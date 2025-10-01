#!/bin/bash
set -e

LAMBDA_DIR=lambda
ZIP_FILE=lambda_package.zip
S3_BUCKET=auto-decom-scripts-bucket
REGION=us-east-1

echo "📦 Packaging Lambda..."
cd $LAMBDA_DIR

# Clean old build
rm -f $ZIP_FILE
rm -rf package

# Install dependencies if requirements.txt exists
if [ -f requirements.txt ]; then
    echo "📥 Installing dependencies from requirements.txt..."
    pip install -r requirements.txt --target ./package
    cd package
    zip -r9 ../$ZIP_FILE .
    cd ..
fi

# Add Lambda function code
zip -g $ZIP_FILE lambda_function.py

cd ..

echo "☁️ Uploading Lambda to S3..."
aws s3 cp $LAMBDA_DIR/$ZIP_FILE s3://$S3_BUCKET/lambda_package.zip --region $REGION

echo "🚀 Deploying Lambda with Terraform..."
cd terraform/lambda_deployment
terraform init
terraform apply -auto-approve
cd ../..

echo "🧪 Setting up test environment..."
cd terraform/test_environment
terraform init 
terraform apply -auto-approve
cd ../..

echo "✅ Deployment complete!"
