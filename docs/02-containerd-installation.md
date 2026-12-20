# 02. Install and Configure containerd

**containerd** is the container runtime that `kubelet` uses to run containers on each node.

## 1. Install containerd
```bash
- sudo dnf install -y containerd.io
``` 

2. Configure systemd cgroups

```bash
- sudo mkdir -p /etc/containerd
- containerd config default | sudo tee /etc/containerd/config.toml >/dev/null
```

Open /etc/containerd/config.toml and set SystemdCgroup = true in the runc options.

3. Start containerd
```bash
- sudo systemctl enable --now containerd
- sudo systemctl restart containerd
- sudo systemctl status containerd
```

4. Verify
```bash
- containerd --version
- sudo journalctl -u containerd -n 50 --no-pager
```

---

