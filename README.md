# Galaxy Book Linux Fixes

Community-driven fixes, diagnostics and workarounds for running Linux on Samsung Galaxy Book devices.

> **Current validation scope:** Samsung **767XCL / NP767XCM-K02BR**, Ubuntu **26.04.1**. Graphics and video decoding were validated on Linux **7.0.0-44-generic**; Bluetooth remains separately validated on **7.0.0-38-generic**. Other models and kernel versions are untested.

[Português abaixo](#português)

## Validated fixes

| Area | Problem | Status | Validated on |
|---|---|---|---|
| Bluetooth | Intel CcP / `hci_uart` support for `INT33E4` | ✅ Validated | 767XCL, Ubuntu 26.04, Linux 7.0 |
| Bluetooth | `ibt-20-1-3.sfi/.ddc` missing from initramfs | ✅ Validated | 767XCL, Ubuntu 26.04, Linux 7.0 |
| Graphics | Lakefield `8086:9840` GPU rendering and VA-API decode | ⚠️ Experimental; validated after reboot | 767XCL / 144d:c18b, Ubuntu 26.04.1, Linux 7.0.0-44 |
| Waydroid | Black screen when launching a game | ⚠️ Experimental workaround; validated only with Avatar World 1.226 | 767XCL, Waydroid 1.6.3 |
| Audio | Lakefield ALC298 amplifier initialization | ✅ Runtime observed; exact 767XCL only | 767XCL / 144d:c18b, Ubuntu 26.04.1 |
| Battery | Lakefield ISH/ECLite battery interface | ✅ Boot service and DKMS modules observed | 767XCL, Linux 7.0.0-43 and -44 |
| Suspend | No published fix yet | ⏳ Pending documentation/validation | — |
| Other Galaxy Book issues | Contributions welcome | 🧪 Case-by-case | — |

## Bluetooth symptoms addressed

Typical symptoms included:

```text
No default controller available
```

and:

```text
Direct firmware load for intel/ibt-20-1-3.sfi failed with error -2
Bluetooth: hci0: Failed to load Intel firmware file (-2)
```

The validated machine had `hci_uart` and `btintel` in the initramfs, while the required Intel Bluetooth firmware was missing from it. After the firmware was materialized with the exact requested names and explicitly added to dracut's `install_items`, boot logs showed:

```text
Found device firmware: intel/ibt-20-1-3.sfi
Firmware loaded
Found Intel DDC parameters: intel/ibt-20-1-3.ddc
Applying Intel DDC parameters completed
Setup complete
```

## Install the Bluetooth fix

Read [fixes/bluetooth/README.md](fixes/bluetooth/README.md) first.

```bash
chmod +x fixes/bluetooth/install.sh
sudo ./fixes/bluetooth/install.sh --instalar
```

To remove:

```bash
sudo ./fixes/bluetooth/install.sh --remover
```

Battery/ECLite and audio source packages, install/remove instructions, kernel scope, and validation notes are in [fixes/battery](fixes/battery/README.md) and [fixes/audio](fixes/audio/README.md). Both installers fail closed outside the exact supported hardware/kernel scope documented there.

## Experimental graphics acceleration

See [graphics installation, verification, kernel updates and rollback](fixes/graphics/README.md). Exact-machine i915 + Mesa patches enable GPU rendering while preserving firmware display. Linux 7.0.0-44 and hardware video decoding were validated after reboot. A guarded hook rebuilds modules for later 7.0.0 ABI updates; it does not claim compatibility with future kernel series. Sober integration is documented [here](fixes/sober/README.md).

### Waydroid game startup workaround

On Waydroid 1.6.3, Avatar World 1.226 rendered its scene and accepted controls after a reversible `lxc.no_new_privs=0` compatibility change. This setting weakens a security restriction for **all apps in the Android container**, so use it only if that tradeoff is acceptable. The script checks the exact Waydroid version and host rule, saves a backup, restarts only the container, and can restore the prior setting. Other games are untested; see [the instructions and limits](fixes/graphics/waydroid/README.md).

## Project principles

- No compatibility claims without a real report.
- Fixes should be reversible.
- Hardware/kernel checks should fail closed.
- Diagnostics and evidence belong in the repository.
- Experimental work must be labeled as experimental.

See [CONTRIBUTING.md](CONTRIBUTING.md).

---

# Português

Coleção comunitária de correções, diagnósticos e workarounds para Linux em notebooks Samsung Galaxy Book.

> **Escopo atualmente validado:** Samsung **767XCL / NP767XCM-K02BR**, Ubuntu **26.04.1**. Os gráficos e a decodificação de vídeo foram validados no Linux **7.0.0-44-generic**; o Bluetooth continua validado separadamente no **7.0.0-38-generic**. Outros modelos e versões de kernel não foram testados.

## Correções validadas

| Área | Problema | Status | Validado em |
|---|---|---|---|
| Bluetooth | Suporte Intel CcP / `hci_uart` para `INT33E4` | ✅ Validado | 767XCL, Ubuntu 26.04, Linux 7.0 |
| Bluetooth | `ibt-20-1-3.sfi/.ddc` ausentes do initramfs | ✅ Validado | 767XCL, Ubuntu 26.04, Linux 7.0 |
| Gráficos | Renderização na GPU Lakefield `8086:9840` e decodificação VA-API | ⚠️ Experimental; validada após reinício | 767XCL / 144d:c18b, Ubuntu 26.04.1, Linux 7.0.0-44 |
| Waydroid | Tela preta ao abrir um jogo | ⚠️ Alternativa experimental; validada somente com Avatar World 1.226 | 767XCL, Waydroid 1.6.3 |
| Áudio | Inicialização dos amplificadores Lakefield ALC298 | ✅ Execução observada; somente 767XCL | 767XCL / 144d:c18b, Ubuntu 26.04.1 |
| Bateria | Interface de bateria Lakefield ISH/ECLite | ✅ Serviço de boot e módulos DKMS observados | 767XCL, Linux 7.0.0-43 e -44 |
| Suspensão | Ainda sem correção publicada | ⏳ Aguardando documentação/validação | — |
| Outros problemas | Contribuições são bem-vindas | 🧪 Caso a caso | — |

## Instalação da correção de Bluetooth

Leia primeiro [fixes/bluetooth/README.md](fixes/bluetooth/README.md).

```bash
chmod +x fixes/bluetooth/install.sh
sudo ./fixes/bluetooth/install.sh --instalar
```

Remoção:

```bash
sudo ./fixes/bluetooth/install.sh --remover
```

Os pacotes-fonte de bateria/ECLite e áudio, instruções de instalação/remoção, limites de kernel e notas de validação estão em [fixes/battery](fixes/battery/README.md) e [fixes/audio](fixes/audio/README.md). Os instaladores param com segurança fora do hardware e do escopo de kernel descritos.

## Importante

Este projeto não é oficial da Samsung nem do Ubuntu. Faça backup e leia o script antes de executá-lo. As correções mexem em componentes de baixo nível do sistema e podem deixar de funcionar após atualizações de kernel.

### Aceleração gráfica experimental

[Instalação, verificação, atualizações de kernel, limites e reversão dos gráficos](fixes/graphics/README.md). Patches i915 + Mesa para o modelo exato, validados após reinício no kernel 7.0.0-44. O atualizador tenta compilar versões ABI posteriores da série 7.0.0 e falha de modo seguro quando os fontes ou patches não correspondem; outras séries não são cobertas.


A correção gráfica possui integração para [Flatpak](fixes/graphics/flatpak/README.md), [Snap](fixes/graphics/snap/README.md) e [Waydroid](fixes/graphics/waydroid/README.md), com bibliotecas próprias para cada ambiente. Os testes e limites estão em [VALIDATION](fixes/graphics/VALIDATION.md). A compatibilidade de jogos Android depende de cada aplicativo.

### Alternativa para jogos no Waydroid

No Waydroid 1.6.3, Avatar World 1.226 mostrou a cena e aceitou os controles depois de uma alteração reversível para `lxc.no_new_privs=0`. Essa opção reduz uma proteção de segurança para **todos os aplicativos do contêiner Android**; use-a somente se aceitar essa consequência. O script confere a versão e a regra do host, guarda um backup, reinicia apenas o contêiner e permite restaurar o valor anterior. Outros jogos não foram testados; consulte [instruções e limites](fixes/graphics/waydroid/README.md).


A instalação gráfica padrão agora atende todas as contas locais normais, inclusive contas criadas depois, com extensão Flatpak de sistema e concessão do nó de renderização a cada novo login. Consulte [contas múltiplas e vídeo VA-API](fixes/graphics/README.md#contas-locais-existentes-e-futuras). O Waydroid continua limitado a uma sessão Android ativa por vez.

Vídeo VA-API experimental validado para H.264, HEVC Main 8-bit e VP9 Profile 0, com trabalho dos motores dedicados e comparação dos quadros. Fontes, limites e instalação em [gráficos](fixes/graphics/README.md#vídeo-por-va-api-19102026).

O quadrado preto em vídeos do YouTube no Chrome foi resolvido excluindo `youtube.com` no Dark Reader. Veja [o diagnóstico e o procedimento](fixes/graphics/README.md#chrome-youtube-e-dark-reader); não foi necessário reinstalar o Chrome nem desativar a aceleração gráfica.
