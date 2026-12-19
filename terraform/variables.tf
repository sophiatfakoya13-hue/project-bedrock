variable "use_emulator" {
  description = "Whether to use the local AWS Emulator for Terraform rehearsal"
  type        = bool
  default     = false
}

variable "region" {
  description = "AWS region for Project Bedrock"
  type        = string
  default     = "us-east-1"
}

variable "student_id" {
  description = "AltSchool student ID normalized to lowercase letters and digits"
  type        = string
  default     = "altsoebar0260109"
}

variable "project_tag" {
  description = "Required project tag for all AWS resources"
  type        = string
  default     = "barakat-2026-capstone"
}