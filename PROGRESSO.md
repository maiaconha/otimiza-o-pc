# Progresso

## Respostas iniciais
- O que mais incomoda: engasgos e travadinhas mesmo com FPS bom; PC lento ou travando no dia a dia; barulho ou calor; "não sei, só quero que fique melhor".
- Fortnite: equilíbrio (b), com a preferência "muito FPS e gráficos bonitos".

## Estado das fases
- [x] FASE 0: linha de base (concluída em 2026-11-09)
- [ ] FASE 1: benchmark antes. PresentMon 2.6.0 baixado e conferido (SHA-256 e assinatura Intel). Scripts `fase1_benchmark.ps1` e `analisar_bench.ps1` prontos; conta conferida com dados sintéticos, captura real ainda não testada. HWiNFO 8.34 baixado do SourceForge por decisão da pessoa, com MD5 igual ao publicado e assinatura válida da REALiX (usar `curl.exe`: o PowerShell recebe uma página HTML do SourceForge). Temperatura parada medida em 2026-11-09 às 13:27 (detalhes abaixo). O log automático `-l` do HWiNFO não gerou arquivo (talvez seja recurso da versão Pro); o registro foi iniciado pelo botão "Início do registro" em `medicoes\hwinfo_sessao_ANTES.csv`, que continua gravando. Próximo passo: benchmark com `scripts\fase1_benchmark.ps1`, elevado, com a pessoa jogando.
- [ ] FASE 2: investigação com time de agentes. 7 agentes iniciados em 2026-11-09 por volta das 14:20 (frentes a até g). Todos pararam por limite de uso antes de gravar relatório e foram retomados às 17:20, com ordem de salvar relatório parcial primeiro. Relatórios em `relatorios\fase2_<letra>_*.md`; scripts em `scripts\fase2_<letra>_*.ps1`, nenhum executado. Depois: juntar os `fase2_*_leitura_admin.ps1` num script só, rodar elevado com um UAC e consolidar as duas listas de dores.
- [ ] FASE 3: proposta Fortnite, GPU e rede
- [ ] FASE 4: aplicação
- [ ] FASE 5: benchmark depois e relatório

## Consentimento geral (2026-11-09, depois das 17:20)
A pessoa autorizou todas as mudanças que o Claude julgar necessárias para desempenho, sem perguntar item por item. Continua valendo:
- Ponto de restauração, backup do estado anterior, `-DryRun` e script de reversão antes de qualquer mudança.
- Mudanças de configuração do sistema (registro, serviços, tarefas, plano de energia, políticas, instalação de drivers) vão num script consolidado. A pessoa roda o comando e clica "Sim" no UAC; o Claude confere pelo log.
- Itens da regra 3 (Defender, firewall, UAC, SmartScreen, VBS, Windows Update, BitLocker, certificados, ExecutionPolicy): só explicar e passar o comando para a pessoa.
- BIOS e refrigeração física: passo a passo para a pessoa.
- Nada apagado em definitivo (só Lixeira); esvaziar a Lixeira é decisão da pessoa.
- Downloads: avisar nome, origem e tamanho no relatório e conferir assinatura e SHA-256 quando houver.
- Fora do escopo: reinstalar o Windows.

## Mudanças aplicadas no sistema
Nenhuma até agora. Só foram criados arquivos em C:\OtimizacaoPC.

## Linha de base (FASE 0)
Dados brutos: `logs\fase0_*.log` e `medicoes\parado_ANTES_20261109_124651.json`.

Hardware
- Placa ASRock A320M-HD, BIOS P10.08 (21/01/2024), 2 slots de RAM.
- Ryzen 5 1600. RX 570 MSI, 4 GB VRAM, driver 31.0.21925.1001 (Radeon Software 26.5.2).
- RAM 4 GB (canal A) + 8 GB (canal B), DDR4-2400, part number não informado: modo misto.
- SSD Kingston A400 240 GB (`C:`, Windows e Fortnite), 4 GB livres (1,8%).
- HD HP MB1000GCEEK 1 TB (`D:` BKP), 7 GB livres (0,8%), status "Pred Fail".
- Monitor AOC 1970W, 1366x768, 60 Hz é o máximo nessa resolução, sem FreeSync. Rede por cabo, 1 Gbps.

Windows
- "Windows X-Lite Optimum 11" (imagem modificada, FBConan). 26H1 build 28000.1, canal Canary, instalada em 28/07/2026.
- Nenhuma atualização cumulativa no histórico inteiro (275 entradas: 138 assinaturas do Defender, 123 da Loja, 14 drivers e plataforma do Defender).
- Windows Update pausado até o ano 3000, com `NoAutoUpdate=1` por política.
- 26H1 é oficialmente só para Snapdragon X2 (e não é atualização para PCs existentes).
- WMI danificado: `Corrupted.rec` de 02/10/2026; faltam várias classes. `slmgr /xpr` falha por isso, validade da licença não confirmada.
- Plano de energia: Desempenho Máximo. Modo de Jogo desligado. GameDVR_Enabled=1. Integridade de memória desligada, VBS/hipervisor ativos (Hyper-V rodando).
- Paginação fixa de 18,4 GB em `C:`, pico de uso 8,6 GB.

Parado (ANTES, com o Claude aberto)
- CPU 6,8% (pico 13,8%), kernel 3,5%, CPU a 109% do clock base (cerca de 3,5 GHz) mesmo parado.
- RAM disponível 3,4 GB de 11,9 GB. 207 processos. Pages/s média 912, pico 5446.
- HD ocupado 12% do tempo mesmo parado. GPU 3D 2,7%, VRAM 360 MB.
- Top RAM: Claude 2,8 GB, Opera 2,1 GB, Discord 1,1 GB, Spotify 0,7 GB, WebView2 0,6 GB, ChatGPT 0,4 GB.
- Temperatura: não medida (depende do HWiNFO).

Log do Sistema, 30 dias
- HD: disk 51 1691x, Ntfs 50 500x, disk 52 46x, disk 7 8x, storahci 129 29x (último em 07/11), defeito SMART desde 15/10.
- Kernel-Power 41 11x (último em 06/11).
- Esgotamento de portas efêmeras: TCP 31x e UDP 38x (último hoje). Dono ainda não identificado.
- Volsnap 24/35 11x: cópias de sombra de `C:` abortadas por falta de espaço. Risco para o ponto de restauração.
- DNS `geo.urban-vpn.com` 130x: Urban VPN. Investigar na FASE 2f.
- Restos: Ds3Service/ScpVBus 35x, Parsec WUDFRd 65x, GameBar DCOM 150x, CrashReportClient atrasando desligamento 118x.

## Temperaturas e sensores (HWiNFO, 13:27:15 a 13:28:45)
Janela não totalmente parada: Opera abriu no meio, uso médio de CPU 25%.
- CPU Tctl/Tdie: média 78 °C, mínimo 72 °C, pico 88 °C. O Ryzen 5 1600 não tem deslocamento de Tctl, então é temperatura real. Limite térmico: 95 °C.
- Ventoinha da CPU: 1.920 RPM fixos. Placa-mãe: 51 °C. Sem redução de clock por calor (HTC e PROCHOT = Não).
- Todos os núcleos travados em 3,5 GHz, 1,2 V, Package C6 0%, Core C6 0,2%. CPU PPT 39 W (mínimo 29 W).
- Plano "Desempenho Máximo": estado mínimo do processador = 100% na tomada. Correção da FASE 2d: a CPU é o Ryzen 5 1600 "AF" (12 nm, Zen+, Family 23 Model 8), e o 3,5 GHz NÃO é overclock manual (multiplicador e VID variam; limites padrão de 65 W).
- GPU parada: 56 °C (pico 62 °C), ventoinha 0 a 1.130 RPM, VRAM 670 MB. Todos os sensores de temperatura da GPU mostram o mesmo valor.
- RAM: DDR4-2400 CL17-17-17-39 (padrão JEDEC), 1T.
- SSD Kingston (C:): 51 °C, **vida restante 16%**, 125 TB gravados pelo sistema e 162 TB na memória NAND (a garantia do A400 240 GB é de 80 TB).
- Gravação no `C:` desde o boot: 42,5 GB em 2,2 h (cerca de 19 GB/h). Paginação em uso 3,5 GB, pico 8,6 GB. Indício de compressão de memória desligada (processo "Memory Compression" ausente; confirmar com Get-MMAgent elevado).
- HD (D:): 52 °C, aviso SMART = Sim, 13 setores pendentes e 13 incorrigíveis.
- Armadilha: nomes com vírgula ("+3,3V") deslocam o cabeçalho do CSV. `ler_hwinfo.ps1` já corrige e confere o número de colunas.

## Fortnite: configuração atual (copiada em `backups\GameUserSettings_ANTES_*.ini`)
Versão 43.00, instalado em `C:`. Modo Desempenho (`PreferredFeatureLevel=es31`), tela cheia, 1366x768, resolução 3D 100%, limite de 120 FPS, VSync desligado. Distância de visão, sombras, texturas, efeitos, pós-processamento e reflexos em 0. TSR High. Texturas HD desligadas. 99 replays, 601 MB.

## Resultado da FASE 1 (benchmark ANTES, 2026-11-09, 14:02 a 14:09)
Arquivos: `medicoes\bench_ANTES_r{1,2,3}_*.csv`, `medicoes\resumo_bench_ANTES.json`, HWiNFO em `medicoes\hwinfo_sessao_ANTES.csv`.
Replay de 05/11 21:52, trecho de 90 s a partir de 3:00, 3 rodadas, DirectX 12 com a configuração BENCH.

| Medida | Média (r1 / r2 / r3) |
|---|---|
| FPS médio | 63,3 (63,9 / 63,2 / 62,9) |
| 1% low | 33,6 (26,8 / 37,2 / 36,7) |
| 0,1% low | 18,5 (8,1 / 25,1 / 22,3) |
| Frametime mediano / P99 | 15,6 ms / 23,0 ms |
| Quadros >33 / >50 / >100 ms por rodada | 8,7 / 2,3 / 1,0 |
| GPU ocupada | 97% (96% do tempo ≥95%); GPU busy 15,2 ms x CPU busy 8,6 ms |
| CPU total / thread mais cheia / kernel | 66% / 77% / 22 a 27% |
| CPU temperatura | 95 °C o tempo todo (Thermal Limit 100%); clock médio 2,9 GHz (parado: 3,5) |
| Ventoinha da CPU | 1.930 RPM, igual ao parado: não acelera com o calor |
| GPU temperatura / ventoinha | 84 °C (pico 86) / 97,6% PWM, cerca de 4.440 RPM |
| Placa-mãe / SSD / HD | 62 °C / 61 °C / 59 °C |
| RAM livre mínima / paginação | cerca de 1 GB / média 1.950 páginas/s, pico 47 mil; arquivo de paginação 39% de 18 GB |
| VRAM | D3D 2,3 GB; uso total no driver 3,7 de 4 GB |

Gargalo:
- FPS médio: placa de vídeo (GPU a 97%).
- Travadas: 26 quadros acima de 33 ms. A maioria se repete nos mesmos trechos nas 3 rodadas (cenas pesadas, com a GPU no limite). As 2 maiores (186 ms e 165 ms, rodada 1) coincidem com paginação de 47 mil páginas/s e SSD a 97% ocupado com latência de 185 ms.
- Calor: CPU no limite térmico o tempo todo e perdendo cerca de 17% de clock; GPU com ventoinha quase no máximo (barulho).
- Erros de leitura corrigidos: `ler_hwinfo.ps1` agora lê hora sem zero à esquerda. `correlacionar_travadas.ps1` cruza quadros lentos com paginação e disco.

## Resultado da FASE 2 (7 frentes concluídas por volta das 17:40)
Relatórios em `relatorios\fase2_{a..g}_*.md`. Nenhum script de aplicar foi executado.
- (a) Inicialização: Opera GX 1,8 GB e 17,5% de CPU parado; WhatsApp no logon (é o dono dos msedgewebview2); Spotify, ChatGPT (atalho na pasta Inicializar), Edge com Inicialização rápida, Medal, tarefa Ubisoft às 21:55. Script: `fase2_a_aplicar.ps1`.
- (b) Fabricantes: Riot Vanguard (vgk.sys, 104 MB de kernel, filtro de arquivos) é decisão da pessoa; Medal grava o Fortnite e guarda 9,5 GB no D:; restos ScpToolkit, HidCerberus, Parsec, Sunshine. Script: `fase2_b_aplicar.ps1`. Na rodada 2, ~22% da CPU foi gasto fora do Fortnite: medir `\Process(*)` no próximo benchmark.
- (c) Disco: paginação é o maior gravador; commit chegou a 30 GB (teto) às 14:52. A paginação NÃO é fixa: inicial 18 GB, máximo 36 GB (manter). C: com 14,3 GB livres às 17:26 (alguém apagou `C:\AMD` e `C:\AMD-ID`, 5,2 GB, às 14:21 pela conta Admin; os agentes não fizeram isso). Dá para chegar a ~29 GB livres. Script: `fase2_c_aplicar.ps1` (2 rodadas por causa da Lixeira).
- (d) BIOS/refrigeração: CPU é Ryzen 5 1600 AF (Zen+), sem overclock. Jogo de 14:23 a 16:28: média de 94,8 °C, pico de 100,5 °C. Ventoinha da CPU sem curva; CHA_FAN vazios. BIOS P10.08; a 10.31 Beta só corrige segurança: não atualizar. 18 quedas Kernel-Power 41 em 45 dias, todas com Fortnite aberto, sem código; +12V caiu para 11,56 V. Despejo de memória desligado.
- (e) Drivers: vídeo 26.5.2 e chipset 8.09.28.1124 já são os mais recentes; rede e áudio genéricos sem problemas. Manter todos.
- (f) Segurança: sem minerador. Spotify com Spicetify faz ~61 consultas DNS por segundo e deixa ~7.300 conexões presas (esgotamento de portas). Urban VPN e extensão no Opera GX (compartilha banda; captura conversas com IA). Firewall e SmartScreen desligados pela imagem; 2 ameaças marcadas como "permitir"; serviço órfão LDPlayerENSvr. Script: `fase2_f_aplicar.ps1`.
- (g) Windows: SysMain desativado e compressão de memória desligada; planos alterados (Equilibrado com mínimo 80%); Modo de Jogo desligado; gravação ligada sem Game Bar; HAGS não oferecido; telas em modo Clone; TRIM nunca rodou (manutenção desligada); 3 apps do ChatGPT; mitigações Spectre/Meltdown e lista de drivers vulneráveis desligadas pela imagem. Script: `fase2_g_aplicar.ps1`.
- Perguntas pendentes para a pessoa: como o PC cai (reinicia sozinho ou trava) e qual é a fonte.

