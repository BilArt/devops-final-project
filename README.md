# DevOps Final Project (AWS): Terraform + EKS + Jenkins + Argo CD + RDS + ECR + Monitoring

This project provisions a full DevOps stack on AWS using Terraform and deploys a sample Django app to EKS. It includes CI (Jenkins), GitOps (Argo CD), container registry (ECR), database (RDS PostgreSQL), storage (EBS CSI), and monitoring (Prometheus + Grafana).

## Architecture

- **VPC** with public/private subnets.
- **EKS** cluster with managed node group and OIDC provider.
- **IRSA** (IAM Roles for Service Accounts):
  - `ebs-csi-controller` for dynamic EBS (gp3) volumes.
  - `jenkins` for ECR access.
- **ECR** repository:  
  `314175685469.dkr.ecr.eu-north-1.amazonaws.com/devops-final-project-app`
- **RDS PostgreSQL** (single instance):  
  `appdb.cfeiuokywbkt.eu-north-1.rds.amazonaws.com:5432`
- **Jenkins** (Helm) for CI pipelines.
- **Argo CD** (Helm) for GitOps CD.
- **Monitoring**: kube-prometheus-stack (Prometheus, Grafana).
- **Application**: minimal Django app served by Gunicorn, packaged in Docker and deployed via Helm.

## Prerequisites

- Terraform ≥ 1.6
- AWS CLI (configured with permissions)
- kubectl, Helm
- Docker Desktop (for building and pushing the app image)
- Access to AWS region **eu-north-1**

## Repository Structure (high level)

Project/
├── main.tf # Wires modules together
├── outputs.tf
├── modules/
│ ├── vpc/
│ ├── ecr/
│ ├── eks/ # EKS + OIDC + EBS CSI driver
│ ├── rds/
│ ├── jenkins/
│ ├── argo_cd/
│ └── monitoring/ # kube-prometheus-stack
├── charts/
│ └── django-app/ # Helm chart for the app (HPA, Service, etc.)
└── app/ # Minimal Django app + Dockerfile


## Deploy: Terraform

terraform init -upgrade
terraform apply
Useful outputs:

eks_cluster_name = "devops-final-project-eks"

ecr_repo_url = "314175685469.dkr.ecr.eu-north-1.amazonaws.com/devops-final-project-app"

rds_endpoint = "appdb.cfeiuokywbkt.eu-north-1.rds.amazonaws.com:5432"

Configure kubeconfig if needed:

aws eks update-kubeconfig \
  --region eu-north-1 \
  --name devops-final-project-eks
Check core namespaces:

kubectl get all -n jenkins
kubectl get all -n argocd
kubectl get all -n monitoring
Jenkins: IRSA and Access
ServiceAccount jenkins is annotated with IRSA role:

arn:aws:iam::314175685469:role/devops-final-project-jenkins-irsa
Quick IRSA check inside the cluster:

kubectl -n jenkins apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: aws-whoami
spec:
  serviceAccountName: jenkins
  restartPolicy: Never
  containers:
  - name: c
    image: public.ecr.aws/aws-cli/aws-cli:2.15.39
    command: ["aws","sts","get-caller-identity"]
YAML

kubectl -n jenkins logs aws-whoami
Build & Push the App Image (to ECR)
Run locally with Docker Desktop running.

