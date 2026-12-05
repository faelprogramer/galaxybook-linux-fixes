#!/usr/bin/env bash
set -Eeuo pipefail
if (( EUID != 0 )); then exec sudo /bin/bash "$(readlink -f "$0")" "$@"; fi

name=galaxybook-lkf-eclite
version=1.0
src="$(cd -- "$(dirname -- "$(readlink -f "$0")")" && pwd)"
dest="/usr/src/${name}-${version}"
unit=/etc/systemd/system/galaxybook-lkf-battery.service
helper=/usr/local/sbin/galaxybook-lkf-battery-enable
mode=${1:---instalar}

if [[ $mode == --remover ]]; then
    systemctl disable --now galaxybook-lkf-battery.service 2>/dev/null || true
    if dkms status -m "$name" -v "$version" 2>/dev/null | grep -q .; then
        dkms remove -m "$name" -v "$version" --all
    fi
    rm -f "$unit" "$helper"
    rm -rf -- "$dest"
    systemctl daemon-reload
    depmod -a
    echo 'Correção de bateria/ECLite removida. O suporte ISH original do kernel foi preservado.'
    exit 0
fi
[[ $mode == --instalar ]] || { echo 'Uso: sudo bash install.sh [--instalar|--remover]'; exit 2; }
[[ $(cat /sys/class/dmi/id/product_name) == 767XCL ]] || { echo 'Este instalador é exclusivo do Samsung 767XCL.'; exit 1; }
[[ -e /sys/bus/pci/devices/0000:00:12.0 ]] || { echo 'Dispositivo Lakefield ISH ausente.'; exit 1; }
[[ $(cat /sys/bus/pci/devices/0000:00:12.0/vendor) == 0x8086 && $(cat /sys/bus/pci/devices/0000:00:12.0/device) == 0x98fc ]] || { echo 'ID PCI ISH diferente do validado; nenhuma alteração feita.'; exit 1; }
kernel=$(uname -r)
[[ $kernel =~ ^7\.0\.0-[0-9]+-generic$ ]] || { echo "Kernel $kernel fora do escopo compilado; nenhuma alteração feita."; exit 1; }
[[ -d /sys/bus/ishtp/devices ]] || { echo 'Barramento ISHTP ausente.'; exit 1; }
[[ ! -e $dest && ! -e $unit && ! -e $helper ]] || { echo 'Já há uma instalação nesses destinos; interrompido para preservar arquivos.'; exit 1; }
stock=$(modinfo -n intel_ishtp_eclite 2>/dev/null || true)
[[ -z $stock || $stock != */updates/* && $stock != */extra/* ]] || { echo 'Outro módulo ECLite personalizado está ativo; interrompido.'; exit 1; }
apt-get install -y --no-install-recommends build-essential dkms "linux-headers-$kernel"
install -d "$dest"
install -m 0644 "$src/ishtp_eclite.c" "$src/Makefile" "$src/dkms.conf" "$src/LICENSE-GPL-2.0" "$dest/"
registered=0
rollback() {
    rc=$?
    if (( rc != 0 )); then
        systemctl disable --now galaxybook-lkf-battery.service 2>/dev/null || true
        if (( registered )); then dkms remove -m "$name" -v "$version" --all 2>/dev/null || true; fi
        rm -f "$unit" "$helper"
        rm -rf -- "$dest"
        systemctl daemon-reload
        depmod -a || true
        echo 'Instalação incompleta; arquivos desta tentativa revertidos.' >&2
    fi
}
trap rollback EXIT
if ! dkms add -m "$name" -v "$version"; then echo 'DKMS já conhece esta versão; nenhuma substituição foi feita.'; exit 1; fi
registered=1
dkms build -m "$name" -v "$version" -k "$kernel"
dkms install -m "$name" -v "$version" -k "$kernel"
install -m 0755 "$src/galaxybook-lkf-battery-enable" "$helper"
install -m 0644 "$src/galaxybook-lkf-battery.service" "$unit"
systemctl daemon-reload
systemctl enable --now galaxybook-lkf-battery.service
systemctl --quiet is-active galaxybook-lkf-battery.service
trap - EXIT
echo "Correção instalada e ativa no $kernel. DKMS só aceita kernels da série 7.0.0."