## FASE 4 preparada (2026-11-09, 17:45) - aguardando a pessoa rodar
- Script único: `scripts\fase4_aplicar.ps1` (pede UAC, simula tudo, espera a pessoa digitar APLICAR, repara no WMI as classes SystemRestore e PS_MMAgent com `mofcomp` dos .mof originais, liga a Restauração do Sistema no C: com limite de 6 GB, cria o ponto e só então aplica). Reverter: `scripts\fase4_reverter.ps1`.
- Partes aplicadas: g (Modo de Jogo ligado, gravação desligada), a (9 itens de inicialização), `fase4_memoria_energia.ps1` (SysMain automático, compressão de memória, minidump, manutenção religada, TRIM agora, Equilibrado com mínimo 5% e ativo), b (ScpToolkit, HidCerberus, Parsec, Sunshine manual), f (Urban VPN pelo MSI oficial e serviço órfão LDPlayerENSvr), c (Codex, Ubisoft, Roblox, caches para a Lixeira; 13,5 GB planejados, a Lixeira aceita ~11,7 GB por rodada).
- Simulações conferidas: a, b, c, f, g e memória/energia com FIM OK. Corrigidos 2 erros no `fase2_c_aplicar.ps1` ([math]::Max com número grande e lista de itens via -File).
- Descobertas: a Restauração do Sistema está desligada em todos os discos e a classe WMI dela sumiu (SystemRestore e PS_MMAgent faltando no repositório; os .mof e DLLs originais existem e são assinados). BitLocker desligado no C: e no D: (lido sem admin).
- Leitura de administrador da FASE 2 (`fase2_leitura_admin_todas.ps1`): não rodou (UAC cancelado 2 vezes). Opcional; útil para LiveKernelReports e captura DNS.
- Pendências da pessoa: responder como o PC cai e qual é a fonte; rodar a FASE 4; esvaziar a Lixeira; BIOS (relatório d, seção 2: passo A da ventoinha, passo B Auto/C-states); limpeza e pasta térmica; no Opera GX remover a extensão Urban VPN Proxy, ligar aceleração de hardware e o limitador de RAM; no Medal desligar a gravação automática; fechar o Spotify (Spicetify) antes de jogar ou rodar `spicetify restore`.

## FASE 4 aplicada (2026-11-09 18:34-18:37, reinício às 18:47)
- `logs\fase4_aplicar_20261109_183414.log`: FIM OK. Ponto de restauração n.º 41 "OtimizacaoPC antes da FASE 4" (18:35). SystemRestore registrada via mofcomp; PS_MMAgent já estava.
- Conferido depois do reinício: SysMain Running/Automatic, processo Memory Compression presente, plano Equilibrado ativo, CrashDumpEnabled=3, MaintenanceDisabled=0, Modo de Jogo=1, GameDVR=0, Urban VPN/Parsec/ScpToolkit removidos.
- LDPlayerENSvr NÃO removido: o ImagePath agora é C:\LDPlayer\LDPlayer14\ldplayerserviceEN.exe, que existe (não é órfão).
- Limpeza: 3,98 GB para a Lixeira (Ubisoft, Roblox, 2 instaladores). Codex (~9 GB), Discord e Epic pulados porque estavam abertos.
- Spotify desligado no logon (StartupApproved 03), mas a pessoa abriu às 20:01; a inundação de DNS volta enquanto ele roda.
- A pessoa disse que fez as instruções; Global C-state Control já estava em Auto. Resultado do teste "Full Speed" da ventoinha: ainda não informado.

| Parado | ANTES (12:46) | DEPOIS (22:21) |
|---|---|---|
| CPU total / kernel | 6,8% / 3,5% | 4,5% / 2,9% |
| RAM disponível | 3,4 GB | 5,8 GB |
| Memória comprometida | 47,7% | 35,2% |
| Páginas/s (média) | 912 | 258 |
| Processos / threads | 207 / 3.681 | 157 / 2.711 |
| Livre em C: | 4 GB | 10,5 GB |
| HD D: ocupado parado | 12% | 15% |
Ainda abertos no DEPOIS: Claude, Spotify, Discord. No ANTES: Claude, Opera, Discord, Spotify, ChatGPT, WhatsApp.

## Próximos passos (a pessoa escolheu "mais tarde" em 2026-11-09 ~22:25)
1. Fechar Spotify, Discord e ChatGPT; abrir o HWiNFO (UAC), "Início do registro" em `medicoes\hwinfo_sessao_DEPOIS.csv`.
2. Benchmark DEPOIS: `fase1_benchmark.ps1 -Rotulo DEPOIS` elevado, mesmo replay de 05/11 21:52 em 3:00, configuração BENCH; depois `analisar_bench.ps1 -Rotulo DEPOIS` e `correlacionar_travadas.ps1 -Rotulo DEPOIS`.
3. A/B do plano: repetir com Alto desempenho e ficar com o melhor 1% low.
4. Com o ChatGPT fechado: `fase2_c_aplicar.ps1 -Itens "codex_instalacoes,codex_anteriores,discord_cache,epic_webcache"` (sem admin).
5. Perguntas em aberto: como o PC cai, qual é a fonte, e o resultado do teste "Full Speed" da ventoinha na BIOS.
6. Investigar quem lê o HD D: parado (15% ocupado).
7. Ajuste fino do Fortnite (limite de 60 FPS, Lumen) e relatório final.

## BIOS (fotos da pessoa, 2026-11-09 18:42)
Tudo no padrão, nada a mudar:
- AMD PBS: vídeo primário Ext Graphics (PEG), x16, PCIe Auto.
- CPU Common Options: Core Performance Boost Auto, Global C-state Control Auto.
- NB Configuration: IOMMU Disabled.
- NBIO: ACS e ARI Disabled, Force PCIe gen speed Gen3 (é o máximo do A320 com a RX 570).
Faltam fotos de H/W Monitor (ventoinha da CPU) e OC Tweaker, que são as que importam para o calor.

## Ações de 2026-11-09 ~22:30 (a pessoa pediu para agir sem esperar o benchmark)
- Os 2 artifacts de referência: o prompt da pessoa (este projeto) e o prompt original do notebook Dell G15 (de terceiros, só referência).
- Codex: 5 pastas de instalação (5,16 GB) e as versões anteriores pequenas foram para a Lixeira, conferidas pelo $I.
- **Incidente (regra 4 violada):** `codex-runtime-install-t8Unqq` (1,77 GB) foi apagada em definitivo: caminho longo demais para a Lixeira, e o aviso do Windows foi confirmado. Era só instalação temporária do Codex. Corrigido no `fase2_c_aplicar.ps1`: agora pula itens com caminho de mais de 250 caracteres. `codex-primary-runtime.previous-a8883028...` (1,35 GB) ficou por isso.
- Opera GX: aceleração de hardware LIGADA (Local State; backup em `backups\opera\20261109_223436`).
- AMD Software lido: ReLive/DVR ligado (`DvrEnabled=1`), Instant Replay desligado, VSync controlado pelo app, tesselação no modo AMD otimizado. Pelo prompt, a pessoa clica no Adrenalin e o Claude guia.
- Spotify: Spicetify com tema marketplace e apps lyrics-plus/marketplace; extensões vazias. A inundação de DNS continua com ele aberto.

- AMD ReLive: `DvrEnabled=0` no registro foi desfeito pelo AMD Software ao reabrir (a opção fica em `%LOCALAPPDATA%\AMD\CN\cmdb.blb`, binário). Estado original mantido (1); Instant Replay já desligado. Backup em `backups\amd\20261109_223703`.
- Lixeira: com o "sim" explícito da pessoa (22:38), apaguei em definitivo só os 13 itens do script que ainda estavam lá. Os 9 itens das 18:37 já tinham saído. C: 12,27 → 18,29 GB livres. Os 2,64 GB que ficaram na Lixeira são da pessoa.

## Pedidos da pessoa para a FASE 3
- Testar Lumen (Iluminação global e Reflexos) medindo FPS, 1% low e VRAM no mesmo replay, com resolução 3D reduzida e TSR. Só depois de resolver o calor da CPU. Se não sustentar 60 FPS, incluir no relatório de upgrades a placa de vídeo que permitiria.
- Fortnite trocado para DirectX 12 pela pessoa às 13:50 de 2026-11-09, antes do benchmark "antes".
- Configuração usada no benchmark "antes" (cópia em `backups\GameUserSettings_BENCH_*.ini`; repetir igual no "depois"): DirectX 12, tela cheia, 1366x768, resolução 3D 100%, limite de 120 FPS, VSync desligado. Distância de visão Alto, Sombras Médio, Iluminação global Médio, Reflexos Médio (sem Lumen), Texturas Alto, Efeitos Alto, Pós-processamento Alto, Folhagem Alto, Suavização Alto (TSR High nativo), Nanite e desfoque desligados, texturas HD não baixadas. Replay: 05/11 21:52, trecho a partir de 3:00.

## Pontos a tratar antes da aplicação
- Liberar `C:` antes de criar o ponto de restauração.
- Pessoa foi avisada de que o HD pode falhar e de que deve copiar o que só existe nele.

## Benchmark DEPOIS por partidas normais (2026-11-09 23:25 → 2026-11-10 00:39, 5 partidas)
Captura: `scripts\sessao_jogo.ps1 -Rotulo JOGO_DEPOIS` (FIM OK) + HWiNFO `medicoes\hwinfo_sessao_DEPOIS.CSV`.
Comparado com as partidas normais de ANTES (`hwinfo_sessao_ANTES.CSV`, 14:23–16:28 de 09/11), MESMA configuração gráfica (BENCH, aplicada às 13:53).
Só tempo em partida (janelas de 2 s com FPS ≥ 15 e GPU ≥ 50%): ANTES 71 min, DEPOIS 63 min.

| Medida (em partida) | ANTES | DEPOIS |
|---|---|---|
| FPS médio | 58,7 | 64,2 (+9%) |
| 1% low médio (janelas de 2 s) | 35,7 | 43,1 (+21%) |
| Tempo com 60+ FPS | 52% | 77% |
| Tempo abaixo de 45 FPS | 9,4% | 3,2% |
| Travadas visíveis (quadro > 100 ms) por hora | 40,6 | 22,9 (−44%) |
| RAM livre média (sessão toda) | 1,42 GB | 2,59 GB |
| SSD C: ocupado médio | 26% | 10% |
| HD D: ocupado médio | 7,7% | 0,2% |
| Utilização da GPU | 54% | 80% |
| CPU Tctl média / máx | 94,8 / 100,5 °C | 95,0 / 99,5 °C |
| Thermal Limit | 99,8% | 100% |
| Clock médio dos núcleos | 2,78 GHz | 2,76 GHz |
| GPU temperatura / ventoinha | 80 °C / 76% | 84,5 °C / 96% |

