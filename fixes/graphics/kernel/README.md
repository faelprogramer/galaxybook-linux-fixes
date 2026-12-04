# Atualização de kernel da experiência Lakefield

O instalador gráfico registra hooks para tentar reconstruir o módulo i915 experimental após atualizações Ubuntu da série `7.0.0`, sem reutilizar um binário compilado para outro kernel.

## O que a instalação configura

- `header-postinst` tenta compilar o módulo quando são instalados cabeçalhos `7.0.0-<ABI>-generic`.
- `apt-postinst.conf` tenta compilar para o kernel mais novo da série com cabeçalhos disponíveis ao final da transação do APT.
- `build-module.sh` exige o notebook e os IDs PCI exatos, confirma que os fontes Ubuntu correspondem à ABI, aplica o patch sem tolerância a diferenças e compila contra os cabeçalhos daquele kernel. O resultado fica em `/opt/galaxybook-lakefield/kernels/<versão>/` com manifesto e `vermagic` verificados.
- No boot, o serviço só tenta carregar o módulo da versão exata em execução. Também exige os testes de GPU, preservação do framebuffer e VA-API antes de disponibilizar o render node para as contas locais.

Instale ou atualize os hooks pela opção **Instalar/restaurar sistema e integrações** do pacote gráfico, ou com `graphics.sh --install`. Uma falha de compilação não bloqueia a atualização do Ubuntu nem força o módulo experimental: o status fica em `/var/lib/galaxybook-lakefield/kernel-build-status/` e os gráficos originais permanecem disponíveis. A ausência do módulo exato também faz o serviço manter o caminho gráfico original.

## Escopo e validação

A máquina validada é Samsung 767XCL / NP767XCM-K02BR com Intel Lakefield `8086:9840`, Ubuntu 26.04.1 e Linux `7.0.0-44-generic`. As verificações de GL, VA-API e atividade real de decodificação passaram após reinicialização nesse kernel.

Os hooks cobrem somente a série Ubuntu `7.0.0-<ABI>-generic`. Um ABI maior pode exigir a mesma manutenção se os fontes mudarem; o hook verifica a versão e o patch e falha fechado caso não consiga compilar. **A compilação automática para um ABI futuro não significa que esse kernel foi testado.** Repita as verificações descritas em [VALIDATION.md](../VALIDATION.md) após o primeiro boot. Kernels de outra série, como `7.1.0`, não estão cobertos.
