# Auto Decommission AWS Resources

A Terraform-deployed AWS Lambda project that automatically identifies idle EC2 and RDS instances and stops or terminates them based on CPU and network usage thresholds. The Lambda function can optionally send SNS notifications with a summary of actions performed.

---

## **Features**

- Automatically stop or terminate idle EC2 instances.
- Automatically delete idle RDS instances.
- CloudWatch scheduled to run Lambda every 24 hours.
- DRY_RUN mode for safe testing without affecting resources.
- SNS email notifications for all actions taken.
- Fully deployed and managed using Terraform.
- S3 bucket for Lambda package storage with versioning and encryption.

---

## **Architecture**

1. **Lambda Function**: Monitors EC2 & RDS metrics, stops/terminates idle resources.
2. **CloudWatch Event Rule**: Triggers Lambda every 24 hours.
3. **SNS Notification**: Sends summary emails to a configured address.
4. **Terraform**: Manages AWS resources (Lambda, IAM, S3, SNS, CloudWatch).

---

## **Project Structure**
```
auto-decom-project
|-- Makefile
|-- README.md
|-- deploy-makefile.sh
|-- deploy.sh
|-- deploy_backup.sh
|-- destroy-makefile.sh
|-- destroy.sh
|-- lambda
|   |-- lambda_function.py
|   |-- lambda_function_backup.py
|   |-- output.json
|   `-- temp
|       `-- lambda_function.py
|-- output.json
|-- terraform
|   |-- lambda_deployment
|   |   |-- iam.tf
|   |   |-- lambda.tf
|   |   |-- outputs.tf
|   |   |-- provider.tf
|   |   |-- s3.tf
|   |   |-- terraform.tfstate
|   |   |-- terraform.tfstate.backup
|   |   |-- terraform.tfvars
|   |   `-- variables.tf
|   `-- test_environment
|       |-- ec2.tf
|       |-- main.tf
|       |-- outputs.tf
|       |-- provider.tf
|       |-- rds.tf
|       |-- terraform.tfstate
|       |-- terraform.tfstate.backup
|       `-- variables.tf
`-- terraform-cleanup.sh
```

---

## **Setup Instructions**

### **1. Clone the repository**

```bash
git clone <your-repo-url>
cd auto-decom-project
```

### 2. Configure AWS credentials

Make sure AWS CLI is configured:

```bash
aws configure
```
---

### 3. Update Terraform variables

Edit **terraform/lambda_deployment/terraform.tfvars** to configure:

```hcl
region = "us-east-1"
s3_bucket_name = "auto-decom-scripts-bucket"
idle_days = 2
cpu_threshold = 1.0
net_threshold = 1000000
dry_run = true
notification_email = "you@example.com"
```

- Set **dry_run = false** to enable real termination.

### 4. Deploy Lambda and supporting resources

```bash
bash deploy.sh
# or using Makefile
make all
```

This will:

- Package the Lambda function
- Upload to S3
- Deploy Lambda, IAM roles, CloudWatch rules, and SNS topic

---

### 5. Test Lambda manually

```bash
aws lambda invoke --function-name auto-decom-lambda --payload '{}' output.json
cat output.json
```  

---

### 6. Destroy resources

```bash
bash destroy.sh
# or using Makefile
make destroy-test
make destroy-lambda
```

---

# Lambda Function Behavior

- Checks EC2 and RDS instances launched more than IDLE_DAYS ago.
- Compares average CPU and network metrics against thresholds.
- Stops or terminates idle EC2 instances.
- Deletes idle RDS instances.
- Sends an SNS notification with the summary of actions.

---

# Environment Variables

| Variable      | Description                                 |
| ------------- | ------------------------------------------- |
| REGION        | AWS region                                  |
| IDLE_DAYS     | Days since last activity to consider idle   |
| CPU_THRESHOLD | CPU utilization threshold (%)               |
| NET_THRESHOLD | Network in/out threshold (bytes)            |
| DRY_RUN       | `true` to only simulate, `false` to execute |
| SNS_TOPIC_ARN | SNS topic ARN for notifications             |
