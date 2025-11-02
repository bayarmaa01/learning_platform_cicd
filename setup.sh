#!/usr/bin/env bash
# setup.sh - build, dockerize, push (optional), and deploy via Helm.

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

AWS_ACCOUNT_ID="<aws_account_id>"
AWS_REGION="<region>"
ECR_REPO_NAME="learning-app"
IMAGE_TAG="0.1.0"
ECR_URI="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPO_NAME}"

echo "1) Maven build"
mvn -B -DskipTests=false clean package

echo "2) Build Docker image"
docker build -t ${ECR_REPO_NAME}:${IMAGE_TAG} .

echo "3) Push to ECR (optional)"
if [[ "$AWS_ACCOUNT_ID" != "<aws_account_id>" ]]; then
  aws ecr create-repository --repository-name ${ECR_REPO_NAME} --region ${AWS_REGION} || true
  aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
  docker tag ${ECR_REPO_NAME}:${IMAGE_TAG} ${ECR_URI}:${IMAGE_TAG}
  docker push ${ECR_URI}:${IMAGE_TAG}
else
  echo "Edit setup.sh with your AWS details to push to ECR."
fi

echo "4) Helm deploy"
if helm version >/dev/null 2>&1; then
  helm upgrade --install learning-app ./charts/learning-app \
    --set image.repository=${ECR_URI} \
    --set image.tag=${IMAGE_TAG} \
    --namespace dev --create-namespace
else
  echo "Helm not installed — skipping deploy."
fi
