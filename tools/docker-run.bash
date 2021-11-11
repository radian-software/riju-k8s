#!/usr/bin/env bash

set -euo pipefail

if (( "$#" < 1 )) || [[ "$1" =~ -h|--help|-help|help ]]; then
    echo >&2 "Usage:  ./docker-run.bash [OPTIONS] IMAGE [COMMAND] [ARG...]"
    echo >&2
    echo >&2 "This script approximately runs:"
    echo >&2 "  [sudo] docker run -it -v /path/to/riju:/src -w /src"
    echo >&2 "                    -u $UID [OPTIONS] IMAGE [COMMAND] [ARG...]"
    exit 1
fi

docker=(docker)
if [[ "${OSTYPE:-}" != darwin* ]] && [[ "${EUID}" != 0 ]]; then
    docker=(sudo -E "${docker[@]}")
fi

repo="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"

cmd=("${docker[@]}" run -it -v "${repo}:/src" -w /src --entrypoint=/src/tools/docker-pid1.bash "$@")
echo >&2 "${cmd[@]}"
exec "${cmd[@]}"
