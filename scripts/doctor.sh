#!/usr/bin/env bash
set -euo pipefail

strict=false
if [[ ${1:-} == "--strict" ]]; then
    strict=true
elif [[ $# -ne 0 ]]; then
    echo "usage: $0 [--strict]" >&2
    exit 2
fi

failures=0

report() {
    printf '%-24s %s\n' "$1" "$2"
}

require_match() {
    local label=$1
    local value=$2
    local pattern=$3
    report "${label}" "${value}"
    if [[ ! ${value} =~ ${pattern} ]]; then
        failures=$((failures + 1))
    fi
}

device_tree_value() {
    local path=$1
    if [[ -r ${path} ]]; then
        tr -d '\0' < "${path}"
    else
        printf 'unavailable'
    fi
}

echo "HIT OrangePi hardware report"
echo "============================"

model=$(device_tree_value /proc/device-tree/model)
compatible=$(device_tree_value /proc/device-tree/compatible)
architecture=$(uname -m)

require_match "board model" "${model}" "Orange Pi 5 Plus|unavailable"
require_match "architecture" "${architecture}" "aarch64|arm64"
report "device compatible" "${compatible}"
report "kernel" "$(uname -r)"
if [[ -r /etc/os-release ]]; then
    operating_system=$(grep -m1 '^PRETTY_NAME=' /etc/os-release | cut -d= -f2- | tr -d '"')
else
    operating_system=unknown
fi
report "operating system" "${operating_system:-unknown}"
report "root filesystem" "$(findmnt -n -o SOURCE,FSTYPE / 2>/dev/null || printf 'unavailable')"
report "memory" "$(awk '/MemTotal/ {printf "%.1f GiB", $2 / 1024 / 1024}' /proc/meminfo)"

if lsblk -dn -o NAME,TRAN 2>/dev/null | grep -Eq '[[:space:]]nvme$'; then
    report "NVMe" "present"
else
    report "NVMe" "not detected"
    failures=$((failures + 1))
fi

for device in /dev/rknpu /dev/rga /dev/mpp_service /dev/dri/renderD128; do
    if [[ -e ${device} ]]; then
        report "device ${device}" "present"
    else
        report "device ${device}" "not detected"
    fi
done

if compgen -G '/dev/video*' >/dev/null; then
    report "video devices" "$(printf '%s ' /dev/video*)"
else
    report "video devices" "not detected"
    failures=$((failures + 1))
fi

report "network interfaces" "$(find /sys/class/net -mindepth 1 -maxdepth 1 -printf '%f ' 2>/dev/null)"

if ${strict} && ((failures > 0)); then
    echo "strict check failed with ${failures} required condition(s)" >&2
    exit 1
fi

if ((failures > 0)); then
    echo "informational check completed with ${failures} unresolved condition(s)"
else
    echo "informational check completed without unresolved required conditions"
fi
