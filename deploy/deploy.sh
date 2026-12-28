#!/bin/bash

set -euo pipefail

# SecureShip deployment configuration
AWS_REGION="ap-south-1"
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
SECRET_ARN=$(aws ssm get-parameter \
  --name "/secureship/production/rds-secret-arn" \
  --region "$AWS_REGION" \
  --query "Parameter.Value" \
  --output text)
IMAGE_TAG="${1:-latest}"

PROJECT_DIR="/opt/secureship"
COMPOSE_FILE="${PROJECT_DIR}/deploy/docker-compose.prod.yml"
ENV_FILE="${PROJECT_DIR}/deploy/.env"

echo "Starting SecureShip deployment..."

# Authenticate with Amazon ECR
aws ecr get-login-password --region "$AWS_REGION" \
  | docker login \
      --username AWS \
      --password-stdin \
      "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

# Retrieve database credentials from Secrets Manager
SECRET_JSON=$(aws secretsmanager get-secret-value \
  --secret-id "$SECRET_ARN" \
  --region "$AWS_REGION" \
  --query SecretString \
  --output text)

# Extract credentials from the RDS secret
DB_HOST=$(aws ssm get-parameter \
  --name "/secureship/production/rds-endpoint" \
  --region "$AWS_REGION" \
  --query "Parameter.Value" \
  --output text)
MYSQL_DATABASE="secureship"
MYSQL_USER=$(printf '%s' "$SECRET_JSON" | jq -er '.username')
MYSQL_PASSWORD=$(printf '%s' "$SECRET_JSON" | jq -er '.password')

if [[ -z "$DB_HOST" || -z "$MYSQL_USER" || -z "$MYSQL_PASSWORD" ]]; then
    echo "ERROR: Required database credentials are missing."
    exit 1
fi

# Create deployment environment file
mkdir -p "$PROJECT_DIR/deploy"
umask 077

cat > "$ENV_FILE" <<EOF
AWS_ACCOUNT_ID=${AWS_ACCOUNT_ID}
AWS_REGION=${AWS_REGION}
IMAGE_TAG=${IMAGE_TAG}
DB_HOST=${DB_HOST}
MYSQL_DATABASE=${MYSQL_DATABASE}
MYSQL_USER=${MYSQL_USER}
MYSQL_PASSWORD=${MYSQL_PASSWORD}
EOF

# Pull application images
cd "$PROJECT_DIR"

docker compose \
  --env-file "$ENV_FILE" \
  -f "$COMPOSE_FILE" \
  pull

# Start application containers
docker compose \
  --env-file "$ENV_FILE" \
  -f "$COMPOSE_FILE" \
  up -d --remove-orphans

echo "SecureShip deployment command completed."
