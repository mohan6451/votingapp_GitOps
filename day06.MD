encrypt and decrypt using base64

echo "content" | base64

echo "encoded value" | base64 --decode


i="mohan"

for i in [[ 1..5 ]]; do
    echo $1 | base64
done
print $i


writing manifest ! don't know where to start? 

Start with the hireacy order:

1. Namespace
2. serviceAccount, role, & RoleBindling (RBAC)
3. ConfigMap & Secret
4. PVC
5. Workloads ( Deployment, Statefulset, Daemonset, Job) independent service -> dependent services
6. Service
7. Ingress & HorizontalPodAutoscaler (HPA)

Namespace:
If you are unsure whether a k8s resources required namespace run the below command to check the details:

• Namespaced resources: kubectl api-resources --namespaced=true
• Cluster-scoped resources: kubectl api-resources --namespaced=false

points to remember:
1. Kubernetes strictly forbids uppercase letters in PVC names