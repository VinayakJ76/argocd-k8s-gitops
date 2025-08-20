# Argo CD GitOps Kubernetes Deployment with Auto-Validations

This repository is a **complete, opinionated** starter for deploying Kubernetes apps with **Argo CD** and **auto validations**.
It uses:
- **Kustomize** for environment overlays
- **Argo CD** (App-of-Apps) to deploy apps and platform policies
- **Kyverno** for in-cluster admission policies (fail at admission)
- **Conftest/OPA** (Rego) for policy-as-code in CI (fail at PR)
- **kubeconform** for Kubernetes schema validation
- **kube-linter** for best-practice checks
- **yamllint** for YAML quality
- **pre-commit** to enforce local checks before commit

> Tip: If you typed "AGRO-CD", this project assumes you meant **Argo CD** 😉

---

## Repo Layout

```
.
├─ argocd/
│  ├─ namespace.yaml
│  ├─ project.yaml
│  ├─ app-of-apps.yaml
│  └─ applications/
│     ├─ policies.yaml
│     └─ microservice-dev.yaml
├─ apps/
│  └─ microservice/
│     ├─ base/
│     │  ├─ deployment.yaml
│     │  ├─ service.yaml
│     │  └─ kustomization.yaml
│     └─ overlays/
│        ├─ dev/
│        │  ├─ kustomization.yaml
│        │  ├─ configmap.yaml
│        │  ├─ hpa.yaml
│        │  ├─ ingress.yaml
│        │  └─ patch-resources.yaml
│        └─ prod/
│           ├─ kustomization.yaml
│           ├─ configmap.yaml
│           ├─ hpa.yaml
│           ├─ ingress.yaml
│           └─ patch-resources.yaml
├─ policies/
│  ├─ kyverno/
│  │  ├─ require-limits.yaml
│  │  ├─ disallow-latest-tag.yaml
│  │  └─ require-probes.yaml
│  └─ conftest/
│     ├─ policies/
│     │  ├─ no_latest_tag.rego
│     │  ├─ require_limits.rego
│     │  └─ require_probes.rego
│     └─ testdata/ # sample manifests gathered via Kustomize in CI
├─ .github/workflows/ci.yaml
├─ .pre-commit-config.yaml
└─ tools/
   └─ scripts/
      ├─ render.sh
      └─ validate.sh
```

---

## Quick Start

### 0) Prereqs

- A Kubernetes cluster (kind, k3d, GKE, EKS, AKS—anything)
- `kubectl`, `kustomize`, `helm` (optional), `git`

### 1) Install Argo CD (one-time, cluster bootstrap)

```bash
kubectl create namespace argocd
# Option A: official manifests (version pin recommended)
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Expose the Argo CD server (dev only)
kubectl port-forward svc/argocd-server -n argocd 8080:443
# Initial password:
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
```

### 2) Point Argo CD at this repo & sync the **App-of-Apps**

Apply the bootstrap manifests to register apps/policies:

```bash
kubectl apply -f argocd/namespace.yaml
kubectl apply -f argocd/project.yaml
kubectl apply -f argocd/app-of-apps.yaml
```

Argo CD will create two child Applications from `argocd/applications/`:
- `policies` → installs Kyverno & policies
- `microservice-dev` → deploys the sample service to the `dev` namespace

### 3) CI Validations (PR checks)

GitHub Actions is configured in `.github/workflows/ci.yaml` to run on PRs:
- `kustomize build` → render manifests for each overlay
- `kubeconform` → schema validation
- `kube-linter` → best-practices
- `conftest` → policy-as-code (no `:latest`, limits, probes)
- `yamllint` → YAML hygiene

### 4) Local Validations

```bash
pre-commit install
# Then on each commit, hooks auto-run. Or run them all:
pre-commit run --all-files

# Or manually:
./tools/scripts/render.sh
./tools/scripts/validate.sh
```

### 5) Promote to Prod

Copy `argocd/applications/microservice-dev.yaml` to a `microservice-prod.yaml` and point its `path` to `apps/microservice/overlays/prod`. Or make a second ApplicationSet if desired.

---

## Customization

- Replace the sample app in `apps/microservice` with your own (Helm or raw YAML).
- Add more apps under `apps/` and create corresponding Argo CD Application manifests in `argocd/applications/`.
- Tune Kyverno & Rego policies to your org standards.

Happy GitOps!
