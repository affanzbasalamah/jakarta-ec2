variable "aws_region" {
  description = "AWS region to deploy the EC2 instance. Change this to switch regions."
  type        = string
  default     = "ap-southeast-3" # Jakarta
}

variable "instance_type" {
  description = "EC2 instance type. t3.micro is free tier eligible in ap-southeast-3."
  type        = string
  default     = "t3.micro"
}

variable "project_name" {
  description = "Name tag applied to the EC2 instance and related resources."
  type        = string
  default     = "affanz-jakarta-ec2"
}

variable "aws_profile" {
  description = "AWS CLI profile to use for authentication."
  type        = string
  default     = "affanzbasalamah"
}