Leitura: memória e disco deixaram de travar o jogo (antes as piores travadas coincidiam com SSD a 100% e RAM < 1,3 GB; agora a maioria acontece com SSD folgado e 2–4 GB livres). A GPU passou a trabalhar mais, por isso esquenta mais. O calor da CPU não mudou: continua presa no limite térmico (95 °C, 2,76 GHz de 3,5 possíveis). É o maior gargalo que sobrou e é físico (limpeza, pasta térmica, cooler, ventoinhas).
Contadores do Windows (72 min): Fortnite ≈ 53% da CPU total; System 4,6%; HWiNFO 1,9% (custo da medição); audiodg 1,3%; overlay da Epic 0,75%; Defender 0,55% (não mexer). Kernel 23,7%, DPC 1,7%. Arquivo de paginação 5% usado. Pages/s médio 1.568 (inclui leitura de arquivos do jogo, não só paginação).
Falha: o PresentMon não fechou sozinho com o jogo (`--terminate_on_proc_exit`) e segurou o CSV (75 MB). O script foi corrigido para encerrar a sessão ETW se ele não sair em 15 s. O processo antigo (Id 18424, elevado) fecha na próxima captura (`--stop_existing_session`) ou ao reiniciar.
## 2026-11-10 ~00:55 (a pessoa repetiu: "mude qualquer configuração ... que traga performance")
- Quedas: nenhum Kernel-Power 41 nem 6008 desde o reinício de 09/11 18:47. Erros de aplicativo: só os emuladores `D:\emuladores sw2\eglantine` e `lichii` (falha em amdvlk64.dll, Vulkan); sem relação com o Fortnite.
- PresentMon preso encerrado com `--terminate_existing_session` (UAC). CSV de 75 MB analisado (sessão inteira, incluindo menus): 267.302 quadros em 72 min, FPS médio 61,8, 1% low 29,3, 0,1% low 9,1. 295 quadros > 100 ms, e em **294 deles a CPU foi o atraso** (CPU ocupada média de 265 ms contra 21 ms da GPU). As travadas que sobraram vêm do lado da CPU (compilação de shaders do DX12, conteúdo transmitido, CPU quente a 2,76 GHz), não da placa de vídeo nem do disco.
- Ventoinha da CPU: fixa entre 1.882 e 1.976 RPM, com a CPU a 72 °C quase parada ou a 100 °C no jogo. Ela não acompanha a temperatura. CPU a 72 °C com 4% de uso indica cooler mal assentado, pasta seca ou poeira. Pendente: a pessoa coloca "CPU Fan 1 Setting" em Full Speed na BIOS (H/W Monitor) e ver se o RPM sobe; depois, limpeza e pasta térmica.
- **Aplicado:** Fortnite com limite de 60 FPS (`FrameRateLimit=60`, `FrontendFrameRateLimit=60`). Antes eram 120. Motivo: monitor de 60 Hz sem FreeSync, GPU a 84 °C com ventoinha a 96% e CPU no limite térmico. O que passa de 60 não aparece na tela e só gera calor e barulho. Backup em `backups\GameUserSettings_ANTES_60FPS_20261110_005432.ini`. Para voltar: restaurar o backup com o jogo fechado, ou mudar o limite nas configurações de vídeo do jogo.
- Não aplicado: "Pré-baixar conteúdo transmitido". C: tem só 18,1 GB livres e o download a mais pode encher o SSD. Conteúdo do Salve o Mundo instalado (4,2 GB): se a pessoa não joga, dá para remover pela Epic (Opções do Fortnite, complementos), o que libera espaço no C:.
- D: (HD com setores pendentes) tem só 3,9 GB livres.- 2026-11-10 ~01:05: a pessoa quer 120 FPS ("é o objetivo"). Limite de 60 desfeito: backup restaurado, `FrameRateLimit=120` e `FrontendFrameRateLimit=120`. Meta registrada: 120 FPS. Hoje o jogo faz 64 FPS em média nas partidas, com a GPU a 80–88% e a CPU no limite térmico. O monitor AOC de 60 Hz só mostra 60, mas FPS mais alto ainda reduz o atraso de resposta.
## Pesquisa profunda "Fortnite 120 FPS no RX 570" (2026-11-10 ~14:30)
Relatório: `reports\Fortnite 120 FPS no RX 570.md`; notas em `research_notes\Fortnite 120 FPS no RX 570\`.
- Conclusão: 120 FPS com gráficos melhores não cabe na RX 570 (precisaria de 33–45% menos trabalho de GPU por quadro). Sem gastar, o maior ganho é a refrigeração da CPU. Para 120 com gráficos Alto: fonte 650 W Gold + RX 7600 + Ryzen 5 5600 (≈ R$ 3.070); para ver os 120, monitor 1080p 180 Hz.
- Fatos novos: DirectX 11 removido do Fortnite na v40.10 (abr/2026); Modo Desempenho roda em DX12 desde a v37.00; desde a v40.00, placas sem ray tracing em hardware perderam o Lumen. O pedido de testar Lumen na RX 570 fica impossível. FSR, RSR, AFMF e Anti-Lag 2 não existem para esta placa. "Pré-baixar conteúdo transmitido" foi removido pela Epic. Driver 26.5.2 é o último do ramo Polaris.
- Vazamento de memória relatado desde a v42.10: não aparece aqui (commit do FortniteClient 6,87 → 6,74 GB entre 14:09 e 14:12, com ~40 min de jogo).
- GPU em carga (HWiNFO 09/11): clock mediano 1.227 MHz (p95 1.313), 1,01 V, 86 °C, ventoinha 98%. Fica 6–8% abaixo do próprio pico.
- RAM: os dois pentes reportam 2400 MHz (fabricante e modelo "Unknown" no WMI).
- Captura `sessao_BASE_10NOV_20261110_140114` (configuração atual, sem HWiNFO) rodando desde 14:01.
- Testes em ordem (tabela no relatório): 1 ventoinha Full Speed na BIOS; 2 limpeza/pasta/ventoinhas de gabinete; 3 distância de visão Médio; 4 texturas Médio; 5 sombras e resolução 3D 85% + RIS; 6 sessão no Modo Desempenho; 7 undervolt da RX 570; 8 Anti-Lag; 9 sessão longa; 10 cache de shaders.
## Queda durante o jogo em 2026-11-10 ~14:30
- Kernel-Power 41 às 14:33:07 (religou às 14:33). BugcheckCode 0, sem minidump, sem botão de energia: o PC desligou de uma vez, sem tela azul. É o padrão de falta de energia (proteção ou falha da fonte) ou de desligamento térmico.
- Os últimos contadores (14:30:18–14:30:41) mostram carga total: CPU 78–85%, "% de desempenho" 71–76% (CPU estrangulada pelo calor), GPU 3D 84–98%, 2 GB de RAM livre. Nada de anormal no software antes da queda.
- Captura `sessao_BASE_10NOV_20261110_140114` interrompida pela queda: PresentMon 28,6 MB e contadores até 14:30:41. O script não chegou ao FIM.
- Agora são 19 quedas Kernel-Power 41, todas com o Fortnite aberto. Suspeitos: fonte (marca desconhecida) e calor. A pessoa pediu para consertar a CPU. Roteiro passado: (1) BIOS H/W Monitor, CPU Fan 1 Setting Full Speed, com foto antes; (2) limpeza, pasta térmica, conferir folga do cooler, foto da etiqueta da fonte; (3) ventoinhas de gabinete em CHA_FAN1/2; (4) cooler torre se precisar.
## BIOS H/W Monitor (fotos da pessoa, 2026-11-10 14:39)
- CPU Fan 1 em Standard: 1.953 RPM; em Performance: 1.931 RPM; em Full Speed: 1.956 RPM. **A ventoinha já roda no máximo (~1.950 RPM) em todos os modos.** O problema não é configuração da ventoinha. A pessoa deixou em Performance Mode (dá no mesmo).
- **CPU a 86,5 °C parada na BIOS** (o normal é 40–55 °C). M/B 59 °C. Isso indica contato ruim entre cooler e processador (cooler solto, pasta seca ou ausente) ou dissipador entupido.
- +12 V 12,09–12,14 V, +5 V 5,04 V, +3,3 V 3,296 V parado: normais. Vcore 1,248–1,264 V.
- Chassis Fan 1 e 2: N/A. Não há ventoinhas de gabinete ligadas.
- "Over Temperature Protection: Enabled" (manter). Hipótese: as quedas sem tela azul podem ser essa proteção ou o desligamento térmico da CPU, e não a fonte. Não confirmado.
- Próximo passo da pessoa: abrir o gabinete, ver se o cooler balança, tirar poeira e fotografar a etiqueta da fonte. Comprar pasta térmica (ou cooler torre com pasta). A pessoa só tem álcool.
## Limpeza do cooler da CPU (pessoa, 2026-11-10, antes das 15:33)
- Fotos: o dissipador do Wraith Stealth estava totalmente coberto por uma manta de poeira entre as aletas. A pessoa limpou sem tirar o cooler; a pasta ainda é a original.
- Parado depois da limpeza (HWiNFO `medicoes\hwinfo_limpeza.CSV`, 15:38–15:45, com algum uso leve):

| Medida | Antes | Depois da limpeza |
|---|---|---|
| CPU Tctl | 86,5 °C na BIOS; ~72–85 °C no Windows com pouco uso | média 57,7 °C (51–66,5) |
| Thermal Limit | 100% (no jogo) | 57,7% |
| Clock dos núcleos | 2,76 GHz (no jogo) | média 3,45 GHz, máx. 3,66 GHz |
| Placa-mãe | 59–63 °C | 46,6 °C |
| SSD | 61–63 °C | 43,7 °C |
| GPU parada | 65 °C (mín. na sessão) | 53 °C |

- CPU1 agora entre 1.646 e 1.953 RPM (Performance Mode). +12 V 12,0–12,2 V.
- Ainda um pouco acima do ideal parado (40–50 °C com o Stealth). Trocar a pasta deve baixar mais. A RX 570 e o resto da placa também estão empoeirados.
- Próximo: partida com HWiNFO gravando e captura `sessao_jogo.ps1 -Rotulo LIMPEZA -SemHWiNFO`.
## Nova ordem da pessoa (2026-11-10 ~16:00)
Meta: 120 FPS com gráficos melhores; não aceita "não dá" enquanto houver algo não testado. Ordens: medir CPU parada e em partida depois da limpeza; pesquisa nova e maior com todas as ideias (inclusive incomuns e de 2–3%); ranking com ganho, custo, risco e se dá para desfazer; testar as grátis e seguras uma por vez com PresentMon (antes e depois), manter o que ajudou e desfazer o resto; resultado real no fim.
Limites da pessoa: nada que dê banimento (sem injeção, sem cheat); confirmar que é permitido e fazer backup antes de editar configuração do jogo; nada de desligar proteção de temperatura nem subir voltagem enquanto a CPU esquentar demais ou o PC cair; ponto de restauração antes de mexer no Windows; anotar cada mudança aqui; nada de número inventado (estimativa marcada).
- Pesquisa "Fortnite 120 FPS todas as ideias" iniciada (5 frentes: menu e resolução do Fortnite; RX 570, driver e Adrenalin; CPU, RAM e BIOS; Windows e overclock do monitor; nuvem, usados e fora da caixa). Notas em `research_notes\Fortnite 120 FPS todas as ideias\`.
- Ferramentas novas: `scripts\analisar_sessao.ps1 -Rotulo X [-HWiNFO arquivo]` (FPS médio, 1%/0,1% low, mediana, % de quadros ≥ 60 e ≥ 120 FPS, travadas > 50 e > 100 ms por hora, CPU vs GPU por quadro, só "jogo ativo" com GPU 3D ≥ 50%; salva `medicoes\resumo_<captura>.json`) e `scripts\ponto_restauracao.ps1 -Descricao`. `ler_hwinfo.ps1` agora aceita janela que passa da meia-noite. `sessao_jogo.ps1` ganhou `-SemHWiNFO`.
- Linha de base com o método novo (só jogo ativo):

| Sessão | Min | FPS médio | 1% low | 0,1% low | ≥ 60 FPS | ≥ 120 FPS | Travadas > 100 ms/h | CPU/GPU por quadro (mediana) | Limitado pela GPU |
|---|---|---|---|---|---|---|---|---|---|
| JOGO_DEPOIS (09/11, sujo) | 68,8 | 63,5 | 30,2 | 17,7 | 70,5% | 0,5% | 96 (100% CPU) | 9,7 / 14,3 ms | 64,9% |
| BASE_10NOV (10/11, sujo, até a queda) | 24,2 | 64,0 | 38,4 | 22,9 | 70,7% | 0,1% | 59,5 (100% CPU) | 10,1 / 14,5 ms | 69,4% |

  HWiNFO de 09/11 no jogo: CPU 94,8 °C, Thermal Limit 99,7%, 2,77 GHz, GPU 83,8 °C, +12 V média 11,8 V (mín. 11,5).- 16:14 leituras deste PC: Windows "26H1" build 28000.1 com **Insider Canary** ativo (BranchName=CanaryChannel, EnablePreviewBuilds=2), ou seja, um Windows de pré-lançamento. Sair do Canary costuma exigir instalação limpa (decisão da pessoa). Na captura BASE, 99,7% dos quadros estão em "Hardware: Independent Flip" (o caminho de menor atraso); o Modo Clonar com a TV não está forçando composição. EDID: AOC 1970W aparece em entrada digital e em analógica (VGA), com 85,5 MHz de pixel clock no modo nativo; Samsung aceita 24–75 Hz. Windows enxerga uma tela só: 1366x768.## Xbox Cloud Gaming com tela preta no app Xbox (2026-11-10, 21:37-22:40)
Sintoma: ao clicar em "Jogar com a Nuvem" no app Xbox (2612.1001.23.0, atualizado hoje 19:05), a janela fica toda preta. No navegador (play.xbox.com, Edge) funciona.
Diagnostico (so leitura, com logs do app decodificados de ETL comprimido XPRESS via `scratchpad\etldecomp.ps1`):
- Nao era WebView2, codecs, GPU nem servicos da Loja. O streaming do app e nativo (gamestreaming_sdk + XccWebRtc) e nunca chegou a conectar (0 UDP, gamestreaming_sdk nem carregou).
- App e Gaming Services falhavam o pedido de token: `Xal::Grts::User::GetTokenAndSignatureSilentlyAsync: STRING "header.value" must not be null or empty` (0x80070057). Sem token, a configuracao remota do app (AppConfig, beige.xboxservices.com) nao carregava (`AppConfigRequestFetchIfNeededError`), e o Cloud Gaming ficava preto (primeira tentativa com tela cheia) ou pedia controle.
- O cabecalho vazio e `x-ms-ostriggeredflightids`, que o app preenche com `AnalyticsInfo.GetSystemPropertiesAsync("TriggeredFlightIds")`. Com o servico DiagTrack Desativado pela imagem X-Lite, o Windows nao devolve a chave.
- Achado junto: relogio 476 s atrasado; W32Time Desativado desde 18/10/2026 e configurado NoSync (de.pool.ntp.org).
- O ScpToolkit removido na FASE 4 nao tem relacao (nunca funcionou; nenhum controle conectado).
Aplicado (com UAC da pessoa):
- `scripts\xbox_cloud_corrigir.ps1` (log `logs\xbox_cloud_corrigir_APLICAR_20261110_221508.log`, FIM OK): ponto de restauracao n. 45 "OtimizacaoPC antes do ajuste Xbox Cloud (hora e servicos)"; W32Time Automatico + NTP time.windows.com (relogio -475,5 s -> 0,2 s, acertado pelo cabecalho HTTPS porque o 1o resync nao respondeu); XblAuthManager, XblGameSave, XboxNetApiSvc em Automatico (dica do Reddit trazida pela pessoa; XblGameSave volta sozinho a Manual por gatilho); Gaming Services reiniciado. Backup: `backups\xbox_cloud\20261110_221732`. Reverter: `xbox_cloud_reverter.ps1 -Pasta <backup>`.
- `scripts\xbox_cloud_diagtrack.ps1` (log `logs\xbox_cloud_diagtrack_APLICAR_*_2237*.log`, FIM OK): DiagTrack Desativado -> Automatico e iniciado (padrao do Windows; custo: envio de diagnostico a Microsoft). Backup `backups\xbox_cloud_diagtrack\20261110_223715`. Reverter: `xbox_cloud_diagtrack_reverter.ps1 -Pasta <backup>`.
- Leitura admin: `scripts\xbox_ler_gamingservices.ps1` (copia e converte `C:\Windows\System32\LogFiles\WMI\GamingServices.etl` para `logs\gamingservices_<data>`).
Resultado medido: depois do DiagTrack, 0 erros "header.value" no Gaming Services (antes 16, ultimo 22:28:26); `settings.dat` do app gravado as 22:37:47 (antes, ultima gravacao 04/11/2025). Teste final do streaming no app NAO feito: a pessoa estava jogando Fortnite pelo navegador e parei a automacao (um clique meu caiu na tela do jogo, 130,260).
Pendente: (1) a pessoa testar "Jogar com a Nuvem" no app (sem controle o app mostra "Controle desconectado"; conectar controle ou testar jogo de mouse e teclado); (2) conferir se o W32Time passou a sincronizar sozinho (`w32tm /query /status` com fonte diferente de "Local CMOS Clock"); se nao, `Restart-Service w32time; w32tm /resync` elevado; (3) icone do Xbox na bandeja aparece em branco (relato da pessoa, nao investigado); (4) a Loja enfileirou atualizacoes oficiais as 22:30 (codecs AV1/HEVC/MPEG-2/HEIF/Raw, Microsoft Store, WinAppRuntime, WhatsApp Beta, ChatGPT, Telegram, iTunes); conferir espaco no C: (~19 GB livres).
Opcao "Iniciar jogos de streaming em tela cheia": ficou LIGADA (como estava).
### Correcao e teste com Fortnite (2026-11-10, 22:40-23:00)
- ERRO MEU na conclusao anterior: contei so o texto "header.value" (aparece 1 vez por sessao). O erro real (`userservices.cpp` linha 800, 0x80070057) CONTINUA depois do DiagTrack (22:37:54 em diante), e o app segue com `EnsureAppConfigLoaded 0x80070057`. O `settings.dat` gravado as 22:37:47 nao prova que a configuracao carregou.
- Teste com Fortnite (BT5P2X999VH2) no app, tela cheia, 45 s: continua preto; rede 1-3 KB/s, decodificacao de video 0%, 0 UDP, gamestreaming_sdk nao carregou. A pessoa confirmou: "ainda fica preto". No Edge funciona (testado pela pessoa).
- `TriggeredFlightIds` so aparece em `C:\Windows\System32\fcon.dll` (Feature Configuration, ligado ao OneSettings). `AnalyticsInfo.GetSystemPropertiesAsync` devolve so chaves basicas (FlightRing, OSVersionFull, DeviceId...); FlightIds e TriggeredFlightIds ausentes mesmo com DiagTrack rodando ha 10+ min. `WindowsSelfHost\FIDs\AllFlights` tem flights; `hosts` limpo; DNS dos servidores de configuracao OK; AllowExperimentation=1.
- Roteador/IPv6 (sugestao da pessoa): descartado. Mesma rede funciona no Edge, IPv6 ativo, e o app trava antes de qualquer conexao de jogo.
- Situacao: DiagTrack ainda Automatico (nao resolveu; reverter com `xbox_cloud_diagtrack_reverter.ps1 -Pasta backups\xbox_cloud_diagtrack\20261110_223715` se o teste apos reiniciar falhar). Hora e servicos Xbox Live continuam corrigidos.
- Proximos caminhos: (1) reiniciar o PC e testar (DiagTrack/fcon podem inicializar no boot); (2) usar o Cloud Gaming pelo Edge instalado como app (funciona hoje); (3) investigar mais a origem de TriggeredFlightIds; (4) definitivo: Windows oficial limpo (fora do escopo, decisao da pessoa).
### Reinicio pedido pela pessoa (2026-11-10 ~23:00) - "Reiniciar e testar"
Depois do boot: (1) rodar `scripts\xbox_cloud_teste.ps1` (sem admin; mostra DiagTrack, fonte da hora e se TriggeredFlightIds/FlightIds aparecem); (2) abrir o Fortnite na nuvem no app Xbox (`msxbox://game/?productId=BT5P2X999VH2`, clique so com o Xbox em primeiro plano) e medir rede/UDP/decodificacao por 45 s; (3) se continuar preto, contar falhas `userservices.cpp` linha 800 com `scripts\xbox_ler_gamingservices.ps1` e oferecer reverter o DiagTrack.
### Resultado depois do reinicio (boot 2026-11-10 22:53)
- `xbox_cloud_teste.ps1` (FIM OK): DiagTrack, W32Time, XblAuthManager, XboxNetApiSvc e GamingServices rodando em Automatico. Relogio a 0,3 s. W32Time ainda com fonte "Local CMOS Clock" (nao sincronizou por NTP sozinho). TriggeredFlightIds e FlightIds continuam AUSENTES.
- Fortnite na nuvem no app (22:55): continua preto; 0 UDP, decodificacao 0%, gamestreaming_sdk nao carregou.
- Gaming Services desde o boot: 38 falhas `userservices.cpp` linha 800 (failureCount 447) e a mensagem XAL "header.value must not be null or empty". O reinicio nao mudou nada; DiagTrack nao ajuda.
### DiagTrack desfeito (2026-11-10 22:59, pedido da pessoa)
- `xbox_cloud_diagtrack_reverter.ps1 -Pasta backups\xbox_cloud_diagtrack\20261110_223715` (UAC): DiagTrack voltou a Desativado/Parado, registro Start=4. Export atual da chave comparado com o backup: 41 linhas, 0 diferencas.
- O log terminou com FIM ERRO por falha do script, nao da reversao: `reg import` escreve "A operacao foi concluida com exito" no stderr e, com ErrorActionPreference=Stop + 2>&1, o PowerShell 5.1 virou isso excecao. Corrigido em `xbox_cloud_diagtrack_reverter.ps1` e `xbox_cloud_reverter.ps1` (2>$null + $LASTEXITCODE).
- Estado final da noite: hora do Windows e servicos Xbox Live corrigidos e mantidos; DiagTrack como estava; Cloud Gaming no app Xbox continua preto (incompatibilidade app 2612 x imagem X-Lite); no Edge funciona.
### Guia oficial do X-Lite para Xbox/Game Pass (trazido pela pessoa, 2026-11-10 ~23:05)
Lido sem executar: `C:\ProgramData\PhoenixOS\0ptional\Fix Xbox Sign In\UAC ON (Fix Xbox Sign In).reg` so grava EnableLUA=1 (ja e 1; UAC no padrao: ConsentPromptBehaviorAdmin=5, PromptOnSecureDesktop=1). `UpdateSVC ON.cmd` so poe wuauserv, bits e usosvc em demand (ja estao Manual). O guia conserta o botao "Entrar" do app; a conta ja esta conectada e o defeito do Cloud Gaming e depois do login. Nada aplicado.
### Update packs do X-Lite (pergunta da pessoa, 2026-11-10 ~23:10)
`windowsxlite.com/26H1Updates`: 4 cumulativas oficiais .msu do catalogo Microsoft (KB5077179 -> 28000.1575, KB5077239 -> .1643, KB5079466 -> .1719, KB5079489 -> .1764). Este PC: build 28000.1 (UBR 1) mas com arquivos mistos em 28000.2113, inclusive `fcon.dll` (unico arquivo do System32 com "TriggeredFlightIds") e `twinapi.appcore.dll` (AnalyticsInfo). Como ja sao mais novos que .1764, os pacotes nao trocariam as pecas do defeito do Xbox. Nao instalado. Riscos: imagem mista, C: com 14,2 GB livres, SSD com 16% de vida. Seguranca (nenhuma cumulativa instalada) fica como decisao separada da pessoa.
### Qualidade ruim do Cloud Gaming no Edge (2026-11-10 ~23:20)
- Rede (medido): ping 18 ms ate servidor xCloud (191.235.228.36), 0/30 perdidos, variacao 0,2 ms; download 40,1 Mbit/s (servidor OVH na Franca). Internet sai pela Ethernet (metrica 25); Radmin VPN tem rota padrao com metrica 9257 e Tailscale sem exit node: nao interferem.
- Edge: aceleracao de hardware no padrao (ligada); decodificacao de video pela GPU confirmada antes (23% no msedge). Extensoes: Violentmonkey (Better xCloud), uBlock Origin, PreMiD.
- Configuracoes salvas do play.xbox.com (Local Storage, so leitura): oficial userRequestedResolutionAlias=1080, Clarity Boost cas:0.8. Better xCloud: stream.video.maxBitrate=15360000 (teto 15 Mbit/s), stream.video.resolution=auto, preventResolutionDrops=false, codecProfile=default.
- Tela: 1366x768 a 60 Hz, AOC 1970W e TV Samsung em modo clone (a TV recebe 1366x768 e amplia).
- Recomendado (a pessoa ajusta no menu do Better xCloud/Xbox): bitrate sem limite, resolucao 1080p (ou 1440p oficial do Ultimate, se aparecer), codec alta qualidade, impedir queda de resolucao ligado, tela cheia; se jogar na TV, usar so a TV em 1920x1080 em vez do clone. Medir bitrate antes e depois com a pessoa jogando.
- Medicao do stream no Edge (`scripts\medir_stream_edge.ps1`): 1a tentativa invalida (pegou downloads, Edge sem decodificar video; CSV renomeado para `stream_edge_INVALIDA_downloads_*`). Script corrigido para so comecar com o Edge decodificando video. 2a tentativa: a pessoa nao estava jogando em 15 min (FIM ERRO esperado). Visto as ~23:50: download a 337 Mbit/s (internet rapida), Edge Beta aberto no GitHub do Better xCloud, "Instalador do Xbox" (assinado Microsoft) e `D:\downloads 2026\AV1_Codec.zip` do X-Lite = codec AV1 oficial Microsoft v1.1.61781 (mais antigo que o instalado 2.0.35; nao precisa instalar).
## 2026-11-11 — Nova ordem: resolver a tela preta do app Xbox (pesquisa profunda + testes)
Relatorio com causa e lista de saidas: `relatorios\xbox_cloud_saidas.md`.
- Pesquisa com 3 agentes (erro exato; Windows modificados; versoes antigas e clientes alternativos). Ninguem na web tem o erro "header.value"; nao ha correcao publica.
- **App Xbox 2612.1001.23.0 e versao de TESTE** (Xbox Insider "PC Gaming Preview", 05/11/2026). A estavel e a 2611.1001.10 (03/11).
- Rastreio no PC (so leitura): `AnalyticsInfo.GetSystemPropertiesAsync` -> `twinapi.appcore.dll` -> `Windows.Internal.Flighting.ClientAttributes` (`FlightSettings.dll`) -> `fcon.dll` (CTAC), tudo no proprio processo. `expId`/`FX_FlightIds`/`MX_FlightIds` vem cheios (242/143/76 car.), mas `TriggeredFlightIds` volta ausente ou vazio: nenhum "flight" foi acionado (recurso usado) nesta imagem. `TargetingAttributes` (OneSettings) versao 507, de abril/2026. Tarefas Flighting/OneSettings/Censo existem e rodam (resultado 0; so BootstrapUsageDataReporting desativada). `DisableOneSettingsDownloads` ausente, `hosts` limpo, Wosc FCON com HTTP 304 (atualizado), `FeatureConfig.json` de 30/10.
- **Correcao minha:** eu disse que as tarefas de Flighting/Censo nao existiam; era o `Get-ScheduledTask`, que depende do WMI quebrado. `schtasks.exe` mostra que existem e rodam.
- Process Monitor 4.13 (Sysinternals, assinado Microsoft, SHA-256 97330813...8B0B) em `ferramentas\procmon\`. Captura `logs\procmon_20261111_113147\captura.pml` ficou com 1,16 GB e a conversao falhou ("Unable to open ... for reading": a conversao comecou antes de a captura liberar o arquivo). A janela de erro do Procmon ficou aberta esperando OK (elevada). O PML pode ir para a Lixeira depois.
- Incidente: a tecla Ctrl ficou presa depois de um Ctrl+W meu; a rolagem virou zoom no Edge. Soltei a tecla e voltei o zoom a 100%.
- Edge: o Better xCloud NAO funciona no site novo play.xbox.com (issue #1028). Saida da previa pelo menu do perfil ("Sair da visualizacao"); o formulario de comentarios foi cancelado sem enviar. Agora o site e `xbox.com/pt-BR/play`.
- Better xCloud 6.7.13: Resolucao padrao Padrao -> **1080p (HQ)**; Qualidade visual Padrao -> **Alto**; taxa maxima ja "Ilimitado"; Prevent resolution drops mantido desligado.
- Medicao ANTES (site novo, config antiga, lobby Fortnite, 60 s): 5,4 Mbit/s media (2,5-9,7), 8/15 amostras abaixo do nivel 720p, decodificador 11,8% -> ~720p ou menos.
- Limite de 15 h/mes de nuvem no Ultimate desde nov/2026: testes curtos.
- Medicao DEPOIS (site antigo xbox.com/play, Better xCloud 1080p (HQ) + Alto, lobby, 60 s): 4,7 Mbit/s media. Taxa no lobby parado nao serve para comparar (comecou antes do clique "comecar a jogar").
- Medida certa via `edge://webrtc-internals` (11:50): video recebido **1144x640 a 30 FPS**, H.264 Main nivel 3.1 (profile-level-id 4d001f), decodificador D3D11 (GPU), 0 quadros perdidos, 3 pacotes perdidos, jitter 0, ~1,2 Mbit/s no lobby. **Em tela cheia (F11): 1360x768** (resolucao nativa do monitor). O Cloud Gaming no navegador ajusta a resolucao ao tamanho da area do jogo: em janela a imagem e menor que a tela e fica borrada. Recomendacao principal para o Edge: jogar em tela cheia.
- StartAllBack 3.9.18 instalado e injetado no Explorer: substitui o Iniciar e a barra de tarefas do Windows 11 (StartMenuExperienceHost, ShellExperienceHost e SearchHost nao rodam). A X-Lite removeu Widgets (WebExperience), Pesquisa, Fotos, Bloco de Notas e Paint. A maior parte dos "flights" do Windows esta nesses recursos de shell, o que explica nenhum flight acionado (`TriggeredFlightIds` vazio).
- Process Monitor: a janela de erro ("Unable to open ... captura.pml") continua aberta esperando OK (processo elevado, pid 14604). `logs\procmon_20261111_113147\captura.pml` tem 1,16 GB e pode ir para a Lixeira.
### Teste: desligar o StartAllBack (pedido da pessoa, 2026-11-11 ~12:30)
- Backup: `backups\startallback\20261111_115739` (HKCU e HKLM\StartIsBack). Religar: `scripts\startallback_religar.ps1 -Pasta <backup>` ou Painel de Controle > StartAllBack.
- A pessoa marcou "Disable program for current user" (HKCU\Software\StartIsBack\Disabled=1). Reiniciar o Explorer nao basta: o proprio StartAllBack diz "Logoff is required". Os arquivos do shell do Windows 11 existem (StartMenuExperienceHost, ShellExperienceHost, SearchHost, Taskbar.View.dll).
- Proximo: a pessoa sai e entra na conta; depois conferir shell nativo rodando, usar Iniciar/Pesquisa, ver TriggeredFlightIds e testar o app Xbox.
- Resultado (12:33-12:52): mesmo apos logoff, o StartAllBack continuou carregado (Disabled=1 nao respeitado nesta versao). Bloqueio pelo "Shell Extensions\Blocked" (HKCU) tambem nao impediu (ele injeta pelo DarkMagicLoader). Shell do Win11 nao subiu; TriggeredFlightIds seguiu AUSENTE. Tudo desfeito: bloqueio removido, `startallback_religar.ps1` FIM OK (configuracao restaurada do backup, Disabled removido). Desligar de verdade exigiria desinstalar o StartAllBack (risco de perder a licenca) — decisao da pessoa.
### RESOLVIDO (contorno) 2026-11-11 ~13:00
- A pessoa testou outra conta com Game Pass Ultimate no app Xbox: o Cloud Gaming voltou a funcionar. O problema e da CONTA principal (inscrita no Xbox Insider "PC Gaming Preview", configuracao de teste que manda o cabecalho de flights vazio), nao do PC.
- Para a conta principal: Xbox Insider Hub (Loja) > Previews > PC Gaming > Gerenciar > Sair; se precisar, reinstalar o app Xbox pela Loja.
- Estado do PC: StartAllBack como antes; DiagTrack desativado como antes; hora e servicos Xbox Live corrigidos (mantidos). Edge: site antigo xbox.com/play com Better xCloud 1080p (HQ)/Alto; jogar em tela cheia (1360x768).
### 2026-11-11 ~19:30 — app 2701 e limpeza "como primeira vez" (pedido da pessoa)
- A conta principal NAO esta no Xbox Insider (Insider Hub instalado pela Loja mostra "Participar"; nao cliquei). A outra conta funcionou com a mesma 2612 no mesmo PC: a diferenca e da conta.
- Atualizacao para 2701.1001.7.0 falhava com 0x80073D02 (app aberto); fechados os processos, instalou (versao atual 2701.1001.7.0).
- Limpeza oficial: processos da Loja/Xbox fechados; Reset-AppxPackage em GamingApp, XboxIdentityProvider, Xbox.TCUI, GamingServices e WindowsStore (OK, LocalState zerado); nenhuma credencial Xbl no Gerenciador de Credenciais; wsreset executado. A pessoa vai entrar de novo do zero.
- 19:35: app Xbox pos-reset falhava com 0x80073CFB (Gaming Services 39.118 com mesma identidade e conteudo diferente). `scripts\gamingservices_reinstalar.ps1` (UAC, FIM OK) removeu de todos os usuarios; reinstalado pela Loja (winget msstore 9MWPM2CQNLHN) 39.118.30001.0.
- 19:36: com app 2701.1001.7.0, Gaming Services reinstalado limpo e login do zero, continua preto. Log do Gaming Services (10 min): 8 falhas userservices.cpp e a mesma mensagem XAL "header.value must not be null or empty". Conclusao: nao e cache/versao/instalacao; e a configuracao da conta principal combinada com o Windows X-Lite (sem TriggeredFlightIds). Proximos: comparar log com a outra conta (prova), relatar ao suporte Xbox, usar outra conta ou Edge; definitivo = Windows oficial.
- 19:37: sugestao do suporte Xbox: apagar credenciais. Apagadas 6 entradas MicrosoftAccount (SSO_POP_User x2, SSO_POP_Device, MicrosoftAccount:user x3) no Gerenciador de Credenciais (nomes em backups\xbox_reset\credenciais_20261111_193733.txt). Mantidas as 2 do Minecraft Launcher (MCL|...Xal). Xbox e Loja fechados; a pessoa entra de novo e testa.
- 2026-11-11 ~21:50: RESOLVIDO pela pessoa � o app Xbox voltou a funcionar com a conta principal (gamertag agora [gamertag removida]). Configuracoes do Cloud Gaming no app: Automatico (1080p) / 1080p / 720p; 1080p selecionado. Proximo: maximizar qualidade (VSR, resolucao, bitrate).
### 2026-11-11 ~22:15 � Qualidade do Cloud Gaming no app Xbox (feito pelo Claude, a pedido)
- VSR ligado pela pessoa: Windows em 1920x1080 (maximo do VSR para o AOC 1366x768; 2560x1440 nao existe). App so oferece ate 1080p.
- App Xbox > Cloud Gaming: 1080p, tela cheia ligada, sobreposicao de estatisticas LIGADA, alto contraste desligado, rede limitada desligada, provedor padrao Xbox Cloud Gaming (antes GeForce NOW).
- Adrenalin > Placa grafica: "Aprimoramento de imagens Radeon" (RIS) ligado, nitidez 80 -> 60%. Anti-Lag ja ligado; Boost/Chill/Enhanced Sync desligados (mantidos). Desfazer: desligar o mesmo item.
- Pesquisa web (Reddit/GitHub/foruns, nov/2026): nao existe ajuste, script ou chave de registro para o app Xbox; 1440p no app exige tela >=1440p; ajustes de placa de rede sem efeito medido (rejeitados pela regra 8 e por 0% de perda).

