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

O cache de pipelines pode ser movido para outro SSD pelo `options.ini`:
`cache_dir = E:\LarpCache` (ou `default` para manter na pasta do pacote).
Em `user.ps1` também funciona: `$env:LARP_CACHE_DIR = 'E:\LarpCache'`.

## Configuração padrão

Este é o arquivo principal, já com a configuração padrão testada na Intel Arc. Se quiser
qualquer diferença visual (mais nitidez, mais sombra, mais FPS), abra o jogo e ajuste no
menu **F10**, testando uma opção por vez:

- várias opções são exclusivas de Intel (fence LDS, no live quads, exposure wait) e existem para evitar bugs do driver;
- opções de DLSS não funcionam na Arc - use FSR como upscaler e MVFG/FSR como gerador de quadros;
- mudar opções de shader invalida o cache e força recompilação (pode demorar);
- mudar demais no F10 durante a sessão pode derrubar o device - configure, abra e jogue.

## Desempenho medido (Arc B580 12 GB + Ryzen 7 5700G, 16 GB)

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
