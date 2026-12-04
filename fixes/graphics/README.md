# Galaxy Book S Intel Lakefield: aceleração gráfica experimental

Validada neste **Samsung 767XCL / NP767XCM-K02BR**, GPU **8086:9840**, subsistema **144d:c18b**, Ubuntu 26.04.1, GNOME 50.1 em Wayland, kernel **7.0.0-44-generic** e Mesa **26.0.8**, em 03/12/2026. Após reinício, o desktop GNOME submeteu trabalho ao motor de renderização Intel, o OpenGL informou `Accelerated: yes` e o usuário confirmou imagem normal e melhora na fluidez. A decodificação VA-API também foi validada neste kernel. Consulte [VALIDATION.md](VALIDATION.md).

Esta é uma implementação local experimental, não suporte oficial da Intel/Mesa. Não generalize para outros Galaxy Books, GPUs, kernels ou distribuições.

## Diagnóstico e solução

O kernel original não reconhecia esta GPU como dispositivo i915 e a Mesa original não incluía seu identificador. O painel funcionava via simpledrm, mas o desktop usava llvmpipe, renderizando pela CPU.

A solução combina os patches de kernel/Mesa e o módulo de vídeo descrito abaixo:

- i915 V4: habilita renderização e os dois motores VDBOX de decodificação no dispositivo exato; preserva o framebuffer do firmware e reserva sua faixa no GGTT para evitar que alocações da GPU sobrescrevam a imagem. Desativa recursos não validados, incluindo gerenciamento de energia específico da GPU e OA/perf.
- Mesa: identifica Lakefield, habilita Iris e ANV mediante opt-in e permite que Iris compartilhe buffers lineares com simpledrm. A GPU renderiza; o caminho de apresentação preserva o painel configurado pelo firmware. Há cópia pelo processador na apresentação final; isto não equivale a controle nativo completo do painel pelo i915.

As bibliotecas ficam em `/opt/galaxybook-lakefield/mesa`; o módulo fica fora da árvore padrão do kernel. Não se substituem as bibliotecas da distribuição, o i915 original, initramfs ou GRUB. O serviço verifica modelo, IDs PCI, versão do kernel e um teste real de shader/compartilhamento de framebuffer antes de liberar as variáveis de ambiente para as contas locais normais. Os dispositivos i915 ficam fora do assento gráfico padrão; o simpledrm continua controlando o painel.

O serviço usa `systemd-run --no-block` para iniciar o monitor de confirmação: esperar um monitor de dez minutos dentro de um serviço de inicialização com prazo de 65 segundos causava timeout e foi corrigido antes da validação final.

## Uso na máquina já corrigida

```bash
bash fixes/graphics/graphics.sh --verify
```

O script sem argumentos apresenta um menu. Verificar não altera configurações. `--install` restaura uma instalação local íntegra que tenha sido desativada; não recarrega o driver nem encerra a sessão atual. Se já estiver ativa, atualiza as integrações disponíveis para as novas sessões.

O pacote deixado localmente na Área de Trabalho contém os binários compilados e verificados nesta máquina. **Os binários não estão no GitHub**: o repositório contém fontes, patches, instalação, verificação e reversão. Copie a pasta inteira do pacote local, não somente seu lançador.

## Compilação e instalação a partir deste repositório

Necessários o hardware exato acima, Secure Boot desativado, kernel validado, espaço para os fontes/objetos e acesso aos pacotes Ubuntu das versões indicadas. Não desative Secure Boot por conta do script: assinaturas e outras políticas não foram implementadas.

```bash
bash fixes/graphics/graphics.sh --dependencies
bash fixes/graphics/graphics.sh --build
bash fixes/graphics/graphics.sh --install
```

Dependências e instalação pedem autenticação administrativa. A compilação roda como usuário comum, usa dois processos por padrão (`JOBS=1` a `4`) e não reinicia o computador. O builder baixa a Mesa do arquivo oficial e confere SHA-256; usa cabeçalhos e fontes Ubuntu que correspondam à ABI 7.0.0 em execução. Hooks de atualização tentam compilar um módulo independente para cada ABI da série Linux 7.0.0. Uma compilação parcial anterior pode exigir novo `XDG_CACHE_HOME`.

