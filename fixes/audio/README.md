# Áudio — Samsung Galaxy Book S 767XCL

Esta correção inicia os amplificadores do codec Realtek ALC298 do subsistema Samsung `144d:c18b`. O serviço verifica modelo, codec, ID de subsistema, versão dos amplificadores, estado inicial e os 612 comandos da sequência antes de alterar os registros. Em caso de parada, tenta restaurar os valores capturados antes da inicialização.

O daemon controla os amplificadores apenas para o formato de alto-falante que foi verificado (estéreo, 48 kHz, 24 bits); mantém a saída desativada para formatos desconhecidos e quando detecta fones. Esta implementação está sendo usada pela máquina 767XCL. O registro do boot atual confirma inicialização dos amplificadores e alternância da saída durante reprodução. Outros modelos, codecs e formatos não estão validados.

## Instalação

O pacote contém as fontes e arquivos de serviço atualmente instalados. A configuração `snd_intel_dspcfg dsp_driver=4` seleciona o caminho SOF/AVS usado por este notebook. A sequência em JSON é específica do amplificador C18B; não a aplique em outros equipamentos.

```bash
sudo bash fixes/audio/install.sh --instalar
```

A instalação copia os arquivos, habilita o serviço para o próximo boot e não reinicia o áudio no meio da sessão. O serviço opera em segundo plano como root para acessar a interface HDA de baixo nível. Leia o código antes de usá-lo em outra máquina.

## Remoção

```bash
sudo bash fixes/audio/install.sh --remover
```

A remoção para e desativa o serviço e remove somente os arquivos deste pacote. Ela não altera o firmware nem reinstala o driver de áudio de distribuição. A seleção `dsp_driver=4` adicionada por este pacote também é removida.

## Validação e limites

- Samsung 767XCL, codec Realtek ALC298, subsistema `144d:c18b`.
- Inicialização do amplificador e ativação/desativação observadas no journal do serviço.
- Sequência com 612 entradas; comandos limitados aos quatro endereços de amplificador esperados.
- Sem alegação de suporte para outro modelo, revisão de placa, codec, formato de reprodução ou kernel.
