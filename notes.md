kubectl create deployment redis \
  --image=redis:alpine \
  --port=6379 \
  --dry-run=client -o yaml > redis.yaml

mohan6451/votingapp-result:v1
mohan6451/votingapp-vote:v1  
mohan6451/votingapp-worker:v1 


kubectl explain deployment.spec.template.spec.containers --recursive | less

kubectl explain <manifest_file>

manifest files:
deployments, services, namespaces, secrets, statefulset, ingress, configMaps


all manifest list - kubectl api-resources

argoCD - application
prometheus - ServiceMonitor and PrometheusRule
ExternalSecret operator - ExternalSecret 

kubectl config get-contexts
kubectl config cuttent-context
kubectl config use-context

update kubeconfig: 

aws eks update-kubeconfig --region us-east-1 --name voting-cluster
