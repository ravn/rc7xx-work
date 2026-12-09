#!/usr/bin/env bash
# Byg XIOS1.CON og XIOS4.CON med UASM + LINK-86 og verificér byte-identitet.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "$SCRIPT_DIR/rc/rc759/xios/build_uasm.sh" "$@"
