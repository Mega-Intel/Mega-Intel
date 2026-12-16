# Otimizacao para Intel Arc B580 - plano por etapas

Objetivo: mais fps reais SEM reduzir efeitos nem resolucao.
Hardware: Arc B580 (Xe2, wave32 nativo), Ryzen 7 5700G, Windows.

Regra: cada etapa precisa de medicao antes/depois na mesma cena. Nada entra so por
"parecer mais rapido". O benchmark embutido do launch2 (`-BenchRuns 1 -BenchRoute <n>`)
e o `LARP_TIME_SPLIT` (linha de 5 s no log) sao os instrumentos.

## Evidencia ja coletada

- A GPU e o limitador: 61 ms de fila grafica por quadro em cena pesada; a CPU fica
  esperando ("ms on the GPU" de 40-80 ms). O fps sobe quando a resolucao cai.
- Custo por draw: ~6-9 us de GPU. 8-10 mil draws/frame.
- Wave64 do console roda como duas waves32: cada troca entre metades custa 2 barreiras
  de grupo; reducoes, ballot, readfirstlane/readlane e ordem de LDS usam isso
  (relatorio de 15/12, `exchange_halves`, lower.rs:6080/6088).
- Uma barreira por acesso LDS com split_lds (lower.rs:7991-7997) e um fence LDS Intel
  por acesso (lower.rs:7980-8002, workaround do bug #2246).
- Alternancia mesh<->rest: ~23 mil trocas de PSO/assinatura por frame no Arc
  (mesh_rest.rs). Testado `LARP_MESH_REST=off`: sem ganho medido.
- Fence LDS desligado: sem ganho medido e corrompeu a imagem (por isso existe).
- Fila de compute marcou 0,00 ms nos logs, mesmo com async compute ligado - ou o
  titulo intercala os computes na lista grafica, ou nao esta usando a fila.
- Listas cortadas a cada ~64 draws no Intel (LARP_LIST_CUT=256); 1024 foi pior.
- Descritores: um shader quente faz 64 createHandleFromHeap + 85 annotateHandle.
- XeFG (frame gen) custa caro: no larc 1.6.0 caiu de ~6 ms para ~1,6 ms por quadro
  gerado - ha espaco.

## Etapas

### E0 - Instrumentacao (feito)
`LARP_TIME_SPLIT`: cache hits/misses, traducoes, translation_ms, decode_ms, emit_ms,
pipelines_waiting. Patch em `W\ArcLab\opencode-b580-01.patch`.
Falta: medir numa sessao real.

### E1 - Barreiras da troca entre metades
Alvo: `exchange_halves` (lower.rs). Ideia: pares de dwords alternados (ping-pong) e
remover a barreira WAR onde ela e garantida por outra posterior; em loops, manter.
Pre-requisito: rastreio de contexto de loop no emissor (hoje nao existe).
Validacao: `cargo test -p larp-shader` (bit-exatidao) + A/B de fps.
Ganho esperado: so nos computes que trocam muito (luzes, sombras, RT).

### E2 - Descritores nos shaders quentes
Alvo: `Gather_Classified_18` (776d835da5ffa646). Ler cada slot de descritor uma vez
e reusar o handle (o `f22a76fcb967ee59` ja foi otimizado assim a mao).
Pre-requisito: converter o DXIL de volta para HLSL (dxil-spirv + SPIRV-Cross).
Artefatos: `target\Gather_Classified_18-notas.md`.

### E3 - Filas
Pergunta: por que a fila de compute nao trabalha? Ler onde o titulo submete e se
`async_compute_enabled` chega ao caminho certo (host.rs:11300 ordena graficos apos
compute; queues.rs). Validar com `LARP_CARD_TIMES=1`.

### E4 - Pipelines e listas
- Medir de novo `pipeline_hold=drawn` vs `all` com o cache quente.
- Ver se o corte de lista pode ser mais barato (nao aumentar o limite; reduzir o
  custo do replay, ex.: nao recriar RTVs quando o alvo nao muda - P2 do relatorio).

### E5 - Shaders substituidos (Intel)
Escrever substituicoes para os mais caros sem versao Intel: Gather_Classified_18,
cb6adcc6da2613ff. Cada um exige estudo do assembly e validacao de imagem.

### E6 - XeFG mais barato
Comparar com o larc 1.6.0 (~1,6 ms/quadro gerado) e ver o que eles mudaram no
`xefg.rs` deles (repo Ritchietos/larc-linux, clone em Default Project\larc-linux).

## Meta honesta
30 fps nativos em 1080p com efeitos completos NAO esta provado possivel nesta
maquina. As etapas acima sao as com evidencia de custo; cada uma sera medida.
