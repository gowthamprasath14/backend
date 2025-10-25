# AWS Resources

# EC2 Instance
resource "aws_instance" "vm" {
  count = var.aws_instance_type != "" ? 1 : 0
  
  ami           = data.aws_ami.latest_amazon_linux.id
  instance_type = var.aws_instance_type
  
  tags = {
    Name        = "infra-automation-vm"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

data "aws_ami" "latest_amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# S3 Bucket
resource "aws_s3_bucket" "bucket" {
  count = var.aws_bucket_name != "" ? 1 : 0
  
  bucket = var.aws_bucket_name

  tags = {
    Name        = "infra-automation-bucket"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_public_access_block" "bucket" {
  count = var.aws_bucket_name != "" ? 1 : 0
  
  bucket = aws_s3_bucket.bucket[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# VPC
resource "aws_vpc" "main" {
  count = var.aws_vpc_cidr != "" ? 1 : 0
  
  cidr_block           = var.aws_vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "infra-automation-vpc"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

resource "aws_subnet" "main" {
  count = var.aws_vpc_cidr != "" ? 1 : 0
  
  vpc_id            = aws_vpc.main[0].id
  cidr_block        = cidrsubnet(var.aws_vpc_cidr, 8, 1)
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name        = "infra-automation-subnet"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

data "aws_availability_zones" "available" {
  state = "available"
}

resource "aws_internet_gateway" "main" {
  count = var.aws_vpc_cidr != "" ? 1 : 0
  
  vpc_id = aws_vpc.main[0].id

  tags = {
    Name        = "infra-automation-igw"
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}
