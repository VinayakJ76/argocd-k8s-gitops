package main

deny[msg] {
  input.kind == "Deployment"
  some i
  c := input.spec.template.spec.containers[i]
  not c.readinessProbe
  msg := sprintf("container %q must define readinessProbe", [c.name])
}

deny[msg] {
  input.kind == "Deployment"
  some i
  c := input.spec.template.spec.containers[i]
  not c.livenessProbe
  msg := sprintf("container %q must define livenessProbe", [c.name])
}
