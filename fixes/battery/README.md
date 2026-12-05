# Bateria e ECLite — Samsung Galaxy Book S Lakefield

## Problema e solução

No 767XCL, a interface de bateria depende do dispositivo Intel ISH `0000:00:12.0` e do cliente ECLite no barramento ISHTP. O kernel identifica o hardware, mas a correção usada nesta máquina inclui o identificador PCI `8086:98fc`, o módulo ECLite compilado por DKMS e um serviço que faz o vínculo do dispositivo e carrega o cliente após a inicialização dos módulos.

O serviço `galaxybook-lkf-battery.service` concluiu com sucesso no boot atual. Os módulos DKMS ECLite estão instalados para `7.0.0-43-generic` e `7.0.0-44-generic`; o kernel em execução é `7.0.0-44-generic`. Este é o escopo validado. Não há alegação de compatibilidade com outra série de kernel.

## Instalar

No checkout deste repositório:

```bash
sudo bash fixes/battery/install.sh --instalar
```

O instalador só prossegue no modelo 767XCL, com o dispositivo ISH presente e em um kernel `7.0.0-N-generic`. Se já houver arquivos ou outra implementação ECLite nos destinos, interrompe sem substituí-los. Secure Boot não é desativado.

## Remover

```bash
sudo bash fixes/battery/install.sh --remover
```

A remoção desativa o serviço e remove somente este pacote DKMS e os dois arquivos que ele instala. O driver ISH fornecido pelo kernel não é removido. Como o módulo pode continuar carregado até o fim da sessão, reinicie após a remoção.

## Arquivos

- `ishtp_eclite.c`: cliente ECLite derivado do driver Intel, GPL-2.0-only.
- `galaxybook-lkf-battery-enable`: vínculo do ID PCI específico e carga do cliente.
- `galaxybook-lkf-battery.service`: execução única no boot.
- `dkms.conf`: compilação limitada à série de kernels 7.0.0.

Uma atualização de kernel fora dessa série exige revisar a API, compilar e validar antes de ampliar a regra DKMS.
