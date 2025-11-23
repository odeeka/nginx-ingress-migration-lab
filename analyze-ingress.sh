#!/bin/bash

# Migration helper script - List all NGINX Ingress resources and annotations

echo "NGINX Ingress Migration Analysis"
echo "===================================="
echo ""

echo "IngressClass Resources:"
kubectl get ingressclass -A
echo ""

echo "Ingress Resources with NGINX class:"
kubectl get ingress -A -o json | jq -r '.items[] | select(.spec.ingressClassName == "nginx" or (.metadata.annotations["kubernetes.io/ingress.class"] // "") == "nginx") | "\(.metadata.namespace)/\(.metadata.name)"'
echo ""

echo "Detailed Ingress Information:"
echo ""

for ns in $(kubectl get ns -o jsonpath='{.items[*].metadata.name}'); do
    ingresses=$(kubectl get ingress -n $ns -o json | jq -r '.items[] | select(.spec.ingressClassName == "nginx" or (.metadata.annotations["kubernetes.io/ingress.class"] // "") == "nginx") | .metadata.name' 2>/dev/null)
    
    if [ ! -z "$ingresses" ]; then
        echo "Namespace: $ns"
        echo "---"
        
        for ingress in $ingresses; do
            echo "  Ingress: $ingress"
            echo "  Annotations:"
            kubectl get ingress $ingress -n $ns -o json | jq -r '.metadata.annotations | to_entries[] | select(.key | startswith("nginx.ingress.kubernetes.io/")) | "    \(.key): \(.value)"'
            echo "  Rules:"
            kubectl get ingress $ingress -n $ns -o json | jq -r '.spec.rules[] | "    Host: \(.host // "ANY") | Paths: \([.http.paths[].path] | join(", "))"'
            echo ""
        done
    fi
done

echo ""
echo "Migration Considerations:"
echo "  1. Review all NGINX-specific annotations"
echo "  2. Check path types (Prefix, Exact, ImplementationSpecific)"
echo "  3. Verify TLS configurations"
echo "  4. Test rewrite rules and redirects"
echo "  5. Validate load balancing behavior"
echo ""

echo "To export all ingress resources:"
echo "  kubectl get ingress -A -o yaml > nginx-ingress-backup.yaml"
echo ""
