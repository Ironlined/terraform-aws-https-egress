locals {
  policy = jsonencode({ workloads = [for w in var.workloads : {
    source = w.source
    mode   = "observe"
    hosts  = sort(distinct([for h in w.hosts : lower(h)]))
  }] })
}
