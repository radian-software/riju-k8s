#!/usr/bin/env bash

set -euo pipefail

go_dir="$(dirname "$0")/go"
make -C "${go_dir}" -s bin/template
exec "${go_dir}/bin/template" "$@"
