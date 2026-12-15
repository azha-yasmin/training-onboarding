#!/bin/bash

set -e

echo "Checking eksctl installation..."

if ! command -v eksctl >/dev/null 2>&1; then
    echo "Installing eksctl..."

    curl -fsSLo /tmp/eksctl_Linux_amd64.tar.gz \
      https://github.com/eksctl-io/eksctl/releases/latest/download/eksctl_Linux_amd64.tar.gz

    tar -xzf /tmp/eksctl_Linux_amd64.tar.gz -C /tmp

    sudo install -m 0755 /tmp/eksctl /usr/local/bin/eksctl
fi

eksctl version

CLUSTER_NAME="training-eks"
REGION="us-east-1"

echo "Checking whether EKS cluster exists..."

if aws eks describe-cluster \
    --name "$CLUSTER_NAME" \
    --region "$REGION" >/dev/null 2>&1; then

    echo "EKS cluster already exists. Skipping creation."

else

    echo "Creating EKS cluster..."

    eksctl create cluster \
      --name "$CLUSTER_NAME" \
      --region "$REGION" \
      --nodegroup-name training-nodes \
      --node-type t2.medium \
      --nodes 2 \
      --managed
fi

echo "EKS setup completed!"