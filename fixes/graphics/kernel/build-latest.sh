#!/usr/bin/env bash
set -euo pipefail
[[ $EUID == 0 && $(cat /sys/class/dmi/id/product_name) == 767XCL ]]
modules=()
for path in /lib/modules/7.0.0-*-generic/build; do [[ -e $path ]] && modules+=("${path%/build}"); done
((${#modules[@]})) || exit 0
kver=$(printf '%s\n' "${modules[@]##*/}" | sort -V | tail -1)
if [[ -f /opt/galaxybook-lakefield/kernels/$kver/build.json ]] && python3 - "$kver" <<'PY'
import json,sys
from pathlib import Path
p=Path('/opt/galaxybook-lakefield/kernels')/sys.argv[1]/'build.json'
d=json.loads(p.read_text());raise SystemExit(0 if d.get('status')=='built' and d.get('kernel')==sys.argv[1] else 1)
PY
then exit 0;fi
/usr/local/libexec/galaxybook-lakefield-build-module "$kver"
