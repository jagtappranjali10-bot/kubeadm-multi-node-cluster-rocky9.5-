# 08. Troubleshooting Runbook

Start with evidence: check **status**, **conditions**, **events**, and **logs**, then apply a targeted fix. Avoid resetting a node without understanding the impact.

## Quick Reference Table

| Symptom | First Checks | Common Causes |
| :--- | :--- | :--- |
| Node `NotReady` | `kubectl describe node <node>`, `systemctl status kubelet containerd` | `kubelet`/runtime failure, CNI issue, network loss, resource pressure |
| Pod `Pending` | `kubectl describe pod <pod> -n <ns>` | Insufficient resources, taints, selectors, unbound PVC |
| `ImagePullBackOff` | Pod events | Wrong image/tag, registry auth, DNS/network issue |
| `CrashLoopBackOff` | `kubectl logs <pod> -n <ns> --previous` | Application, configuration, or startup error |
| `OOMKilled` | `kubectl describe pod <pod> -n <ns>` | Memory limit exceeded |
| Service unreachable | `kubectl get svc,endpointslices -n <ns>` | Selector mismatch, no ready backends, port/firewall block |
| PVC `Pending` | `kubectl describe pvc <pvc> -n <ns>` | No matching PV, StorageClass/provisioner problem |

## Useful Commands
```bash
- kubectl get nodes -o wide
- kubectl get pods -A
- kubectl describe node <node-name>
- kubectl describe pod <pod-name> -n <namespace>
- kubectl logs <pod-name> -n <namespace> --previous
- sudo journalctl -u kubelet -n 100 --no-pager
- sudo systemctl status containerd


