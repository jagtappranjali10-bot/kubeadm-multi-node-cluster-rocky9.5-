# 03. Install kubeadm, kubelet, and kubectl

Run these steps on **all nodes** (control plane and worker.

## 1. Add Kubernetes Repository

A repository (repo) is where Linux finds and downloads software packages.

```bash
cat <<'EOF' | sudo tee /etc/yum.repos.d/kubernetes.repo
[kubernetes]
name=Kubernetes
baseurl=[https://pkgs.k8s.io/core:/stable:/v1.35/rpm/](https://pkgs.k8s.io/core:/stable:/v1.35/rpm/)
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=[https://pkgs.k8s.io/core:/stable:/v1.35/rpm/repodata/repomd.xml.key
EOF
```

```bash
- curl -Iv https://pkgs.k8s.io
- sudo dnf makecache
- sudo dnf repolist
```

What each field means:
 * cat <<'EOF' | sudo tee ... — writes the multi-line repo file cleanly.
 * [kubernetes] — unique repository ID.
 * name — display name of the repository.
 * baseurl — package source URL.
 * enabled=1 — allows dnf/yum to use this repo.
 * gpgcheck=1 — verifies downloaded RPM signatures.
 * repo_gpgcheck=1 — verifies repository metadata integrity.
 * gpgkey — public key URL used for signature verification.

## 2. Check Available Packages
```bash
- sudo dnf repolist
- sudo dnf makecache
- sudo dnf list --available kubeadm kubelet kubectl
```

## 3. Install Components
```bash
- sudo yum install -y kubeadm kubelet kubectl
- sudo systemctl enable --now kubelet
```

## Core components:
 * kubeadm — creates, initializes, and manages/joins Kubernetes clusters.
 * kubelet — node agent that runs and manages pods/containers on each node.
 * kubectl — CLI tool used to talk to the Kubernetes API server and manage resources.

## 4. Verify
```bash
- kubeadm version
- kubectl version --client
```

