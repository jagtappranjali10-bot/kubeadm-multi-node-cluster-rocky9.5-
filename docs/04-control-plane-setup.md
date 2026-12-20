# 04. Control Plane Setup & Calico CNI

Run these steps **only on the Control Plane (Master) node**.

## 1. Initialize Kubernetes Control Plane
Bootstrap the control plane and define the Pod network CIDR (`192.168.0.0/16` for Calico):

```bash
sudo kubeadm init \
  --kubernetes-version=1.36.0 \
  --pod-network-cidr=192.168.0.0/16
```

**Important**: Save the Worker Join Command
After kubeadm init finishes, it prints a kubeadm join command containing the API server endpoint, bootstrap token, and CA cert hash. Save it safely—you will run it on every worker node:

```bash
sudo kubeadm join <control-plane-ip>:6443 \
  --token <bootstrap-token> \
  --discovery-token-ca-cert-hash sha256:<ca-cert-hash>
```

**Forgot or expired token**?
Run this on the control plane node anytime to generate a fresh join command:
```bash
kubeadm token create --print-join-command
```

## 2. Configure kubectl for Non-Root User

Copy the admin kubeconfig (/etc/kubernetes/admin.conf) to your user directory so you can run kubectl commands without sudo:

```bash
- mkdir -p $HOME/.kube
- sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
- sudo chown $(id -u):$(id -g)$HOME/.kube/config
```

## 3. Verify Control Plane (Before CNI)
Check the system pods and node status:

```bash
- kubectl get pods -n kube-system
- kubectl get nodes
```

At this stage, coredns pods stay in Pending state and the control plane node shows NotReady because no Pod network (CNI) plugin is installed yet.

## 4. Install Calico CNI (Network Plugin)

Calico provides Pod-to-Pod networking across nodes and enforces network policies:
```bash
- kubectl apply -f [https://raw.githubusercontent.com/projectcalico/calico/v3.28.0/manifests/calico.yaml]
```

## 5. Verify CNI & Cluster Architecture Pods

Confirm all kube-system pods are Running (1/1) and the node is Ready:
```bash
- kubectl get pods -n kube-system
- kubectl get nodes
```

## Core Pods Created in kube-system (Cluster Architecture)

### Control Plane & Add-on Pods (Master):

 * **kube-apiserver** — Front-end API server that validates and processes all kubectl and cluster requests.
 * **etcd** — Distributed key-value store that holds all cluster state and configuration data.
 * **kube-scheduler** — Watches newly created pods and assigns them to a healthy node.
 * **kube-controller-manager** — Runs background control loops (node health, replica counts, endpoints) to maintain desired cluster state.
 * **kube-proxy** — Maintains network rules on nodes so Services can route traffic to Pods.
 * **coredns** — Cluster DNS server that resolves Service names to ClusterIPs inside the cluster.

### Calico CNI Pods (Added After CNI Apply):

 * **calico-node** — DaemonSet pod running on every node to handle Pod IP routing and enforce network policies.
 * **calico-kube-controllers** — Watches Kubernetes API resources and syncs network policy and IPAM state for Calico.
