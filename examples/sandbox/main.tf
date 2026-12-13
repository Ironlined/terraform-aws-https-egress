terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "name" {
  type        = string
  description = "Unique sandbox stack name."
  default     = "ironlined-egress-lab"
  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{0,49}$", var.name))
    error_message = "Use a short CloudFormation name starting with a letter."
  }
}
variable "image_id" {
  type        = string
  description = "Current regional AMI ID selected from the Ironlined Gateway Marketplace listing."
}
variable "public_subnet_ids" {
  type        = tuple([string, string])
  description = "Two existing public IPv4 subnets, in separate zones of the same sandbox VPC."
}
variable "networks" {
  type        = tuple([string, string])
  description = "Two unused private /24 networks in the sandbox VPC."
  validation {
    condition     = alltrue([for cidr in var.networks : endswith(cidr, "/24")])
    error_message = "Use two unused private /24 networks."
  }
}
variable "hosts" {
  type        = list(string)
  description = "Exact hostnames to observe."
}
variable "deploy_paid_gateways" {
  type        = bool
  default     = false
  description = "Requires a subscription and creates two billed instances. Does not connect test clients."
}
data "aws_subnet" "public" {
  count = 2
  id    = var.public_subnet_ids[count.index]
}
data "aws_ami" "gateway" {
  count  = var.deploy_paid_gateways ? 1 : 0
  owners = ["aws-marketplace"]
  filter {
    name   = "image-id"
    values = [var.image_id]
  }
  filter {
    name   = "product-code"
    values = ["2ia6yiswv0uaa10j5zpxh3mg"]
  }
  filter {
    name   = "state"
    values = ["available"]
  }
}
module "policy" {
  source    = "../.."
  workloads = [for cidr in var.networks : { source = cidr, hosts = var.hosts }]
}
resource "aws_route_table" "local_only" {
  vpc_id = data.aws_subnet.public[0].vpc_id
  route  = []
  lifecycle {
    precondition {
      condition     = data.aws_subnet.public[0].vpc_id == data.aws_subnet.public[1].vpc_id && data.aws_subnet.public[0].availability_zone != data.aws_subnet.public[1].availability_zone
      error_message = "Select two zones in the same sandbox VPC."
    }
  }
}
resource "aws_subnet" "test" {
  count                   = 2
  vpc_id                  = aws_route_table.local_only.vpc_id
  availability_zone       = data.aws_subnet.public[count.index].availability_zone
  cidr_block              = var.networks[count.index]
  map_public_ip_on_launch = false
}
resource "aws_route_table_association" "test" {
  count          = 2
  subnet_id      = aws_subnet.test[count.index].id
  route_table_id = aws_route_table.local_only.id
}
locals {
  template = try(file("${path.module}/gateway.json"), "")
}
resource "aws_cloudformation_stack" "gateway" {
  count         = var.deploy_paid_gateways ? 1 : 0
  name          = var.name
  template_body = local.template
  capabilities  = ["CAPABILITY_IAM"]
  parameters = {
    VpcId         = aws_route_table.local_only.vpc_id
    ZoneA         = aws_subnet.test[0].availability_zone
    ZoneB         = aws_subnet.test[1].availability_zone
    PublicSubnetA = var.public_subnet_ids[0]
    PublicSubnetB = var.public_subnet_ids[1]
    ClientCidrA   = aws_subnet.test[0].cidr_block
    ClientCidrB   = aws_subnet.test[1].cidr_block
    ImageId       = data.aws_ami.gateway[0].id
    PolicyJson    = module.policy.policy_json
  }
  lifecycle {
    precondition {
      condition     = sha256(local.template) == "64abb51b8d21d7c8ba5728e6ad6f9b9e4d0937a92316accac7ba827fce071334"
      error_message = "Use the exact reviewed public Gateway template."
    }
  }
}
output "observe_policy" { value = module.policy.policy_json }
output "test_subnets" { value = aws_subnet.test[*].id }
output "gateway_outputs" { value = aws_cloudformation_stack.gateway[*].outputs }
