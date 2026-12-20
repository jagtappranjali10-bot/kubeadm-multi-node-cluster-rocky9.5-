#!/usr/bin/env bash
set -euo pipefail

K8S_MINOR="${K8S_MINOR:-v1.35}"
ENABLE_CONTAINERD="${ENABLE_CONTAINERD:-true}"
INSTALL_K8S_PKGS="${INSTALL_K8S_PKGS:-true}"

run_root() {
  if [[ "$(id -u)" -eq 0 ]]; then
    "$@"
  else
    sudo "$@"
  fi
}

echo "[1/5] Disabling SELinux (permissive)..."
run_root setenforce 0 || true
run_root sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config

echo "[2/5] Disabling swap..."
run_root swapoff -a
run_root sed -i '/\sswap\s/s/^/#/' /etc/fstab

echo "[3/5] Loading kernel modules and sysctl settings..."
cat <<'EOF' | run_root tee /etc/modules-load.d/k8s.conf >/dev/null
overlay
br_netfilter
EOF

run_root modprobe overlay
run_root modprobe br_netfilter

cat <<'EOF' | run_root tee /etc/sysctl.d/k8s.conf >/dev/null
net.bridge.bridge-nf-call-iptables=1
net.bridge.bridge-nf-call-ip6tables=1
net.ipv4.ip_forward=1
EOF

run_root sysctl --system >/dev/null

if [[ "$ENABLE_CONTAINERD" == "true" ]]; then
  echo "[4/5] Checking containerd..."
  if command -v containerd >/dev/null 2>&1; then
    run_root mkdir -p /etc/containerd
    if [[ ! -f /etc/containerd/config.toml ]]; then
      containerd config default | run_root tee /etc/containerd/config.toml >/dev/null
    fi
    run_root systemctl enable --now containerd
    run_root systemctl restart containerd
  else
    echo "containerd not found. Install containerd.io first (see docs/02-containerd-installation.md)."
  fi
fi

if [[ "$INSTALL_K8S_PKGS" == "true" ]]; then
  echo "[5/5] Configuring Kubernetes repo (${K8S_MINOR}) and installing packages..."
  cat <<EOF /etc/yum.repos.d/kubernetes.repo run_root tee |>/dev/null
[kubernetes]
name=Kubernetes
baseurl=https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/rpm/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/rpm/repodata/repomd.xml.key
EOF

  run_root dnf makecache
  run_root dnf install -y kubelet kubeadm kubectl
  run_root systemctl enable --now kubelet
fi

echo "Done. Check /etc/containerd/config.toml for SystemdCgroup = true before kubeadm init/join."
