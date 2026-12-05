# Changelog

## 2026-12-05 — bateria/ECLite e áudio Lakefield

- Publicar fonte DKMS ECLite, serviço de vínculo ISH e instruções reversíveis da correção de bateria usada no 767XCL.
- Publicar daemon, sequência C18B, serviço systemd e configuração de áudio atualmente instalados, com verificações de hardware e limites documentados.
- Registrar escopo de kernel observado para ECLite (7.0.0-43 e -44); sem alegar suporte a outras séries.

## 2026-12-05 — compatibilidade de jogos no Waydroid

- Adicionar alternativa reversível para Waydroid 1.6.3: Avatar World 1.226 exibiu a cena e aceitou controles com `lxc.no_new_privs=0`.
- Documentar que a mudança reduz uma proteção para todos os processos Android, exige consentimento consciente e tem restauração com backup.
- Limitar a validação ao Avatar World 1.226; nenhum suporte geral a jogos Android é declarado.

## 2026-12-03 — kernel 7.0.0-44 e vídeo no Chrome

- Validar após reinicialização a aceleração OpenGL/GNOME e a decodificação VA-API H.264, HEVC Main 8-bit e VP9 Profile 0 no kernel 7.0.0-44.
- Adicionar hooks para compilar um módulo por ABI da série Linux 7.0.0 quando os fontes e cabeçalhos Ubuntu correspondentes estiverem disponíveis; manter o driver de distribuição quando a compilação ou a pré-verificação falhar.
- Atualizar as integrações de contas locais, Flatpak, Snap e Waydroid para exigir a validação da GPU no kernel em execução.
- Registrar diagnóstico do quadrado preto no YouTube: excluir o site no Dark Reader restaurou a reprodução no perfil normal do Chrome.

## 2026-10-18

- Add experimental Samsung 767XCL / Lakefield 8086:9840 graphics acceleration with i915 and Mesa source patches.
- Validate hardware rendering, GNOME GPU submission, OpenGL, Vulkan and persistence after reboot on Linux 7.0.0-38-generic.
- Include source build, guarded installation, read-only verification, first-boot confirmation/recovery and removal scripts.
- Preserve firmware display and distro graphics files; document pinned-kernel and unvalidated features.
- Add per-user Sober Flatpak Vulkan extension integration and rollback; validate Intel GPU rendering, normal Roblox startup and user-reported gameplay.

## 0.1.0 — 2026-10-04

- Initial public repository structure.
- Added validated Samsung 767XCL Bluetooth fix.
- Added Intel CcP / `hci_uart` DKMS fix.
- Added Intel `ibt-20-1-3.sfi/.ddc` initramfs workaround using dracut.
- Added diagnostics and compatibility documentation.


## 2026-10-19 — vídeo dedicado Lakefield V4

- Habilitados os dois VDBOX mantendo a apresentação pelo firmware e as proteções do driver experimental.
- Adicionado media-driver26.1.5 com descritor Lakefield e heap de36bits, GMM22.9.0 e pacote ABI comum para Linux, Flatpak e Snap; ambiente para todas as contas locais normais.
- Decodificação real H.264/HEVC Main8bits/VP9Profile0 com quadros idênticos à CPU e trabalho dedicado observado após reboot. Desktop permanece acelerado e imagem normal confirmada.
- Instalação, compilação, consulta e limites documentados. Codificação/VPP e Android MediaCodec não são alegados.
