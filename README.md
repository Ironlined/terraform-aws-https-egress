# AWS HTTPS egress policy for Terraform

Build a deterministic observe-mode policy locally for one or two private IPv4 networks. Terraform 1.6 or newer. No AWS provider, credentials, subscription, network changes or infrastructure costs for the root module.

## Install from the [Terraform Registry](https://registry.terraform.io/modules/ironlined/https-egress/aws/1.0.0)

```hcl
module "egress" {
  source  = "registry.terraform.io/ironlined/https-egress/aws"
  version = "1.0.0"

  workloads = [{
    source = "10.20.10.0/24"
    hosts  = ["api.example.com", "files.example.com"]
  }]
}

output "policy_json" {
  value = module.egress.policy_json
}
```

## Export a policy without deploying anything

Save the example as `main.tf` in an empty directory with Git, Terraform and Python 3 installed. The explicit Registry hostname works with Terraform and OpenTofu. For OpenTofu, use `tofu` in place of `terraform` in the commands below. Initialization downloads the module. This example only plans the output and saves a local file.

```sh
terraform init
terraform plan "-out=preview.tfplan"
terraform show -json preview.tfplan | python3 -c 'import json,sys,pathlib; pathlib.Path("policy.json").write_text(json.load(sys.stdin)["planned_values"]["outputs"]["policy_json"]["value"],encoding="utf-8")'
```

Inspect `policy.json`. The single workload should use `observe` and contain both example hostnames. Keep the plan out of version control. [Validate a policy with GitHub Actions](https://github.com/marketplace/actions/ironlined-https-egress-policy-check) or [compare a routed gateway with AWS Network Firewall](https://ironlined.dev/vpc-domain-filtering.html#choices) before choosing a deployment model.

For an offline preview from a clone use [examples/preview](examples/preview). Run `terraform test` from the repository root.

The required **workloads** list contains canonical, disjoint RFC 1918 networks and nonempty lists of exact ASCII DNS names. It rejects wildcards, IP literals, URLs and host bits. **policy_json** normalizes case, removes duplicate hostnames and limits the output to 4,000 characters. Treat plans and state as confidential because they contain destinations.

Observe mode records decisions without enforcing an allowlist. This module does not verify traffic paths. [Check hostname coverage](https://ironlined.dev/https-allowlist.html), compare [monthly costs](https://ironlined.dev/gateway-cost.html) and [rehearse rollback](https://ironlined.dev/gateway-quickstart.html). The Gateway covers only routed IPv4 TCP 443 with a visible TLS hostname. URL filtering, IPv6, QUIC and encrypted ClientHello are outside that scope.

The optional [sandbox example](examples/sandbox) uses AWS and can deploy two paid Ironlined Marketplace gateways. Neither the example nor the root policy modifies existing workload routes. Report issues involving sensitive configuration to security@ironlined.dev.
