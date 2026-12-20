# 07. Deploy & Expose Test Application (NGINX)

Deploy a sample NGINX workload to verify pod scheduling, Service routing, node readiness, and external access.

## 1. Deploy NGINX

```bash
- kubectl create deployment nginx --image=nginx
- kubectl get po
```

## 2. Expose NGINX via NodePort
```bash
- kubectl expose deployment nginx --type=NodePort --port=80
kubectl get svc nginx
```

Access format (replace with a node IP and the assigned NodePort):
```bash
- http://<NODE_IP>:<NODE_PORT>
```

## 3. Access via Firewall or Port-Forward

If a proxy, firewall, or network policy blocks direct NodePort traffic, use one of these options:

**Option A**: Open the NodePort on Rocky Linux firewall (all nodes)

```bash
- sudo firewall-cmd --permanent --add-port=31008/tcp
- sudo firewall-cmd --reload
```

**Option B**: Port-forward the Service (used in this lab)
```bash
kubectl port-forward svc/nginx 8080:80 --address=0.0.0.0
```

Keep the terminal open, then open
```bash
- http://<NODE_IP>:8080
```
in your browser.

## 4. Verify Cluster Nodes
```bash
- kubectl get nodes
- kubectl get nodes -o wide
```

**Expected output**:
|NAME  |          STATUS |  ROLES      |     AGE  | VERSION  |  INTERNAL-IP    |  OS-IMAGE |                  CONTAINER-RUNTIME|
|<control-plane-node> |  Ready   | control-plane  | 32m  | v1.36.0   | <MASTER_IP>      Rocky Linux 9.7     |      containerd://2.2.3|
|<worker-node-01>   |    Ready   | <none>    |      15m   |v1.36.0   | <WORKER_IP_1>  |  Rocky Linux 9.7    |       containerd://2.2.3|
|<worker-node-02>    |   Ready  |  <none>   |       19h |  v1.36.0  |  <WORKER_IP_2>   | Rocky Linux 9.7     |      containerd://2.2.3|
|<worker-node-03>    |   Ready  |  <none>   |       17h |  v1.36.0   | <WORKER_IP_3>   | Rocky Linux 9.7     |      containerd://2.2.3|


