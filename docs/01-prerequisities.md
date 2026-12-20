#** 01. Common Node Prerequisites**

![Kubernetes](https://img.shields.io/badge/Kubernetes-Multi--Node-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)
![Rocky Linux](https://img.shields.io/badge/OS-Rocky%20Linux%209.x-10B981?style=for-the-badge&logo=rockylinux&logoColor=white)
![Target](https://img.shields.io/badge/Run%20On-All%20Nodes-F59E0B?style=for-the-badge&logo=linux&logoColor=white)

> [!IMPORTANT]
> Run **all** steps in this guide on **every node** (control plane and workers) as an authorized administrator (`sudo`).

---

## 📋 Quick Checklist

| Step | Task | Purpose |
| :--- | :--- | :--- |
| **1** | Set Unique Hostname | Identify each node cleanly inside the cluster |
| **2** | Disable Swap | Predictable kubelet memory management for this lab |
| **3** | Load Kernel Modules | Enable `overlay` & `br_netfilter` for container networking |
| **4** | Configure `sysctl` | Enable IPv4 forwarding & bridged traffic inspection |
| **5** | Review SELinux & Firewall | Verify required CNI/runtime rules without opening everything |

---

## 1. Set a Unique Hostname

Replace `<unique-node-name>` with a clear role-based name such as `cp-1`, `worker-1`, `worker-2`, etc. Ensure DNS / `/etc/hosts` name resolution and time synchronization (NTP/chrony) are working across all nodes.

```bash
sudo hostnamectl set-hostname <unique-node-name>
hostnamectl

2. Disable Swap
For this lab, disable swap to keep the kubelet configuration simple and predictable:
sudo swapoff -a
swapon --show

> [!NOTE]
> For persistence across reboots, review /etc/fstab first and comment out only the applicable swap entries after taking a backup. Avoid broad automatic edits that might affect unrelated mounts. Modern Kubernetes versions can support configured swap, so disabling it is not an unconditional requirement for every version.
> 
3. Load Required Kernel Modules
Configure the kernel modules required for container filesystems and bridged networking to load automatically on boot, then load them immediately:
cat <<'EOF' | sudo tee /etc/modules-load.d/k8s.conf
overlay
br_netfilter
EOF

sudo modprobe overlay
sudo modprobe br_netfilter

# Verify loaded modules
lsmod | grep -E 'overlay|br_netfilter'

 * overlay: OverlayFS support, commonly used for container image layers.
 * br_netfilter: Makes bridged packets visible to netfilter hooks when required by the network design.
4. Configure Network sysctl Parameters
Enable IP forwarding and bridge iptables rules so pod traffic can route properly across nodes:
cat <<'EOF' | sudo tee /etc/sysctl.d/99-kubernetes-lab.conf
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF

sudo sysctl --system

# Verify forwarding is enabled
sysctl net.ipv4.ip_forward

 * net.ipv4.ip_forward = 1 enables IPv4 packet forwarding.
 * The bridge-nf-call-* settings support CNI / iptables-based setups (always verify exact requirements for your chosen CNI).
5. SELinux & Firewall Guidelines
> [!WARNING]
> Do not disable SELinux or turn off the firewall indiscriminately as a universal prerequisite.
> 
 * SELinux: Use a supported container runtime/CNI configuration and troubleshoot specific AVC denials if they occur.
 * Firewall: Within your trusted lab network, allow only the ports required by the official Kubernetes and CNI documentation.
<div align="center">
Next Step: 02. Containerd Installation →
</div>

---

Ab aap **`02-containerd-installation.md`** bhej dijiye, main use bhi same professional & colourful format mein ready kar dunga[span_3](start_span)[span_3](end_span)!

