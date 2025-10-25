# AWS Variables
variable "aws_role_arn" {
  description = "AWS IAM Role ARN for assume role"
  type        = string
  default     = ""
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "aws_instance_type" {
  description = "AWS EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "aws_bucket_name" {
  description = "AWS S3 bucket name"
  type        = string
  default     = ""
}

variable "aws_vpc_cidr" {
  description = "AWS VPC CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

# GCP Variables
variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
  default     = ""
}

variable "gcp_zone" {
  description = "GCP zone"
  type        = string
  default     = "us-central1-a"
}

variable "gcp_machine_type" {
  description = "GCP compute instance machine type"
  type        = string
  default     = "e2-medium"
}

variable "gcp_bucket_name" {
  description = "GCP storage bucket name"
  type        = string
  default     = ""
}

variable "gcp_network_name" {
  description = "GCP network name"
  type        = string
  default     = "default"
}

variable "gcp_credentials_path" {
  description = "Path to GCP service account credentials JSON"
  type        = string
  default     = ""
}

# Azure Variables
variable "azure_client_id" {
  description = "Azure client ID"
  type        = string
  default     = ""
}

variable "azure_client_secret" {
  description = "Azure client secret"
  type        = string
  default     = ""
  sensitive   = true
}

variable "azure_tenant_id" {
  description = "Azure tenant ID"
  type        = string
  default     = ""
}

variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
  default     = ""
}

variable "azure_vm_size" {
  description = "Azure VM size"
  type        = string
  default     = "Standard_B1s"
}

variable "azure_storage_account" {
  description = "Azure storage account name"
  type        = string
  default     = ""
}

variable "azure_vnet_cidr" {
  description = "Azure VNet CIDR block"
  type        = string
  default     = "10.1.0.0/16"
}
