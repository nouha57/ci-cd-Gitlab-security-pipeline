#!/bin/bash
# Rollback Script
# Reverts traffic to the previous blue/green environment

set -e

# Configuration
NAMESPACE="${NAMESPACE:-production}"
APP_NAME="${APP_NAME:-sample-app}"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}Starting Rollback Process${NC}"

# Get current active environment
CURRENT_ENV=$(kubectl get service ${APP_NAME} -n ${NAMESPACE} -o jsonpath='{.spec.selector.version}' 2>/dev/null)

if [ -z "$CURRENT_ENV" ]; then
    echo -e "${RED}Error: Could not determine current environment${NC}"
    exit 1
fi

echo -e "${BLUE}Current active environment: ${CURRENT_ENV}${NC}"

# Determine rollback target
if [ "$CURRENT_ENV" == "blue" ]; then
    ROLLBACK_ENV="green"
else
    ROLLBACK_ENV="blue"
fi

echo -e "${YELLOW}Rolling back to ${ROLLBACK_ENV} environment${NC}"

# Verify rollback target exists and is ready
ROLLBACK_READY=$(kubectl get deployment ${APP_NAME}-${ROLLBACK_ENV} -n ${NAMESPACE} -o jsonpath='{.status.readyReplicas}' 2>/dev/null || echo "0")

if [ "$ROLLBACK_READY" == "0" ]; then
    echo -e "${RED}Error: Rollback environment ${ROLLBACK_ENV} is not ready${NC}"
    exit 1
fi

echo -e "${GREEN}Rollback environment is ready with ${ROLLBACK_READY} replicas${NC}"

# Perform health check on rollback environment
POD_NAME=$(kubectl get pods -n ${NAMESPACE} -l app=${APP_NAME},version=${ROLLBACK_ENV} -o jsonpath='{.items[0].metadata.name}')

if kubectl exec -n ${NAMESPACE} ${POD_NAME} -- wget -q -O- http://localhost:3000/health > /dev/null 2>&1; then
    echo -e "${GREEN}✓ Rollback environment health check passed${NC}"
else
    echo -e "${RED}✗ Rollback environment health check failed${NC}"
    echo -e "${RED}Cannot rollback to unhealthy environment${NC}"
    exit 1
fi

# Switch traffic back
echo -e "${YELLOW}Switching traffic to ${ROLLBACK_ENV}${NC}"
kubectl patch service ${APP_NAME} -n ${NAMESPACE} -p "{\"spec\":{\"selector\":{\"version\":\"${ROLLBACK_ENV}\"}}}"

# Verify rollback
sleep 5
NEW_ENV=$(kubectl get service ${APP_NAME} -n ${NAMESPACE} -o jsonpath='{.spec.selector.version}')

if [ "$NEW_ENV" == "$ROLLBACK_ENV" ]; then
    echo -e "${GREEN}✓ Rollback completed successfully${NC}"
    echo -e "${GREEN}Traffic is now routed to ${ROLLBACK_ENV} environment${NC}"
    exit 0
else
    echo -e "${RED}✗ Rollback verification failed${NC}"
    exit 1
fi
