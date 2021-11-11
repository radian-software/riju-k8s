#!/usr/bin/env bash

set -euo pipefail

cat <<"EOF" > /etc/sudoers.d/riju
%sudo ALL=(ALL:ALL) NOPASSWD: ALL
EOF

groupadd -g "$(stat -c %g "$PWD")" -o -p '!' -r riju
useradd -u "$(stat -c %u "$PWD")" -g "$(stat -c %g "$PWD")" -o -p '!' -m -N -l -s /usr/bin/bash -G sudo riju

runuser -u riju touch /home/riju/.sudo_as_admin_successful

ls -A /var/run/riju/home | while read dir; do
    ln -sT "/var/run/riju/home/${dir}" "/home/riju/${dir}"
done

if (( "$#" == 0 )); then
    set -- bash
fi

exec runuser -u riju -- "$@"
