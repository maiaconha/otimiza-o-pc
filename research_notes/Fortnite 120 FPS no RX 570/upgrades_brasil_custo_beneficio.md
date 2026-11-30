# Upgrades de hardware com melhor custo-benefício no Brasil (preços em R$, nov/2026) para ~120 FPS no Fortnite

Contexto do PC (dado pelo coordenador): Ryzen 5 1600 AF (Zen+), RX 570 4 GB, 12 GB DDR4-2400 (4+8, assimétrico), ASRock A320M-HD (AM4, A320, PCIe 3.0, BIOS P10.08), SSD SATA 240 GB, monitor 1366x768 60 Hz sem FreeSync, fonte desconhecida (Kernel-Power 41; +12 V lido em 11,56 V).

Observação geral sobre preços: data de coleta = 10/11/2026 quando vier do HardwareBarato ("Preços verificados em 10/11/2026 às 14:07/14:08"). Os demais são snapshots de busca com datas variadas, indicadas em cada linha. Novembro é mês de "Black November" no varejo brasileiro, e os preços mudam diariamente. Memória RAM está em crise de preço desde 2025 (ver seção RAM).

---

## 1. Placas de vídeo (novas/usadas) no Brasil em 2026: preço, Fortnite, consumo, fonte, PCIe 3.0 e Resizable BAR

### Takeaway
A RX 570 4 GB é o principal gargalo com gráficos bons; a RX 7600 (≈R$ 1.900) é hoje a GPU nova mais barata por FPS e cabe numa A320 com PCIe 3.0 com perda pequena. A RX 9060 XT 8 GB (≈R$ 2.900–3.200) é ~40% mais rápida que a RX 7600, mas só rende isso com CPU melhor que o 1600 AF. Arc B570/B580 devem ser evitadas neste PC (sem ReBAR em Zen+/A320 e sobrecarga de driver em CPU antigo).

### Cited Findings

