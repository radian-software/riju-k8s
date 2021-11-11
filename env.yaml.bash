#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")"

if [[ -f env.yaml ]]; then
    echo >&2 "already exists: env.yaml"
    exit 1
fi

cat <<EOF > env.yaml
db:
  root_password: "$(pwgen -s 32 1)"
EOF
