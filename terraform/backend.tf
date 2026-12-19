terraform {
  backend "s3" {
    bucket       = "bedrock-tfstate-altsoebar0260109"
    key          = "project-bedrock/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
