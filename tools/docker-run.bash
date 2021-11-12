#!/usr/bin/env bash

set -euo pipefail

if (( "$#" < 1 )) || [[ "$1" =~ -h|--help|-help|help ]]; then
    echo >&2 "Usage:  ./docker-run.bash [OPTIONS] IMAGE [COMMAND] [ARG...]"
    echo >&2
    echo >&2 "This script approximately runs:"
    echo >&2 "  [sudo] docker run -it --network=host -v /path/to/riju:/src -w /src"
    echo >&2 "                    -v $HOME/.aws:/home/riju/.aws"
    echo >&2 "                    -v $HOME/.docker:/home/riju/.docker"
    echo >&2 "                    -v $HOME/.kube:/home/riju/.kube"
    echo >&2 "                    -v /var/run/docker.sock:/var/run/docker.sock"
    echo >&2 "                    -u $UID [OPTIONS] IMAGE [COMMAND] [ARG...]"
    exit 1
fi

docker=(docker)
if [[ "${OSTYPE:-}" != darwin* ]] && [[ "${EUID}" != 0 ]]; then
    docker=(sudo -E "${docker[@]}")
fi

repo="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"

home_dirs=(".aws" ".docker" ".kube")
home_dir_args=()

for dir in "${home_dirs[@]}"; do
    mkdir -p "${HOME}/${dir}"
    home_dir_args=("${home_dir_args[@]}" -v "${HOME}/${dir}:/var/run/riju/home/${dir}")
done

cmd=(
    "${docker[@]}" run -it --network=host -v "${repo}:/src"
    -w /src "${home_dir_args[@]}" -v /var/run/docker.sock:/var/run/docker.sock
    --entrypoint=/src/tools/docker-pid1.bash "$@"
)

echo >&2 "${cmd[@]}"
exec "${cmd[@]}"