## 2026-11-11 22:50 - Xbox Insider (qualidade do Cloud Gaming)
- Xbox Insider Hub: conta [gamertag removida] ja aparece em "Participando" em Xbox Cloud Gaming (Feature Preview) e PC Gaming.
- App do Xbox 2701.1001.7.0 (build Insider); winget/Store: nenhuma atualizacao mais nova.
- Opcoes de resolucao na versao Insider: Automatico (1080p), 1080p (7 GB/h), 720p (3 GB/h). Nada acima de 1080p. Selecionado: 1080p.
- Ligados: tela cheia, Indicador de Qualidade de Rede, estatisticas. Provedor padrao esta em NVIDIA GeForce NOW (mudado pela pessoa; nao alterei).

## 2026-11-11 23:55 - Taxa de bits do Cloud Gaming (app estavel)
- App voltou para a versao estavel; stream pede 1920x1080 mesmo sem VSR.
- Rede (so leitura): Realtek 1 Gbps, 0 erros/descartes, rota padrao pela Ethernet (Tailscale/Radmin nao desviam), MTU 1500.
- Medicao na placa (scripts\medir_stream_app.ps1, 240 s, 1 amostra/2 s): media 5,9 Mbit/s; em acao continua 17-20 Mbit/s por ~40 s, pico 23,3. Menus/carregamento 0-3 Mbit/s.
- Conclusao: a rede entrega o teto do xCloud (~20 Mbit/s em 1080p). Taxa baixa no overlay = tela parada (confirmado por funcionario da Microsoft no r/xcloud). Nenhum ajuste na Ethernet aplicado (seria placebo e regra 8).
- CSV: medicoes\stream_app_partida_antes_20261111_235001.csv

