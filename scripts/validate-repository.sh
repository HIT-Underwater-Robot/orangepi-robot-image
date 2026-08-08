#!/usr/bin/env bash
set -euo pipefail

repository_root=$(git rev-parse --show-toplevel)
cd "${repository_root}"

required_files=(
    AGENTS.md
    CHANGELOG.md
    README.md
    acceptance/templates/orangepi-5-plus-v1.yaml
    contracts/companion-v1.yaml
    docs/ARCHITECTURE.md
    docs/HARDWARE_BASELINE.md
    docs/HARDWARE_ACCEPTANCE.md
    docs/IMAGE_LAYERS.md
    docs/INTERFACE_CONTRACT.md
    docs/ROADMAP.md
    docs/UWSIM_COMPATIBILITY.md
    profiles/orangepi-5-plus.yaml
    scripts/doctor.sh
)

for path in "${required_files[@]}"; do
    if [[ ! -f ${path} ]]; then
        echo "required file is missing: ${path}" >&2
        exit 1
    fi
done

grep -Fxq 'contract_id: hit-companion-v1' contracts/companion-v1.yaml
grep -Fxq 'profile_id: orangepi-5-plus-rk3588-v1' profiles/orangepi-5-plus.yaml
grep -Fq 'pixhawk_serial_owner: blueos' contracts/companion-v1.yaml
grep -Fq 'owner: safety_control_adapter' contracts/companion-v1.yaml
grep -Fq '/sim/truth/*' contracts/companion-v1.yaml
grep -Fq 'overall_status: not_run' acceptance/templates/orangepi-5-plus-v1.yaml

if command -v shellcheck >/dev/null 2>&1; then
    shellcheck scripts/*.sh
else
    echo "shellcheck not installed; shell validation skipped locally" >&2
fi

if command -v yamllint >/dev/null 2>&1; then
    yamllint contracts profiles .github/workflows
else
    echo "yamllint not installed; YAML lint skipped locally" >&2
fi

while IFS= read -r path; do
    if LC_ALL=C grep -q $'\r' "${path}"; then
        echo "CRLF is not allowed: ${path}" >&2
        exit 1
    fi
done < <(git ls-files '*.md' '*.sh' '*.yaml' '*.yml' Makefile)

echo "repository contract checks passed"