ACCOUNT=314175685469
REGION=eu-north-1
REPO=${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com/devops-final-project-app
TAG=v$(date +%s)

aws ecr get-login-password --region $REGION \
| docker login --username AWS --password-stdin ${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com

docker buildx build \
  --platform linux/amd64 \
  -t ${REPO}:${TAG} \
  -t ${REPO}:latest \
  -f app/Dockerfile app \
  --push
If worker nodes can’t pull from ECR, ensure the EC2 node role has AmazonEC2ContainerRegistryReadOnly attached.

Database Secret (Kubernetes)
Create a secret with DB connection parameters (adjust password if you changed it):

kubectl -n default create secret generic app-db \
  --from-literal=DB_HOST="appdb.cfeiuokywbkt.eu-north-1.rds.amazonaws.com" \
  --from-literal=DB_PORT="5432" \
  --from-literal=DB_NAME="appdb" \
  --from-literal=DB_USER="appuser" \
  --from-literal=DB_PASSWORD="<YOUR_STRONG_DB_PASSWORD>" \
  --dry-run=client -o yaml | kubectl apply -f -
Deploy the App (Helm)
charts/django-app/values.yaml (key parts):

image:
  repository: 314175685469.dkr.ecr.eu-north-1.amazonaws.com/devops-final-project-app
  tag: latest
  pullPolicy: IfNotPresent

# Pull all DB_* and DJANGO_SETTINGS_MODULE from the secret:
envFromSecret: "app-db"

hpa:
  enabled: true
  minReplicas: 2
  maxReplicas: 5
  targetCPUUtilizationPercentage: 70
Install/upgrade:

helm upgrade --install django-app ./charts/django-app -n default \
  --set image.tag=${TAG} \
  --set image.pullPolicy=Always

kubectl -n default rollout status deploy/django-app
kubectl -n default get pods -l app=django-app
Port-forward and test:

kubectl -n default port-forward svc/django-app 8000:8000
# New terminal:
curl -s http://127.0.0.1:8000/        # -> ok
curl -s http://127.0.0.1:8000/healthz/ # -> ok
Access the UIs
Jenkins
kubectl -n jenkins port-forward svc/jenkins 8080:8080
# http://127.0.0.1:8080

# Admin password (from chart secret):
kubectl -n jenkins exec -it svc/jenkins -c jenkins -- \
  /bin/cat /run/secrets/additional/chart-admin-password && echo
Argo CD
kubectl -n argocd port-forward svc/argo-cd-argocd-server 8081:443
# https://127.0.0.1:8081

# Initial admin password:
kubectl -n argocd get secret \
  $(kubectl -n argocd get secret -o name | grep -i initial-admin | head -n1) \
  -o jsonpath='{.data.password}' | base64 -d; echo

# Grafana service name (kube-prometheus-stack)
kubectl -n monitoring get svc | grep grafana
kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80
# http://127.0.0.1:3000

# Credentials:
GRAFANA_SECRET=$(kubectl -n monitoring get secret -l app.kubernetes.io/name=grafana -o name | head -n1)
kubectl -n monitoring get $GRAFANA_SECRET -o jsonpath='{.data.admin-user}' | base64 -d; echo
kubectl -n monitoring get $GRAFANA_SECRET -o jsonpath='{.data.admin-password}' | base64 -d; echo

# Prometheus (optional)
kubectl -n monitoring port-forward svc/prometheus-kube-prometheus-stack-prometheus 9090:9090
# http://127.0.0.1:9090
CI/CD Demo
CI with Jenkins
Pipeline builds Docker image from app/, tags with commit/TIMESTAMP, pushes to ECR.

Auth to AWS via Jenkins IRSA.

Then:

Either runs helm upgrade --install with the new tag, or

Commits a values change into Git for GitOps via Argo CD.

Minimal Jenkinsfile idea (Buildx + push):

pipeline {
  agent any
  environment {
    AWS_REGION = 'eu-north-1'
    ACCOUNT_ID = '314175685469'
    REPO       = "${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/devops-final-project-app"
    TAG        = "build-${env.BUILD_NUMBER}"
  }
  stages {
    stage('Login to ECR') {
      steps {
        sh '''
          aws ecr get-login-password --region $AWS_REGION \
          | docker login --username AWS --password-stdin ${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
        '''
      }
    }
    stage('Build & Push') {
      steps {
        sh '''
          docker buildx build \
            --platform linux/amd64 \
            -t ${REPO}:${TAG} \
            -t ${REPO}:latest \
            -f app/Dockerfile app \
            --push
        '''
      }
    }
    stage('Deploy (Helm)') {
      steps {
        sh '''
          helm upgrade --install django-app ./charts/django-app -n default \
            --set image.repository=${REPO} \
            --set image.tag=${TAG} \
            --set image.pullPolicy=Always
        '''
      }
    }
  }
}
CD with Argo CD (GitOps)
Create an Application that points to your repo and chart path:

apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: django-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/<your-user>/devops-final-project.git
    path: charts/django-app
    targetRevision: HEAD
    helm:
      values: |
        image:
          repository: 314175685469.dkr.ecr.eu-north-1.amazonaws.com/devops-final-project-app
          tag: latest
        envFromSecret: app-db
  destination:
    server: https://kubernetes.default.svc
    namespace: default
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
Apply:

kubectl apply -f argo-app-django.yaml
Monitoring & HPA
HPA is enabled in the chart:

hpa:
  enabled: true
  minReplicas: 2
  maxReplicas: 5
  targetCPUUtilizationPercentage: 70
Check:

kubectl -n default get hpa
kubectl -n kube-system get deploy metrics-server
Generate some test load (e.g. hey, wrk, or a simple curl loop) to see scaling behavior.

Troubleshooting
Image pull errors / 401 on nodes: ensure the EKS node IAM role has AmazonEC2ContainerRegistryReadOnly.

PVC or disk errors: verify EBS CSI driver is installed and StorageClass gp3 exists.

App CrashLoopBackOff / ModuleNotFound: verify the Django package and DJANGO_SETTINGS_MODULE=app.settings are present in the image, and Gunicorn command is correct.

RDS password: change via Terraform (db_password variable) and terraform apply (or aws rds modify-db-instance --apply-immediately).

Grafana service name: kube-prometheus-stack-grafana (not just grafana).

Costs & Cleanup
Important: Cloud resources cost money. Destroy them when you’re done.

If Argo CD manages your app, delete the Application first or disable auto-sync:

kubectl -n argocd delete application django-app || true
Optionally uninstall the app:

helm -n default uninstall django-app || true
Delete ECR images (so the repo can be removed cleanly later):

aws ecr batch-delete-image \
  --repository-name devops-final-project-app \
  --image-ids imageTag=latest || true
Destroy the infra:

terraform destroy
If your backend (S3/DynamoDB) was created by Terraform too, remember the correct order on subsequent runs (bootstrap backend first, then init the main stack).
