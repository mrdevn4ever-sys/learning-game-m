#!/usr/bin/env bash
set -euo pipefail
# Nur offene unsignierte Diagnose. Keine Builds/xcresult hochladen.
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode_27.1.app/Contents/Developer}"
export PYTHONDONTWRITEBYTECODE=1
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
exec "${PYTHON:-python}" phase0_run.py "$@"
