# Configuracao principal

Estes arquivos sao a configuracao principal do MEGA INTEL, testada na Intel Arc B580.

| Arquivo | Para que serve |
|---|---|
| `settings.ini` | as opcoes do menu F10 (visual, upscaler, sombras...). Igual para 16 e 32 GB |
| `options-16gb.ini` | `options.ini` otimizado para **16 GB de RAM** (pipeline `drawn`, compilacao `default`, stream budget 2500) |
| `options-32gb.ini` | `options.ini` otimizado para **32 GB de RAM** (pre-compila tudo: menos engasgos, mais RAM) |
| `launcher.ini.example` | exemplo do `launcher.ini`, com o cache de shaders em outra particao |

## Como usar

1. Copie `settings.ini` para `data\<TituloID>\settings.ini` do pacote.
2. Copie `options-16gb.ini` **ou** `options-32gb.ini` para `options.ini` na raiz do pacote.
3. (Opcional) renomeie `launcher.ini.example` para `launcher.ini` e ajuste o `cache_dir`.

Ou rode `tools\set-ram.ps1` (sem argumento detecta a RAM; `-Gb 16` / `-Gb 32` escolhe),
que faz o passo 2 sozinho.

## Testes

Nao edite estes arquivos para testar: abra o jogo e use o menu **F10** (as opcoes
aplicam na hora e o proprio jogo grava o resultado no `settings.ini`).
O **F9** mostra o painel de desempenho para comparar.

Se um teste derrubar o jogo, volte ao valor anterior no F10 (ou recopie o
`settings.ini` daqui).
