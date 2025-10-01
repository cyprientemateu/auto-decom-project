import boto3
from datetime import datetime, timedelta, timezone
import os
import json

# === Config from environment variables ===
DRY_RUN = os.environ.get("DRY_RUN", "true").lower() == "true"
IDLE_DAYS = int(os.environ.get("IDLE_DAYS", "2"))
CPU_THRESHOLD = float(os.environ.get("CPU_THRESHOLD", "1"))
NET_THRESHOLD = float(os.environ.get("NET_THRESHOLD", "1000000"))
REGION = os.environ.get("REGION", "us-east-1")
SNS_TOPIC_ARN = os.environ.get("SNS_TOPIC_ARN")

# === AWS clients ===
ec2_client = boto3.client("ec2", region_name=REGION)
rds_client = boto3.client("rds", region_name=REGION)
cloudwatch = boto3.client("cloudwatch", region_name=REGION)
sns_client = boto3.client("sns", region_name=REGION)

def lambda_handler(event, context):
    now = datetime.now(timezone.utc)
    cutoff = now - timedelta(days=IDLE_DAYS)
    
    summary = {"ec2": [], "rds": []}
    print(f"Checking EC2 instance {inst_id}, state={inst['State']['Name']}, launch_time={launch_time}")
    print(f"CPU={cpu}, NET_IN={net_in}, NET_OUT={net_out}")

    # === Check EC2 ===
    instances = ec2_client.describe_instances(Filters=[{"Name":"instance-state-name","Values":["running","stopped"]}])
    for r in instances["Reservations"]:
        for inst in r["Instances"]:
            launch_time = inst["LaunchTime"]
            inst_id = inst["InstanceId"]

            if launch_time > cutoff:
                summary["ec2"].append({"InstanceId": inst_id, "action": "skipped (recently launched)"})
                continue

            cpu = get_metric("AWS/EC2", "CPUUtilization", inst_id, "InstanceId")
            net_in = get_metric("AWS/EC2", "NetworkIn", inst_id, "InstanceId")
            net_out = get_metric("AWS/EC2", "NetworkOut", inst_id, "InstanceId")

            if cpu < CPU_THRESHOLD and net_in < NET_THRESHOLD and net_out < NET_THRESHOLD:
                action = "stop" if inst["State"]["Name"] == "running" else "terminate"
                take_action_ec2(inst_id, action)
                summary["ec2"].append({"InstanceId": inst_id, "action": f"{action} (low usage)"})
            else:
                summary["ec2"].append({"InstanceId": inst_id, "action": "skipped (usage above threshold)"})

    # === Check RDS ===
    rds_instances = rds_client.describe_db_instances()["DBInstances"]
    for db in rds_instances:
        db_id = db["DBInstanceIdentifier"]
        launch_time = db["InstanceCreateTime"]

        if launch_time > cutoff:
            summary["rds"].append({"DBInstanceId": db_id, "action": "skipped (recently launched)"})
            continue

        cpu = get_metric("AWS/RDS", "CPUUtilization", db_id, "DBInstanceIdentifier")
        net_in = get_metric("AWS/RDS", "NetworkReceiveThroughput", db_id, "DBInstanceIdentifier")
        net_out = get_metric("AWS/RDS", "NetworkTransmitThroughput", db_id, "DBInstanceIdentifier")

        if cpu < CPU_THRESHOLD and net_in < NET_THRESHOLD and net_out < NET_THRESHOLD:
            take_action_rds(db_id)
            summary["rds"].append({"DBInstanceId": db_id, "action": "deleted (low usage)"})
        else:
            summary["rds"].append({"DBInstanceId": db_id, "action": "skipped (usage above threshold)"})

    # === Send SNS notification ===
    if SNS_TOPIC_ARN:
        sns_message = json.dumps(summary, default=str, indent=2)
        if DRY_RUN:
            print(f"[DRY RUN] Would send SNS notification:\n{sns_message}")
        else:
            sns_client.publish(
                TopicArn=SNS_TOPIC_ARN,
                Subject="Auto Decommission Summary",
                Message=sns_message
            )

    return summary

def get_metric(namespace, metric, resource_id, dimension_name):
    now = datetime.utcnow()
    start_time = now - timedelta(hours=24)
    end_time = now
    if start_time >= end_time:
        start_time = end_time - timedelta(minutes=5)
    stats = cloudwatch.get_metric_statistics(
        Namespace=namespace,
        MetricName=metric,
        Dimensions=[{"Name": dimension_name, "Value": resource_id}],
        StartTime=start_time,
        EndTime=end_time,
        Period=300,
        Statistics=["Average"]
    )
    datapoints = stats.get("Datapoints", [])
    return datapoints[-1]["Average"] if datapoints else 0.0

def take_action_ec2(inst_id, action):
    if DRY_RUN:
        print(f"[DRY RUN] Would {action} EC2 instance {inst_id}")
        return
    if action == "stop":
        ec2_client.stop_instances(InstanceIds=[inst_id])
        print(f"Stopped EC2 {inst_id}")
    else:
        ec2_client.terminate_instances(InstanceIds=[inst_id])
        print(f"Terminated EC2 {inst_id}")

def take_action_rds(db_id):
    if DRY_RUN:
        print(f"[DRY RUN] Would delete RDS {db_id}")
        return
    rds_client.delete_db_instance(
        DBInstanceIdentifier=db_id,
        SkipFinalSnapshot=True,
        DeleteAutomatedBackups=True
    )
    print(f"Deleted RDS {db_id}")
