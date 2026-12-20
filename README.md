# Kubernetes 1.36 Multi-Node Cluster Setup (Rocky Linux 9.7)

Hands-on notes and guides for bootstrapping a multi-node Kubernetes cluster with `kubeadm`, `containerd`, and Calico CNI on Rocky Linux 9.7. All cluster steps in `docs/` were performed manually, and the NGINX sample app was deployed via `kubectl` commands rather than a YAML manifest.

## Cluster Overview
- OS: Rocky Linux 9.7
- Kubernetes: `v1.36.0` (`kubeadm`, `kubelet`, `kubectl`)
- Container Runtime: `containerd`
- Pod Network (CNI): Calico
- Sample Workload: NGINX deployed using `kubectl create deployment` and exposed via NodePort / `port-forward`

## How This Repo Is Organized
- `docs/` — Step-by-step manual runbooks (`01` to `07`)

- `scripts/` — Helper setup script(s) for common node prep (optional reference/reuse; cluster setup itself was done manually)
```bash
chmod +x scripts/common-setup.sh
sudo ./scripts/common-setup.sh
```

- `manifests/` — Optional reference manifest(s) (not required to follow the `kubectl` command flow in `06-nginx-deployment.md`)

- `assets/` — Redacted screenshots/diagrams (if added)

```text
.
├── README.md
├── .gitignore
├── docs/
│   ├── 01-prerequisites.md
│   ├── 02-containerd-installation.md
│   ├── 03-kubernetes-installation.md
│   ├── 04-control-plane-setup.md
│   ├── 05-worker-node-setup.md
   ├── 06-nginx-deployment.md
   └── 07-troubleshooting.md
├── scripts/
├── manifests/
└── assets/

