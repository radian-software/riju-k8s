#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

if [[ -f env.yaml ]]; then
    echo >&2 "already exists: env.yaml"
    exit 1
fi

cat <<EOF > env.yaml
aws:
  region: us-east-1
  s3:
    terraform_bucket_name: "riju-tf-$(pwgen -s 8 1)"
    web_frontend_bucket_name: "riju-web-frontend-$(pwgen -s 8 1)"
    dev_frontend_bucket_name: "riju-dev-frontend-$(pwgen -s 8 1)"
dns:
  web_domain: "example.com"      # change this
  dev_domain: "dev.example.com"  # change this
db:
  root_password: "$(pwgen -s 32 1)"
  artifact_manager_password: "$(pwgen -s 32 1)"
  job_manager_password: "$(pwgen -s 32 1)"
  dashboard_server_password: "$(pwgen -s 32 1)"
  session_manager_password: "$(pwgen -s 32 1)"
  language_manager_password: "$(pwgen -s 32 1)"
EOF
