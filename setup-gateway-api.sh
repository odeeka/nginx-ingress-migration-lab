#!/bin/bash

set -e

echo "Installing Gateway API CRDs and Controller..."

# Install Gateway API CRDs from the Standard channel
echo "Installing Gateway API CRDs..."
kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.4.0/standard-install.yaml

# Wait for CRDs to be established
echo "Waiting for Gateway API CRDs to be ready..."
kubectl wait --for condition=established --timeout=60s crd/gatewayclasses.gateway.networking.k8s.io
kubectl wait --for condition=established --timeout=60s crd/gateways.gateway.networking.k8s.io
kubectl wait --for condition=established --timeout=60s crd/httproutes.gateway.networking.k8s.io

# Install NGINX Gateway Fabric (Gateway API implementation)
echo "Installing NGINX Gateway Fabric..."
# https://artifacthub.io/packages/helm/nginx-gateway-fabric/nginx-gateway-fabric
#helm install ngf oci://ghcr.io/nginx/charts/nginx-gateway-fabric --create-namespace -n nginx-gateway

# Wait for NGINX Gateway Fabric to be ready
# echo "Waiting for NGINX Gateway Fabric to be ready..."
# kubectl wait --namespace nginx-gateway \
#   --for=condition=ready pod \
#   --selector=app.kubernetes.io/name=nginx-gateway \
#   --timeout=180s

echo "Installing Envoy Gateway Controller..."
#https://gateway.envoyproxy.io/docs/install/gateway-helm-api/
# https://gateway.envoyproxy.io/docs/install/install-argocd/
helm install eg oci://docker.io/envoyproxy/gateway-helm --version v1.6.0 -n envoy-gateway-system --create-namespace

helm install eg oci://docker.io/envoyproxy/gateway-helm --version v1.6.0 -n envoy-gateway-system --create-namespace --set envoyProxy.service.type=NodePort

echo ""
echo "Gateway API installation complete!"
echo ""
echo "Verify installation:"
echo "  kubectl get gatewayclass"
echo "  kubectl get gateway -A"
echo "  kubectl get pods -n nginx-gateway"
echo ""
