encrypt and decrypt using base64

echo "content" | base64

echo "encoded value" | base64 --decode

# Day 06: 5-Service Voting App on Kubernetes (k3d)

I deployed the Docker Voting App (`vote`, `result`, `worker`, `redis`, `db`) on a local k3d cluster with 1 server and 2 agents.

## Result

![Voting page](image-8.png) 
![Results page](image-7.png)

## Architecture

```
browser -> Ingress (Traefik) -> vote   -> redis -> worker -> db
                             -> result ------------------> db
```

| Component | Workload | Service | Port | Role |
|---|---|---|---|---|
| `db` (Postgres) | StatefulSet | Headless (`clusterIP: None`) | 5432 | Stores votes |
| `redis` | Deployment | ClusterIP | 6379 | Queues votes |
| `worker` | Deployment | None | - | Moves votes from `redis` to `db` |
| `vote` | Deployment | ClusterIP | 8000 → 4000 | Voting UI |
| `result` | Deployment | ClusterIP | 8081 | Results dashboard |

## Quick start

```bash
k3d cluster create lab --servers 1 --agents 2 \
  --api-port 127.0.0.1:6445 -p "8080:80@loadbalancer"
kubectl apply -f .   # from the manifest folder
```

Full steps, including the hosts file entry, are in [RUNBOOK.md](RUNBOOK.md).

## Challenges I faced

| Symptom | Cause | Fix |
|---|---|---|
| `vote` pod in CrashLoopBackOff | `OOMKilled` during startup | Increased the memory limit |
| Browser could not reach the app | Load balancer port not mapped | Added `8080:80@loadbalancer` |

## Coming in Day 07

- Readiness and liveness probes
- HPA
- A structured folder layout