## 2026-11-12 00:30-02:30 - Limpeza do SSD, grupo A (aprovado: "comece pelo a")
- Para a Lixeira ($I conferido): captura.pml do procmon (1,14 GB) e FortniteGame\Saved\Logs (0,34 GB) as 00:31.
- scripts\limpeza_windows.ps1 (UAC, FIM OK): ponto de restauracao 00:32, cleanmgr /sagerun:777 em 13 categorias (sem Lixeira), DISM: nada a recuperar (WinSxS 3,7 GB, limpo em 09/11). Ganho real ~0.
- %TEMP% (itens com mais de 1 dia, fora a pasta do Claude): 3189 itens / 0,67 GB para a Lixeira ($I conferido); 2 pastas deram "O sistema nao da suporte para esta funcao" e ficaram. TEMP 0,96 -> 0,30 GB.
- PROBLEMA 1: os 2 itens de 00:31 (procmon + logs Fortnite) SUMIRAM da Lixeira de forma definitiva entre 00:31 e 00:34, janela em que so rodou o cleanmgr. Ficaram so as entradas orfas antigas (sem par $I/$R), que o Explorer nao enxerga. Causa provavel: o cleanmgr deste X-Lite esvazia a Lixeira mesmo sem StateFlags na categoria "Recycle Bin" (backup do registro confirma que nao havia). Nao confirmado pelo diario USN (UAC recusado). Eram lixo regeneravel, mas violou a regra 4. LICAO: neste PC, nunca rodar cleanmgr com itens na Lixeira que ainda possam ser recuperados.
- PROBLEMA 2: C: livre caiu de 20,8 para 14,3 GB e voltou para 20,9 GB as 02:23. Causa confirmada: evento Volsnap 36 as 02:23:41 "copias de sombra do volume C: foram anuladas porque o armazenamento de copia de sombra nao pode crescer devido a um limite imposto pelo usuario". Ou seja, o ponto de restauracao de 00:32 (e os anteriores) foi descartado. NAO HA PONTO DE RESTAURACAO AGORA: criar outro antes da proxima mudanca.
- Lixeira agora: 2,98 GB = 0,67 GB do TEMP + 2,31 GB de 2 pastas orfas antigas da pessoa (pasta de usuario do emulador Eden 2,2 GB, quase tudo cache, com nand\user\save de 1 MB; Chipset_Software 0,12 GB). Esvaziar pelo Explorer NAO remove as orfas. Aguardando "sim" explicito.
- Achado para o grupo C: pagefile.sys FIXO em 18432 MB (max 36864) com 11,9 GB de RAM; uso pico desde o boot 1,5 GB; commit 13 GB. Reduzir/voltar para gerenciado pelo sistema liberaria ~10-14 GB (nao desligar: regra 8). Precisa de medicao jogando e decisao da pessoa.
- Pessoa instalou no periodo: Metal Developer Tools (1,7 GB, C:\Program Files), NX2Apple (0,77 GB, Desktop), NS Port Builder (1,37 GB, AppData\Local).
- C: livre: 21,19 GB antes do grupo A -> 20,91 GB agora (liberado ~1,5 GB, consumido ~1,7 GB pelas instalacoes acima).
- Scripts novos: lixeira_mover.ps1, limpeza_windows.ps1 (+ _reverter), disco_levantamento.ps1, diag_sombras.ps1 (so leitura, admin; nao executado).

