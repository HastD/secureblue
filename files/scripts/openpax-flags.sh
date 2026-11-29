#!/usr/bin/env bash

# SPDX-FileCopyrightText: Copyright 2026 The Secureblue Authors
#
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

print0_executables() {
    local file
    while IFS= read -r file; do
        if [[ ! -L "${file}" && -f "${file}" && -x "${file}" ]]; then
            printf '%s\0' "${file}"
        fi
    done
}

openpax_enabled_packages=(
    coreutils
    systemd
)

# Enable all OpenPaX features for coreutils binaries
rpm -ql "${openpax_enabled_packages[@]}" |
    print0_executables |
    xargs -0 setfattr -n 'user.pax.flags' -v 'PEMRS'

# Disable W^X protections for selected binaries
requires_wx=(
    '/usr/lib64/trivalent/trivalent'
)

setfattr -n 'user.pax.flags' -v 'pEmRS' "${requires_wx[@]}"
