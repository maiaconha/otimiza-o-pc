# Hookshot / Longshot (Zelda Ocarina of Time recompilado) - progresso

Atualizado: 2026-11-24 (auditoria inicial, só leitura).

## O que é o "Hookshot" neste PC (confirmado)
- O build que roda o Zelda hoje é o **Longshot v3.2.0** (source `1f0bf123`), canal stable, instalado pelo
  **Longshot Launcher v1.2.0** em 24/11 às 18:22-19:39. É o sucessor do HookshotBuilder.
- O **HookshotBuilder v2.3.2** (17/11) continua instalado em `%LOCALAPPDATA%\HookshotBuilder`, mas não há jogo
  montado por ele em `%USERPROFILE%\Games`. Os pacotes de ferramentas do Longshot ainda se chamam "hookshot-v2.1.0".
- Upstream: `https://git.magicbean.dev/MagicBeanDev/Longshot` (Gitea; API pública em `git-cdn.magicbean.dev/api/v1`).

## Caminhos
| O quê | Onde |
|---|---|
| Jogo montado (29,8 GB) | `C:\Users\Admin\Games\Longshot\stable\v3.2.0` |
| Executável / renderizador | `...\v3.2.0\bin\longshot.exe` (583 MB), `bin\longshot_vk.dll` |
| Log do jogo | `...\v3.2.0\logs\longshot_log.txt` (cresce ~25 MB por sessão de 1 h; o anterior vira `.1.txt`) |
| Caches de shader (~1,9 GB) | `...\v3.2.0\cache\` (`longshot_pipelines.bin` 1 GB, `longshot_vk_pipelines.bin` 0,7 GB, `longshot_programs.bin` 150 MB) |
| Opções efetivas | `%APPDATA%\Longshot\longshot_options.ini` (o log confirma; a cópia em `v3.2.0\` é a antiga do auto-ajuste) |
| Saves (compartilhados) | `%APPDATA%\Longshot\save` (link em `v3.2.0\user\save`) |
| Chaves de teste | `...\v3.2.0\longshot_env.txt` (NAME=VALUE, `#` = comentário; só nomes RX_/HOS_/...; lido ao abrir o jogo) |
| Launcher | `%LOCALAPPDATA%\Programs\LongshotLauncher`, dados em `%LOCALAPPDATA%\LongshotLauncher` (`builds.json`, `settings.json`, `work\`) |
| Código-fonte do renderizador (vem no builder) | `C:\Recomps\LongshotBuilder-v3.2.0-windows-x64\LongshotBuilder\tools\gpu\vk` (630 arquivos) |
| Lista documentada de chaves | `...\tools\gpu\vk\switches.def` (formato `SW(NOME, tipo, ..., "padrão", "efeito")`; `GONE(...)` = removida) |
| Leitor do `longshot_env.txt` | `...\tools\host\hos_main.c` (`load_longshot_env`, `env_line_allowed`) |
| Dump do jogo | `C:\Roms\NS2\zelda oot.nup` (3 texturas danificadas, substituídas por parecidas: Fairy Fountain, Ganon, Water Temple; ver `longshot_damaged_files.txt`) |

## Linha de base (sessão de 24/11 20:13, jogo ainda aberto na auditoria)
Arquivo: `medicoes\longshot\BASE_longshot_log_20261124.txt`; opções: `BASE_longshot_options_20261124.ini`.
Resumo por `scripts\longshot_analisar_log.ps1` em [BENCHMARKS.md](BENCHMARKS.md).
- Configuração: Quality preset **Auto (this PC)** = "Minimum" no RX 570; saída 1360x768 janela; upscaler do próprio jogo; V-Sync off.
- Driver AMD 26.5.2 (31.0.21925.1001), Vulkan 1.3, **sem mesh shaders** -> programas task/mesh rodam como compute ("fallback").
- FPS: o jogo trava em 30. Mediana 30, 5% pior 27,4, 38 amostras < 25 e 23 < 20 (em 1.219 amostras de 120 quadros).
- **GPU 26,8 ms por quadro** (p95 28): está no limite de 33 ms; qualquer cena mais pesada derruba o FPS. Gargalo = GPU.
- O driver AMD **travou (0xc0000005) compilando 3 programas do fallback** (`55d1da3fea1603d4`, `5c9454152ebde335`,
  `93e3e999f2fb9fd8`): "its draws are left out". Com `RX_VK_DRIVER_FAULTS` no padrão, eles ficam fora **nesta e nas próximas** sessões.
- Compilações do fallback de **até 230 s cada**, até 10 ao mesmo tempo, no início.
- 10 "networks left out on this card" (redes neurais de upscaling da Switch 2): esperado sem matrizes cooperativas.

## Causa mais provável das faíscas brancas (hipótese forte, com evidência)
Issues oficiais com o mesmo sintoma em Polaris + driver AMD do Windows: #717, #1204, #1836, **#2271** (aberta, prioridade alta).
Explicação do PR rascunho **#2158** (`fix/gcn-mesh-shared-warp`, não mesclado):
- Os programas mesh da NVN foram escritos para warps de 32 pistas. GCN/Polaris só tem subgrupos de 64, então cada estágio do
  fallback com ballot/vote/shuffle usa a **emulação de warp 32 sobre 64 pistas**.
- No driver AMD do Windows isso compila muito devagar (53-310 s), às vezes trava o compilador, e os relatos de folhagem,
  cabelo, Link e texto "em faíscas" vêm justamente dessas máquinas. No Linux (RADV) o mesmo RX 580 desenha certo.
- O conserto: fazer ballots/votes/shuffles do fallback pela memória do workgroup (`RX_VK_MESH_SHARED_WARP=1`).
- **Essa chave já existe no v3.2.0** (`vk_coopmat.cpp:714`, `mesh_pages_wanted`): no padrão só liga no Intel Mesa, mas o valor
  `1` liga em qualquer driver. Ou seja, dá para testar o conserto do PR **sem compilar nada**.
- O PR avisa: as faíscas podem ser outro bug (multiplicações reordenadas pelo compilador AMD). Esse já tem conserto no
  v3.2.0 (`mesh_fallback_strict_fmul=1` aparece ligado na linha de política do log), e as faíscas continuam: ponto a favor da
  hipótese do warp.

## Hipóteses descartadas ou rebaixadas (com motivo)
- `RX_VK_ASTC_RGBA8` / `RX_VK_ASTC_BC7`: existem no v3.2.0, mas no #717 (RX 580 **8 GB**) os dois causaram **timeout do
  driver**. Com 4 GB o risco é maior, e o sintoma (faíscas em geometria, cabelo e texto) não combina com textura. Por último.
- `RX_VK_OOT_EXPOSURE`, `RX_VK_OOT_VISUAL`, `RX_VK_OOT_FOG`, `RX_VK_TAAU_HIST_LEAK`, `RX_VK_NO_A2C`: **removidas** (GONE) em
  11-16/11; não fazem nada no v3.2.0.
- NaN: a guarda de NaN nas saídas de cor já está ligada (`colour outputs NaN-guarded`) e `nan_bits=1` (isnan por bits no AMD).

## Experimentos preparados (`scripts\longshot_teste.ps1`, sem admin, reversível)
Rodar **com o jogo fechado**. Na primeira vez o script copia o cache (~1,9 GB) para `backups\longshot_cache_ANTES`.
| Teste | Chaves | Objetivo | Como julgar |
|---|---|---|---|
| E1 | `RX_VK_MESH_SHARED_WARP=1`, `..._CHECK=1`, `RX_VK_COMPUTE_LOG_MS=1000` | Conserto do PR #2158 + conferência | Faíscas somem na Floresta Kokiri? Log: "0 different", sem "driver faulted", compilações curtas |
| E1b | E1 sem `_CHECK` | FPS com o conserto | Comparar com a base |
| E2 | E1b + `RX_VK_NO_F16=1` | Precisão f16 no GCN4 | Só se sobrar faísca |
| E3 | E1b + `RX_VK_TAAU_CLAMP=1` | Brilho/bloom estourado e pontos piscando | Só se sobrar brilho exagerado |
| E4 | E1b + `RX_VK_PASS_TIMING=1` | Onde vão os 27 ms de GPU (a cada 600 quadros) | Escolher o que reduzir para segurar 30 FPS |
| Reverter | apaga `longshot_env.txt` (Lixeira) | Volta ao padrão | - |
Primeira execução do E1: espere uma retradução única dos programas do fallback (no RADV foram ~200 compilações de 1-3 s).
Mesmo trajeto para comparar: carregar o save, ficar 60 s na Floresta Kokiri girando a câmera na grama, entrar numa casa,
sair; tirar print no mesmo ponto. Depois: `scripts\longshot_analisar_log.ps1 -Rotulo E1`.

## Próximos passos
1. Pessoa fecha o jogo -> rodar E1 -> jogar o trajeto -> analisar log e prints.
2. Se E1 resolver: E1b para FPS; propor no upstream um comentário no #2271/#2158 com os dados (a pessoa decide se posta).
3. E4 para achar o passe mais caro na GPU; ajustar resolução/sombras/grama só com número na mão.
4. Só se o upstream não resolver: branch própria `polaris/…` a partir do código do builder (o Launcher compila local).

## Erros e armadilhas já vistos
- O log de uma sessão longa passa de 25 MB: ler só com `Select-String`/o script de análise, nunca inteiro.
- Opções reais ficam em `%APPDATA%\Longshot`, não na pasta do jogo.
- O launcher refaz o build inteiro (~30 GB, ~1 h 15 min) a cada versão nova; `keepBuildFiles=true`.

## Resultado E1 (24/11 21:52-22:23, rodado pelo Claude via ponte de controle, cópia do save)
- **Hipótese do warp (PR #2158) REFUTADA neste PC.** `RX_VK_MESH_SHARED_WARP_CHECK`: 3.314.479.719 respostas comparadas,
  **0 diferentes**. As faíscas continuaram iguais (prints em `medicoes\longshot\runs\E1\shots\02_continuar.png`).
- Os shaders que derrubam o driver são estágios 1x1x1 do fallback (mesmos hashes da base + outros 6, 9 no total numa
  preparação a frio); o warp compartilhado não os alcança. Compilação mais longa ainda 211 s.
- Custo: **trocar `RX_VK_MESH_SHARED_WARP` (ligar OU desligar) refaz a preparação de shaders: ~12 min + carga de pipelines.**
  Para voltar sem esperar, dá para restaurar `backups\longshot_cache_ANTES` com o jogo fechado.
- Trocar o Upscaler para FSR 3.1 **ao vivo** travou o renderizador (VRAM 3.219 de 3.219 MB). Trocar só com o jogo fechado.

## Nova hipótese principal: falta de anti-aliasing temporal
- O upscaler do jogo é uma rede neural. Nesta placa ela é trocada por um substituto linear + FXAA (`RX_VK_TAAU_KEYS`:
  "network replaced by the renderer's TAAU stand-in"; log: "network left out on this card").
- Cabelo e grama usam transparência pontilhada/especular fina que só fica lisa com acúmulo temporal. Sem ele, e a 50%
  (768x432) esticado, viram pontos brilhantes que o bloom espalha.
- Teste F1: Upscaler = "AMD FSR 3.1" (`dlss=3` no ini), embutido no renderizador ("fsr3: AMD FSR 3.1 can run on this GPU").

## Resultados F1 e E3 (24/11, ~22:25-23:20)
- **F1, Upscaler "AMD FSR 3.1" (`dlss=3`): o renderizador TRAVA** ao entrar no mapa (0 fps, GPU parada, jogo vivo), tanto
  trocando ao vivo quanto abrindo já com ele. Bug do Longshot v3.2.0 + RX 570; não usar. Candidato a relato no upstream.
- **E3, `RX_VK_TAAU_CLAMP=1`: faíscas iguais** (`runs\E3\shots\01_kokiri.png`). Não é histórico temporal.
- Cada abertura do jogo custa 6-10 min de carga de pipelines nesta placa; o driver volta a tentar os mesmos 5 shaders
  problemáticos (55d1da3f..., 5c289971..., 6dbfda5a..., 93e3e999..., ea4dd64d...) por 150-200 s cada.
- Ponte de controle oficial: `tools\scripts\longshot_ctl.py launch <jogo> --save <save real> --user <pasta de teste>`
  roda com cópia do save e das opções; `press A`, `wait in_play`, `shot`, `stop`. O Python vem em
  `%LOCALAPPDATA%\LongshotLauncher\toolchains\v3.2.0\LongshotBuilder\tools\python\python.exe` (usar `-I`).
- Próximo: E2 (`RX_VK_NO_F16=1`, refaz shaders). Se falhar: identificar o programa das faíscas com `RX_VK_SKIP_PROG`/dumps.
- **E2, `RX_VK_NO_F16=1`: faíscas iguais** (`runs\E2b\shots\02_kokiri.png`). Não é precisão f16. Refez a preparação (~11 min).
- Fechar o Claude mata a sessão de teste aberta pela ponte (o supervisor morre junto). Reabrir com outra pasta `--run`.
- Pelo título, o primeiro A às vezes abre "Carregar" (lista) em vez de continuar: apertar A até `state play`.
- E5 (`RX_VK_ASTC_BC7=1`): hipótese de mapas de normal estragados na reconversão ASTC -> BC3 na GPU. Em andamento.

## 25/11 00:00 - Pista do NX2navi (Tobim6) conferida no código do Longshot
- NX2navi 0.11.0 preview 4 (14/11), commit `1610ab6e08` "Write each word of a mesh fallback draw's record with exactly one
  command" (runtime/vk_mesh_fb.c): um fill do registro inteiro com 1 e fills/cópias por cima, sem barreira -> ordem livre
  na GPU -> no RX 580 metade dos draws com contagens erradas -> folhagem piscando/branca.
- **Longshot v3.2.0 NÃO tem esse defeito**: `vk_draw.cpp:8560-8575` escreve o cabeçalho do registro com fills que não se
  sobrepõem (o comentário cita exatamente esse risco); `mesh_indirect_convert` (8057-8077) tem barreira TRANSFER->TRANSFER
  entre o fill com 1 e a cópia, e no modo padrão (RX_VK_MESH_CONV=2) o anel é preenchido uma vez, com fence.
- Hookshot PR #1513 (saídas iniciadas em (0,0,0,1)): **presente** (`emit_spirv_mesh.cpp:581`, `spirv_emit_context.h:447`).
- Caches não estão velhos: preparados pelo v3.2.0 e retraduzidos nos testes.
- **E5 (`RX_VK_ASTC_BC7=1`): VK_ERROR_DEVICE_LOST** (driver resetou), como no #717. Não usar.
- Evidência-chave: no laboratório do PR #2158, o RX 580 no Linux (RADV) roda `main` **sem faíscas**. A causa está no que o
  Longshot faz diferente no driver AMD do Windows: `frag_shuffle_fallback` (só AMD proprietário; comentário: shuffles
  nativos desenharam "a basket in Link's house as a white blob"), `mesh_no_optimizer`, `nan_bits`, ou o compilador do driver.
- E6 = os três desligados juntos (bissecção depois).
- **E6 (FRAG_SHUFFLE_FALLBACK=0 + MESH_OPT=1 + NAN_BITS=0): faíscas iguais** (`runs\E6\shots\01_kokiri.png`). Nenhuma das
  diferenças de política Windows x Linux explica sozinha. Sobra o compilador do driver AMD ou algo de dados (texturas).
- 00:42: cache original restaurado de `backups\longshot_cache_ANTES` (o do E6 foi movido para `backups\longshot_cache_E6_*`),
  evita ~20 min de retradução. **Truque: para voltar ao padrão, restaurar o backup em vez de deixar retraduzir.**
- Método novo (sem chutar chaves): sessão D1 com `RX_VK_DRAW_STATS=<pasta>` (criar `<pasta>\draw_stats.now` grava as
  estatísticas de um quadro por desenho, com a chave do programa) e `RX_VK_SKIP_FILE=<arquivo>` (relido a cada 300 ms:
  busca binária dos programas na mesma cena, sem reabrir). Os dois só entram pelo `--env` da ponte (nomes de arquivo
  não são aceitos no longshot_env.txt).

## 25/11 ~15:40 - Patch do issue #2520 (Nyzx, RX 580 2048SP, mesmo driver 26.5.2 e source 1f0bf123)
- Patch: `patches\issue2520-parche-rx580.patch` (auditado: só C++ do renderizador). Três partes:
  1. `vk_texture.cpp`: com `RX_VK_GCN_STRICT_CUBE=1`, arrays 2D BC com camadas % 6 != 0 sem `CUBE_COMPATIBLE` (AMD Win GCN).
     Log: "Polaris array layout: ... without cube compatibility".
  2. `vk_main.cpp`: em AMD Win GCN, alpha-to-coverage pelo pipeline (padrão do patch, sem chave; `RX_VK_DYN_A2C=1` volta ao dinâmico).
  3. `vk_draw.cpp`: `RX_VK_GCN_FALLBACK_NOOPT=1` opcional.
- Não está em nenhum commit oficial (25/11).
- **Como recompilar só o renderizador** (oficial, como `scripts\devtools\packs.py`): na árvore
  `%LOCALAPPDATA%\LongshotLauncher\toolchains\v3.2.0\LongshotBuilder\tools`, com
  `OOT_WORK=%LOCALAPPDATA%\LongshotLauncher\work`, `RX_RELEASE=1`, `RX_VK_ONLY=1`,
  `RX_VK_PGO=<work>\longshot_vk.shipped.profdata`, `LONGSHOT_MINGW=<tools>\llvm-mingw`:
  `python\python.exe -I nx2/build.py --standalone --jobs 2` -> `<work>\sa\build\longshot_vk.dll`. 7,7 min, 0 falhas
  (recompila o renderizador todo: os objetos dele não ficam no cache). Não liga o exe do jogo, não mexe em RomFS.
- Fontes alterados guardados em `longshot_dev\2520\src`; fontes do Launcher devolvidos ao original (hash conferido).
- DLL original: `backups\longshot_vk_ORIGINAL_v3.2.0.dll` (sha 10C3226A6C02...). Novo: `longshot_dev\2520\longshot_vk_2520.dll`
  (sha CDA59392F2DA...), instalado em `bin\`. Para voltar: copiar o original de volta para `bin\longshot_vk.dll`.

## RESULTADO 25/11 16:40 - CORRIGIDO com o patch #2520 (A/B no RX 570 4 GB, mesma posição em Kokiri, 1280x720, preset Minimum, sem FSR/FG)
- **B** (DLL #2520 + `RX_VK_GCN_STRICT_CUBE=1`): **sem faíscas, sem bloom estourado, grama/folhas/hera/cabelo corretos**,
  também perto da casa do Link (`runs\P_B\shots\01_kokiri.png`, `03_casa.png`). Log: 15 arrays BC 128x128 (x27, x88, x200;
  formatos 137/139/141) sem cube compat, 0 cube views recusadas, 0 device lost. 30 FPS estáveis após a carga; GPU 22 ms/quadro
  (base: 26,8). RAM livre caiu a 2,1 GB; VRAM cheia (3219/3219) como antes.
- **A** (mesmo DLL, sem STRICT_CUBE; só o alpha-to-coverage pelo pipeline): faíscas brancas e bloom somem, mas a grama fica com
  **pontos rosa** e as folhas vermelhas/laranja, faltando hera (`runs\P_A\shots\01_kokiri.png`). Ou seja:
  **A2C dinâmico quebrado no driver GCN = faíscas brancas; arrays BC criados cube-compatible = texturas de folhagem erradas.**
- Ativo no jogo normal: DLL com patch em `bin\` + `longshot_env.txt` com `RX_VK_GCN_STRICT_CUBE=1` (`longshot_teste.ps1 -Teste FIX2520`).
- Desfazer tudo: `longshot_teste.ps1 -Teste Reverter` e copiar `backups\longshot_vk_ORIGINAL_v3.2.0.dll` para `bin\longshot_vk.dll`.
- ATENÇÃO: uma atualização/reconstrução pelo Launcher substitui o DLL. Antes de atualizar, ver se a nova versão já traz a correção;
  senão, refazer a compilação acima (7,7 min) com o patch.
- Pendentes: FSR 3.1 com `RX_VK_FSR3_CHAIN=0` (o F1 travou no caminho padrão); medir FPS/1% low de uma sessão longa; RAM livre baixa.

## 25/11 noite - Problema novo: cada abertura recompila tudo (AMD Windows) - EM INVESTIGAÇÃO
- Sintoma: toda abertura pelo Launcher ou pela ponte: "the driver's shader cache has 0 of 48 noted pipelines asked: it lost them
  ... built again before the title" -> 9-27 min até o menu, CPU alta, FPS 13-24 e travadas >100 ms até a compilação de fundo acabar.
  Na sessão de 24/11 (primeira abertura após a instalação) a verificação não rodou e a preparação levou 19,5 s.
- Descartado: (a) cache do driver bagunçado pelos testes: reset pelo Adrenalin + aquecimento W1/W2 -> W2 ainda 0/48, 18 min;
  (b) cache de pipelines do jogo inchado (1.343 MB): movido para `backups\longshot_vkpipelines_INCHADO_20261125_214428`,
  aquecimento W3/W4 -> W4 ainda 0/48, 10 min, e **GPU hang** (FATAL, 30 s sem terminar submissão) durante a compilação de fundo.
- Código: `vk_draw.cpp` `notes_lost_by_driver()` (11559) pergunta ao driver com cache de rascunho vazio; se "perdido", apaga o
  marcador e refaz o aquecimento (11627). Escrito para a NVIDIA. No AMD proprietário dá 0/48 sempre (falso positivo?), e o cache
  de pipelines do próprio jogo (1,3 GB passado em pInitialData) também não evita a recompilação: possível recusa silenciosa
  (vk_draw.cpp:5286 cai para cache vazio sem log) ou chave diferente.
- Próximo (merece esforço extra): log de aceitação do pInitialData no AMD; testar RX_VK_PRECOMPILE=0 / pular a verificação;
  relatar no upstream com os números (relacionado ao #2316 da NVIDIA).
- Scripts: `scripts\longshot_aquecer_cache.ps1` (aquece + reabre + mede; AQ_RUN1/AQ_RUN2), `scripts\longshot_bench.ps1`.

### CAUSA ENCONTRADA (25/11 ~23:30, esforço extra): pipelines de compute do fallback nunca entram no arquivo de cache
- Em TODAS as sessões (inclusive a boa de 24/11): "pipeline cache 34-46 MB larger in play: written once it is 64 MB larger, or
  by a forced save". São os pipelines de compute do fallback que o driver AMD compila na etapa "load at create" (59 compilações
  de 10-230 s no W4; 31 repetidas entre W3 e W4). O cache só é regravado em jogo após +64 MB (`RX_VK_PLAY_SAVE_START_MB`) e
  fechar a janela NÃO grava (`vk_draw.cpp:13240`, "pipeline_cache_close saves the generation only"). Logo: recompilados a cada abertura.
- Agravante: `notes_lost_by_driver()` (vk_draw.cpp:11559) dá falso "0 of 48" no AMD proprietário porque, sob
  FAIL_ON_PIPELINE_COMPILE_REQUIRED, o driver só responde pelo cache entregue (vazio), não pelo dele em disco
  (vk_draw.cpp:3548). Isso força o "warm" de ~39 mil pipelines a cada abertura (~2 min com o cache do jogo bom; 20 min sem).
- Tentativa: `RX_VK_PLAY_SAVE_START_MB=16` (chave oficial; save em jogo a cada 300 quadros, vk_replay.cpp:5640). 16 e não 0:
  com 0 o arquivo de ~750 MB seria reescrito a cada crescimento (SSD com 16% de vida). Perfil `longshot_teste.ps1 -Teste FIXCACHE`.
- Contorno manual sem chave: menu Insert > "Restart now" força a gravação (vk_menu.cpp:5298).
- W5/W6 (limite 16 MB): W5 gravou 759 MB em jogo; W6 até o menu em 362 s (W4: 614 s), compute recompilados 14 (W4: 59). Sobraram 3 pipelines de 5-8 min (ecbbff..., b4b1f3..., 5096bc...) que terminam depois da 1a gravação (+2 MB < 16) e 11 que variam por sessão. Limite baixado para 1 MB; ciclo W7/W8.
- W7/W8 (limite 1 MB, 26/11 00:08-01:25): W7 gravou o cache 2x em jogo (759,2 -> 760,7 MB); W8 leu 760,7 e gravou 762,8 MB.
  **Os 3 pipelines de 5-8 min deixaram de ser recompilados** (W8: 0). W8 ainda compilou 19 pipelines de compute (soma 2245 s; 0 repetidos do W7, 0 do W6) e levou 518 s até o menu (W6: 362; variação grande).
  W7 em jogo, aquecido: 29,4-30 FPS, GPU 22,7-25,5 ms. O bench do W8 caiu no menu (script não entrou no jogo): não comparável.
  Cache acumula entre sessões; espera-se convergir. Pendentes: falso '0 of 48' (warm ~2 min/abertura, só com mudança no código),
  compilações esporádicas, 3-4 programas que derrubam o compilador AMD. Config ativa: longshot_env.txt FIXCACHE
  (RX_VK_GCN_STRICT_CUBE=1, RX_VK_PLAY_SAVE_START_MB=1).

## 26/11 tarde - travou ao carregar o save: falta de memória causada pelas compilações de compute
- Sessão da pessoa (13:14-13:39, pelo Launcher, FIXCACHE): ~25 min na tela de título com o driver compilando; ao carregar o save,
  AppHang (evento 1002, 13:39:50). Log: "commit limit near: 182 MB of commit left" (limite 35,9 GB), 8 "commit ... at the commit
  limit", "the driver is compiling 12" ao mesmo tempo, um pipeline do fallback levou 978,6 s, 5 "driver faulted".
- No driver AMD do Windows o jogo não limita compilações de compute simultâneas (`RX_VK_COMPUTE_AT_ONCE`: limite por memória só
  em Intel Mesa e RADV integrada). Com o otimizador ligado, cada uma usa muita RAM.
- Teste FIXMEM (W9/W10): + `RX_VK_GCN_FALLBACK_NOOPT=1` (patch #2520: fallback sem otimizador em GCN) + `RX_VK_COMPUTE_AT_ONCE=3`.
  Medir: tempo até o menu, compilações e falhas, pico de memória (CSV em medicoes\longshot\memoria_W9W10_*.csv) e GPU ms em jogo.
- **FIXMEM aprovado no teste (26/11 16:40)**: W10 (reabertura) 5 compilações de compute (428 s, max 159 s) contra 19 (2245 s) no W8; sem 'commit limit near'; pico de commit 29,7 GB (W9, a 1a sessão sem otimizador, chegou a 41,9 GB e a paginação cresceu); sem hang. Em jogo 28-30 FPS (média 28,2), GPU 25,5-29,7 ms (antes 22-25: o fallback sem otimizador custa ~3-4 ms). 10 travadas >100 ms, 2 'driver faulted'. Config ativa: longshot_env.txt FIXMEM.

## 26/11 noite - ajuste de FPS na floresta (sessões T1-T3)
- Sessão da pessoa (16:39-16:45, FIXMEM): ~23 FPS na floresta, GPU 32,8 ms (máx 46), thread de render até 40 ms; cache funcionando.
- Método: teleporte dispara cena (inválido); câmera girando deriva o ângulo (inválido). Válido: ponto do save (-25,110,8.9) com a
  câmera PARADA, 40 s por config, intercalando a config atual (A) como controle. Script: `scripts\longshot_estatico.ps1`.
- Resultado T1b (estático, FIXMEM): A 67% 18,7 FPS / GPU 49 ms; grama 0,5x 48,8 ms; 50% 47,4 ms; 50%+grama 47,2 ms.
  **Resolução e grama quase não importam**: o custo é fixo por quadro (~1.520 draws, 126 dispatches do fallback de mesh shaders).
- Suspeita: o fallback sem otimizador (`RX_VK_GCN_FALLBACK_NOOPT=1`) custa muito mais GPU do que os 3-4 ms estimados.
  T2 = FIXMEM + PASS_TIMING; T3 = idem com NOOPT=0 (versões otimizadas devem estar no cache; AT_ONCE=3 segura a memória).
- T2/T3 (estático, câmera padrão do save, PASS_TIMING): NOOPT=1 21,6 FPS / 40,7 ms; NOOPT=0 21,9 FPS / 40,3 ms -> **o otimizador não
  muda o desempenho; manter NOOPT=1** (evita o esgotamento de memória). Memória: pico 29,95 GB, sem 'commit near'.
- Para onde vão ~40 ms por quadro (T3): passes de desenho 13,9 ms (2.218 draws), dispatches de compute do jogo 11,6 ms (140),
  fallback de mesh shaders 10,2 ms (68), barreiras 3,1 ms (282). Custo fixo por quadro, independe de resolução/qualidade.
- Conclusão: neste ponto da floresta o RX 570 fica em ~22-25 FPS com qualquer configuração; em outros lugares 28-30.
  Ganho real só por código (custo por draw do fallback: upstream #549) ou hardware. Resolução fica em 67% (serrilhado).
- Abertura: ~12 min até a compilação de fundo assentar (falso '0 of 48' + fallback). Próximo passo possível: corrigir
  notes_lost_by_driver no AMD (recompilar o DLL; 1 reaquecimento).