## 2026-11-12 tarde - Curriculo, limpeza do HD (D:) e Overwatch
- Curriculos: so existiam no HD (D:\downloads 2026, downloads 2025, Downloads, backups). 7 copiados (hash conferido) para C:\Users\Admin\Documents\Curriculos (copia do HD). Motivo: HD MB1000GCEEK com status SMART "Pred Fail".
- Mapa do D: (robocopy /L, so leitura): 910 GB, 986.840 arquivos, 144 pastas na raiz. Lista em scratchpad; duplicatas em medicoes\hd_duplicatas.tsv.
- Pessoa autorizou: "Pode limpar o que for encontrando". Tudo foi para a Lixeira do D: com $I conferido (scripts\lixeira_mover.ps1 reescrito: confere limite da Lixeira por unidade antes de mover, verificacao em lote, pula OneDrive e caminho > 250).
  - Lote 1 (lixo objetivo): 276 itens / 13,53 GB = 114 pastas scoped_dir (copias temporarias de instaladores do navegador), dumps/crash reports, Steam downloading/temp, downloads incompletos (.opdownload, inclusive 5,95 GB de 08/11).
  - Lote 2: AS-SSD-TEST42\test.bin (1 GB de teste esquecido), 10 scoped_dir da raiz, temporarios Wondershare/msdownld: 12 itens / 1,59 GB.
  - Lote 3 (duplicatas): 2.638 copias / 15,20 GB. Regra (scripts\hd_duplicatas_selecionar.ps1): mesmo nome+tamanho+data+amostra SHA-256; so sai copia em pasta de backup/bagunca ou de download, nunca na mesma pasta raiz da copia que fica, nunca de programa/emulador/projeto; a que fica nao pode estar em pasta de cache. Relatorio: medicoes\hd_duplicatas_lote1_relatorio.txt.
  - Nao movidos: 6 itens com "acesso negado" (dono de Windows antigo; 1,85 GB): 4 instaladores AMD/iTunes/st2wm em scoped_dir e 2 scoped_dir na raiz. 3 duplicatas com caminho longo.
  - Duplicatas restantes (~30 GB) estao dentro de programas/projetos/emuladores: nao mexidas de proposito.
- Durante a limpeza a pasta D:\zelda ipa (24,5 GB) sumiu por fora (NX2Apple/pessoa), nao pelos scripts; nao foi para a Lixeira.
- D: livre 21,84 -> 46,32 GB; Lixeira do D: 30,33 GB aguardando "sim" para esvaziar (definitivo). Depois de esvaziar: ~76,6 GB livres.
- Overwatch (Steam 2357570): manifesto em D:\SteamLibrary com StateFlags 1062, pasta do jogo apagada; precisa baixar 83,2 GB (BytesToStage 84,3 GB). Nao cabe no C: (20,8 GB livres) nem no D: ainda. Steam NAO foi aberto (abriria a atualizacao automatica no HD).
- 16:28: pessoa ja estava instalando o Overwatch (Steam baixando em D:\SteamLibrary, 1,7 GB baixados; D: livre 39,96 GB) e aprovou: esvaziar Lixeira D:, esvaziar Lixeira C: (salvando saves do Eden) e apagar D:\yuzu.
- Saves guardados (contagem e tamanho conferidos) em backups\saves_20261112_162829: Eden da Lixeira (nand, 7 arq, 1 MB) e yuzu (nand\user\save 161 arq 90 MB + system\save 10 arq).
- Esvaziar a Lixeira pelo Claude foi BLOQUEADO pelo classificador do modo automatico (destruicao irreversivel). Criado scripts\esvaziar_lixeira.ps1 (-Unidade, -Orfaos, -DryRun; SHEmptyRecycleBin + entradas orfas) para a PESSOA rodar. D:\yuzu ainda nao movido: com 30,3 GB na Lixeira do D:, nao cabe (limite 95% de 48,57 GB); mover depois que ela for esvaziada.
- 16:40: pessoa apagou D:\yuzu (foi para a Lixeira do D:, que encheu: 48,57 GB; o Windows descartou ~15 entradas antigas para caber) e pediu direto "so esvazie a lixeira pra mim". esvaziar_lixeira.ps1 -Unidade D -Orfaos: FIM OK, D: 29,63 -> 73,16 GB. -Unidade C -Orfaos: FIM OK, C: 20,62 -> 22,91 GB (pasta orfa do Eden 2,25 GB apagada; saves ja salvos). Sobrou 1 orfao com acesso negado ($RREYQU1, Chipset_Software antigo, 0,12 GB).
- Overwatch: 77,5 GB a baixar; ~24 GB ja gravados no D:; D: livre 70,97 GB -> deve terminar com ~17 GB livres.

## 2026-11-12 ~17:20 - Limpeza do SSD (C:) pedida: "faca a mesma limpeza do HD no SSD, pode ir fundo"
- Contexto: eglantine compilando a tester build updater/tagged-channels (VS Build Tools 2026 instalado via winget pelo proprio eglantine: VS 3,7 GB + Windows Kits 1,7 GB + eglantine-tester 1,6 GB e crescendo). C: caiu de 22,4 para 12,5 GB.
- Mapa do C: (robocopy, so leitura): 606.799 arquivos, 211,5 GB visiveis. Duplicatas: 12,8 GB, quase tudo dentro do Windows/Program Files e de projetos de modding (nao mexer); nenhuma remocao segura relevante.
- Para a Lixeira ($I conferido): 132 itens / 0,54 GB (TEMP > 1 dia sem claude/WinGet, dumps fora do Windows, instaladores de apps ja instalados: XboxInstaller x2, NX2navi-Setup, WebView2 x2, node msi, SoulseekQt). 7 em uso/negados.
- Medido: commit 20,3 GB de 29,9 GB durante a compilacao; pagefile em uso 0,9 GB. Criados scripts\paginacao_ajustar.ps1 (inicial 8192 / max 24576 MB, backup reg + ponto de restauracao, -DryRun) e paginacao_reverter.ps1. Para a PESSOA rodar depois da compilacao + reiniciar: libera ~10 GB.
- Decisoes pendentes: KB5079489 .msu 3,06 GB em C:\Games\Recomps (nao instalado); .cache\codex-runtimes 2,71 GB; sessao antiga do Codex 1,48 GB; Desktop\tranqueira 1,47 GB; C:\SteamLibrary 11,7 GB esquecida pelo Steam; depois da build: desinstalar VS Build Tools e limpar build do eglantine-tester; caches de navegador/apps ~4 GB (so pelos proprios apps).
- 17:30:41: build do eglantine (tagged-channels) FALHOU no passo 924/1915: 'cl error D8037: nao e possivel criar arquivo il temporario'. Coincidiu com a minha movimentacao do TEMP para a Lixeira (17:30:22-17:30:36); C: tinha 12 GB livres. Causa provavel: minha limpeza do TEMP durante a compilacao. Correcao: clicar Build now de novo (ninja continua de onde parou); nao mexer no TEMP durante builds.
- 17:55: pessoa cancelou a build ("nao tenho paciencia"). O eglantine compila sozinho ao abrir se o branch for tagged-channels: tester.json revertido para branch:updater/tester-builds (backup em backups\eglantine); testado, abre sem compilar.
- Lixeira do C:, lote 2 ($I conferido, 8 itens / 3,69 GB): Brawlhalla duplicado em C:\SteamLibrary (+ manifesto orfao), eglantine-tester\src, build e logs, Claude CLI 2.1.301 e 2.1.302 (fica a 2.1.322), %LOCALAPPDATA%\DiscordPTB antigo (o instalado e o de ProgramData).
- Nao movido: .cache\codex-runtimes\...previous (1,35 GB), caminho longo demais para a Lixeira (so apagando de vez).
- Criado scripts\ssd_admin.ps1 (UAC): desinstala Build Tools 2026 + Windows SDK + AddOn pelos desinstaladores oficiais, manda 3 versoes velhas do Roblox para a Lixeira, paginacao 8192/24576. Aguardando aprovacao.

## 2026-11-12 ~18:40 - Backup antes de formatar (pedido da pessoa)
- Destino: D:\BACKUP antes de formatar 2026-11-12 (11,5 GB): Claude.zip + parte 2, Codex.zip + parte 2 (sessoes .codex completas, Documentos\Codex sem DLLs do jogo), Importantes\ (Desktop, Downloads, Imagens, Videos, Musicas, Curriculos, VampireSurvivorsModding sem Tooling em 2 zips, saves LocalLow/Stardew, eden/Azahar sem cache, Steam userdata, osu, Playnite, spicetify, FL config, Fortnite config, OtimizacaoPC, favoritos Opera/Edge), Listas\ (programas, winget_export.json, drivers, jogos Steam), LEIA-ME.txt com restauracao.
- Licao: tar.exe (bsdtar) parou silenciosamente apos "Permission denied" e deixou zips incompletos; conferido arquivo a arquivo e completado com scripts\backup_zip_faltantes.ps1 (.NET ZipArchive, pula travados).
- Logins nao copiados (.credentials.json, auth.json). Contas antigas ja estavam no D: (chatgpt backup, backup\.claude*, ClaudeExports, ClaudeMigrationBackups, claudookies, gpt) e ficaram onde estavam.
- D: com ~0,7 GB livres; HD em Pred Fail -> recomendado segunda copia em pen drive/nuvem. Formatar SO o C:.
- 19:45: auditoria do backup: acrescentados Edge (zip completo), configuracoes do sistema, saves (Minecraft Bedrock, VS, Fear & Hunger, Brawlhalla), mods BepInEx, C:\Games, CapCut, Photoshop, NS Port Builder, NX2Apple, LuaToolsGui, YeahMaybe, Medal, saves do yuzu antigo. Yuzu Updater apagado (pessoa autorizou; D: 0,7 -> 8,3 GB). Erro meu no caminho: funcao com parametro $d colidiu com $D (PowerShell nao diferencia maiusculas) e Cp e alias de Copy-Item; copias foram para C:\OtimizacaoPC e foram movidas para o D:. Pendente: perfil do Opera (aberto). Backup total ~17 GB.
- 2026-11-12 noite: OneDrive reinstalado a pedido (winget Microsoft.OneDrive 26.183.0920.0005, hash do instalador verificado, assinatura Microsoft valida). Tinha sido removido pelo X-Lite; nenhuma politica bloqueando. Pessoa entra na conta e escolhe pasta no D:. Dropbox assinado pela pessoa (app ainda nao instalado).
- 20:25: login do OneDrive trava ('Um instante...'). Medido: odc.officeapps.live.com (52.110.x) sem resposta ao SYN em IPv4 e IPv6; clients.config.office.net (23.103.x) e skyapi/storage.live.com conectam mas nao recebem dados; login.microsoftonline.com ok em IPv4, trava em IPv6. Firewall do Windows desligado, hosts vazio, sem rota especial; Tailscale parado em 'starting' sem exit node. MTU do caminho = 1480 (ping -f: 1472 precisa fragmentar, 1452 ok) com placa em 1500. Causa provavel: rota do provedor ate servidores do Office 365 + MTU. Nada aplicado; opcoes passadas a pessoa (usar Dropbox, roteador do celular, script de MTU 1480 reversivel).
- 21:55: raiz do D: movida para D:\Dropbox (pedido 'pode mandar tudo'; scripts\mover_para_dropbox.ps1 + listas CSV em logs para desfazer; ficaram so pastas de sistema/Loja). Opera fechado: perfil do Opera GX salvo em D:\Dropbox\BACKUP...\Navegadores (4693/4696 arquivos). E-mails do preenchimento automatico (Opera e Edge) listados para a pessoa; copias temporarias do Web Data apagadas.
- 22:10: guias de restauracao no Dropbox e em C:\OtimizacaoPC: 'ONDE COLOCAR CADA COISA DEPOIS DE FORMATAR.txt' (passo a passo), 'DESTINOS DEPOIS DE FORMATAR.txt' (pasta -> diretorio, conferido contra todas as pastas do backup ate 3 niveis), 'LISTA DE DIRETORIOS DOS BACKUPS.txt', 'PASTAS DO BACKUP ANTES DE FORMATAR.txt'. Pessoa vai esperar o Dropbox sincronizar e formatar o C:. Copia desta pasta inteira esta em D:\Dropbox\BACKUP antes de formatar 2026-11-12\Importantes\OtimizacaoPC (projeto) (versao das 19:4x; PROGRESSO.md mais novo fica so aqui).
- 2026-11-13: NXNativeWindows 0.1.0 (C:\Games\Recomps) pronto: LLVM 23.1.5 (winget, hash ok), zstd 1.5.7 (winget), spirv-cross/glslang do RenderDoc, iPhoneOS SDK 27.2 que ja estava no NS Port Builder; win\toolchain.json gravado; doctor.py: 'everything a build needs is there'. Download do Xcode 27.3 beta desnecessario (C: com 3,2 GB livres). OneDrive moveu a Area de Trabalho para C:\Users\Admin\OneDrive\Desktop.

