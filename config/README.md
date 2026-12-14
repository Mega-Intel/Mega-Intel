# Configuracao principal

Estes arquivos sao a configuracao principal do MEGA INTEL, testada na Intel Arc B580:

- `settings.ini` - as opcoes do menu F10 (upscaler, frame generation, sombras, texturas...)
- `options.ini` - as opcoes do launcher (frame rate, stream budget, pipeline hold...)
- `launcher.ini.example` - exemplo do `launcher.ini` com o cache em outra particao

Para usar, copie por cima dos arquivos correspondentes no pacote:

| Aqui | No pacote |
|---|---|
| `config\settings.ini` | `data\<TituloID>\settings.ini` (ou ajuste tudo pelo F10) |
| `config\options.ini` | `options.ini` |
| `config\launcher.ini.example` | `launcher.ini` (renomeie e ajuste o cache) |

## Testes

Nao edite estes arquivos para testar: abra o jogo e use o menu **F10** (as opcoes
aplicam na hora e o proprio jogo grava o resultado no `settings.ini`).
O **F9** mostra o painel de desempenho para comparar.

Se um teste derrubar o jogo, volte ao valor anterior no F10 (ou recopie o
`settings.ini` daqui).
