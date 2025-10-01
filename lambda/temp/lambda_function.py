import boto3
from datetime import datetime, timezone, timedelta
import os

region = os.environ.get("REGION", "us-east-1")
ec2_client = boto3.client("ec2", region_name=region)
cloudwatch = boto3.client("cloudwatch", region_name=region)
rds_client = boto3.client("rds", region_name=region)

IDLE_DAYS = 2
CPU_THRESHOLD = 1.0
NET_THRESHOLD = 1000000
DRY_RUN = os.environ.get("DRY_RUN", "true").lower() == "true"

def lambda_handler(event, context):
    now = datetime.now(timezone.utc)
    cutoff = now - timedelta(days=IDLE_DAYS)

    # === Check EC2 ===
    instances = ec2_client.describe_instances(Filters=[{"Name":"instance-state-name","Values":["running","stopped"]}])
    for r in instances["Reservations"]:
        for inst in r["Instances"]:
            launch_time = inst["LaunchTime"]
            inst_id = inst["InstanceId"]

            if launch_time > cutoff:
                continue

            cpu = get_metric("AWS/EC2", "CPUUtilization", inst_id, "InstanceId")
            net_in = get_metric("AWS/EC2", "NetworkIn", inst_id, "InstanceId")
            net_out = get_metric("AWS/EC2", "NetworkOut", inst_id, "InstanceId")

            if cpu < CPU_THRESHOLD and net_in < NET_THRESHOLD and net_out < NET_THRESHOLD:
                action = "stop" if inst["State"]["Name"] == "running" else "terminate"
                take_action_ec2(inst_id, action)

    # === Check RDS ===
    rds_instances = rds_client.describe_db_instances()["DBInstances"]
    for db in rds_instances:
        db_id = db["DBInstanceIdentifier"]
        launch_time = db["InstanceCreateTime"]

        if launch_time > cutoff:
            continue

        cpu = get_metric("AWS/RDS", "CPUUtilization", db_id, "DBInstanceIdentifier")
        net_in = get_metric("AWS/RDS", "NetworkReceiveThroughput", db_id, "DBInstanceIdentifier")
        net_out = get_metric("AWS/RDS", "NetworkTransmitThroughput", db_id, "DBInstanceIdentifier")

        if cpu < CPU_THRESHOLD and net_in < NET_THRESHOLD and net_out < NET_THRESHOLD:
            take_action_rds(db_id)

def get_metric(namespace, metric, resource_id, dimension_name):
    stats = cloudwatch.get_metric_statistics(
        Namespace=namespace,
        MetricName=metric,
        Dimensions=[{"Name": dimension_name, "Value": resource_id}],
        StartTime=datetime.utcnow()-timedelta(days=IDLE_DAYS),
        EndTime=datetime.utcnow(),
        Period=3600,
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
    rds_client.delete_db_instance(DBInstanceIdentifier=db_id, SkipFinalSnapshot=True, DeleteAutomatedBackups=True)
    print(f"Deleted RDS {db_id}")
