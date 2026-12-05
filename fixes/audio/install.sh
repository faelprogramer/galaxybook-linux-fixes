#!/usr/bin/env bash
set -Eeuo pipefail
if (( EUID != 0 )); then exec sudo /bin/bash "$(readlink -f "$0")" "$@"; fi

src="$(cd -- "$(dirname -- "$(readlink -f "$0")")" && pwd)"
share=/usr/local/share/galaxybook-lakefield-audio
daemon=/usr/local/sbin/galaxybook-lakefield-audio
volume=/usr/local/bin/galaxybook-audio-volume
unit=/etc/systemd/system/galaxybook-lakefield-audio.service
modprobe=/etc/modprobe.d/galaxybook-lakefield-audio.conf
mode=${1:---instalar}

if [[ $mode == --remover ]]; then
    systemctl disable --now galaxybook-lakefield-audio.service 2>/dev/null || true
    rm -f "$daemon" "$volume" "$unit" "$modprobe"
    rm -rf -- "$share"
    systemctl daemon-reload
    echo 'Pacote de áudio removido. Reinicie para o driver de áudio voltar à seleção padrão.'
    exit 0
fi
[[ $mode == --instalar ]] || { echo 'Uso: sudo bash install.sh [--instalar|--remover]'; exit 2; }
[[ $(cat /sys/class/dmi/id/product_name) == 767XCL ]] || { echo 'Este pacote é exclusivo do Samsung 767XCL.'; exit 1; }
compgen -G '/proc/asound/card*/codec#0' >/dev/null || { echo 'Nenhum codec HDA apareceu; a correção não será instalada.'; exit 1; }
grep -Rq 'Codec: Realtek ALC298' /proc/asound/card*/codec#0 || { echo 'Codec Realtek ALC298 ausente.'; exit 1; }
for path in "$share" "$daemon" "$volume" "$unit" "$modprobe"; do
    [[ ! -e $path ]] || { echo "Destino já existe ($path); interrompido para preservar o arquivo."; exit 1; }
done
enabled=0
rollback() {
    rc=$?
    if (( rc != 0 )); then
        if (( enabled )); then systemctl disable galaxybook-lakefield-audio.service 2>/dev/null || true; fi
        rm -f "$daemon" "$volume" "$unit" "$modprobe"
        rm -rf -- "$share"
        systemctl daemon-reload
        echo 'Instalação incompleta; arquivos desta tentativa revertidos.' >&2
    fi
}
trap rollback EXIT
install -d -m 0755 "$share"
install -m 0644 "$src/c18b-amplifier-init.json" "$share/c18b-amplifier-init.json"
install -m 0644 "$src/LICENSE-GPL-2.0" "$share/LICENSE-GPL-2.0"
install -m 0755 "$src/galaxybook-lakefield-audio" "$daemon"
install -m 0755 "$src/galaxybook-audio-volume" "$volume"
install -m 0644 "$src/galaxybook-lakefield-audio.service" "$unit"
install -m 0644 "$src/galaxybook-lakefield-audio.conf" "$modprobe"
systemctl daemon-reload
enabled=1
systemctl enable galaxybook-lakefield-audio.service
trap - EXIT
echo 'Pacote instalado. Reinicie para aplicar dsp_driver=4; o serviço de áudio iniciará no boot.'
