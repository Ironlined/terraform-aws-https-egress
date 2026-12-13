variable "workloads" {
  description = "One or two disjoint RFC 1918 networks with exact HTTPS destinations. Always generates observe mode."
  type = list(object({
    source = string
    hosts  = list(string)
  }))
  nullable = false
  validation {
    condition = length(var.workloads) >= 1 && length(var.workloads) <= 2 && alltrue([
      for w in var.workloads : try(
        cidrhost(w.source, 0) == split("/", w.source)[0] &&
        tostring(tonumber(split("/", w.source)[1])) == split("/", w.source)[1] &&
        anytrue([
          for private in ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"] :
          cidrhost(format("%s/%s", split("/", w.source)[0], split("/", private)[1]), 0) == split("/", private)[0] &&
          tonumber(split("/", w.source)[1]) >= tonumber(split("/", private)[1])
          ]) && length(w.hosts) > 0 && alltrue([
          for h in w.hosts : length(h) <= 253 && can(regex("^[A-Za-z0-9.-]+$", h)) &&
          !can(regex("^[0-9.]+$", h)) && length(split(".", h)) >= 2 &&
          alltrue([for label in split(".", h) : can(regex("^[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?$", label))])
      ]), false)
    ])
    error_message = "Supply one or two canonical private IPv4 networks, each with at least one exact DNS name. URLs, wildcards and IPs are invalid."
  }
  validation {
    condition = length(var.workloads) != 2 || try(length(distinct([
      for w in var.workloads : cidrhost(format("%s/%d", split("/", w.source)[0], min([for n in var.workloads : tonumber(split("/", n.source)[1])]...)), 0)
    ])) == 2, false)
    error_message = "Workload networks must not overlap."
  }
}
