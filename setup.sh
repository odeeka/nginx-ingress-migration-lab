#!/bin/bash

set -e

echo "Setting up NGINX Ingress Migration Lab..."

# Check if kind is installed
if ! command -v kind &> /dev/null; then
    echo "kind is not installed. Please install kind first:"
    echo "https://kind.sigs.k8s.io/docs/user/quick-start/#installation"
    exit 1
fi

# Check if kubectl is installed
if ! command -v kubectl &> /dev/null; then
    echo "ubectl is not installed. Please install kubectl first:"
    echo "   https://kubernetes.io/docs/tasks/tools/"
    exit 1
fi

# Create Kind cluster
echo "Creating Kind cluster..."
kind create cluster --config kind-cluster-config.yaml

# Wait for cluster to be ready
echo "Waiting for cluster to be ready..."
kubectl wait --for=condition=Ready nodes --all --timeout=120s

# Install NGINX Ingress Controller
echo "Installing NGINX Ingress Controller..."
kubectl apply -f nginx-ingress.yaml

# Wait for NGINX Ingress Controller to be ready
echo "Waiting for NGINX Ingress Controller to be ready..."
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app=nginx-ingress \
  --timeout=120s

# Deploy demo applications
echo "Deploying demo applications..."
kubectl apply -f demo-apps.yaml

# Wait for demo apps to be ready
echo "Waiting for demo applications to be ready..."
kubectl wait --namespace demo-apps \
  --for=condition=ready pod \
  --selector=app=hello \
  --timeout=120s
kubectl wait --namespace demo-apps \
  --for=condition=ready pod \
  --selector=app=world \
  --timeout=120s
kubectl wait --namespace demo-apps \
  --for=condition=ready pod \
  --selector=app=api \
  --timeout=120s

# Create Ingress resources
echo "Creating Ingress resources..."
kubectl apply -f ingress-resources.yaml

# Add entries to /etc/hosts (requires sudo)
echo ""
echo "To test the ingress, add these entries to your /etc/hosts file:"
echo ""
echo "127.0.0.1 demo.local hello.demo.local api.demo.local"
echo ""
echo "Run this command to add them (requires sudo):"
echo "sudo sh -c 'echo \"127.0.0.1 demo.local hello.demo.local api.demo.local\" >> /etc/hosts'"
echo ""

# Display status
echo "Setup complete!"
echo ""
echo "Cluster status:"
kubectl get nodes
echo ""
echo "NGINX Ingress Controller status:"
kubectl get pods -n ingress-nginx
echo ""
echo "Demo applications status:"
kubectl get pods -n demo-apps
echo ""
echo "Ingress resources:"
kubectl get ingress -n demo-apps
echo ""
echo "Test the ingress with:"
echo "   curl http://demo.local/hello"
echo "   curl http://demo.local/world"
echo "   curl http://demo.local/api"
echo "   curl http://hello.demo.local"
echo "   curl http://api.demo.local"
echo ""
