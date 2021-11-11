#!/usr/bin/env bash

groupadd -g "$(stat -c %g "$PWD")" -o -p '!' -r riju
useradd -u "$(stat -c %u "$PWD")" -g "$(stat -c %g "$PWD")" -o -p '!' -m -N -l -s /usr/bin/bash -G sudo riju

runuser -u riju touch /home/riju/.sudo_as_admin_successful

if (( "$#" == 0 )); then
    set -- bash
fi

exec runuser -u riju -- "$@"
