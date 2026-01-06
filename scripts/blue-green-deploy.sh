#!/bin/bash
# Blue-Green Deployment Script
# Orchestrates deployment to green environment and traffic switching

set -e

# Configuration : if variable value not set, use the default value ( -production, -sample-app etc )
NAMESPACE="${NAMESPACE:-production}"
APP_NAME="${APP_NAME:-sample-app}"
IMAGE_TAG="${IMAGE_TAG:-latest}"
IMAGE_URL="${IMAGE_URL}"
HEALTH_CHECK_PATH="${HEALTH_CHECK_PATH:-/health}"
HEALTH_CHECK_DURATION="${HEALTH_CHECK_DURATION:-300}" # 5 minutes

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}Starting Blue-Green Deployment${NC}"
echo "Namespace: $NAMESPACE"
echo "App: $APP_NAME"
echo "Image: $IMAGE_URL"

# Determine current active environment
CURRENT_ENV=$(kubectl get service ${APP_NAME} -n ${NAMESPACE} -o jsonpath='{.spec.selector.version}' 2>/dev/null || echo "blue")
echo -e "${BLUE}Current active environment: ${CURRENT_ENV}${NC}"

# Determine target environment
if [ "$CURRENT_ENV" == "blue" ]; then
    TARGET_ENV="green"
    OLD_ENV="blue"
else
    TARGET_ENV="blue"
    OLD_ENV="green"
fi

echo -e "${GREEN}Deploying to ${TARGET_ENV} environment${NC}"

# Update deployment with new image
kubectl set image deployment/${APP_NAME}-${TARGET_ENV} \
    ${APP_NAME}=${IMAGE_URL} \
    -n ${NAMESPACE}

# Wait for rollout to complete
echo "Waiting for deployment rollout..."
kubectl rollout status deployment/${APP_NAME}-${TARGET_ENV} -n ${NAMESPACE} --timeout=10m

# Get pod name for health checks
POD_NAME=$(kubectl get pods -n ${NAMESPACE} -l app=${APP_NAME},version=${TARGET_ENV} -o jsonpath='{.items[0].metadata.name}')
echo "Target pod: $POD_NAME"

# Health check monitoring
echo -e "${GREEN}Starting health check monitoring (${HEALTH_CHECK_DURATION}s)${NC}"
START_TIME=$(date +%s)
FAILED_CHECKS=0
MAX_FAILURES=3

while [ $(($(date +%s) - START_TIME)) -lt ${HEALTH_CHECK_DURATION} ]; do
    if kubectl exec -n ${NAMESPACE} ${POD_NAME} -- wget -q -O- http://localhost:3000${HEALTH_CHECK_PATH} > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} Health check passed"
        FAILED_CHECKS=0
    else
        echo -e "${RED}✗${NC} Health check failed"
        FAILED_CHECKS=$((FAILED_CHECKS + 1))
        
        if [ $FAILED_CHECKS -ge $MAX_FAILURES ]; then
            echo -e "${RED}Health checks failed ${MAX_FAILURES} times. Aborting deployment.${NC}"
            exit 1
        fi
    fi
    sleep 10
done

echo -e "${GREEN}Health checks passed. Switching traffic to ${TARGET_ENV}${NC}"

# Switch traffic by updating service selector
kubectl patch service ${APP_NAME} -n ${NAMESPACE} -p "{\"spec\":{\"selector\":{\"version\":\"${TARGET_ENV}\"}}}"

echo -e "${GREEN}Traffic switched to ${TARGET_ENV} environment${NC}"
echo -e "${BLUE}Old ${OLD_ENV} environment will be retained for 30 minutes for potential rollback${NC}"

# Store deployment info for rollback
echo "${OLD_ENV}" > /tmp/previous-env.txt
echo "${TARGET_ENV}" > /tmp/current-env.txt

echo -e "${GREEN}Deployment completed successfully!${NC}"

# Enable strict error handling
set -euo pipefail

# Error handling function
error_exit() {
    echo "Error: $1" >&2
    exit 1
}
