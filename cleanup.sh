#!/bin/bash

set -e

echo "🧹 Cleaning up NGINX Ingress Migration Lab..."

# Delete the Kind cluster
if kind get clusters | grep -q "nginx-ingress-demo"; then
    echo "🗑️  Deleting Kind cluster..."
    kind delete cluster --name nginx-ingress-demo
    echo "✅ Cluster deleted successfully!"
else
    echo "ℹ️  No cluster named 'nginx-ingress-demo' found."
fi

echo ""
echo "📝 Don't forget to remove the /etc/hosts entries if you added them:"
echo "   127.0.0.1 demo.local hello.demo.local api.demo.local"
echo ""
echo "Run this to remove them:"
echo "   sudo sed -i '/demo.local/d' /etc/hosts"
echo ""
