#!/bin/bash
set -e

LAMBDA_DIR=lambda
ZIP_FILE=lambda_package.zip
REGION=us-east-1

echo "🚀 Initializing Terraform for Lambda deployment..."
cd terraform/lambda_deployment
terraform init

# 1️⃣ Create the S3 bucket first
echo "☁️ Ensuring S3 bucket exists..."
terraform apply -auto-approve -target=aws_s3_bucket.scripts_bucket

cd ../..

echo "📦 Packaging Lambda..."
cd $LAMBDA_DIR

# Clean old build
rm -f $ZIP_FILE
rm -rf package

# Add Lambda function code
zip -r $ZIP_FILE lambda_function.py

cd ..

# 2️⃣ Upload Lambda package to the S3 bucket created by Terraform
S3_BUCKET=$(terraform -chdir=terraform/lambda_deployment output -raw s3_bucket)
echo "☁️ Uploading Lambda to S3 bucket $S3_BUCKET..."
aws s3 cp $LAMBDA_DIR/$ZIP_FILE s3://$S3_BUCKET/lambda_package.zip --region $REGION

# 3️⃣ Deploy Lambda function and CloudWatch schedule
echo "🚀 Deploying Lambda with Terraform..."
cd terraform/lambda_deployment
terraform apply -auto-approve
cd ../..

# 4️⃣ Deploy test environment
echo "🧪 Setting up test environment..."
cd terraform/test_environment
terraform init 
terraform apply -auto-approve
cd ../..

echo "✅ Deployment complete!"
