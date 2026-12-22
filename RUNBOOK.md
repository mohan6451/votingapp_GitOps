# Day 06 Runbook: Deploying a 5-Service Voting App on Kubernetes (k3d)

In this runbook I show how I deployed the Docker Voting App on a local k3d cluster, the challenges I faced, and how I fixed them. Follow the steps in order.

## What you will build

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

**Before you start:** install Docker, k3d and kubectl.

## Step 1: Create the cluster

```bash
k3d cluster create lab --servers 1 --agents 2 \
  --api-port 127.0.0.1:6445 -p "8080:80@loadbalancer"
kubectl get nodes
```

![Missing port mapping](image-4.png)


You should see 3 nodes in `Ready` state. The `-p` flag matters (see Step 6).

## Step 2: Apply the manifests

All my manifests are in one folder. Run this from inside it:

```bash
kubectl apply -f .
```

If you see `namespace "votingapp" not found`, run the command again.

All services run in the `votingapp` namespace, so they reach each other by short names such as `redis` and `db`. `worker` has no Service because nothing connects to it. It only polls `redis` and writes to `db`.

> **Security:** the database credentials are in a Secret (`db-cred`). Base64 is encoding, not encryption, so don't commit real Secrets to Git. In production, use External Secrets Operator or Sealed Secrets.

## Step 3: Check the database

```bash
kubectl get pods,pvc -n votingapp
```

I used a StatefulSet with `volumeClaimTemplates`, so Postgres gets a stable identity and its own storage. Set `PGDATA` to a subdirectory, so a `lost+found` folder on the volume doesn't stop Postgres from starting:

```yaml
env:
  - name: PGDATA
    value: /var/lib/postgresql/data/pgdata
```

> **Naming tip:** use lowercase names (`dbstorage`, not `dbStorage`), or Kubernetes rejects them.

## Step 4: Check the pods

```bash
kubectl get pods -n votingapp
```

All pods should be `Running`.

### Challenge 1: `vote` pod in CrashLoopBackOff

**What I saw:** the `vote` pod kept restarting.

![CrashLoopBackOff](image.png)

**How I investigated:**

```bash
kubectl get events -n votingapp --sort-by=.lastTimestamp
kubectl describe pod <vote-pod> -n votingapp
```

![Pod description](image-1.png)

**Cause:** the container was `OOMKilled` during startup.

**Fix:** I increased the memory limit and applied the manifest again.

![Port-forward check](image-2.png)

## Step 5: Check internal connectivity

Do this before adding Ingress.

```bash
kubectl get endpoints vote result -n votingapp
kubectl port-forward svc/result 8081:8081 -n votingapp
```

Open `http://localhost:8081`. Press `Ctrl+C` when done.



## Step 6: Expose the app with Ingress

```bash
kubectl get ingress -n votingapp
```

Add this to your hosts file (`C:\Windows\System32\drivers\etc\hosts` on Windows, as Administrator):

```
127.0.0.1 vote result
```

![Hosts file](image-3.png)

Open `http://vote:8080` and `http://result:8080`.

### Challenge 2: browser could not reach the app

**What I saw:** the URLs didn't load, even with the Ingress and hosts entry in place.

`kubectl port-forward` both worked, so the problem was outside the Services.

**How I investigated:**

```bash
kubectl get pods -A | grep traefik
kubectl get ingress -n votingapp
docker ps --filter "name=serverlb"
```

![Ingress details](image-5.png)


**Cause:** I had mapped the API port but not the load balancer HTTP port.

**Fix:** I added the mapping to the running cluster.

```bash
k3d cluster edit lab --port-add "8080:80@loadbalancer"
```

![App reachable after the fix](image-6.png)

## What I learned

- Use lowercase resource names.
- Keep related services and Secrets in one namespace.
- Map load balancer ports when creating a k3d cluster.

# Result pages:
vote URL
![alt text](image-7.png)

result URL
![alt text](image-8.png)
