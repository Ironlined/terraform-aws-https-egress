output "policy_json" {
  description = "Compact JSON for the Gateway. This does not apply rules or route traffic."
  value       = local.policy
  precondition {
    condition     = length(local.policy) <= 4000
    error_message = "Policy exceeds the Gateway CloudFormation parameter limit of 4000 characters."
  }
}
