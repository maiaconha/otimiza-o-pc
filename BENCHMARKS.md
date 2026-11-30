# Medições (antes e depois)

Fortnite e Windows: ver `PROGRESSO.md` (FASE 1, benchmark ANTES de 09/11).

## Longshot v3.2.0 (Zelda OOT) - RX 570 4 GB, driver 26.5.2, Ryzen 5 1600, 12 GB
Ferramenta: `scripts\longshot_analisar_log.ps1` (lê o log do jogo; FPS em janelas de 120 quadros, cargas < 1 fps ignoradas).

| Rodada | Data | Chaves | Amostras | FPS mediana | FPS 5% pior | < 25 / < 20 | GPU ms (med / p95) | Driver travou | Compile mais longo | Faíscas |
|---|---|---|---|---|---|---|---|---|---|---|
| BASE | 24/11 20:13 (~1 h) | nenhuma; preset Auto (=Minimum) | 1219 | 30 | 27,4 | 38 / 23 | 26,8 / 28,0 | 3 programas | 230 s | sim (relato + prints da pessoa) |
| E1 | 24/11 21:52 | RX_VK_MESH_SHARED_WARP=1 + CHECK | curto | ~18 (com a conferência, não comparável) | - | - | - | 9 programas (preparação a frio) | 211 s | **sim, iguais** |

Observação: o jogo limita a 30 FPS; o número que importa é o 5% pior e o tempo de GPU (quanto falta para os 33,3 ms).

