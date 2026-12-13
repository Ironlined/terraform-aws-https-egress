module "preview" {
  source = "../.."
  workloads = [
    { source = "10.20.10.0/24", hosts = ["api.example.com", "files.example.com"] }
  ]
}
output "policy_json" {
  value = module.preview.policy_json
}
