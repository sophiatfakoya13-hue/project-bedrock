# Project Bedrock: InnovateMart's First Production Deployment on Amazon EKS

## Architecture

Project Bedrock deploys Google's Online Boutique microservices application to Amazon EKS using Terraform, Helm, Amazon ECR, Amazon ElastiCache for Redis, and AWS Load Balancer Controller.

The infrastructure includes:

- A custom VPC with public and private subnets across two Availability Zones
- One NAT Gateway for private subnet outbound access
- Amazon EKS Kubernetes 1.37 cluster
- Managed node group with three `t3.medium` nodes
- Amazon ECR repositories for 11 microservices
- Amazon ElastiCache Redis for cart storage
- AWS Secrets Manager for the Redis connection string
- AWS Load Balancer Controller and internet-facing Application Load Balancer
- kube-prometheus-stack for Prometheus and Grafana monitoring
- GitHub Actions CI/CD using AWS IAM OIDC federation

![Project Bedrock Architecture](architecture.png)

## Prerequisites

Install and configure the following tools:

- Terraform
- AWS CLI
- kubectl
- Helm 3
- Docker
- Git
- GitHub account and repository
- AWS account with permissions to create the required infrastructure

Verify the tools:

```bash
terraform version
aws --version
kubectl version --client
helm version
docker --version
git --version
```

Configure AWS CLI credentials:

```bash
aws configure
```

Set the AWS region to:

```text
us-east-1
```

## Rehearsal on AWS Emulator

The Terraform configuration was tested locally using the AWS Emulator before deploying to AWS.

Start the emulator using Docker:

```bash
docker run --rm -d --name aws-emulator --memory=2g -p 127.0.0.1:9297:9297 \
-e HOME="$HOME" -v "$HOME/.aws/emulator:$HOME/.aws/emulator" \
aws-emulator -p 9297 --telemetry off
```

Unset any real AWS credentials and configure the emulator environment:

```bash
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE

export AWS_ENDPOINT_URL=https://127.0.0.1:9297
export AWS_SHARED_CREDENTIALS_FILE=~/.aws/emulator/9297/emulator_credentials
export AWS_CONFIG_FILE=~/.aws/emulator/9297/config
export AWS_CA_BUNDLE=~/.aws/emulator/9297/ca.pem
export AWS_REGION=us-east-1
export AWS_EC2_METADATA_DISABLED=true
export AWS_DISABLE_HOST_PREFIX_INJECTION=true
```

Verify the emulator connection:

```bash
aws sts get-caller-identity
```

Navigate to the Terraform directory:

```bash
cd ~/project-bedrock/terraform
```

Initialize Terraform using the local emulator backend:

```bash
terraform init -reconfigure
```

Validate the configuration:

```bash
terraform validate
```

Apply the configuration:

```bash
terraform apply -var-file="emulator.tfvars"
```

After the apply completes, run a second plan:

```bash
terraform plan -var-file="emulator.tfvars"
```

The second plan should report:

```text
No changes. Your infrastructure matches the configuration.
```

The emulator evidence is saved in:

- `evidence/emulator-apply.txt`
- `evidence/emulator-replan.txt`

## Deploy

The infrastructure is deployed to AWS using Terraform.

Navigate to the Terraform directory:

```bash
cd terraform
```

Initialize Terraform:

```bash
terraform init
```

Validate the configuration:

```bash
terraform validate
```

Review the infrastructure changes:

```bash
terraform plan
```

Apply the infrastructure:

```bash
terraform apply
```

Configure kubectl to connect to the EKS cluster:

```bash
aws eks update-kubeconfig \
  --region us-east-1 \
  --name project-bedrock-cluster
```

Check the cluster nodes:

```bash
kubectl get nodes
```

The Online Boutique application is built from the source code in `src/`. The 11 microservice images are built for `linux/amd64` and pushed to their respective Amazon ECR repositories.

The application is deployed using Helm:

```bash
helm upgrade --install onlineboutique ./helm-chart \
  --namespace online-boutique \
  --create-namespace \
  --values helm/values-eks.yaml
```

Apply the Ingress resource:

```bash
kubectl apply -f k8s/ingress.yaml
```

Check the application deployment:

```bash
kubectl get pods -n online-boutique
kubectl get services -n online-boutique
kubectl get ingress -n online-boutique
```

The frontend is exposed through an internet-facing Application Load Balancer.

## Pipeline

GitHub Actions is used to automate Terraform and application deployment.

The Terraform workflow is located at:

```text
.github/workflows/terraform.yml
```

It runs Terraform formatting checks, validation, and a plan for pull requests. Terraform apply runs when changes are pushed to the main branch.

The application deployment workflow is located at:

```text
.github/workflows/deploy.yml
```

It builds the 11 microservice images, pushes them to Amazon ECR, configures kubectl, and deploys Online Boutique using Helm.

AWS authentication is handled through IAM OIDC federation. Long-lived AWS access keys are not stored in GitHub Actions.

## Teardown

To reduce AWS costs, destroy the infrastructure when it is no longer needed.

Delete the Ingress first and wait for the associated Application Load Balancer to be removed:

```bash
kubectl delete -f k8s/ingress.yaml
```

Uninstall the monitoring release:

```bash
helm uninstall kps -n monitoring
```

Uninstall Online Boutique:

```bash
helm uninstall onlineboutique -n online-boutique
```

Uninstall AWS Load Balancer Controller:

```bash
helm uninstall aws-load-balancer-controller -n kube-system
```

Destroy the Terraform infrastructure:

```bash
cd terraform
terraform destroy
```

The Terraform state bucket should only be deleted after grading is complete and the state is no longer required.

AWS resources such as EKS nodes, NAT Gateway, and ElastiCache incur charges while running. Destroy the infrastructure after testing to avoid unnecessary costs.
