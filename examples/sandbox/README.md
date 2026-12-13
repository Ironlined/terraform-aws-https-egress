# Two-zone sandbox

Requires Terraform 1.7+, AWS credentials, a dedicated nonproduction VPC, two public subnets with an internet gateway in separate zones and two free private /24 ranges. The test subnets use a local-only route table. They can reach other VPC resources, so use a dedicated VPC and do not place real workloads in them. The main route table applies briefly during creation. Set AWS_REGION and check your identity with `aws sts get-caller-identity`.

Create a local terraform.tfvars with your own identifiers. Never commit credentials or state.

```hcl
public_subnet_ids = ["subnet-replace-a", "subnet-replace-b"]
networks = ["10.20.10.0/24", "10.20.11.0/24"]
hosts = ["api.example.com"]
image_id = "unused-until-opt-in"
deploy_paid_gateways = false
```

Run `terraform init`, `terraform validate`, then `terraform plan`. The default creates two empty subnets, a route table and associations only if you apply. Do not use an existing production workspace.

## Optional paid evaluation

Subscribe using [Ironlined Gateway on AWS Marketplace](https://aws.amazon.com/marketplace/pp/prodview-43apelczdv5nc). Choose the current regional Marketplace AMI. Both gateways incur infrastructure charges. A seven-day trial covers software for only one eligible instance. The second gateway incurs software charges immediately. The trial converts to paid usage automatically.

Download the exact [public stack](https://ironlined-marketplace-release-downloads-use1.s3.us-east-1.amazonaws.com/gateway/2026.12.09/gateway.json) as gateway.json in this directory. Preserve the bytes. Review its IAM role, autoscaling groups, security groups, routing, logs, addresses and SSM policy before continuing. The example checks the SHA-256 digest and AMI product code. Set image_id to the regional AMI ID and deploy_paid_gateways to true. Review the plan, then use `terraform apply` only when you accept the charges.

The stack creates independent gateway route tables. Test subnets remain on local-only routes until you explicitly connect them. To test with disposable clients, use the matching zone's RoutesA or RoutesB stack output for the association in this example. Never change a production association. Check the decision log and gateway health before considering any policy change. The example always starts in observe mode.

## Rollback

Restore both associations to aws_route_table.local_only.id and apply before disabling gateways. Remove test clients and any separately managed dependencies. Review `terraform plan -destroy`, then run `terraform destroy` in this sandbox only. Verify CloudFormation deletion, instance termination, released addresses and any retained disks or logs. Cancel the subscription separately if finished. Deleting resources does not cancel a Marketplace subscription.

Terraform validation and mock plans do not establish live network behavior. Validate in your own environment.
