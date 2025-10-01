.PHONY: all package upload deploy test-env destroy-test destroy-lambda clean

LAMBDA_DIR=lambda
LAMBDA_FILE=lambda_function.py
ZIP_FILE=lambda_package.zip
S3_BUCKET=auto-decom-scripts-bucket
REGION=us-east-1

all: deploy package upload test-env

package:
	@echo "📦 Zipping Lambda function..."
	cd $(LAMBDA_DIR) && zip -r $(ZIP_FILE) $(LAMBDA_FILE)

upload:
	@echo "☁️ Uploading Lambda package to S3..."
	aws s3 cp $(LAMBDA_DIR)/$(ZIP_FILE) s3://$(S3_BUCKET)/lambda_package.zip --region $(REGION)

deploy:
	@echo "🚀 Deploying Terraform (lambda_deployment)..."
	cd terraform/lambda_deployment && terraform init && terraform apply -auto-approve

test-env:
	@echo "🖥️ Deploying test environment..."
	cd terraform/test_environment && terraform init && terraform apply -auto-approve

destroy-test:
	@echo "💥 Destroying test environment..."
	cd terraform/test_environment && terraform destroy -auto-approve

destroy-lambda:
	@echo "💥 Destroying lambda deployment..."
	cd terraform/lambda_deployment && terraform destroy -auto-approve

destroy-all: destroy-test destroy-lambda clean
	@echo "✅ All resources destroyed!"

clean:
	@echo "🧹 Cleaning up local Lambda package..."
	rm -f $(LAMBDA_DIR)/$(ZIP_FILE)