Depois da instalação, salve o trabalho, reinicie normalmente e entre na conta escolhida. **Em até dez minutos após o arranque**, execute:

```bash
bash fixes/graphics/graphics.sh --confirm
```

Isso verifica o renderizador e o uso da GPU pelo GNOME e pede confirmação explícita de imagem normal. Sem confirmação, o primeiro arranque desativa esta configuração e reinicia para os gráficos originais por software. O prazo começa antes do login; não deixe a máquina esperando na tela de login durante esse teste. Na máquina validada, a confirmação já foi feita e essa reversão inicial foi cancelada.

## Reversão

```bash
bash fixes/graphics/graphics.sh --disable
```

Depois reinicie. O script desativa a inicialização, remove as regras e variáveis privadas, e conserva `/opt/galaxybook-lakefield` para histórico/restauração. Não descarrega um módulo usado pelo desktop. Se a interface não abrir, use um terminal de recuperação para executar `sudo bash /opt/galaxybook-lakefield/uninstall.sh` e reinicie. Para um kernel sem módulo compilado e validado, o sistema conserva o caminho gráfico original.

## Limites conhecidos

- **Atualizações de kernel:** os módulos ficam separados por versão. Os hooks em [`kernel/`](kernel/README.md) tentam recompilar o i915 V4 para cada kernel Ubuntu `7.0.0-<ABI>-generic`, desde que os fontes e cabeçalhos correspondentes estejam disponíveis. No boot, só ativa o módulo exato após conferir o modelo, a GPU, o framebuffer preservado, os motores VCS e uma pré-verificação VA-API. Se os fontes não corresponderem, o patch não aplicar sem ajustes ou a pré-verificação falhar, registra o erro e mantém os gráficos originais por software. Não força código incompatível. A validação atual abrange `7.0.0-44-generic`; um ABI futuro só deve ser considerado validado após reiniciar e passar novamente pelas verificações. Kernels de outra série (como 7.1.0) não estão cobertos.
- Não foram validados suspensão/retomada, monitor externo, brilho, autonomia, estabilidade prolongada ou toda a suíte de conformidade gráfica. O driver Vulkan anuncia conformidade `0.0.0.0`, pois não passou CTS; abrir uma API 1.4 não constitui certificação.
- O aviso `Forcing probe of unsupported ... Lakefield experimental` é esperado e preservado para identificar esta ativação experimental. `glxgears` e FPS isoladamente não comprovam o uso da GPU; `--verify` verifica o renderizador e o trabalho do compositor.
- **Sober/Flatpak:** o sandbox usa sua própria Mesa; a integração adicional em [fixes/sober](../sober/README.md) habilitou o driver Vulkan corrigido no aplicativo. O Sober abriu normalmente e o usuário relatou que conseguiu jogar. A correção do desktop continua independente dessa integração; estabilidade prolongada e todas as experiências não foram validadas.

## Chrome, YouTube e Dark Reader

Um quadrado preto cobria o vídeo do YouTube no Chrome, enquanto o Firefox reproduzia normalmente. Testes temporários sem decodificação de vídeo pela GPU, sem composição GPU e sem buffers GPU não removeram o defeito. O mesmo vídeo funcionou no perfil Convidado e no perfil normal com extensões desativadas. No perfil normal, permitir as outras extensões e desligar o Dark Reader para o YouTube restaurou a imagem; depois, o usuário confirmou que a reprodução continuava normal ao abrir o Chrome normalmente.

