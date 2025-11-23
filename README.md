# NGINX Ingress Migration Lab

A complete demo environment for testing NGINX Ingress Controller and practicing migration to alternative ingress solutions.

## 🎯 Overview

This lab provides a working Kind (Kubernetes in Docker) cluster with:

- NGINX Ingress Controller fully configured
- Multiple demo applications with different routing patterns
- Path-based and host-based ingress examples
- Migration analysis tools

## 📋 Prerequisites

Before starting, ensure you have the following installed:

- **Docker**: [Install Docker](https://docs.docker.com/get-docker/)
- **kind**: [Install kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation)
- **kubectl**: [Install kubectl](https://kubernetes.io/docs/tasks/tools/)
- **jq** (optional, for analysis script): `sudo apt-get install jq` or `brew install jq`

## 🚀 Quick Start

### 1. Setup the Environment

Run the setup script to create everything:

```bash
./setup.sh
```

This will:

- Create a 3-node Kind cluster (1 control-plane, 2 workers)
- Install NGINX Ingress Controller
- Deploy 3 demo applications
- Create ingress resources with different routing patterns

### 2. Configure /etc/hosts

Add the following entries to your `/etc/hosts` file:

```bash
sudo sh -c 'echo "127.0.0.1 demo.local hello.demo.local api.demo.local" >> /etc/hosts'
```

### 3. Test the Ingress

Test path-based routing:
```bash
curl http://demo.local/hello
curl http://demo.local/world
curl http://demo.local/api
```

Test host-based routing:
```bash
curl http://hello.demo.local
curl http://api.demo.local
```

## 📁 Project Structure

```
.
├── kind-cluster-config.yaml    # Kind cluster configuration
├── nginx-ingress.yaml          # NGINX Ingress Controller manifests
├── demo-apps.yaml              # Sample applications (3 services)
├── ingress-resources.yaml      # Ingress resources with routing rules
├── setup.sh                    # Complete setup script
├── cleanup.sh                  # Cleanup script
├── analyze-ingress.sh          # Migration analysis tool
└── README.md                   # This file
```

## 🔧 Components

### Demo Applications

Three simple echo services demonstrating different patterns:

1. **hello-service** - Returns "Hello from App 1"
2. **world-service** - Returns "World from App 2"
3. **api-service** - Returns "API Service v1.0"

### Ingress Resources

**Path-based Ingress** (`demo-ingress`):
- Routes based on URL paths
- `/hello` → hello-service
- `/world` → world-service
- `/api` → api-service

**Host-based Ingress** (`host-based-ingress`):
- Routes based on hostnames
- `hello.demo.local` → hello-service
- `api.demo.local` → api-service

## 🔍 Migration Analysis

Run the analysis script to examine your ingress configuration:

```bash
./analyze-ingress.sh
```

This will show:
- All IngressClass resources
- Ingress resources using NGINX
- NGINX-specific annotations
- Routing rules and hosts
- Migration considerations

## 📊 Useful Commands

### Check Cluster Status
```bash
kubectl get nodes
kubectl get pods -n ingress-nginx
kubectl get pods -n demo-apps
```

### View Ingress Resources
```bash
kubectl get ingress -n demo-apps
kubectl describe ingress demo-ingress -n demo-apps
```

### View NGINX Configuration
```bash
kubectl exec -n ingress-nginx $(kubectl get pods -n ingress-nginx -l app=nginx-ingress -o jsonpath='{.items[0].metadata.name}') -- cat /etc/nginx/nginx.conf
```

### Check Ingress Controller Logs
```bash
kubectl logs -n ingress-nginx -l app=nginx-ingress -f
```

### Export Ingress Resources
```bash
kubectl get ingress -A -o yaml > nginx-ingress-backup.yaml
```

## 🔄 Migration Scenarios

This lab is designed to help you practice migrating from NGINX Ingress to other solutions like:

- **Traefik**
- **Kong**
- **HAProxy**
- **Istio Gateway**
- **Envoy Gateway**
- **AWS ALB Controller**
- **GKE Ingress**

### Migration Steps Overview

1. **Analyze**: Run `./analyze-ingress.sh` to understand current setup
2. **Backup**: Export all ingress resources
3. **Install New Controller**: Deploy alternative ingress solution
4. **Convert Resources**: Translate NGINX annotations to new format
5. **Test**: Verify routing works correctly
6. **Cutover**: Update IngressClass or create new ingress resources
7. **Cleanup**: Remove old NGINX controller

## 🧹 Cleanup

To remove the entire lab environment:

```bash
./cleanup.sh
```

Remove /etc/hosts entries:
```bash
sudo sed -i '/demo.local/d' /etc/hosts
```

## 🎓 Learning Objectives

By working with this lab, you'll understand:

- How NGINX Ingress Controller works
- Different ingress routing patterns (path-based, host-based)
- NGINX-specific annotations and their purposes
- IngressClass and controller selection
- Migration strategies and challenges
- Testing and validation approaches

## 📝 Common NGINX Annotations

The demo includes examples of common NGINX annotations:

- `nginx.ingress.kubernetes.io/rewrite-target`: URL rewriting
- `nginx.ingress.kubernetes.io/ssl-redirect`: Force HTTPS
- `kubernetes.io/ingress.class`: Legacy class annotation

## 🐛 Troubleshooting

### Ingress not responding
```bash
# Check if ingress controller is running
kubectl get pods -n ingress-nginx

# Check ingress events
kubectl describe ingress -n demo-apps

# Check service endpoints
kubectl get endpoints -n demo-apps
```

### Port conflicts
If ports 80/443 are already in use, modify `kind-cluster-config.yaml` to use different ports:
```yaml
- containerPort: 80
  hostPort: 8080  # Change this
```

### DNS not resolving
Ensure /etc/hosts entries are correct:
```bash
cat /etc/hosts | grep demo.local
```

## 🔗 Resources

- [NGINX Ingress Controller Docs](https://kubernetes.github.io/ingress-nginx/)
- [Kubernetes Ingress Docs](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [Kind Documentation](https://kind.sigs.k8s.io/)
- [Ingress Migration Guide](https://kubernetes.io/docs/concepts/services-networking/ingress-controllers/)

## 📄 License

This is a demo/educational project. Feel free to use and modify as needed.

## 🤝 Contributing

Suggestions and improvements are welcome! This lab can be extended with:
- TLS/SSL examples
- Rate limiting configurations
- Authentication examples
- More complex routing scenarios
- Alternative ingress controller examples

---

**Happy Learning! 🚀**
