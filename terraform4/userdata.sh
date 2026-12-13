#!/bin/bash
set -euxo pipefail

curl -fsSL https://get.docker.com | sh

id ssm-user &>/dev/null || useradd -m ssm-user
usermod -aG docker ssm-user

mkdir -p /opt/rackula
cd /opt/rackula

# Rackula web UI: host port 8080 -> container port 8080
# Rackula API: container port 3001 (internal only, not exposed)
curl -fsSL https://raw.githubusercontent.com/RackulaLives/Rackula/main/deploy/docker-compose.persist.yml -o docker-compose.yml
mkdir -p data && sudo chown 1001:1001 data
docker compose up -d
