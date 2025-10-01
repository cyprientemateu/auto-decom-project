#!/bin/bash
set -e

LAMBDA_DIR=lambda
REGION=us-east-1

echo "🧹 Destroying test environment..."
cd terraform/test_environment
terraform destroy -auto-approve
cd ../..

echo "🧹 Destroying Lambda function and CloudWatch schedule..."
cd terraform/lambda_deployment
terraform destroy -auto-approve
cd ../..

echo "📦 Cleaning local Lambda package..."
cd $LAMBDA_DIR
rm -f lambda_package.zip
rm -rf package
cd ..

echo "✅ All resources destroyed!"
