# Phase 1 Basic Dev: LangGraph Agent on Amazon EKS

This starter kit builds a basic **FastAPI + LangGraph agent orchestration service** and deploys it to an **Amazon EKS Dev cluster**.

## What Phase 1 includes

- FastAPI API service
- LangGraph workflow with simple nodes
- Mock tool execution node
- Health endpoints for Kubernetes probes
- Dockerfile
- ECR build/push script
- EKS cluster creation script using eksctl
- Kubernetes manifests
- Helm chart for Dev deployment
- Redis dev deployment placeholder

## Architecture

```text
Client / curl / Postman
        |
FastAPI service on EKS
        |
LangGraph workflow
        |
Intent -> Plan -> Mock Tool -> Validate -> Final Response
        |
Redis placeholder for Phase 2 state/cache
```

## Prerequisites

Install these locally:

```bash
aws --version
kubectl version --client
helm version
eksctl version
docker --version
```

Also configure AWS:

```bash
aws configure
aws sts get-caller-identity
```

## Local run first

```bash
python -m venv .venv
source .venv/bin/activate  # Windows Git Bash: source .venv/Scripts/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

Test:

```bash
curl http://localhost:8000/health/ready

curl -X POST http://localhost:8000/agent/invoke \
  -H "Content-Type: application/json" \
  -d '{"message":"Run KYC check for customer risk", "thread_id":"dev-1"}'
```

Open Swagger:

```text
http://localhost:8000/docs
```

## Create EKS Dev cluster

Default region is `us-east-1`.

```bash
export AWS_REGION=us-east-1
export CLUSTER_NAME=langgraph-dev
./scripts/create-eks-dev.sh
```

## Build and push image to ECR

```bash
export AWS_REGION=us-east-1
export ECR_REPOSITORY=langgraph-agent
export IMAGE_TAG=dev
./scripts/build-push-ecr.sh
```

Copy the printed `IMAGE_URI` if you want to use raw Kubernetes manifests.

## Deploy using Helm

```bash
./scripts/deploy-dev.sh
```

Check pods:

```bash
kubectl get pods -n agent-dev
kubectl get svc -n agent-dev
```

Port-forward locally:

```bash
kubectl port-forward svc/langgraph-agent-api 8080:80 -n agent-dev
```

Test EKS service:

```bash
curl http://localhost:8080/health/ready

curl -X POST http://localhost:8080/agent/invoke \
  -H "Content-Type: application/json" \
  -d '{"message":"Run KYC status check", "thread_id":"eks-dev-1"}'
```

## Deploy using raw Kubernetes manifests instead of Helm

Replace image placeholder:

```bash
IMAGE_URI="<your-ecr-image-uri>"
sed "s|REPLACE_WITH_ECR_IMAGE_URI|${IMAGE_URI}|g" k8s/deployment.yaml > /tmp/deployment.yaml
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/redis.yaml
kubectl apply -f /tmp/deployment.yaml
kubectl apply -f k8s/service.yaml
```

## Useful commands

```bash
kubectl logs -f deployment/langgraph-agent-api -n agent-dev
kubectl describe pod -n agent-dev -l app=langgraph-agent-api
kubectl rollout restart deployment/langgraph-agent-api -n agent-dev
kubectl delete namespace agent-dev
```

## Phase 2 upgrades

After this works, add:

- Real Redis checkpointing or Postgres checkpointing
- Bedrock/OpenAI/Claude model gateway
- RAG with OpenSearch or pgvector
- External Secrets Operator + AWS Secrets Manager
- ALB Ingress
- CloudWatch + OpenTelemetry + Langfuse/LangSmith
- GitHub Actions CI/CD
