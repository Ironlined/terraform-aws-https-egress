run "exact" {
  command = plan
  variables {
    workloads = [{ source = "10.2.0.0/24", hosts = ["API.example.com", "api.example.com"] }, { source = "172.16.4.0/23", hosts = ["cdn.example.com"] }]
  }
  assert {
    condition     = jsondecode(output.policy_json).workloads[0].hosts == ["api.example.com"] && jsondecode(output.policy_json).workloads[1].mode == "observe"
    error_message = "Expected exact, normalized hosts and observe mode."
  }
}
run "invalid_0" {
  command = plan
  variables {
    workloads = [{ source = "192.168.0.1/24", hosts = ["example.org"] }]
  }
  expect_failures = [var.workloads]
}
run "invalid_1" {
  command = plan
  variables {
    workloads = [{ source = "172.32.0.0/16", hosts = ["example.org"] }]
  }
  expect_failures = [var.workloads]
}
run "invalid_2" {
  command = plan
  variables {
    workloads = [{ source = "10.0.0.0/7", hosts = ["example.org"] }]
  }
  expect_failures = [var.workloads]
}
run "invalid_3" {
  command = plan
  variables {
    workloads = [{ source = "0.0.0.0/0", hosts = ["example.org"] }]
  }
  expect_failures = [var.workloads]
}
run "invalid_4" {
  command = plan
  variables {
    workloads = [{ source = "::/0", hosts = ["example.org"] }]
  }
  expect_failures = [var.workloads]
}
run "invalid_5" {
  command = plan
  variables {
    workloads = [{ source = "10.0.2.0/24", hosts = ["*.example.org"] }]
  }
  expect_failures = [var.workloads]
}
run "invalid_6" {
  command = plan
  variables {
    workloads = [{ source = "172.20.1.0/24", hosts = ["1.2.3.4"] }]
  }
  expect_failures = [var.workloads]
}
run "invalid_7" {
  command = plan
  variables {
    workloads = [{ source = "192.168.0.0/24", hosts = ["foo-.example.org"] }]
  }
  expect_failures = [var.workloads]
}
run "invalid_8" {
  command = plan
  variables {
    workloads = [{ source = "10.1.0.0/24", hosts = ["example..org"] }]
  }
  expect_failures = [var.workloads]
}
run "overlap" {
  command = plan
  variables {
    workloads = [{ source = "10.0.0.0/16", hosts = ["a.test"] }, { source = "10.0.1.0/24", hosts = ["b.test"] }]
  }
  expect_failures = [var.workloads]
}
run "too_large" {
  command = plan
  variables {
    workloads = [{ source = "10.0.0.0/24", hosts = [for i in range(400) : format("server%d.example.org", i)] }]
  }
  expect_failures = [output.policy_json]
}
