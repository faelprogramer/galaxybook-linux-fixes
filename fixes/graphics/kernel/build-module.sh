#!/usr/bin/env bash
# Build the exact Lakefield render/video i915 module for one Ubuntu kernel ABI.
set -euo pipefail
[[ $EUID == 0 && $# == 1 ]]
kver=$1
[[ $kver =~ ^7\.0\.0-[0-9]+-generic$ ]] || exit 2
[[ $(cat /sys/class/dmi/id/product_name) == 767XCL ]]
pci=/sys/bus/pci/devices/0000:00:02.0
[[ $(cat "$pci/vendor") == 0x8086 && $(cat "$pci/device") == 0x9840 && $(cat "$pci/subsystem_vendor") == 0x144d && $(cat "$pci/subsystem_device") == 0xc18b ]]
headers=/lib/modules/$kver/build
[[ -e $headers/Makefile && -r /usr/src/linux-source-7.0.0/linux-source-7.0.0.tar.bz2 ]]
abi=${kver#7.0.0-};abi=${abi%-generic}
srcpkg=$(dpkg-query -W -f='${Version}' linux-source-7.0.0)
[[ $srcpkg =~ ^7\.0\.0-${abi}\. ]] || { logger -t galaxybook-lakefield "i915 auto-build deferred: source package $srcpkg does not match kernel $kver"; exit 1; }
base=/opt/galaxybook-lakefield
patchfile=$base/patches/i915-lakefield-render-only.patch
[[ -r $patchfile && -r $base/SHA256SUMS ]]
patchsum=$(sha256sum "$patchfile" | cut -d' ' -f1)
status=/var/lib/galaxybook-lakefield/kernel-build-status/$kver
install -d -m700 "$(dirname "$status")"
work=/var/cache/galaxybook-lakefield/kernel-build/$kver
if [[ -e $work ]]; then
 [[ -f $work/.galaxybook-build-work ]] || { logger -t galaxybook-lakefield "i915 auto-build refused unknown build directory $work"; exit 1; }
 rm -rf -- "$work"
fi
install -d -m700 "$work"
touch "$work/.galaxybook-build-work"
fail() {
 rc=$?
 trap - ERR
 printf '{"kernel":"%s","status":"failed","source":"%s","patch":"%s","exit":%s}\n' "$kver" "$srcpkg" "$patchsum" "$rc" > "$status.tmp"
 chmod 600 "$status.tmp";mv "$status.tmp" "$status"
 logger -t galaxybook-lakefield "i915 auto-build failed for $kver (status $rc); stock graphics will be retained."
 exit "$rc"
}
trap fail ERR
mkdir "$work/i915"
tar -xf /usr/src/linux-source-7.0.0/linux-source-7.0.0.tar.bz2 -C "$work" --strip-components=4 linux-source-7.0.0/drivers/gpu/drm/i915
patch --batch --fuzz=0 -p1 -d "$work/i915" < "$patchfile"
python3 - "$work/i915" <<'PY'
from pathlib import Path
import re,sys
r=Path(sys.argv[1]);m=r/'Makefile';s=m.read_text();old='obj-$(CONFIG_DRM_I915_GVT_KVMGT) += kvmgt.o';assert s.count(old)==1;m.write_text(s.replace(old,'# External Lakefield experiment excludes kvmgt module.')+'\nccflags-y += -I$(src) -I$(src)/gvt -I$(src)/display\n')
for name,sub in [('i915_trace.h','.'),('intel_uncore_trace.h','.'),('gvt/trace.h','gvt'),('display/intel_display_trace.h','display')]:
 p=r/name;s=p.read_text();s,n=re.subn(r'(?m)^#define TRACE_INCLUDE_PATH .*$',f'#define TRACE_INCLUDE_PATH {sub}',s);assert n==1,(name,n);p.write_text(s)
PY
make -C "$headers" M="$work/i915" -j2 modules
module=$work/i915/i915.ko
[[ $(modinfo -F vermagic "$module") == "$kver "* ]]
[[ $(modinfo -F lkf_experiment "$module") == render-media-preserve-bootfb-9840-samsung-c18b-v4 ]]
strip --strip-debug "$module"
out=$base/kernels/$kver
install -d -m755 "$base/kernels"
tmp=$base/kernels/.${kver}.new
[[ ! -e $tmp ]]
install -d -m755 "$tmp"
install -m644 "$module" "$tmp/i915.ko"
printf '{"kernel":"%s","status":"built","source":"%s","patch":"%s","sha256":"%s"}\n' "$kver" "$srcpkg" "$patchsum" "$(sha256sum "$tmp/i915.ko" | cut -d' ' -f1)" > "$tmp/build.json"
chmod 644 "$tmp/build.json"
[[ ! -e $out || -f $out/build.json ]]
if [[ -e $out ]]; then rm -rf -- "$out"; fi
mv "$tmp" "$out"
python3 - "$base" <<'HASH'
from pathlib import Path
import hashlib,sys
b=Path(sys.argv[1]);target=b/'SHA256SUMS';tmp=b/'.SHA256SUMS.new'
files=sorted(p for p in b.rglob('*') if p.is_file() and not p.is_symlink() and p not in (target,tmp))
tmp.write_text(''.join(hashlib.sha256(p.read_bytes()).hexdigest()+'  ./'+str(p.relative_to(b))+'\n' for p in files))
tmp.chmod(0o644);tmp.replace(target)
HASH
printf '{"kernel":"%s","status":"built","source":"%s","patch":"%s","sha256":"%s"}\n' "$kver" "$srcpkg" "$patchsum" "$(sha256sum "$out/i915.ko" | cut -d' ' -f1)" > "$status.tmp"
chmod 600 "$status.tmp";mv "$status.tmp" "$status"
trap - ERR
logger -t galaxybook-lakefield "i915 render/video module built for $kver; runtime preflight still required before user GPU variables are enabled."
