#!/usr/bin/env bash
# One administrator authentication for the native driver and available modules.
set -euo pipefail
[[ $EUID == 0 ]]
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
user=${1:?Specify the desktop account}
[[ $user =~ ^[a-z_][a-z0-9_-]*$ && $(id -u "$user") -ge 1000 ]]
base=/opt/galaxybook-lakefield
if [[ ! -d $base ]]; then
 /usr/bin/bash "$root/package/install.sh" "$user"
elif ! systemctl is-active --quiet galaxybook-lakefield-graphics.service; then
 current=$(uname -r)
 if [[ -r $root/package/payload/kernels/$current/i915.ko && ! -r $base/kernels/$current/i915.ko ]]; then
  install -d -m755 "$base/kernels/$current"
  install -m644 "$root/package/payload/kernels/$current/i915.ko" "$base/kernels/$current/i915.ko"
  cp -a "$root/package/payload/kernels/$current/build.json" "$base/kernels/$current/build.json" 2>/dev/null || true
  printf '%s\n' "$current" > "$base/kernel-release"
  python3 - "$base" <<'HASH'
from pathlib import Path
import hashlib,sys
b=Path(sys.argv[1]);out=b/'SHA256SUMS';files=sorted(p for p in b.rglob('*') if p.is_file() and not p.is_symlink() and p!=out);out.write_text(''.join(hashlib.sha256(p.read_bytes()).hexdigest()+'  ./'+str(p.relative_to(b))+'\n' for p in files))
HASH
 fi
 /usr/bin/bash "$root/restore.sh"
fi
(cd "$base" && sha256sum --status -c SHA256SUMS)
for file in user-environment.sh start-graphics.sh access-user.py user-access.conf uninstall.sh; do
 install -m644 "$root/$file" "$base/$file"
done
install -d -m755 "$base/patches" /usr/local/libexec /etc/kernel/header_postinst.d /etc/apt/apt.conf.d
install -m644 "$root/patches/i915-lakefield-render-only.patch" "$base/patches/i915-lakefield-render-only.patch"
install -m755 "$root/kernel/build-module.sh" /usr/local/libexec/galaxybook-lakefield-build-module
install -m755 "$root/kernel/build-latest.sh" /usr/local/libexec/galaxybook-lakefield-build-latest
install -m755 "$root/kernel/header-postinst" /etc/kernel/header_postinst.d/zz-galaxybook-lakefield
install -m644 "$root/kernel/apt-postinst.conf" /etc/apt/apt.conf.d/99galaxybook-lakefield
chmod 755 "$base/"*.sh "$base/access-user.py"
install -d -m755 /etc/systemd/user-environment-generators /etc/systemd/system/user@.service.d
install -m755 "$base/user-environment.sh" /etc/systemd/user-environment-generators/50-galaxybook-lakefield
install -m644 "$base/user-access.conf" /etc/systemd/system/user@.service.d/50-galaxybook-lakefield.conf
python3 - "$base" <<'MANIFEST'
from pathlib import Path
import hashlib,sys
b=Path(sys.argv[1]);p=b/'SHA256SUMS';files=sorted(q for q in b.rglob('*') if q.is_file() and not q.is_symlink() and q!=p);p.write_text(''.join(hashlib.sha256(q.read_bytes()).hexdigest()+'  ./'+str(q.relative_to(b))+'\n' for q in files))
MANIFEST
if [[ -f $root/package/media/manifest.json ]]; then
 python3 "$root/media/install.py" --payload "$root/package/media"
fi
systemctl daemon-reload
"$base/access-user.py" --all
if command -v flatpak >/dev/null && [[ -f $root/package/flatpak-host/manifest.json ]]; then
 python3 "$root/flatpak/install-system.py" install --payload "$root/package/flatpak-host"
fi
if [[ ! -r /run/galaxybook-lakefield/render-node ]]; then
 echo 'Driver preparado para o próximo arranque. As integrações de aplicativos serão concluídas após a pré-verificação da GPU.'
 exit 0
fi
if command -v snap >/dev/null && [[ -f $root/package/flatpak-host/manifest.json ]]; then
 python3 "$root/snap/install.py" install --payload "$root/package/flatpak-host"
fi
if command -v waydroid >/dev/null && [[ -f $root/package/waydroid/manifest.json ]]; then
 python3 "$root/waydroid/install.py" install --payload "$root/package/waydroid"
fi

if command -v waydroid >/dev/null; then python3 "$root/waydroid/install-launcher.py" install; fi
