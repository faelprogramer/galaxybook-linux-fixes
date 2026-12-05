# Waydroid — suporte experimental

O Android usa Bionic e requer uma compilação própria. Não reutilize bibliotecas Linux/Flatpak dentro do Android. A receita usa Mesa 26.0.8, Android NDK r30, API 33, x86_64, Iris e ANV; libdrm/expat vêm dos subprojetos com hashes do Mesa.

Para compilar, obtenha o NDK r30 no site oficial Android e defina ANDROID_NDK_HOME. Compile primeiro os geradores da solução principal e execute `bash waydroid/build.sh`. O pacote inclui as dependências Android libdrm e libexpat, além das bibliotecas EGL/GLES, GBM e Vulkan.

O instalador cria uma sobreposição vendor, guarda as propriedades anteriores e ordena o serviço do contêiner depois do driver do notebook. Não apaga dados ou aplicativos Android. A atualização offline do Waydroid regenera as propriedades e reinicia somente o Android.

Foi confirmado desenho de shader com leitura correta dos pixels dentro do Android e SurfaceFlinger com Intel / OpenGL ES 3.2 Mesa 26.0.8. Isso comprova aceleração da interface, não compatibilidade de todos os jogos.

## Compatibilidade de jogos no Waydroid

Avatar World 1.226 inclui x86_64 e não precisa de tradução ARM. No Waydroid 1.6.3, a cena apareceu e os controles funcionaram depois que o helper de compatibilidade passou a definir `lxc.no_new_privs=0` nessa versão. Esse é o único jogo validado com esta alternativa; não infira compatibilidade com outros títulos.

Definir `lxc.no_new_privs=0` reduz uma proteção herdada pelos processos de **todo o contêiner Android**, não apenas pelo jogo. No Waydroid 1.6.3, mantenha o valor padrão `1` se não aceitar essa redução. O helper reversível foi preparado somente para Waydroid 1.6.3 e para a regra esperada da integração Galaxy Book. Ele guarda a regra anterior em `/var/lib/galaxybook-lakefield/waydroid/waydroid-avatar-world-compat.before-1.6.3-test`, altera o helper do host atomicamente e reinicia apenas `waydroid-container.service`; os dados e aplicativos Android permanecem.

Na raiz do repositório, use a janela de autorização do sistema para aplicar ou restaurar a configuração:

Para preparar o hook do host em uma instalação Galaxy Book ainda sem ele, instale os dois arquivos fornecidos e recarregue o systemd. Faça backup de qualquer arquivo existente nesses caminhos antes de substituí-lo:

```bash
sudo install -D -m 755 fixes/graphics/waydroid/waydroid-avatar-world-compat.py /usr/local/libexec/waydroid-avatar-world-compat
sudo install -D -m 644 fixes/graphics/waydroid/60-avatar-world-compat.conf /etc/systemd/system/waydroid-container.service.d/60-avatar-world-compat.conf
sudo systemctl daemon-reload
```

Esse hook é executado antes de cada início do contêiner. Por padrão, ele mantém `lxc.no_new_privs=0` no Waydroid 1.6.2 e usa `1` nas demais versões. O valor `0` reduz a proteção de todos os processos Android. A ação `apply` amplia explicitamente essa condição para a versão 1.6.3. Antes de aplicar, inicie uma sessão Waydroid para que `waydroid-container.service` esteja ativo.

```bash
pkexec /usr/bin/python3 fixes/graphics/waydroid/waydroid-game-compat.py apply
pkexec /usr/bin/python3 fixes/graphics/waydroid/waydroid-game-compat.py restore
```

O script recusa outras versões do Waydroid, conteúdo inesperado no helper ou um backup incompatível. A sobreposição gráfica tem sua própria reversão: `pkexec /usr/bin/python3 fixes/graphics/waydroid/install.py disable`. Ela restaura as propriedades de vendor sem apagar dados Android.


## Troca de usuário do Linux

O serviço atual acompanha uma sessão Android por vez. Uma sessão congelada da outra conta também ocupa o contêiner. Pare o Waydroid antes de trocar de conta, ou saia completamente dela. O lançador de sistema mostra uma mensagem com esse motivo, sem roubar a sessão ou copiar dados de outro usuário. A extensão gráfica compartilhada não compartilha contas Google nem os dados pessoais Android. Ajustes específicos de jogos ficam fora do escopo deste instalador gráfico.
