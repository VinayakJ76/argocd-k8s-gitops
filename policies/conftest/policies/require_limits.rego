package main

deny[msg] {
  input.kind == "Deployment"
  some i
  c := input.spec.template.spec.containers[i]
  not c.resources
  msg := sprintf("container %q must define resources", [c.name])
}

deny[msg] {
  input.kind == "Deployment"
  some i
  c := input.spec.template.spec.containers[i]
  not c.resources.limits.memory
  msg := sprintf("container %q must define resources.limits.memory", [c.name])
}

deny[msg] {
  input.kind == "Deployment"
  some i
  c := input.spec.template.spec.containers[i]
  not c.resources.limits.cpu
  msg := sprintf("container %q must define resources.limits.cpu", [c.name])
}