**Preços novos (HardwareBarato, verificados em 10/11/2026 14:08; loja não identificada por item)** — [HardwareBarato – Placas de vídeo](https://www.hardwarebarato.com/produtos/placas-de-video)

| GPU | Preço (R$) |
|---|---|
| RX 7600 8 GB | 1.899,99 |
| RTX 3060 12 GB | 2.099,99 (versão 8 GB: 2.179,99) |
| RTX 5050 | 2.299,99 |
| RX 6600 8 GB | 2.327,00 |
| Arc B570 | 2.399,99 |
| Arc B580 | 2.399,99 |
| RTX 4060 | 2.439,99 |
| RTX 5060 8 GB | 2.665,14 |
| RX 7600 XT 16 GB | 2.879,98 |
| RTX 5060 Ti 8 GB | 3.163,60 |
| RX 9060 XT 8 GB | 3.199,99 |
| RX 9060 XT 16 GB | 3.899,99 |
| RTX 5060 Ti 16 GB | 4.213,14 |
| RX 9070 | 5.099,99 |
| RX 6750 XT | 6.299,20 (fora de linha, preço distorcido) |
| RX 6650 XT | não listada (praticamente sumiu do varejo) |

**Outros preços por loja (RX 9060 XT 8 GB e RX 7600)**
- RX 9060 XT 8 GB: Pichau XFX Gaming Edition OC R$ 3.199,99 no PIX; PowerColor Reaper 8 GB R$ 2.899,99 na Pichau (rastreador, registro de 15/10/2026); Kabum Gigabyte Gaming OC 8 GB R$ 3.529,40–3.793,35 no PIX; Sapphire Pulse 8 GB R$ 3.599,00 (Kabum, via rastreador) — [Pichau XFX 9060 XT](https://www.pichau.com.br/placa-de-video-xfx-radeon-rx-9060-xt-gaming-edition-oc-8gb-gddr6-128-bit-rx-96tsw8gbq); [Kabum Gigabyte 9060 XT](https://www.kabum.com.br/produto/877867/placa-de-video-amd-gigabyte-radeon-rx9060-xt-8gb-gaming-oc-gddr6-128bits-9vr9068xgo-00-g10); [HardwareBarato RX 9060 XT 8GB](https://www.hardwarebarato.com/produtos/placas-de-video/rx-9060-xt-8gb)
- Preço de lançamento/pré-venda em jun/2025 era menor (ex.: ASRock Challenger 8 GB R$ 2.629,99 no PIX), ou seja, a placa subiu desde o lançamento — [Pichau Arena](https://www.pichauarena.com.br/hardware/radeon-rx-9060-xt-pre-venda-pichau/)
- RX 7600: guias de set–out/2026 citam ASRock Challenger OC a R$ 2.149,99 e R$ 2.123,51; o HardwareBarato mostra R$ 1.899,99 em 10/11/2026 — [TechTudo out/2026](https://www.techtudo.com.br/listas/2026/10/5-placas-de-video-que-sao-tao-boas-quanto-uma-rtx-5060-edqualcomprarie.ghtml); [Spacemoney 2026](https://www.spacemoney.com.br/tecnologia/melhores-placas-de-video-para-full-hd-2026/); [HardwareBarato](https://www.hardwarebarato.com/produtos/placas-de-video)
- Arc B580: preços vistos de R$ 1.899 (oferta) a R$ 2.468 (Shopee) em guias de 2026 — [TechTudo out/2026](https://www.techtudo.com.br/listas/2026/10/5-placas-de-video-que-sao-tao-boas-quanto-uma-rtx-5060-edqualcomprarie.ghtml); [HardwareBarato B580 vs 5060](https://www.hardwarebarato.com/produtos/placas-de-video/comparar/arc-b580-vs-rtx-5060)
- RX 6600 e RX 5700 XT: snapshot antigo/sem data do HardwareBarato mostrava RX 6600 a R$ 1.499–1.599 e RX 5700 XT a R$ 1.599–1.769 (novas); contradito pelo preço de 10/11/2026 (RX 6600 R$ 2.327) — [GPUPrix BR 5700 XT vs 6600](https://gpuprix.com/pt/brazil/compare/radeon-rx-5700-xt-vs-radeon-rx-6600); [HardwareBarato](https://www.hardwarebarato.com/produtos/placas-de-video)

**Benchmarks de Fortnite (era UE5, dez/2022 em diante)**
- TechSpot/Hardware Unboxed, review da RX 7600 (mai/2023, Fortnite já em UE5): RX 7600 fez média de 90 FPS em 1080p e 52 FPS em 1440p; em 1080p ficou ~10% à frente da RX 6600 e, em 1440p, 27% à frente; desempenho médio comparável a RTX 3060, 2060 Super e 6600 XT; a RTX 3060 12 GB teve 1% low quase 40% maior que a RX 7600. Preset exato não aparece no trecho lido (provavelmente qualidade alta/Épico com DX12) — [TechSpot RX 7600 Review](https://www.techspot.com/review/2686-amd-radeon-7600/). Obs.: um resumo de busca disse que a 7600 ficou "~20% atrás da RTX 3060" em 1080p, o que conflita com "comparável"; o mais provável é que o "~20–40%" se refira ao 1% low.
- TechSpot "AMD Stagnation" (2025): a RX 6600 é só ~18% mais rápida que a RX 5600 XT em 1080p; a RX 9060 XT 8 GB entrega +40–44% sobre a RX 7600 nas configurações testadas (média de jogos; números específicos de Fortnite não visíveis) — [TechSpot AMD Stagnation](https://www.techspot.com/review/3016-amd-radeon-60-gpu-class/)
- TechSpot "Best GPU for Budget PCs: CPU/GPU Scaling" (2026): com CPUs de entrada, a RX 9060 XT ficou 6% à frente da RTX 5060 na média e 10% à frente no 1% low; com Ryzen 5 5600, a RX 9060 XT chegou a 187 FPS contra 175 FPS da RTX 5070 num teste (jogo não identificado no trecho), sinal de menor sobrecarga de driver da AMD quando o CPU é o limite — [TechSpot GPU for Budget PC](https://www.techspot.com/review/3193-gpu-for-budget-pc-scaling-test/)
- Benchmarks enviados por usuários (HowManyFPS, Fortnite 1080p, preset não informado): RTX 5060 + Ryzen 5 5500 = 128 a 137 FPS de média, 1% low ~98–103 FPS; RTX 5060 + Ryzen 7 7800X3D = 136 FPS (ou seja, quase o mesmo FPS com CPU muito mais forte, indicando limite de GPU nesse preset) — [HowManyFPS 5060+5500 (128)](https://howmanyfps.com/benchmarks/fortnite/6a7f20238108ffd528c68816); [HowManyFPS 5060+5500 (137)](https://howmanyfps.com/benchmarks/fortnite/6a7ef9dcb44fd1064e5d28bb); [HowManyFPS 5060+7800X3D](https://pl.howmanyfps.com/benchmarks/fortnite/6ac046d7da7b26bd99d2d8f4)
- RTX 3060 + i5-14600KF: 123 FPS de média e 1% low de 59 FPS em 1080p (usuário, preset não informado) — [HowManyFPS 3060](https://howmanyfps.com/benchmarks/fortnite/69cf7b851a53112df5c25c49)
- GPU101 (fonte de qualidade baixa/média): RX 9060 XT 16 GB ~145 FPS em 1080p Épico, ~15% acima da RTX 5060 — [GPU101](https://gpu101.com/amd-radeon-rx-9060-xt-review-specs-buyers-guide-2026/)
- Estimativas modeladas (não medidas): pc-builds (Ryzen 5 5500, médio, 1080p) RTX 5060 184, RX 9060 XT 176, RX 7600 146 FPS; fpscalculator (1080p High) RTX 3060 ~130, RX 6600 ~126, RX 7600 ~131 FPS — [pc-builds Fortnite](https://pc-builds.com/games/031/fortnite); [fpscalculator RX 7600](https://fpscalculator.net/game/fortnite/gpu/rx-7600)
- Sites de "melhores configurações" com números altos (RX 7600 162–207 FPS "otimizado"; RTX 5060 285–340 FPS em Modo Desempenho) usam configurações baixas/Modo Desempenho, que desliga Nanite e Lumen; não comparáveis com DX12 Alto/Épico — [BetterFPS RX 7600](https://betterfps.com/games/fortnite/best-settings/rx-7600); [BetterFPS RTX 5060](https://betterfps.com/blog/rtx-5060-fortnite-performance-mode-fps-guide-2026)

**Referência atual (RX 570 4 GB)**
- FrameCoach (2026, com i5-8600K): RX 570 ~62 FPS em 1080p com configurações otimizadas e ~33 FPS com tudo no Alto — [FrameCoach RX 570](https://theframecoach.com/best-settings/amd-rx-570/fortnite)
- GPUCheck (RX 570 + Ryzen 5 1600, página de ~5,7 anos, pré-UE5): 78 FPS no Alto e 44 FPS no Ultra em 1080p — [GPUCheck](https://www.gpucheck.com/game-gpu/fortnite-battle-royale/amd-radeon-rx-570/amd-ryzen-5-1600/)

**Consumo e fonte recomendada**
- RX 9060 XT: 150 W (8 GB) / 160 W (16 GB) de potência da placa; AMD indica fonte mínima de 450 W; um conector PCIe 8 pinos; guias sugerem 500–550 W de qualidade — [TechSpot notícia 9060 XT](https://www.techspot.com/news/107090-amd-radeon-9060-xt-details-surface-8gb-16gb.html); [Evetech 9060 XT PSU](https://evezone.evetech.co.za/build-lab/rx-9060-xt-psu-wattage-guide); [NZXT PSU guide](https://support.nzxt.com/hc/en-us/articles/43422053619099-What-Power-Supply-do-I-need-for-my-build)
- RX 6600 TDP 132 W vs RX 5700 XT 225 W (a 5700 XT tem mais desempenho bruto, mas consome bem mais) — [GPUPrix BR](https://gpuprix.com/pt/brazil/compare/radeon-rx-5700-xt-vs-radeon-rx-6600)

**PCIe 3.0 (A320) e VRAM de 8 GB**
- RX 7600 em PCIe 3.0 x8: perda pequena (consenso de fórum; estimativa de ~6% no pior caso, "x8 3.0 ≈ x16 2.0"); o problema grave é com placas x4 (RX 6400/6500 XT, ~14–20%) — [LTT fórum](https://linustechtips.com/topic/1528697-is-there-a-performance-loss-on-with-the-rx-7600-on-pcie-3/); [Notebookcheck RX 6400 PCIe 3.0](https://www.notebookcheck.net/AMD-Radeon-RX-6400-suffers-a-double-digit-performance-decrease-on-PCIe-3-0.617891.0.html)
- Placas de 8 GB com link x8 sofrem muito em PCIe 3.0 quando a VRAM estoura: a TechSpot achou a RTX 5060 Ti 8 GB com "frametime muito ruim" em PCIe 3.0; a versão 16 GB perde só ~4% em PCIe 3.0 x8 (GameGPU) — [TechSpot 5060 Ti PCIe](https://www.techspot.com/review/3004-nvidia-rtx-5060-ti-pcie-benchmark/); [GameGPU](https://en.gamegpu.com/news/zhelezo/poteri-do-5-geforce-rtx-5060-ti-teryaet-proizvoditelnost-na-pcie-3-0)

**Resizable BAR / SAM e Arc**
- AMD validou SAM para Ryzen 5000 e depois Ryzen 3000 (exceto 3200G/3400G); suporte para Ryzen 1000/2000 nunca foi oficial (só demonstrações da ASUS/MSI) — [Back2Gaming](https://www.back2gaming.com/news/amd-enables-smart-access-memory-resizable-bar-support-for-ryzen-3000-cpus/); [VideoCardz](https://videocardz.com/newz/asus-and-msi-demonstrate-resizeable-bar-amd-smart-access-memory-working-on-zen-and-zen2-cpus); [Notebookcheck](https://www.notebookcheck.net/Here-is-why-AMD-might-never-include-Smart-Access-Memory-support-on-Ryzen-3000-and-older-models-while-6-year-old-Intel-CPUs-can-still-benefit-from-this-feature.508036.0.html)
- Relato (anedótico) de que ASRock A320M-HDV R4.0 não oferece ReBAR — [Tom's Hardware fórum](https://forums.tomshardware.com/threads/is-it-worth-it-buying-a-good-mainboard-for-performance-especially-for-smart-access-memory-resizable-bar.3727979/)
- Arc B580 perdia até ~30% com CPU intermediário; drivers de ago–set/2025 melhoraram muito com Ryzen 5 5600, mas o Ryzen 5 2600 (Zen+, mesma geração do 1600 AF) "ainda apanha" em muitos jogos — [TechSpot B580 CPU antigo](https://www.techspot.com/news/106212-intel-arc-b580-massively-underperforms-when-paired-older.html); [PC Gamer](https://www.pcgamer.com/hardware/graphics-cards/intels-quietly-buffed-its-gpu-drivers-to-fix-gaming-frame-rate-issues-with-some-older-processors); [Club386](https://www.club386.com/intel-seems-to-have-fixed-its-arc-driver-overhead-boosting-performance-by-up-to-36/)

### Inferences
- Ordem de custo por FPS (GPU nova, PC atual): RX 7600 (R$ 1.900, ~90 FPS 1080p em preset alto com CPU rápido) é a mais barata por FPS. A RX 6600 nova (R$ 2.327) custa MAIS que a RX 7600 e é ~10% mais lenta: não faz sentido nova. RTX 3060 12 GB (R$ 2.100) tem média parecida com a RX 7600 e 1% low melhor (12 GB), mas custa ~R$ 200 a mais e a NVIDIA tem mais sobrecarga de driver com CPU fraco. RTX 5060 (R$ 2.665) e RX 9060 XT 8 GB (R$ 2.900–3.200) ficam ~35–45% acima da RX 7600 em GPU pura, mas com o 1600 AF esse ganho não aparece (gargalo de CPU).
- Estimativa de RX 9060 XT 8 GB no Fortnite 1080p Alto/Épico com CPU forte: ~125–145 FPS (90 FPS da RX 7600 × 1,40–1,44, e o dado de 145 FPS da GPU101). Estimativa, não medição.
- Entre as GPUs da faixa, a RX 9060 XT é a única com link PCIe x16 (dado de especificação conhecido, não verificado nesta pesquisa); RX 6600/7600 e RTX 4060/5050/5060/5060 Ti são x8. Num A320 (PCIe 3.0), placas x8 de 8 GB ficam mais vulneráveis quando a VRAM estoura. No Fortnite em 1080p Alto sem Lumen/RT a VRAM de 8 GB costuma bastar, então a perda esperada da RX 7600 é de um dígito.
- Arc B570/B580: evitar neste PC. Sem ReBAR (Zen+ e A320) a Arc perde muito, e a sobrecarga de driver em CPU Zen+ continua.
- RX 5700 XT usada: mais força bruta que a RX 6600, mas 225 W, placa de 2019 sem suporte a DX12 Ultimate. Com a fonte atual sob suspeita, é a pior escolha de usada para este PC.
- 768p: com 1366x768 (~51% dos pixels de 1080p), qualquer GPU dessa lista chega antes ao limite do CPU 1600 AF. Na resolução atual, o CPU vira o gargalo bem mais cedo.

### Gaps
- Não achei teste de Fortnite UE5 com preset e API declarados (DX12 Alto/Épico, Nanite/Lumen on/off) cobrindo RX 7600, RX 9060 XT, RTX 5060 e B580 lado a lado. A TechSpot bloqueou a leitura completa (HTTP 403); só vi trechos.
- Nenhum benchmark de Fortnite em 1366x768 foi encontrado para nenhuma GPU.
- Preços de usadas (RX 6600, RX 6600 XT, RX 6650 XT, RX 5700 XT) em OLX/Mercado Livre em 2026: não encontrei dados confiáveis.
- Potência e fonte oficial recomendada para RX 7600, RX 6600, RTX 5060, RTX 3060 e Arc B580 não foram confirmadas nesta pesquisa. Valores conhecidos de especificação, NÃO verificados aqui: RX 7600 ~165 W (AMD recomenda 550 W), RTX 5060 ~145 W (NVIDIA 550 W), RTX 3060 ~170 W, RX 6600 ~132 W, Arc B580 ~190 W, RX 570 ~150 W.
- O suporte a ReBAR na A320M-HD com BIOS P10.08 e Ryzen 5000 não foi confirmado (outro pesquisador cuida da BIOS).

---

## 2. Processadores AM4 para a A320M-HD (5500, 5600, 5600X, 5700X, 5700X3D, 5800X3D): preço e ganho no Fortnite

### Takeaway
O Ryzen 5 5600 (≈R$ 830) é o melhor custo por FPS de CPU e quase dobra o teto de FPS do 1600 AF em cenas limitadas pelo CPU. O 5500 (≈R$ 510) é a opção mais barata. O 5700X3D/5800X3D (≈R$ 1.650–1.940) rende ~20–30% a mais que o 5600, mas custa o dobro e é de 105 W (a VRM da A320 precisa ser verificada).

### Cited Findings
- Preços HardwareBarato (verificados em 10/11/2026 14:07): Ryzen 5 5500 R$ 509,99; Ryzen 5 5600 R$ 829,99; Ryzen 7 5700X R$ 965,20; Ryzen 5 5600GT R$ 999,99; Ryzen 5 5600X R$ 1.039,99; Ryzen 7 5800X3D R$ 1.804,02 (com cupom) — [HardwareBarato Processadores](https://www.hardwarebarato.com/produtos/processadores)
- Ryzen 7 5700X3D: Terabyte R$ 1.939,99 (outra oferta R$ 1.648,99 à vista); OLX ~R$ 1.550–1.850; Pelando registrou R$ 1.699; HardwareBarato mostrou Shopee a R$ 2.759,99 (fora da faixa) — [Terabyte 5700X3D](https://www.terabyteshop.com.br/produto/27329/processador-amd-ryzen-7-5700x3d-30ghz-41ghz-turbo-8-cores-16-threads-am4-sem-cooler-100-100001503wof); [Pelando](https://www.pelando.com.br/d/ryzen-7-5700x3d-8-nucleos-16-threads-am4-673f); [HardwareBarato 5700X3D](https://www.hardwarebarato.com/produtos/processadores/ryzen-7-5700x3d)
- O 5700X3D foi descontinuado pela AMD (estoque limitado, inclusive no usado) — [Adrenaline](https://www.adrenaline.com.br/amd/ryzen-7-5700x3d-chega-ao-fim-de-vida-amd-descontinua-chip-de-8-nucleos-zen-3/)
- A AMD relançou o 5800X3D ("10th Anniversary Edition"); a TechSpot cita a crise de DRAM como motivo para donos de AM4 evitarem migrar para AM5/DDR5 — [TechSpot 5800X3D Anniversary](https://www.techspot.com/review/3149-amd-ryzen-5800x3d-anniversary-edition/)
- Histórico do Ryzen 5 5600: chegou a menos de R$ 510 em set/2025, subiu a R$ 1.219 em mar/2026 e estava ~R$ 920 na data do artigo; o autor sugere comprar abaixo de R$ 750 — [Achados Fy](https://achadosfy.com.br/ryzen-5-5600-vale-a-pena-2026/)
- TechSpot (2022, Fortnite PRÉ-UE5, ressalva): em cenário limitado pelo CPU (Médio), o 5600 foi quase 80% mais rápido que o Ryzen 5 1600; o 1600 "luta para manter acima de 150 FPS", enquanto o 5600 sustentava 200 FPS — [TechSpot 1600 → 5600](https://www.techspot.com/review/2478-amd-ryzen-5600-upgrade/)
- O 5600 tem 32 MB de L3 contra 16 MB do 1600, boost de 4,4 GHz contra 3,6 GHz e 7 nm contra 14 nm (o 1600 AF é o mesmo silício Zen+ do 2600, em 12 nm) — [HowManyFPS 1600 vs 5600](https://howmanyfps.com/processors/comparisons/ryzen-5-1600-vs-ryzen-5-5600)
- HowManyFPS (agregado, preset não declarado): Fortnite 5600X 117 FPS contra 5700X3D 141 FPS (+20%); na média de mais de 100 jogos, o 5700X3D é 30% mais rápido que o 5600X — [HowManyFPS 5600X vs 5700X3D](https://howmanyfps.com/processors/comparisons/ryzen-5-5600x-vs-ryzen-7-5700x3d)
- Tech4Gamers (DX12, 1080p, Baixo): 5700X 287 FPS contra 5600X 270 FPS; 1% low 166 contra 150 — [Tech4Gamers](https://tech4gamers.com/ryzen-7-5700x-vs-ryzen-5-5600x/)
- CapFrameX: no Fortnite, o DX12 rodou de forma mais estável com muitos jogadores; resultados limitados pelo CPU em 720p valem para 1080p com GPU forte — [CapFrameX](https://www.capframex.com/blog/post/A+CPU+test+with+Fortnite)
- TechSpot sobre o Ryzen 5 5500 ("CPU de US$ 75", na crise de DRAM): é opção "razoável, mas imperfeita" para quem já tem um PC AM4 com GPU decente; no Fortnite (Modo Desempenho) a jogabilidade foi fluida; os autores dizem que "nunca gostaram" do 5500 — [TechSpot DRAM Apocalypse](https://www.techspot.com/review/3073-dram-apocalypse-pc-upgrade/)
- Benchmarks de usuário: RTX 5060 + Ryzen 5 5500 dá 128–137 FPS em 1080p (ver seção 1), ou seja, o 5500 já passa de 120 FPS com GPU adequada — [HowManyFPS](https://howmanyfps.com/benchmarks/fortnite/6a7ef9dcb44fd1064e5d28bb)

### Inferences
- FPS ganho por real com CPU: 5500 (R$ 510) e 5600 (R$ 830) dão o maior salto por real em relação ao 1600 AF (~+60–80% de teto de CPU). 5700X3D/5800X3D (R$ 1.650–1.940) dão mais ~20–30% sobre o 5600 pelo dobro do preço, o que vale só no fim do caminho e com uma GPU forte (RX 9060 XT ou acima).
- O 5700X (R$ 965) está quase no preço do 5600 e é 8 núcleos, mas o Fortnite ganha pouco com isso (+6% na média e +10% no 1% low no teste Tech4Gamers com 5600X); o 5600 continua a melhor relação.
- Com a RX 570 e gráficos bons, trocar só o CPU rende pouco no FPS médio (GPU limitada). Ajuda mais no 1% low, no Modo Desempenho e em 768p.
- O 5500 e o 5600GT só têm PCIe 3.0, o que não importa neste A320 (já é PCIe 3.0). O 5500 tem metade do L3 do 5600 (dado de especificação conhecido, não verificado aqui), o que pesa no Fortnite.
- 5700X3D e 5800X3D (105 W TDP, sem cooler na caixa) numa A320M-HD: a VRM simples precisa ser checada; e precisam de cooler comprado.

### Gaps
- Não encontrei um teste de Fortnite UE5 (2023–2026) com Ryzen 5 1600/1600 AF/2600 contra Ryzen 5000 na mesma GPU. O único teste direto (TechSpot 2022) é pré-UE5.
- Suporte da A320M-HD (BIOS P10.08) a cada CPU e capacidade da VRM para 105 W: fora do meu escopo (outro pesquisador).
- Preço de 5600/5500 usados na OLX/ML não foi coletado.

---

## 3. RAM: 2x8 GB ou 2x16 GB DDR4-3200 CL16

### Takeaway
A DDR4 está em crise de preço (subiu 172% no 1º tri/2026). Um kit 2x8 GB DDR4-3200 sai por ≈R$ 365–600 (marcas de entrada e marketplace) e acima de R$ 1.000 em marcas premium. O ganho no Fortnite é real para Zen+, mas o FPS por real é baixo comparado a GPU e CPU.

### Cited Findings
- DDR4 subiu 172% no 1º trimestre de 2026 (mais que a DDR5, +76%); no Brasil, kits de 32 GB ficaram até 270% mais caros em menos de 6 meses; previsão de escassez até 2027, com queda só em 2028 — [Hardware.com.br](https://www.hardware.com.br/noticias/preco-memoria-ddr4-dispara-172-escassez-dram-crise/amp/); [Tecnoblog](https://tecnoblog.net/noticias/preco-das-memorias-ram-deve-subir-mais-40-diz-analista/)
- Nos EUA, um kit Corsair Vengeance LPX 32 GB DDR4-3200 foi de US$ 47,49 (mai/2025) para US$ 262,99 (jan/2026) — [Club386](https://www.club386.com/?p=131856)
- Mercado Livre (nov/2026): kits 2x8 GB DDR4-3200 entre R$ 368 e R$ 550 (ex.: Silicon Power 2x8 GB 3200 a R$ 364,74; parte é importação) — [Mercado Livre](https://lista.mercadolivre.com.br/2x8gb-ddr4-3200mhz)
- OLX (out/2026, usados): 2x8 GB DDR4-3200 de R$ 500 a R$ 850 — [OLX](https://www.olx.com.br/anuncios/memoria-ram-2x8gb-ddr4)
- Amazon BR: Corsair Vengeance LPX 2x8 GB 3200 a R$ 1.012,30; kits de marca entre R$ 1.000 e R$ 1.300 — [Amazon BR](https://www.amazon.com.br/memoria-ram-ddr4-2x8gb-3200mhz/s?k=memoria+ram+ddr4+2x8gb+3200mhz)
- Terabyte: Corsair Vengeance RGB Pro 2x8 GB 3200 (CL16) a R$ 1.899,90 no PIX (premium RGB); Rise Mode Diamond 2x8 GB 3200 listado (preço não lido, a página deu 403) — [Terabyte Corsair RGB Pro](https://www.terabyteshop.com.br/produto/10606/memoria-ddr4-corsair-vengeance-rgb-pro-cmw16gx4m2c3200c16-16gb-2x8gb-3200mhz); [Terabyte Rise Mode](https://www.terabyteshop.com.br/produto/41986/memoria-ddr4-rise-mode-diamond-series-16gb-2x8gb-3200mhz-preto-rm-d4-2x8g-3200d)
- Canaltech: não comprar RAM por impulso, mas não esperar queda milagrosa — [Canaltech](https://canaltech.com.br/hardware/crise-das-memorias-como-escapar-do-preco-inflado-e-montar-um-pc/)

### Inferences
- Os 12 GB atuais (4+8, 2400) funcionam em dual channel só em 8 GB e o resto em single. Um 2x8 GB 3200 casado ajuda mais o Zen+ (Infinity Fabric ligado ao clock da memória) do que o Zen 3, mas o ganho é sobretudo no 1% low, em cena limitada pelo CPU.
- Com a DDR4 cara, a RAM fica atrás de GPU e CPU no FPS por real. Faz sentido só depois deles, ou se o kit sair por até ~R$ 400. 2x16 GB não traz FPS no Fortnite; para jogar, 16 GB bastam.
- Alternativa barata a avaliar: testar primeiro o XMP/DOCP do kit atual (se ele suportar mais que 2400) antes de comprar. Isso é configuração de BIOS, e a pessoa decide.

### Gaps
- Não encontrei preço atual de kits 2x16 GB DDR4-3200 em lojas brasileiras.
- Não encontrei teste de Fortnite UE5 com DDR4-2400 contra 3200 em Zen+ ou Zen 3.
- Velocidade máxima de RAM suportada pela A320M-HD com cada CPU: não verificada.

---

## 4. Monitor: 1080p 144–180 Hz com FreeSync mais barato no Brasil, e por que importa

### Takeaway
Monitores IPS 24" 1080p 180 Hz com FreeSync custam ≈R$ 580–920 (AOC 24G4/P e LG UltraGear 24GS60F). Sem trocar o monitor de 60 Hz, o jogador nunca vê 120 FPS na tela. Mas um monitor 1080p aumenta a carga da GPU (~2x os pixels de 768p), então ele deve vir junto ou depois da GPU nova.

### Cited Findings
- LG UltraGear 24GS60F-B (IPS, 180 Hz, 1 ms, FreeSync/G-Sync compatível, HDR10, DP e HDMI): Kabum R$ 1.166,67 (página, sem data); R$ 919,99 na Kabum (agregador, "atualizado há 3 dias"); Canaltech registrou R$ 881,99 com cupom e R$ 675,61 no PIX na Amazon (data não informada); Oficina da Net: "preço atual" R$ 867,43, menor histórico R$ 566 (10/11/2025) — [Kabum 24GS60F](https://www.kabum.com.br/produto/617865/monitor-gamer-lg-ultragear-24-led-180hz-1ms-hdr10-amd-freesync-displayport-hdmi-24gs60f-b); [Canaltech](https://canaltech.com.br/hardware/amazon-derruba-preco-do-monitor-lg-ultragear-24-para-r-675-no-pix/); [Oficina da Net](https://www.oficinadanet.com.br/monitores/lg-ultragear-24gs60f/rivais)
- Guias brasileiros de 2026 apontam o LG 24GS60F como melhor custo-benefício (preço-alvo ~R$ 600–750) e a faixa de R$ 600–900 para 180 Hz — [Guia dos Periféricos](https://www.guiadosperifericos.com.br/melhores-monitores-custo-beneficio/); [Promotop](https://promotop.net/blog/os-7-melhores-monitores-gamer-custo-beneficio-em-2026-modelos-baratos-ate-144hz-180hz-240hz-curvo-ultrawide-e-4k/)
- AOC 24G4/P (IPS 1080p, 180 Hz, 0,5 ms MPRT, ajuste de altura): Mercado Livre R$ 582,84 com cupom (26/06/2026); R$ 592 com cupom (Canaltech, sem data); Zoom menor preço R$ 699,89 (sem data); R$ 659 na Black Friday 2025 — [Zoom 24G4/P](https://www.zoom.com.br/monitor/monitor-gamer-aoc-24-quot-180hz-0-5ms-ips-ajuste-de-altura-24g4-p); [Canaltech AOC](https://canaltech.com.br/hardware/monitor-gamer-aoc-24-180hz-por-apenas-r-592-com-cupom-no-mercado-livre/); [Olhar Digital](https://olhardigital.com.br/2025/11/28/reviews/oferta-de-black-friday-monitor-gamer-para-quem-quer-a-melhor-experiencia-visual-possivel/)
- AOC 24G15N/24G15N2 (24", 1080p, 180 Hz, FreeSync, HDMI 2.0 e DP): sem preço brasileiro confirmado — [AOC 24G15N2](https://www.aoc.com/pt/gaming/monitors/24g15n2)

### Inferences
- Num monitor de 60 Hz, a tela mostra no máximo 60 imagens por segundo. Rodar a 120 FPS ainda reduz um pouco a latência de entrada, mas o jogador não vê 120 quadros, e sem FreeSync aparece tearing ou o V-Sync acrescenta atraso. Para "ver" 120 FPS é preciso monitor de 120 Hz ou mais. Com 180 Hz e FreeSync, quedas de 120 para 90 FPS ficam suaves (dentro da faixa VRR).
- A RX 570 (Polaris) suporta FreeSync, então um monitor FreeSync já ajudaria a suavidade antes da troca de GPU (especificação conhecida, não verificada aqui). Mas em 1080p nativo a RX 570 perde FPS em relação a 768p; no curto prazo seria preciso usar resolução de renderização menor (TSR/FSR) no 1080p.
- No custo por FPS percebido, o monitor vem depois da GPU, e junto com ou depois do CPU. Sozinho, ele não aumenta o FPS.

### Gaps
- Não achei modelos 144/165 Hz mais baratos que R$ 580 com preço confirmado em nov/2026 (marcas nacionais como Pichau, Mancer, Husky, Redragon não apareceram nos resultados).
- Nenhum preço da Pichau ou Terabyte foi confirmado para o 24GS60F ou o 24G4/P.

---

## 5. Fonte (PSU): modelos confiáveis 550–650 W Bronze/Gold no Brasil e mínimo seguro por GPU

### Takeaway
Uma 650 W 80 Plus Gold de linha atual custa ≈R$ 340–555 (Cooler Master MWE Gold 650 V3, MSI MAG A650GL). As Bronze populares (MSI MAG A650BN, Corsair CX650) são tier C na lista SPL. Toda GPU nova da lista consome 115–190 W, e uma boa 550–650 W sobra. O ponto não é potência, é qualidade e a suspeita sobre a fonte atual.

### Cited Findings
- Cooler Master MWE Gold 650 V3 (ATX 3.1, 80 Plus Gold): Pichau R$ 339,99 no PIX (R$ 399,99 no cartão); Kabum R$ 337–468 no PIX (duas páginas diferentes); Mercado Livre R$ 387–449 — [Pichau MWE Gold 650 V3](https://www.pichau.com.br/fonte-cooler-master-mwe-gold-650-v3-650w-atx-3-1-80-plus-gold-preto-mpe-6502-acaag-3bbr); [Kabum MWE Gold 650 V3](https://www.kabum.com.br/produto/923371/fonte-cooler-master-atx-650w-mwe-gold-v3-80-plus-gold)
- MSI MAG A650GL (80 Plus Gold, modular): Kabum R$ 554,19; Terabyte R$ 521,64–549,09; Mercado Livre R$ 590 — [Kabum A650GL](https://www.kabum.com.br/produto/592392/fonte-msi-mag-a650gl-650w-80-plus-gold-modular-pfc-ativo-preto); [Terabyte A650GL](https://www.terabyteshop.com.br/produto/31695/fonte-msi-mag-a650gl-650w-80-plus-gold-pfc-ativo-black)
- MSI MAG A650BN (Bronze): R$ 286,76 (Magalu via Buscapé) a R$ 409,99 (Terabyte); Corsair CX650: R$ 380–411 — [Terabyte A650BN](https://www.terabyteshop.com.br/produto/23304/fonte-msi-mag-a650bn-650w-80-plus-bronze-pfc-ativo-black); [Buscapé 650W Bronze](https://www.buscape.com.br/busca/650w+80+plus+bronze)
- A650BN listada como tier C na lista de PSUs (fórum Tom's e wiki comunitária); CX650 tier C (há versões 2017 e 2023) — [Tom's Hardware fórum](https://forums.tomshardware.com/threads/msi-a650bn-vs-corsair-cx650-2023-new-model-for-ryzen-3600-and-rtx-3060.3839095); [LTT Corsair CX](https://linustechtips.com/topic/1627847-corsair-cx/)
- Lista SPL: criada por Sir ProvidenceLaw com revisores de PSU; o tier C é indicado para "PCs gamer de orçamento" com GPUs de baixo consumo — [esportstales PSU tier list](https://www.esportstales.com/tech-tips/psu-tier-list)
- RX 9060 XT: AMD indica fonte mínima de 450 W; um conector de 8 pinos; ATX 3.x não é necessário — [Evetech](https://evezone.evetech.co.za/build-lab/rx-9060-xt-psu-wattage-guide); [TechSpot](https://www.techspot.com/news/107090-amd-radeon-9060-xt-details-surface-8gb-16gb.html)
- Corsair RM650e: nenhum preço confiável em Kabum ou Pichau (só um anúncio de R$ 1.099 no ML, fora da faixa) — [Mercado Livre 650W Gold](https://lista.mercadolivre.com.br/fonte-650w-80-plus-gold)

### Inferences
- Consumo estimado do PC com RX 7600 ou RX 9060 XT + Ryzen 5 5600: ~280–330 W no jogo. Qualquer 550–650 W de qualidade (tier B ou melhor) sobra. Com 5700X3D/5800X3D (105 W), ~330–380 W, e uma 650 W continua confortável.
- Mínimo seguro sugerido (qualidade tier B ou melhor): RX 6600/RTX 4060/RTX 5050 → 450–550 W; RX 7600/RTX 5060/RTX 3060/RX 9060 XT → 550 W; Arc B580/RX 5700 XT → 600–650 W. Como a fonte atual é desconhecida e houve Kernel-Power 41, a troca da fonte deve vir ANTES ou JUNTO de qualquer GPU nova.
- +12 V em 11,56 V: dentro da tolerância ATX de ±5% (11,40–12,60 V), mas perto do limite; leituras por software (Super I/O) são imprecisas. Isso não prova defeito, mas reforça a troca preventiva. A tolerância vem da especificação ATX12V, não buscada nesta pesquisa.
- Pelo preço, a MWE Gold 650 V3 (~R$ 340) é a escolha óbvia, SE estiver em tier B ou melhor na lista SPL atual (não confirmado aqui). A A650GL (~R$ 520–555) é a alternativa modular.

### Gaps
- Não consegui abrir a planilha SPL atual para confirmar o tier da Cooler Master MWE Gold 650 V3 e da MSI MAG A650GL (pelo que se sabe, ambas costumam ficar em tier B, mas isso não foi verificado aqui). Outras candidatas (Corsair RM650e, XPG Core Reactor II, Montech Century II, Gigabyte UD650GM) ficaram sem preço confiável.
- Fonte oficial recomendada pela AMD/NVIDIA/Intel para RX 7600, RTX 5060, RTX 3060 e Arc B580 não foi verificada nesta pesquisa.

---

## 6. Refrigeração: coolers torre baratos e fans

### Takeaway
O Thermalright Assassin X 120 Refined SE V2 (≈R$ 160) é o cooler torre mais barato com reputação boa. O DeepCool AK400 (≈R$ 220–240) é o melhor em ruído e temperatura da faixa. Só é necessário se o CPU vier sem cooler (5700X3D/5800X3D) ou se o Wraith Stealth esquentar ou fizer barulho.

### Cited Findings
- Thermalright Assassin X 120 Refined SE V2: Terabyte R$ 159,99 (página atualizada há ~26 dias) — [Terabyte Assassin X 120 R SE V2](https://www.terabyteshop.com.br/produto/29504/cooler-para-processador-thermalright-assassin-x-120-r-se-v2-120mm-intel-amd-preto)
- DeepCool AK400 Digital SE: Terabyte R$ 239,99 no PIX (branco R$ 219,99); um preço antigo da Kabum a R$ 473,81 parece fora da faixa — [Amazon BR AK400](https://www.amazon.com.br/air-cooler-deepcool-ak400/s?k=air+cooler+deepcool+ak400); [Melhora o Preço](https://www.melhoraopreco.com.br/ofertas/kabum/5876919)
- Thermalright Assassin X 120 R Digital ARGB: R$ 233,92–239,99 (Amazon com cupom / Setup Ninja) — [Setup Ninja](https://www.setupninja.com.br/cooler-thermalright-assassin-x-120-r-digital-argb-display-digital-120mm-intelamd-preto-assassin-x-120-r-digital)
- GamersNexus: o AK400 teve a melhor relação ruído/temperatura entre os baratos testados; o Assassin X 120 R SE é o concorrente de preço baixo (teste de 2022) — [GamersNexus AK400](https://gamersnexus.net/coolers/best-cheap-cpu-coolers-benchmarked-deepcool-ak400-review)
- O 5700X3D é vendido "sem cooler" — [Terabyte 5700X3D](https://www.terabyteshop.com.br/produto/27329/processador-amd-ryzen-7-5700x3d-30ghz-41ghz-turbo-8-cores-16-threads-am4-sem-cooler-100-100001503wof)

### Inferences
- Para 5500 ou 5600 (65 W, vêm com Wraith Stealth, dado conhecido não verificado aqui), o cooler é opcional. Ele reduz ruído e evita queda de boost por temperatura, mas o ganho de FPS é pequeno ou nulo. Para 5700X3D/5800X3D, um cooler torre é obrigatório (Assassin X 120 R SE V2 por ~R$ 160 basta).
- Sem medição de temperatura no jogo, cooler e fans entram como "linha no fim", salvo se o HWiNFO mostrar throttling.

### Gaps
- Preços de fans de gabinete (Rise Mode, PCYes, Thermalright TL-C12, Arctic P12) e de coolers Rise Mode/PCYes não foram coletados.
- Não há dado de temperatura do 1600 AF ou da RX 570 deste PC no escopo desta pesquisa.

---

## 7. Caminhos de upgrade ordenados por FPS de Fortnite por real

### Takeaway
A ordem com melhor FPS por real neste PC é: (0) fonte de qualidade como pré-requisito, (1) GPU RX 7600, (2) CPU Ryzen 5 5600, (3) monitor 1080p 180 Hz FreeSync, (4) GPU ou CPU de topo AM4 (RX 9060 XT + 5700X3D/5800X3D). Os ~120 FPS em 1080p com gráficos bons exigem pelo menos RX 7600 + Ryzen 5 5600 (≈R$ 3.100–3.250 com fonte), e o monitor de 180 Hz (≈+R$ 600–900) é o que permite ver esses 120 FPS.

### Cited Findings (base dos números usados nos caminhos)
- Preços: RX 7600 R$ 1.899,99; RX 9060 XT 8 GB R$ 2.899,99–3.199,99; RX 9060 XT 16 GB R$ 3.899,99; Ryzen 5 5500 R$ 509,99; Ryzen 5 5600 R$ 829,99; 5800X3D R$ 1.804,02 (cupom); 5700X3D R$ 1.648,99–1.939,99 — [HardwareBarato GPUs](https://www.hardwarebarato.com/produtos/placas-de-video); [HardwareBarato CPUs](https://www.hardwarebarato.com/produtos/processadores); [Terabyte 5700X3D](https://www.terabyteshop.com.br/produto/27329/processador-amd-ryzen-7-5700x3d-30ghz-41ghz-turbo-8-cores-16-threads-am4-sem-cooler-100-100001503wof)
- Fonte: MWE Gold 650 V3 R$ 339,99 (Pichau PIX); cooler Assassin X 120 R SE V2 R$ 159,99; monitor AOC 24G4/P R$ 583–700; LG 24GS60F R$ 676–920 — [Pichau](https://www.pichau.com.br/fonte-cooler-master-mwe-gold-650-v3-650w-atx-3-1-80-plus-gold-preto-mpe-6502-acaag-3bbr); [Terabyte](https://www.terabyteshop.com.br/produto/29504/cooler-para-processador-thermalright-assassin-x-120-r-se-v2-120mm-intel-amd-preto); [Zoom 24G4/P](https://www.zoom.com.br/monitor/monitor-gamer-aoc-24-quot-180hz-0-5ms-ips-ajuste-de-altura-24g4-p); [Oficina da Net 24GS60F](https://www.oficinadanet.com.br/monitores/lg-ultragear-24gs60f/rivais)
- Desempenho: RX 7600 ~90 FPS 1080p (TechSpot 2023, CPU rápido); RX 9060 XT 8 GB +40–44% sobre a RX 7600; RTX 5060 + Ryzen 5 5500 = 128–137 FPS 1080p; 5600 ~80% mais rápido que o 1600 em cena limitada por CPU (pré-UE5); RX 570 ~33 FPS 1080p Alto / ~62 otimizado — [TechSpot RX 7600](https://www.techspot.com/review/2686-amd-radeon-7600/); [TechSpot Stagnation](https://www.techspot.com/review/3016-amd-radeon-60-gpu-class/); [HowManyFPS](https://howmanyfps.com/benchmarks/fortnite/6a7ef9dcb44fd1064e5d28bb); [TechSpot 1600→5600](https://www.techspot.com/review/2478-amd-ryzen-5600-upgrade/); [FrameCoach](https://theframecoach.com/best-settings/amd-rx-570/fortnite)

### Inferences (estimativas, NÃO medições; DX12 com preset "Alto" e Nanite/Lumen desligados ou baixos, salvo indicação)

| Caminho | Itens (preço nov/2026) | Total aprox. | Fortnite esperado | Gargalo principal depois |
|---|---|---|---|---|
| Hoje | RX 570 4 GB + 1600 AF | R$ 0 | ~35–60 FPS 1080p Alto; ~55–80 em 768p (estimado) | GPU (RX 570, 4 GB) |
| A — "R$ 350–550" | Fonte 650 W Gold (MWE Gold 650 V3 ~R$ 340, ou A650GL ~R$ 520–555) | R$ 340–555 | +0 FPS; tira o risco de fonte e prepara para a GPU | GPU |
| A' (alternativa) | Ryzen 5 5500 (R$ 510) | R$ 510 | Pouco ganho no Alto (GPU limita); ganho grande no Modo Desempenho/768p e no 1% low | GPU |
| B — "≈R$ 2.250" | RX 7600 (R$ 1.900) + fonte (R$ 340) | ≈R$ 2.240 | ~80–100 FPS 1080p Alto (o 1600 AF segura o 1% low); em 768p o CPU limita antes | CPU (1600 AF) e monitor 60 Hz |
| C — "≈R$ 3.250" | B + Ryzen 5 5600 (R$ 830) + cooler opcional (R$ 160) | ≈R$ 3.070–3.230 | ~110–130 FPS 1080p Alto (≈120 com TSR/FSR Qualidade); o 1% low melhora muito | GPU (RX 7600) e monitor 60 Hz |
| C+ — "≈R$ 3.900" | C + monitor 1080p 180 Hz FreeSync (AOC 24G4/P ~R$ 600–700) | ≈R$ 3.700–3.950 | Mesmo FPS de C, agora visível (120 FPS reais na tela, VRR suaviza quedas) | GPU |
| D — "≈R$ 5.000–6.300" | RX 9060 XT 8 GB (R$ 2.900–3.200) + 5700X3D/5800X3D (R$ 1.650–1.940) + fonte (R$ 340) + cooler (R$ 160) + monitor (R$ 600–700) | ≈R$ 5.650–6.340 (≈R$ 5.050–5.640 sem monitor) | ~130–150 FPS 1080p Alto/Épico sem RT, com 1% low firme acima de 100 | Monitor/limite da plataforma AM4 e PCIe 3.0 |

- FPS ganho por real (aprox.): B ≈ +45–50 FPS por R$ 2.240 (≈R$ 45–50 por FPS ganho); o passo C (5600) ≈ +25–35 FPS por R$ 830–990 (≈R$ 25–35 por FPS, o MELHOR por real, mas só depois da GPU); o passo D (9060 XT + X3D no lugar de 7600 + 5600) ≈ +20–30 FPS por mais ~R$ 2.700–3.000 (≈R$ 100+ por FPS, o pior). O monitor não soma FPS, mas é o que permite ver acima de 60.
- Ordem alternativa, CPU primeiro (5600 com a RX 570): ganho quase nulo no preset Alto (GPU limitada), então a GPU deve vir primeiro se o objetivo for "gráficos bons".
- RTX 5060 (R$ 2.665) no lugar da RX 7600 no caminho C: +~R$ 765 por ~+20–35% de GPU pura, porém com link x8 em PCIe 3.0, 8 GB e sobrecarga de driver da NVIDIA em CPU médio. Pior por real que a RX 7600 neste A320. A RX 9060 XT 8 GB (x16) é o melhor "passo acima" se o orçamento permitir.
- Ficar em 768p com a GPU nova: o FPS sobe, mas sem monitor de 120 Hz ou mais o ganho visível fica em 60. Com RX 7600 + 1600 AF em 768p, o gargalo fica totalmente no CPU.

### Gaps
- Todos os números de FPS dos caminhos são estimativas combinando testes diferentes (CPU, preset, versão do jogo e driver variam). Nenhuma fonte testou exatamente "RX 7600/9060 XT + Ryzen 5 1600 AF/5600 em A320, Fortnite DX12 Alto, 1080p ou 768p".
- A validação real exige medir neste PC (PresentMon, conforme o CLAUDE.md) antes e depois de cada passo.
- Compatibilidade de BIOS e VRM da A320M-HD para 5000/X3D: outro pesquisador.