| Rodada | Data | Config | FPS após carga | GPU ms/quadro | Faíscas |
|---|---|---|---|---|---|
| P_B (patch #2520 + STRICT_CUBE) | 25/11 16:20 | Minimum 50%, 1280x720, sem FSR/FG | 30,0 estável (amostra curta) | 22,1-22,3 | **não** |
| P_A (patch, sem STRICT_CUBE) | 25/11 16:35 | idem | ~29,6 | - | sem brancas; pontos rosa e folhas erradas |

### Otimização com a correção #2520 (25/11 ~17:30, sessão O1 aquecida, RAM livre ~3,6 GB, Kokiri, 1280x720, Minimum 50%)
Ferramenta: `scripts\longshot_bench.ps1` (mesmo trajeto de ~45 s: câmera e caminhada pela ponte de controle).
| Config | FPS médio | Pior janela (120 quadros) | GPU ms/quadro |
|---|---|---|---|
| Limite 30, aniso 16x (atual) | 29,3 | 26,4 | 25,1 |
| Limite 30, aniso 4x | 29,8 | 28,9 | 24,5 |
| Limite 60, aniso 16x | 33,8 | 31,4 | 24,4 |
| Limite 60, aniso 4x | 36,3 | 25,8 | 23,5 |
| F2: FSR 3.1 (CHAIN=0), limite 30 | 26,6 | 23,5 | 28,6 |
- Primeira rodada (logo após carregar) descartada: RAM livre 0,3-0,5 GB e compilação de shaders distorceram (17 FPS).
- FSR 3.1 com `RX_VK_FSR3_CHAIN=0` FUNCIONA no RX 570 (o caminho padrão trava), mas custa ~6 ms/quadro: pior para FPS.
- Anisotrópico 16x -> 4x: ~0,6-0,9 ms e 30 mais firme. Limite 60: +15-24% de FPS médio, mas oscila (sem VRR, monitor 60 Hz).
- RAM livre baixa (chegou a 0,3 GB) é o próximo gargalo do PC: fechar Opera/Discord etc. durante o jogo.
- Não há benchmark embutido no Launcher 1.2.0 (só "Performance statistics", envio de relatórios, desligado).

### Resolução interna (25/11 ~17:40, sessão Q1, limite 30, aniso 4x, correção #2520)
| Resolução | FPS médio | Pior janela | GPU ms | RAM livre |
|---|---|---|---|---|
| 50% (768x432) | 28,6 | 25,1 | 24,9 | 4,1 GB |
| 58% | indisponível ("no step reaches 5 on this PC") | | | |
| **67% (1024x576)** | **28,8** | **27,4** | 26,7 | 4,0 GB |
| 75% (1152x648) | 25,3 | 17,1 | 31,3 | 0,3 GB -> aviso "Windows has run out of memory" e o jogo fechou |
**Escolhida e aplicada nas opções reais: limite 30, aniso 4x, 67%, preset Custom** (backup `backups\longshot_options_ANTES_otimizacao_*.ini`).
Memória: arquivo de paginação fixo 16-32 GB (pico 11 GB); limite de commit 30,5 GB. Claude 2 GB + ChatGPT 1,3 GB abertos.

### Abertura do jogo (cache de pipelines), 25-26/11
| Sessão | Config | Até o menu | Compute recompilados (>=1 s) | Observação |
|---|---|---|---|---|
| W2 | padrão, cache do driver zerado | 1086 s | - | 0/48 |
| W4 | cache do jogo limpo | 614 s | 59 | GPU hang |
| W6 | PLAY_SAVE_START_MB=16 | 362 s | 14 (3 de 5-8 min) | |
| W8 | PLAY_SAVE_START_MB=1 | 518 s | 19 (0 dos 3 grandes) | bench caiu no menu |

## MKW recomp 0.1.18 (Mario Kart World) - RX 570 4 GB, Ryzen 5 1600 AF, 12 GB - 28/11/2026
Corrida automatica do proprio jogo (MKW_QUICK_RACE=gp, Grand Prix), do SSD, mkw.ini 720p / fps auto / tex quarter / medium.
| Teste | Velocidade na corrida (janelas de 5 s) | FPS ultimo minuto | 1% low | Quadros > 50 ms | RAM |
|---|---|---|---|---|---|
| HD, fps = 60 (logs 23-24/11) | ~0,5-0,6x (camera lenta) | - | - | - | - |
| R1 SSD 720p auto (8 min) | media 0,97x; 8 de 86 abaixo de 0,95x | 29,9 | 22,1 | 15 | privada 12,5 GB, livre min 0,26 GB |
| R3 SSD 720p auto (10 min) | media 0,98x; 11 de 113 abaixo de 0,95x (so no inicio) | 29,9 | 19,9 | 18 | privada 12,4 GB, livre min 0,49 GB |
| R2 540p (interrompido, a pessoa nao aceita 540p) | parcial | - | - | - | - |
Leitura: fps auto fixa o jogo em 30 na velocidade certa; a camera lenta restante e so nos primeiros 1-2 min (pipelines: 200 esperas no R1, 27 no R3). Limite: CPU e RAM (12 GB).

### MKW 0.1.19 - aquecimento do cache (28/11, 3 corridas automaticas gp, 720p, fps auto, framegen off)
Esperas por shader: partida da pessoa 200 -> AQ1 101 -> AQ2 62 -> AQ3 45. Velocidade 0,96-0,98x (ultimos 100 s ~1,00x). Memoria privada ~13,2 GB, RAM livre minima 0,44-0,70 GB.

### MKW 0.1.18 x 0.1.19 (28/11 noite, corridas automaticas intercaladas, 720p, framegen off, SSD)
| Corrida | Versao/modo | FPS ultimo min | 1% low | Quadros > 50 ms | Trocas de ritmo | Vel. corrida (<0,95) | Esperas shader |
|---|---|---|---|---|---|---|---|
| C0 | 0.1.18 auto (aquecendo) | 37,8 | 26,5 | 3 | 92 | 0,97x (5) | 200 |
| C1 | 0.1.19 auto | 21,5 | 19,0 | 451 | 41 | 0,99x (4) | 71 |
| C2 | 0.1.18 auto | 34,2 | 25,5 | 2 | 91 | 0,98x (3) | 33 |
| C3 | 0.1.19 fps 30 fixo | 28,6 | 18,6 | 30 | 7 | 0,96x (22) | 67 |
| C4 | 0.1.19 auto | 29,4 | 19,7 | 30 | 13 | 0,97x (20) | 17 |
Leitura: 0.1.18 teve 1% low ~25 contra ~19 e 10x menos quadros longos; a 0.1.19 variou muito entre corridas (21,5 a 29,4). fps 30 fixo nao ajudou (mais camera lenta). 0.1.18 troca 30/60 com mais frequencia.