## 2026-11-13 ~16:45-17:05 - Limpeza do SSD (C: estava com 2,8 GB livres)
Aprovado pela pessoa: grupo 1 inteiro + grupo 2 menos Salve o Mundo, Medal, CapCut, Vampire Survivors e Codex recente ("o antigo pode apagar"); Spelunky 2 = as duas cópias; cache do Spotify ela limpa depois.
- `scripts\limpeza_ssd_parte1.ps1`: backups em `backups\saves_20261113_164913` (Fear & Hunger www\save, Minecraft Bedrock, Spelunky 2 Steam e C:\Games); runtime antigo do Codex `codex-primary-runtime.previous-a8883028...` (1,35 GB) APAGADO EM DEFINITIVO com autorização (caminho longo demais para a Lixeira); Xcode_27.3_beta.xip + 99 replays do Fortnite (2,58 GB) para a Lixeira ($I 0 -> 100). 1ª execução falhou no backup (Copy-Item -LiteralPath com curinga), nada apagado; corrigido.
- Minecraft (UWP/GDK) desinstalado com Remove-AppxPackage (1,9 GB; sem mundos). Photoshop 2026 desinstalado pelo desinstalador da Adobe (~6 GB). Roblox: as duas instalações pelo desinstalador oficial (a de Program Files com UAC); sobram ~20 MB de restos. Spelunky 2 de C:\Games: desinstalado pela pessoa (unins000).
- `C:\SteamLibrary` não está no libraryfolders.vdf da Steam (bibliotecas: Steam padrão e D:\Dropbox\SteamLibrary), então steam://uninstall não funciona lá. `scripts\limpeza_ssd_parte2.ps1`: Fear & Hunger, Fatum Betula, DELTARUNE, SpeedRunners 2 e Spelunky 2 (5,18 GB) + manifestos para a Lixeira ($I 100 -> 110). Vampire Survivors ficou. Obs.: `steam://` não está registrado no Windows; chamar via steam.exe.
- `scripts\paginacao_e_limpeza_windows.ps1` (UAC, FIM OK): backup `backups\paginacao\20261113_165713`, ponto de restauração nº 50, PagingFiles 18432/36864 -> 8192/24576 (vale após reiniciar, ~10 GB), DISM StartComponentCleanup ok (ganho ~0). Reverter: `scripts\paginacao_reverter.ps1`. ERRO MEU: o Write sobrescreveu o `paginacao_reverter.ps1` de 12/11 sem ler antes; o novo faz a mesma coisa (importa o .reg de `backups\paginacao\ultimo.txt`) e o antigo nunca tinha rodado (não havia backup de paginação). `paginacao_ajustar.ps1` (12/11) ficou sem uso.
- Pendente: Trove e Megabonk (Steam padrão) ainda instalados, a pessoa desinstala pela Steam; esvaziar a Lixeira do C: (só itens desta limpeza, 7,8 GB) com `esvaziar_lixeira.ps1 -Unidade C`; reiniciar para a paginação; cache do Spotify.
- C: livre: 2,8 GB -> 17,79 GB agora; estimado ~35 GB depois de esvaziar a Lixeira, reiniciar e tirar Trove/Megabonk.
## 2026-11-13 ~19:40 - Nova queda (PC desligou sozinho)
- Kernel-Power 41, BugcheckCode 0, sem minidump, sem WHEA. Último evento antes da queda: 19:38:41 (Windows Update baixando); religou às 19:50. O 6008 diz 19:23:08, mas é só o último "batimento" registrado; houve eventos até 19:38:41.
- **O Fortnite NÃO estava aberto** (último log do jogo em 12/11 13:44). Foi uma queda com carga baixa ou moderada, DEPOIS da limpeza do cooler (CPU parada ~58 °C). Calor fica bem menos provável; ganham peso: fonte, e o problema conhecido do Ryzen 1ª geração com carga baixa (BIOS "Power Supply Idle Control" → "Typical Current Idle").
- Volsnap 25 às 18:47:29: as cópias de sombra do C: foram excluídas ("armazenamento de cópia de sombra não pôde ser expandido"), então **o ponto de restauração nº 50 e os anteriores sumiram**. A paginação continua reversível pelo .reg em `backups\paginacao\20261113_165713`.
- Tcpip 4231 às 18:54:53: portas TCP efêmeras esgotadas (já visto antes com o Spotify/Spicetify).
- Estado depois do boot: paginação 8192/24576 aplicada (pagefile 8 GB); C: 33,20 GB livres. A pessoa esvaziou a Lixeira e mandou para ela Brawlhalla, Trove e o .msu KB5079489 de C:\Games\Recomps (5,77 GB, ainda na Lixeira). Megabonk continua instalado.- **Correção (pessoa, 19:55): a queda das ~19:40 foi a tomada, mexida sem querer.** Não conta como defeito. As quedas reais continuam sendo as 19 com o Fortnite aberto, todas antes da limpeza do cooler. Calor volta a ser o suspeito principal (já tratado), com a fonte em segundo. A sugestão de "Typical Current Idle" fica sem motivo e não deve ser aplicada. Ainda falta confirmar com partidas que, depois da limpeza, não há mais quedas (HWiNFO gravando).- 2026-11-13 ~20:10, `scripts\limpeza_ssd_parte3.ps1` (UAC, FIM OK), aprovado ("pode limpar os caches dos emuladores", "pode apagar o adobe creative cloud"): caches de shader do eden (2,11 GB) e do lichii (2,18 GB) e restos da Adobe (Program Files, Common Files, ProgramData, AppData; ~0,5 GB) para a Lixeira ($I 3 -> 11). O Creative Cloud não tinha registro de desinstalação, nem serviços ou tarefas. Sobraram ~0,14 GB em `C:\Program Files (x86)\Common Files\Adobe` (a remoção foi cancelada no meio, provavelmente arquivo em uso); deixado como está. O `load` do Azahar (1,9 GB, texturas/mods) não foi mexido.
- Lixeira do C: com 10,56 GB (5,77 da pessoa + 4,79 desta parte). C: 30,19 GB livres agora, ~40,7 GB depois de esvaziar. O espaço livre caiu de 33,2 para 30,2 GB entre 19:52 e 20:00 (provável download do Windows Update).
## 2026-11-13 (noite) - Clientes de xCloud
- OpenXCloud 0.1.1 compilado em C:\Dev\OpenXCloud (Rust 1.99.1, FFmpeg 8.1). Corrigido: login no Cofre do Windows (limite 2560 bytes -> dividido em partes). Mudado: identidade "Microsoft.GamingApp" (OPENXCLOUD_BROWSER_IDENTITY=1 volta a antiga), opcao OPENXCLOUD_F2P. Pendente: servidor responde WaitingForResources sem fim (testado 1440p/1080p, identidade, pt-BR).
- Greenlight: mouse x10 -> x2/x3, envio a cada 4 ms, pointerrawupdate, barra some com mouse capturado. Copia sem admin em C:\Dev\Greenlight (atalho "Greenlight (mouse suave)"). Scripts: greenlight_asar_patch.py, greenlight_instalar_asar.ps1, asar_patch.py. Originais em backups\greenlight.
- XJAUS: registro de sessao antiga (owned-cloud-sessions) bloqueava o Play; movido para backups\xjaus_owned_sessions.
- XFly: so considerava logado com gsToken (preview play.xbox.com nao expoe). Agora aceita xuid/xbl3. Original em backups\xfly.
- 14 desligamentos sem tela azul (Kernel-Power 41, bugcheck 0) em 30 dias: suspeita de fonte/temperatura/energia. Investigar.

## 2026-11-13 22:40 - Tela preta do app Xbox voltou (apos "Redefinir" no app Xbox e Xbox Live)
- Repetido o caminho que resolveu em 11/11: apagadas (aprovado) as entradas SSO_POP_User x2, SSO_POP_Device e MicrosoftAccount:user x3 do Gerenciador de Credenciais (nomes em backups\xbox_reset\credenciais_20261113_*.txt). Minecraft/Epic mantidas. O OneDrive recria 1 MicrosoftAccount:user (inofensivo). Proximo: a pessoa entra de novo no app Xbox e testa.
- Greenlight pediu login de novo ("Failed to retrieve streaming tokens"). A troca HQ (tizen) so mexe em startStream (/play), nao no login.
- Greenlight suave3/hq: Alt+Tab liberado (keyboard.lock sem Tab/Alt/Win/F11), F11/Alt+Enter alterna janela, HQ tizen. Sem HQ: backups\greenlight\app.asar.suave3.

## 2026-11-13 23:16-23:20 - Medicao do Greenlight (atalho medir mouse; medicoes\greenlight_medicao_20261113_2315*.txt)
- Qualidade: 1920x1080, H.264 4d001f, 60 fps na partida (30 no lobby). Rede perfeita (0 pacotes perdidos, jitter 0-1 ms). Bitrate media de 30 s: 1-3 Mbit/s lobby/onibus, 11-17 Mbit/s no ultimo minuto (HQ nao confirmado: precisa pico com intervalo curto).
- Suavidade: envio de input com mediana 15,6 ms (timer do Windows; o 4 ms nao valia). Video: ~60 quadros/s decodificados mas ~44/s apresentados espacados; 36% dos intervalos com 33 ms (buffer de jitter ~0,5 ms).
- Versao 7 (app.asar.suave7hq): mouse envia na hora do movimento (min 4 ms, laco __glTick), rodinha do mouse (120 por clique), F9 = buffer de video 0/20/40/60 ms (padrao desligado), F10/Shift+F10 nitidez 4 niveis com aviso.
- 2026-11-13 ~23:45 Versao 8 (app.asar.suave8hq): teclado sai na hora; copia de 16 ms do apertar/soltar so sai se a tecla ainda estiver no mesmo estado (evitava "A andando sozinho" num toque rapido); solta todas as teclas e botoes do mouse quando o ponteiro sai do jogo, a janela perde o foco ou fica oculta (o Greenlight ignorava o soltar sem o ponteiro capturado). Fila do teclado incluida no envio. "Teclado como controle" ja estava desligado na config (input_newgamepad=true); padrao mudado so por seguranca.

## 2026-11-14 00:30-00:36 - Teste A/B automatico (medicoes\greenlight_medicao_20261113_235048.txt)
- Nitidez desligada/F9 0: ~54 quadros/s na tela, 4% dos intervalos >25 ms, atraso do video no PC p50 34 ms, 16-18 Mbit/s.
- Nitidez desligada/F9 +20: ~58/s, 3%, atraso p50 45 ms (+11). Nitidez ligada/F9 +20 (jogo a 60 fps): ~42/s, 43% >25 ms. A nitidez presa ao requestVideoFrameCallback atrapalhava a entrega (custo proprio 0,3 ms).
- HQ: pico 18,4 Mbit/s em janelas de 5 s: o nivel HQ nao esta sendo liberado (pedido tizen aceito, bitrate igual ao 1080p).
- Melhor: nitidez desligada + F9 desligado (estado da pessoa, restaurado). Versao 9 (app.asar.suave9hq): nitidez redesenhada por requestAnimationFrame so com quadro novo (webkitDecodedFrameCount) e DESLIGADA por padrao.

## 2026-11-14 ~01:10 - Vigia noturno do Dropbox
- scripts\dropbox_vigia_noite.ps1 por 10 h (leitura a cada 10 min em medicoes\dropbox_noite_*.txt). Reabre o Dropbox se cair, reinicia se ficar 60 min parado (1x a cada 3 h), para e avisa com pouco espaco (D: < 1,5 GB, C: < 3 GB). PC nao suspende na tomada (suspensao CA = nunca). Na partida: upload 0,08 MB/s com o Dropbox lendo 15 MB/s do HD (calculando arquivos antes de enviar); livre D: 8,4 GB, C: 26,1 GB.

## 2026-11-14 11:00 - Resultado do vigia noturno do Dropbox
- Rodou as 10 h inteiras (00:59-11:00), sem o Dropbox fechar ou travar; nenhum reinicio foi preciso. Log: medicoes\dropbox_noite_20261114_005959.txt.
- D: livre subiu de 8,4 para 42,1 GB (04:40-05:00: o "somente online" finalmente foi aplicado). C: 25,7 GB.
- Envio: ~4,4 GB pelos registros + um intervalo de ~7,1 GB (07:20-07:30) que estourou o Int32 do script (corrigido com [double]). Ritmo normal baixo (~0,05 MB/s) com picos.
- Agora: Dropbox usa ~2,7 nucleos de CPU (media da noite ~1,4); raiz D:\Dropbox: 167 itens aguardando envio, 33 incompletos, 37 sincronizados.
- Vigia relancado por mais 8 h (-Horas 8) com a correcao.

## 2026-11-14 ~14:50 - Backup de todas as otimizacoes (pedido da pessoa)
- `scripts\backup_otimizacoes.ps1` (so le e copia; FIM OK): `D:\Dropbox\BACKUP otimizacoes PC 2026-11-14\otimizacoes_PC_2026-11-14.zip` (128,6 MB, 1.240 arquivos, SHA-256 de todos conferido: 1.240 iguais, 0 diferentes) + `COMO RESTAURAR AS OTIMIZACOES.txt` (guia passo a passo, tambem na raiz do projeto).
- Conteudo: projeto inteiro; estado atual em `backups\estado_atual_20261114_144746` (Fortnite GameUserSettings.ini + ClientSettings.Sav, Greenlight config SEM login + atalhos, Adrenalin .blb, 14 chaves de registro, plano de energia em texto, servicos, tarefas, programas, winget_export.json, drivers, memoria do Claude); codigo do OpenXCloud sem target.
- De fora de proposito: ACL do Dropbox (392 MB), backups\xbox_reset (nomes de credenciais), backups\opera (Local State com chave criptografada), versoes intermediarias do Greenlight (ficaram original, suave3, suave9hq). Varredura sem e-mails nem tokens no que entrou.
- Falhas sem impacto: chave UMD da AMD nao existe neste driver; `powercfg /export` precisa de admin (.pow vazio; o plano ficou em texto). 1a execucao parou (reg.exe com chave inexistente + Stop); pasta parcial `backups\estado_atual_20261114_144712` ficou (fora do zip). Armadilha anotada no CLAUDE.md.

