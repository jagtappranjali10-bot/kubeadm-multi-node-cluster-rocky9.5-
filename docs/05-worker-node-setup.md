# 05. Join Worker Nodes

Complete prerequisites (`01`), `containerd` (`02`), and `kubeadm`/`kubelet` installation (`03`) on every worker node first.

## 1. Generate Join Command (Control Plane)

Run this on the **Control Plane (Master)** node to get a fresh join command (or use the one printed at the end of `kubeadm init`):

```bash
sudo kubeadm token create --print-join-command
```

## 2. Join Worker Node to Cluster (Worker Nodes)
Run the generated command with sudo on each Worker Node:
```bash
sudo kubeadm join <CONTROL_PLANE_IP>:6443 \
  --token <BOOTSTRAP_TOKEN> \
  --discovery-token-ca-cert-hash sha256:<CA_HASH>
```

What each parameter does:

 * **<CONTROL_PLANE_IP>:6443** — API server endpoint where the worker contacts the cluster.
 * **--token** — Short-lived bootstrap authentication token.
 * **--discovery-token-ca-cert-hash** — Verifies the control plane's CA certificate identity during TLS bootstrap.

## 3. Verify Worker Nodes (Control Plane)

Back on the Control Plane node, confirm the worker node joined and reached Ready status:

```bash
- kubectl get nodes -o wide
- kubectl describe node <worker-node-name>
```

**Expected output**:

NAME                   STATUS   ROLES           AGE   VERSION
<control-plane-node>   Ready    control-plane   18m   v1.36.0
<worker-node-01>       Ready    <none>          1m    v1.36.0

## 4. Common Errors

 * **must be run as root** — Run the join command with sudo.
 * **Connection timeout** — Check network reachability to port 6443 on the control plane and review firewall rules.
 * **Expired token** — Generate a new token on the control plane with sudo kubeadm token create --print-join-command.
 * **NotReady status** — Verify kubelet, containerd, and Calico CNI pods (kubectl get pods -n kube-system) are running on the worker node.


