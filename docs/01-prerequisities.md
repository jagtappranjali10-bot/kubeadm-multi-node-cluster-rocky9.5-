# 01. Common Prerequisites (Run on All Nodes)

Before setting up the Kubernetes cluster, prepare every node (control plane and worker nodes) with these basic settings.

## 1. Set Hostname

Give each node a unique hostname so it is easy to identify in the cluster.

```bash
- hostnamectl set-hostname <node-name>
```

## 2. Disable SELinux

Kubernetes networking can run into issues with SELinux in enforcing mode during setup.

```bash
- setenforce 0
- sed -i 's/^SELINUX=.*/SELINUX=permissive/' /etc/selinux/config
```

## 3. Disable Swap

Kubernetes works best with swap disabled so memory usage stays predictable.

```bash
- swapoff -a
- sed -i '/\sswap\s/s/^/#/' /etc/fstab
- swapon --show
```

## 4. Load Kernel Modules

Load the kernel modules needed for container layers and pod networking.

```bash
- cat <<EOF> /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

- modprobe overlay
- modprobe br_netfilter
```

## 5. Apply Sysctl Network Settings

Enable packet forwarding and bridge iptables rules for pod communication.

```bash
- cat <<EOF> /etc/sysctl.d/k8s.conf
net.bridge.bridge-nf-call-iptables=1
net.bridge.bridge-nf-call-ip6tables=1
net.ipv4.ip_forward=1
EOF

- sysctl --system
```