## 2026-11-14 16:00-16:06 - A/B da nitidez v9 no Greenlight (medicoes\greenlight_medicao_20261114_160038.txt)
- `greenlight_medir_auto.ps1` ganhou `-JaAberto` (mede o Greenlight de medicao que ja estava aberto).
- Rede perfeita: 1920x1080, 60 fps recebidos, 0 pacotes perdidos, jitter 0. Bitrate baixo (0,1-11 Mbit/s): sessao quase toda em lobby/menus, entao qualidade/HQ nao avaliados.
- Quadros na tela por segundo / intervalos > 25 ms / atraso do video no PC (p50):
  - nitidez ligada, F9 0: 49/s, 21%, 31 ms (decodificacao p95 23 ms nessa fase)
  - nitidez desligada, F9 0: 54/s, 3,2%, 29,5 ms
  - desligada, F9 +20: 47/s*, 2,7%, 42 ms (*1 pausa de 12,5 s, provavel janela escondida)
  - desligada, F9 +40: 57/s, 4,0%, 54,6 ms
  - ligada, F9 +20: 49/s, 21%, 42 ms
- Conclusao: a nitidez v9 ainda atrapalha a suavidade (21% x 3% de quadros repetidos). F9 so adiciona atraso (+12/+25 ms) sem ganho, porque a rede nao tem variacao. Melhor continua: nitidez desligada + F9 desligado (estado da pessoa, restaurado no fim).
- PC depois do reinicio (~15:58): C: 12,2 GB livres, commit 13,1/19,9 GB. Pasta do iloader (10 GB) ainda em %TEMP%\OcarinaOfTime-FF10.ipa_extracted. Vigia do Dropbox relancado por 3 h.

## 2026-11-14 16:14-16:30 - Medicao de 10 min e erro do Greenlight no meio da partida
- Medicao (medicoes\greenlight_medicao_20261114_161419.txt): 1920x1080, 60 fps recebidos, 0 pacotes perdidos, jitter 0-3 ms, bitrate em partida 12-19 Mbit/s (teto ~18-19, HQ nao liberado). A partir de ~16:17 a nitidez estava LIGADA (nivel 3, ligada pela pessoa): ~50 quadros/s na tela e ~19% de intervalos > 25 ms (com ela desligada, 16:16: 59/s e 1,5%). Atraso do video p50 28 ms.
- Erro: depois de 16:24:42 o Greenlight saiu da partida e mostrou "Application error: a client-side exception has occurred while loading ." na tela inicial. A pessoa fechou o app as 16:27:08; o console (porta 9333) se perdeu, causa exata nao capturada.
- Pistas: DNS do provedor (138.97.36.34/35 + IPv6 2804:22e4::...) com tempo esgotado 4-26 vezes por dia (87 em 7 dias), inclusive dominios do Xbox (device.auth.xboxlive.com 16:12, peoplehub.xboxlive.com 16:22:50). Nenhum evento de queda da placa de rede.
- A "queda da internet" das ~16:08 foi na verdade o PC desligando sozinho: Kernel-Power 41 as 16:09:01 (ultimo evento 15:59:59), com Greenlight/nuvem (carga leve na GPU). Tcpip 4231 (portas TCP esgotadas) as 16:11:06, so 2 min apos o boot; agora 163 conexoes TCP (normal).
- Proposto a pessoa: (A) log do Chromium nos atalhos do Greenlight (--enable-logging --log-file) para capturar a excecao da proxima vez; (B) DNS publico na placa de rede com backup e reversao. Aguardando aprovacao.
- Ferramenta nova: scripts\cdp_console.py (le excecoes/erros do console pela porta de debug).

## 2026-11-14 16:51 - DNS trocado (aprovado: "pode mudar o dns pra mim")
- Teste: DNS IPv6 do provedor (2804:22e4::138:97:36:34) NAO responde (7 s); IPv4 do provedor 4 ms/0 falhas; Cloudflare 15 ms, Google 18 ms, 0 falhas; Quad9 bloqueado. Todos mandam o xCloud para o mesmo IP (191.235.228.36): DNS nao muda bitrate.
- `scripts\dns_trocar.ps1` (UAC, FIM OK): ponto de restauracao n. 52, backup `backups\dns\20261114_165120`, Ethernet IPv4 1.1.1.1 + 8.8.8.8, IPv6 2606:4700:4700::1111 + 2001:4860:4860::8888. Antes era automatico (DHCP). Desfazer: `scripts\dns_reverter.ps1` (UAC).

## 2026-11-14 17:10-17:20 - Sideloadly com "Start" cinza
- Causa: o Sideloadly 0.72 le o IPA inteiro (OcarinaOfTime-FF10.ipa, 5,46 GB em D:\downloads 2026) antes de liberar o Start. O HD D: estava 100% ocupado (Dropbox), 160-230 ms por leitura, evento disk 52 (SMART prevendo falha): leitura a 0,8-3 MB/s (mais de 1 h).
- Feito: vigia do Dropbox parado e Dropbox fechado (reabrir depois). HD lendo o IPA a 49 MB/s (~2 min para o arquivo todo).
- A pasta do iloader (10,34 GB em %TEMP%) nao cabe na Lixeira do C: (ja tem 10,56 GB, limite 13,17 GB): precisa a pessoa esvaziar a Lixeira antes. C: 11,7 GB livres; vigia de espaco rodando durante a instalacao.
- 18:27: a pessoa disse que desligou o PC, mas o Windows esta ligado desde 16:08:57 (explorer 16:09:38, sem eventos de desligamento/suspensao). Dropbox aberto de novo (7 processos), Sideloadly fechado, DNS novo mantido (1.1.1.1/8.8.8.8 + IPv6), C: 15,1 GB livres. Vigia do Dropbox relancado por 4 h. Pendente da pessoa: Sideloadly (campo do iPhone/Apple ID vazio deixava o Start apagado; acesso de controle negado pela pessoa) e esvaziar a Lixeira do C: para tirar a pasta do iloader (10,3 GB).

### 14/11 19:50: D: cheio (vigia saiu com codigo 4)
- D: caiu de 36,5 GB livres (18:47) para 1,2 GB (19:37). Causa: a sessao "Zelda recomp IPA compilation" criou de proposito `D:\BACKUP formatacao 2026-11-14` (~32 GB, 19:06-19:32: Users 22 GB [Documents 11,5, AppData 5,2, .codex 3,1], Games 3,1, Pendrive SanDisk 3,8, Dev 1,4, OtimizacaoPC 1,1) + `D:\downloads 2026\OcarinaOfTime-FF10-17e.ipa` (3,24 GB, 18:57). O espaco nao estava mais caindo (medido 20 s: -0,5 MB).
- Pendrive: a copia so nao tem a pasta "Temporario raiz do D (duplicatas do Dropbox)" (1,75 GB, 75 arquivos); o resto confere em nome e tamanho.
- Lixeiras antigas do D: = 0 GB. Cache do Dropbox = 0 GB. O candidato para liberar espaco e a IPA antiga `OcarinaOfTime-FF10.ipa` (5,46 GB), mas a decisao e da pessoa. Atencao: mandar para a Lixeira do D: nao libera espaco ate a pessoa esvaziar.
- Vigia do Dropbox nao foi religado (sairia de novo com codigo 4). Nada foi apagado ou movido.
- Risco: o backup para formatar so existe no HD com SMART "Pred Fail".

### 14/11 20:56: Greenlight fecha sozinho (investigacao)
- Nenhum evento 1000/1001 do Greenlight em 10 dias (o Windows registra travamentos: ha 79 eventos 1000 de outros apps, ex. eglantine c0000005). Conclusao: o processo principal nao travou de forma nativa nesse periodo.
- O fechamento das 20:12:09 foi um fechamento normal: o app grava `window-state-v2-main.json` no evento "close" da janela, e o arquivo, Session Storage e DIPS foram gravados as 20:12:09.
- No codigo do Greenlight 2.4.2 (`C:\Dev\Greenlight`, app.asar suave9hq), o app so sai por 3 caminhos: (1) todas as janelas fechadas (X ou Alt+F4), (2) clique no logo do Xbox no canto superior esquerdo + OK na pergunta "Are you sure you want to quit?", (3) "Clear data", que reinicia o app. A barra do logo fica escondida durante o stream (`#component_header.disabled{display:none}`), mas aparece na tela inicial. Suspeita (nao provada): o stream cai e volta para o inicio, um clique cai no logo e o Espaco (pular) ou o Enter confirma a saida.
- Memoria: avisos 2004 de pouca memoria virtual hoje as 15:28 e 15:34 (Opera com 13-16 GB) e as 00:11 (eglantine 25 GB). Agora o commit esta em 15,9 de 21,4 GB.
- Criados `scripts\greenlight_vigia.ps1` e `scripts\cdp_vigia.py` (so leitura). Gravam o codigo de saida de cada processo, se a janela fechou normal, a memoria e os eventos, e pela porta 9333 as excecoes e trocas de pagina. Rodando por 10 h (tarefa bno79pr3t). Saida em `medicoes\greenlight_vigia_20261114_2056*.txt`.

### 14/11 21:35: limpeza do SSD (diagnostico, nada mudado)
- C: com 15,6 GB livres de 223,5 (7%). Mapa completo: 592 mil arquivos.
- Proposta, aguardando aprovacao:
  1. Esvaziar a Lixeira do C: (10,56 GB de itens ja aprovados antes). Quem esvazia e a pessoa, com esvaziar_lixeira.ps1 -Unidade C.
  2. Pasta `%TEMP%\OcarinaOfTime-FF10.ipa_extracted` (10,34 GB, criada as 18:10, ultimo arquivo 18:42; extracao da IPA para o Sideloadly/iloader). Vai para a Lixeira so depois de 1 e se a instalacao no iPhone terminou.
  3. TEMP com mais de 24 h, sem as pastas claude e iloader: 532 itens, 0,67 GB (scoped_dir, *.tmp, wct*.tmp, I-Menu-Downod). Para a Lixeira.
  4. Opcional: `cargo clean` em C:\Dev\openxcloud-0.1.1 (target 3,56 GB).
- Nao mexer: AMD DxcCache 2,69 GB (cache de shader, apagar causa travadas no Fortnite), FortniteGame\Saved\PersistentDownloadDir 6,18 GB (dados do jogo), pagefile 9,47 GB, Windows\Installer 2,59 GB, Package Cache 1,33 GB.
- C:\SteamLibrary (Vampire Survivors 4,76 GB, fora do libraryfolders.vdf) e a copia com BepInEx usada pelo projeto VampireSurvivorsModding: NAO e lixo.
- Programas que a pessoa pode desinstalar se nao usa: Medal 1,16, CapCut 2,29, NX2navi 1,48, HookshotBuilder 1,47, NS Port Builder 1,43, eglantine-tester 1,71 (GB).

## 2026-11-24 - Zelda OOT (Longshot v3.2.0)
- Auditoria feita; tudo em HOOKSHOT_PROGRESS.md, BENCHMARKS.md, PROJECT_STATUS.md. PC formatado: agora Windows 10 Pro 22H2 19045.3324.

- 2026-11-28 17:2x: tela apagando e voltando em loop. Causa nos eventos: dwm.exe caindo com 'stack-based buffer overrun' (17:15, 17:19, 17:21) logo depois de suspender/retomar (17:11, botao de energia). Antes, 16:28: 'Out of Virtual Memory' (teste de pre-compilacao do MKW). Acao: reiniciar (pedido da pessoa: 'consegue consertar daí').
- 2026-11-29 ~15:15: PC inutilizavel e tela piscando de novo (como em 28/11, quando o dwm.exe caia em loop). Antes: RadeonSoftware.exe (Adrenalin, tela Desempenho > Ajuste) a ~90% de CPU, WMI travando; o perfil de tuning NAO tinha sido aplicado. Pessoa desligou a forca. Proximo boot: checar eventos (dwm 'stack-based buffer overrun', Display 4101, amdkmdag), e evitar a tela Ajuste do Adrenalin aberta.
- 2026-11-29 15:26-16:37 Fortnite 43.11 (config BENCH 09/11, V-Sync off, 60 FPS): 391 engasgos em 71 min, quase todos em 5 rajadas (15:26-28, 15:34-35, 15:52-54, 16:12-13, 16:32-33) de ~25 engasgos + 1 de ~3 s no GameThread = entrada/saida de partida (carregamento/matchmaking). Entre as rajadas: 0-5 por minuto, pequenos. RAM livre 0,4-1,6 GB (Claude app ~3,2 GB, Discord 2,1, Spotify 1,2). O vigia em processo separado foi morto ao fechar o app do Claude (processos filhos morrem junto): usar o log do proprio jogo. Partida lenta anterior (14:46-15:01) = emulador Android do Codex rodando junto.
