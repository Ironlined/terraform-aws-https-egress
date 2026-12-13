mock_provider "aws" {}
variables {
  hosts             = ["api.example.org"]
  networks          = ["10.20.0.0/24", "10.20.1.0/24"]
  public_subnet_ids = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  image_id          = "ami-0123456789abcdef0"
}
override_data {
  target = data.aws_subnet.public[0]
  values = { availability_zone = "us-east-1a", vpc_id = "vpc-0123456789abcdef0" }
}
override_data {
  target = data.aws_subnet.public[1]
  values = { availability_zone = "us-east-1b", vpc_id = "vpc-0123456789abcdef0" }
}
run "isolated" {
  command = plan
  assert {
    condition     = length(aws_cloudformation_stack.gateway) == 0 && length(aws_subnet.test) == 2
    error_message = "Default should not create any gateway."
  }
}
run "opt_in" {
  command = plan
  variables { deploy_paid_gateways = true }
  assert {
    condition     = length(aws_cloudformation_stack.gateway) == 1 && length(aws_route_table_association.test) == 2
    error_message = "Expected a single stack and two test subnet associations."
  }
}
