<p align="center">
  <img src="assets/launcher-bg.png" alt="MEGA INTEL" width="420">
</p>

# MEGA INTEL

Camada de compatibilidade para títulos **Xbox Series** no Windows, com foco em **Intel Arc**.
Rebrand e build de teste baseados no [LarpCity](https://github.com/larpcity/larp) `v1.3.1-arc-rc.3`
(GPL-3.0-or-later).

- Executável: `bin\megaintel.exe`
- Perfis: `series-s.cmd` (recomendado em placas de 12 GB ou menos) e `series-x.cmd`
- Nenhum arquivo de jogo é distribuído: use o seu próprio dump.

## Requisitos

- Windows 10/11 x64
- GPU Direct3D 12 com Shader Model 6.6 e Resource Binding Tier 3
- Intel Arc B-series (B570/B580) é o alvo; outras placas rodam os perfis do Larp original
- Seu próprio dump do título Xbox Series
- ~2 GB livres em disco + espaço para o cache (o cache pode ir para outro SSD)

## Instalação

1. Baixe `MEGA-INTEL-v1.3.1-arc-rc.3-dist.zip` em **Releases**.
2. Extraia em uma pasta fora do diretório do jogo.
3. Rode `configure.cmd` e escolha a pasta com o `.exe` do jogo.
4. Inicie `series-s.cmd` (Series S) ou `series-x.cmd` (Series X).

### Cache de shaders em outro SSD

O cache de pipelines compilados pode passar de 10 GB. Ele pode ficar em outra partição/SSD:

- `launcher.ini` (versões atuais): `cache_dir = E:\LarpCache` — a pasta precisa existir antes de abrir o jogo;
- `user.ps1`: `$env:LARP_CACHE_DIR = 'E:\LarpCache'`;
- `options.ini` (versões antigas, que liam a opção dali): `cache_dir = E:\LarpCache`.

Ou rode `tools\set-cache.ps1`: ele lista as unidades, pergunta a pasta, cria se faltar e grava no `launcher.ini` (`-Move` também leva o cache antigo para o novo lugar). Exemplo de `launcher.ini` pronto em `config\launcher.ini.example`.

## Memória: 16 GB ou 32 GB

O perfil de memória muda o que o jogo pré-carrega:

| Opção | 16 GB | 32 GB |
|---|---|---|
| `pipeline_hold` | `drawn` (compila o que desenha) | `all` (pré-compila tudo) |
| `compile_threads` | `default` | `max` |
| `stream_budget` | `2000` | `default` |
| `pipeline_wait` | `8` | `8` |

Com 32 GB o start demora mais compilando, mas há menos engasgos durante o jogo;
com 16 GB usa menos memória. Os dois perfis prontos ficam em
`config\options-16gb.ini` e `config\options-32gb.ini` (veja `config\README.md`).
Rode também `tools\set-ram.ps1 -Gb 16` (ou `-Gb 32`) para aplicar no
`options.ini`, ou sem argumento para detectar a RAM da máquina.

## Launcher simples

`launcher\JOGAR.cmd` abre uma janela enxuta (WPF) sobre `assets/launcher-bg.png`:

- **JOGAR** - inicia o jogo (Series S);
- **Escolher pasta do jogo** - grava em `game-dir.txt`;
- lembrete na tela: **F10** configura e **F9** mostra o desempenho, dentro do jogo.

Para usar no pacote, copie `launcher\JOGAR.cmd`, `launcher\MEGA-INTEL-Launcher.ps1` e `assets\launcher-bg.png` para a raiz do pacote (ao lado de `options.ini`).

## Configuração padrão

Este é o arquivo principal, já com a configuração padrão testada na Intel Arc. Se quiser
qualquer diferença visual (mais nitidez, mais sombra, mais FPS), abra o jogo e ajuste no
menu **F10**, testando uma opção por vez:

- várias opções são exclusivas de Intel (fence LDS, no live quads, exposure wait) e existem para evitar bugs do driver;
- opções de DLSS não funcionam na Arc - use FSR como upscaler e MVFG/FSR como gerador de quadros;
- mudar opções de shader invalida o cache e força recompilação (pode demorar);
- mudar demais no F10 durante a sessão pode derrubar o device - configure, abra e jogue.

A configuração principal, testada na B580, está em `config\` (veja
`config\README.md`): `settings.ini` (as opções do F10), `options.ini` e
`launcher.ini.example`. Copie por cima dos arquivos correspondentes do pacote
(`data\<TituloID>\settings.ini`, `options.ini` e `launcher.ini`).

Para testar variações, **não edite os arquivos**: use o menu **F10** dentro do
jogo (aplica na hora e o jogo grava o resultado) e o **F9** para ver o desempenho.

## Desempenho medido (Arc B580 12 GB + Ryzen 7 5700G, 32GBs ddr4)

- Series S + FSR + FG 2x: **30–40 fps apresentados**
- Cenas abertas: ~20 fps de base → ~40 com FG 2x - o ponto onde o lag fica baixo
- Áreas de combate densas (18 mil draws/frame): 5–13 fps de base
- 6x de FG suaviza mais, mas aumenta bastante a latência
- Com 16 GB de RAM: feche navegador/overlays antes de jogar

## Doação



<p align="center">
  <img src="assets/paypal-qr.png" alt="QR do PayPal" width="240">
</p>

## Créditos e licença

Este projeto é um fork/rebrand do **LarpCity** (<https://github.com/larpcity/larp>), licenciado
sob **GPL-3.0-or-later**. Veja `LICENSE` e `NOTICE.md`. O código-fonte correspondente deste
fork deve ser disponibilizado a quem recebê-lo, como a GPL exige.

## Disclaimer

Projeto feito por fãs, não afiliado à Rockstar Games, Take-Two, Microsoft, Intel ou ao LarpCity.
Nenhum arquivo do jogo, chave ou executável original é hospedado ou distribuído aqui.