A correção é específica ao perfil do Chrome: no Dark Reader, desative o filtro para `youtube.com` usando **Toggle site**. O comportamento é coerente com uma interação do filtro do Dark Reader com a página do YouTube; não foi necessário reinstalar o Chrome nem desativar a aceleração gráfica do sistema. Consulte a [ajuda do Dark Reader](https://github.com/darkreader/darkreader.org/blob/main/src/help/topics/en.md) para os controles por site.

## Fontes e licenças

- Linux: pacote fonte Ubuntu `linux-source-7.0.0` e cabeçalhos da versão exata compilada; verifique a versão no manifesto local do módulo. As modificações do i915 seguem a licença GPL-2.0 aplicável ao kernel; consulte os avisos dos arquivos originais.
- Mesa: [arquivo oficial 26.0.8](https://archive.mesa3d.org/mesa-26.0.8.tar.xz), SHA-256 `caf1c0061a68e88dfa74967a7e780c0e85d65b6c4e334cd69095a5dc54ad78bc`. As alterações preservam as licenças dos arquivos originais Mesa, predominantemente MIT; consulte `docs/license.rst` do tarball.
- Scripts e teste local: licença MIT deste repositório. O pacote compilado local contém componentes Linux/Mesa, sujeitos às respectivas licenças; os patches e a versão exata dos fontes estão documentados aqui. Nenhum dump de BIOS, credencial ou log de conta é distribuído.


## Integração de aplicativos (19/10/2026)

O pacote local do Desktop inclui os módulos Flatpak, Snap e Android. `graphics.sh --install` atualiza os módulos disponíveis com uma autenticação administrativa. Sair e entrar novamente é necessário para novos Snaps abertos pelo menu herdarem as opções atualizadas. Consulte [Flatpak](flatpak/README.md), [Snap](snap/README.md) e [Waydroid](waydroid/README.md) para validação, limites e reversão.

O código no GitHub não inclui binários. A cópia do Desktop contém os pacotes compilados para este notebook e este kernel. Não instale em outro modelo/kernel; os instaladores conferem os identificadores.


## Contas locais existentes e futuras

`graphics.sh --install` agora instala a extensão GL.host em nível de sistema. O ambiente gráfico privado atende contas locais com UID1000–65533. O serviço gráfico concede ACLs somente no nó de renderização validado; um passo anterior ao gerenciador de cada usuário concede a ACL também para contas criadas depois do boot. O greeter, root e contas de serviço não recebem as variáveis privadas. Não se disponibiliza o nó DRM de controle nem se torna o render node gravável por todos.

Na mudança de configuração, saia completamente e entre novamente na conta para carregar o novo ambiente. Foram testados shader GLES3 no host e dentro do sandbox do Sober, e envio/comprovação de resultado Vulkan, executando com UID de uma segunda conta. Isso não substitui a confirmação visual na sessão dela.

A instalação atual do Waydroid acompanha uma sessão Android por vez. Antes de alternar usuários, escolha “Parar Waydroid” no menu do aplicativo ou saia completamente da conta. O lançador global informa quando outra conta ainda está usando o Android; não encerra a sessão alheia nem copia seus dados.

### Vídeo por VA-API (19/10/2026)

A falha de `vainfo` era separada da renderização: faltavam o plugin de vídeo e os motores dedicados no descritor experimental do kernel. A variante V4 mantém o painel do firmware e adiciona VCS0/VCS2 (nomes lógicos vcs0/vcs1). O [módulo de vídeo](media/README.md) registra Lakefield no Intel media-driver 26.1.5 e limita alocações ao espaço de endereçamento real de 36 bits; usa GMM 22.9.0, que já reconhece Lakefield.

Após reinício, H.264 Baseline Full HD, H.264 High, HEVC Main 8 bits e VP9 Profile0 foram decodificados com atividade dos motores dedicados e todos os quadros idênticos à referência por software. OpenGL e o desktop continuaram acelerados; o usuário confirmou imagem aparentemente normal.

O instalador distribui o plugin privado para Linux nativo, GL.host de sistema e pastas de driver do Snap. O ambiente vale para todas as contas locais normais, após sair completamente e entrar novamente. Não há promessa de que todo aplicativo habilite VA-API automaticamente: ele precisa ter acesso à GPU e suporte de vídeo em sua própria compilação/configuração. Codificação, VPP/VEBox e Android MediaCodec não integram esta validação.
