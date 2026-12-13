# AWS HTTPS egress policy for Terraform

Build a deterministic observe-mode policy locally for one or two private IPv4 networks. Terraform 1.6 or newer. No AWS provider, credentials, subscription, network changes or infrastructure costs for the root module.

```hcl
module "egress" {
  source = "git::https://github.com/Ironlined/terraform-aws-https-egress.git?ref=v1.0.0"
  workloads = [{
    source = "10.20.10.0/24"
    hosts  = ["api.example.com", "files.example.com"]
  }]
}

output "policy_json" {
  value = module.egress.policy_json
}
```

Run `terraform init`, then `terraform plan` in an empty working directory containing the example. Inspect the JSON in the plan. For an offline preview from a clone use [examples/preview](examples/preview). Run `terraform test` from the repository root.

The required **workloads** list contains canonical, disjoint RFC 1918 networks and nonempty lists of exact ASCII DNS names. It rejects wildcards, IP literals, URLs and host bits. **policy_json** normalizes case, removes duplicate hostnames and limits the output to 4,000 characters. Treat plans and state as confidential because they contain destinations.

Observe mode records decisions without enforcing an allowlist. This module does not verify traffic paths. [Check hostname coverage](https://ironlined.dev/https-allowlist.html), compare [monthly costs](https://ironlined.dev/gateway-cost.html) and [rehearse rollback](https://ironlined.dev/gateway-quickstart.html). The Gateway covers only routed IPv4 TCP 443 with a visible TLS hostname. URL filtering, IPv6, QUIC and encrypted ClientHello are outside that scope.

The optional [sandbox example](examples/sandbox) uses AWS and can deploy two paid Ironlined Marketplace gateways. Neither the example nor the root policy modifies existing workload routes. Report issues involving sensitive configuration to security@ironlined.dev.
