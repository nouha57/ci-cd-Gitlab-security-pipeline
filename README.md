# CI/CD Security Pipeline - Minimal Version

A streamlined CI/CD pipeline with automated security scanning, testing, and blue-green deployment to Amazon EKS.

## 🚀 Features

- **Automated Builds** - Docker container builds on every commit
- **Security Scanning** - Trivy (containers) and Checkov (Kubernetes)
- **Testing** - Unit tests with coverage reporting (80% threshold)
- **Blue-Green Deployment** - Zero-downtime deployments to EKS
- **Slack Notifications** - Real-time pipeline updates

## 📁 Project Structure

```
.
├── .gitlab-ci.yml              # CI/CD pipeline configuration
├── Dockerfile                  # Multi-stage container build
├── package.json                # Node.js dependencies and scripts
├── jest.config.js              # Jest test configuration
├── README.md                   # This file
├── src/
│   ├── app.js                  # Express.js API application
│   └── __tests__/
│       └── app.test.js         # Unit tests
├── scripts/
│   ├── blue-green-deploy.sh    # Blue-green deployment script
│   └── rollback.sh             # Rollback script
└── k8s/
    ├── deployment.yaml         # Kubernetes deployment manifest
    └── service.yaml            # Kubernetes service manifest
```

## 🏃 Quick Start

### 1. Local Testing

```bash
# Install dependencies
npm install

# Run tests
npm test

# Start application
npm start

# Test endpoint
curl http://localhost:3000/health
```

### 2. Docker Build

```bash
# Build container
docker build -t sample-app:latest .

# Run container
docker run -p 3000:3000 sample-app:latest
```

### 3. GitLab Setup

1. Create GitLab project
2. Push this code to GitLab
3. Configure CI/CD variables:
   - `SLACK_WEBHOOK` - Slack webhook URL (optional)
   - `AWS_ACCESS_KEY_ID` - AWS access key (for deployment)
   - `AWS_SECRET_ACCESS_KEY` - AWS secret key (for deployment)
   - `EKS_CLUSTER_NAME` - EKS cluster name (for deployment)

### 4. Pipeline Execution

The pipeline automatically runs on push and includes:

1. **Build** - Creates and pushes container image
2. **Test** - Runs unit tests with 80% coverage threshold
3. **Security** - Scans container and Kubernetes manifests
4. **Deploy** - Manual blue-green deployment to EKS

## 🔧 Configuration

### Environment Variables

The deployment scripts use these environment variables:

```bash
export NAMESPACE=production          # Kubernetes namespace
export APP_NAME=sample-app          # Application name
export IMAGE_URL=registry/image:tag  # Container image URL
export HEALTH_CHECK_PATH=/health     # Health check endpoint
```

### Customization

- **Application**: Modify `src/app.js` for your API
- **Tests**: Update `src/__tests__/app.test.js` for your tests
- **Deployment**: Adjust `k8s/` manifests for your requirements
- **Pipeline**: Customize `.gitlab-ci.yml` variables and stages

## 🚀 Deployment

### Manual Deployment

```bash
# Set environment variables
export NAMESPACE=production
export APP_NAME=sample-app
export IMAGE_URL=registry.gitlab.com/user/project:latest

# Deploy
./scripts/blue-green-deploy.sh

# Rollback if needed
./scripts/rollback.sh
```

### GitLab Deployment

1. Pipeline runs automatically on push to `main`
2. All stages must pass (build, test, security)
3. Manually trigger "Deploy Production" job
4. Monitor deployment in GitLab logs
5. Use "Rollback Production" if issues occur

## 🔒 Security

- **Container Scanning** - Trivy scans for vulnerabilities
- **Kubernetes Scanning** - Checkov validates manifests
- **Pipeline Fails** - On critical security issues
- **Notifications** - Slack alerts for vulnerabilities

## 🧪 Testing

```bash
# Run unit tests
npm test

# Security scanning (requires tools installed locally)
trivy image sample-app:latest
checkov -d k8s/
```

**Note**: This minimal version focuses on unit tests only. The pipeline architecture supports integration and e2e tests, but they're not implemented to keep the project simple and dependency-free.

## 📊 Pipeline Stages

```
Build → Test → Security → Deploy
  ↓       ↓        ↓        ↓
Image   Tests   Scans   Blue-Green
```

## 🆘 Troubleshooting

### Build Fails
- Check Docker registry credentials
- Verify Dockerfile syntax

### Tests Fail
- Check application code
- Verify test assertions

### Security Scans Fail
- Update dependencies for vulnerabilities
- Fix Kubernetes manifest issues

### Deployment Fails
- Verify AWS credentials and EKS access
- Check Kubernetes cluster status
- Review deployment script logs

## 🎯 Skills Demonstrated

This project showcases:
- GitLab CI/CD pipeline design and configuration
- Docker containerization with multi-stage builds
- Kubernetes deployment manifests
- Security scanning integration (Trivy + Checkov)
- Blue-green deployment strategy with health checks
- Automated unit testing with coverage thresholds
- Bash scripting for deployment automation
- DevOps best practices and pipeline optimization

## 📄 License

MIT License
