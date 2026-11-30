# CPU, RAM, refrigeração e plataforma: Ryzen 5 1600 AF + ASRock A320M-HD (Fortnite)

Observação de método: o site oficial da ASRock (asrock.com, páginas de especificação, lista de CPUs, BIOS e QVL) está atrás de uma verificação anti-robô (Imperva com caixa de "não sou robô"). Não foi contornada. As informações oficiais da ASRock abaixo vêm do **manual oficial em PDF** (download.asrock.com, versão 1.0, outubro de 2017), que foi baixado e lido em texto. Vários sites (TechSpot, Igor's Lab, Pangoly, Fortnite.com) responderam 403; nesses casos, o dado vem do resumo do buscador e está marcado como tal.

## 1. Refrigeração: cooler de fábrica, temperaturas normais, limite térmico e o que 95 °C a 39 W indica

### Takeaway
O 1600 AF vem com o Wraith Stealth. Num Ryzen 5 2600 (mesmo silício de 12 nm, mesma classe de 65 W), esse cooler segura cerca de 72 °C após 1 hora de Blender em ambiente de 21-22 °C. Ficar em 95 °C (limite térmico) com só 39 W, e em 72 °C quase parado, está fora do normal em mais de 20 °C: aponta para mau contato, pasta seca, poeira ou ventoinha sem acelerar, e não para um limite do processador.

### Cited Findings
- O 1600 AF passou a vir com o cooler **Wraith Stealth** (o 1600 original vinha com o Wraith Spire, maior) — [Notebookcheck](https://www.notebookcheck.net/The-US-85-AMD-Ryzen-5-1600-AF-looks-to-be-a-new-12nm-Zen-part-and-even-outperforms-the-Ryzen-5-2600.447885.0.html); a Gamers Nexus confirma: AMD trocou para "the smaller Wraith Stealth cooler", o mesmo do R5 2600 — [Gamers Nexus, review 1600 AF](https://gamersnexus.net/hwreviews/3547-amd-r5-1600-af-cpu-review-best-cpu-under-100).
- Gamers Nexus mediu o 1600 AF segurando **3674 MHz fixos em todos os núcleos** (Blender) e **3699 MHz** em um núcleo (Cinebench R20), sem oscilação; o 1600 original ("AE") fazia 3399 MHz em todos os núcleos. Desempenho em jogos "aproximadamente equivalente a um R5 2600" (ex.: Shadow of the Tomb Raider 1080p 118 FPS no 1600 AF contra ~116 no 2600). O 1600 AF chegou a 4,2 GHz a 1,4 V manualmente. A GN **não** publicou temperaturas nem consumo nessa review — [Gamers Nexus](https://gamersnexus.net/hwreviews/3547-amd-r5-1600-af-cpu-review-best-cpu-under-100).
- Teste de coolers de fábrica da TechSpot, num **Ryzen 5 2600** com Wraith Stealth: cerca de **72 °C** na configuração de fábrica (carga de Blender por 1 hora e sessão de 30 min de Overwatch); com overclock de 4 GHz em todos os núcleos chegou a **87 °C**, com a ventoinha a **~2700 RPM** (o texto fala também em ~2000 RPM em outra leitura). Dado obtido pelo resumo do buscador; a página respondeu 403 — [TechSpot, Wraith Prism vs Spire vs Stealth](https://www.techspot.com/review/1635-amd-wraith-coolers-compared).
- Review do Ryzen 5 2600 (ambiente 21-22 °C): na configuração de fábrica "o pequeno Wraith Stealth faz um bom trabalho" e é muito silencioso — [TechSpot, Ryzen 5 2600, temperaturas](https://www.techspot.com/review/1614-ryzen-2600/page5.html).
- Relato de usuário: 1600 AF com Wraith Stealth chega a 80-85 °C em carga total (sem método nem temperatura ambiente) — [Linus Tech Tips fórum](https://linustechtips.com/topic/1333377-ryzen-5-1600af-cooling/).
- RPM máximo do Wraith Stealth: **dados conflitantes**. Uma loja lista 1900 RPM e "65 W de TDP máximo no AM4" — [ComputerOrbit](https://ca.computerorbit.com/products/amd-wraith-stealth-stock-am4-cpu-cooler); a TechSpot mediu ~2700 RPM no teste com overclock — [TechSpot](https://www.techspot.com/review/1635-amd-wraith-coolers-compared). Não foi encontrada ficha oficial da AMD com o RPM.
- **Offset de Tctl**: a tabela da Guru3D lista o Ryzen 5 2600 com **offset de 0 °C** (Tctl = temperatura real); só os modelos "X" da 1ª geração tinham +20 °C — [Guru3D, R5 2600, consumo/temperaturas](https://www.guru3d.com/articles-pages/amd-ryzen-5-2600-review,7.html); relato de fórum: Ryzen sem "X" estrangula a **95 °C** reais, e os "X" com offset de +20 °C mostram 115 °C — [Tom's Hardware fórum](https://forums.tomshardware.com/threads/what-is-the-temperature-in-which-a-ryzen-5-2600-starts-to-throttle.3781639).
- O Precision Boost 2 (Ryzen 2000 e mais novos) decide o clock com base em temperatura, tipo de carga, núcleos ativos e consumo — [AMD, artigo CPU-PB2](https://www.amd.com/en/resources/support-articles/faqs/cpu-pb2.html).
- Limite de potência de fábrica de um processador AM4 de 65 W: **PPT = 88 W** (regra ~TDP × 1,35) — [Tom's Hardware](https://www.tomshardware.com/news/amd-corrects-socket-am5-for-ryzen-7000-power-specs-230w-peak-power-170w-tdp).

### Inferences
- Medido no PC: no Fortnite, **Tctl 95 °C fixo, "Thermal Limit" 100 % no HWiNFO, clock médio ~2,76 GHz, PPT ~39 W**. Como o PPT de fábrica é 88 W, o processador está usando menos da metade do limite de potência: **quem segura o clock é a temperatura, não a energia**. Contra os ~3,67 GHz que o 1600 AF sustenta normalmente em todos os núcleos (GN), 2,76 GHz é **cerca de 25 % a menos de clock**.
- O Ryzen 5 2600 com o mesmo Wraith Stealth fica em ~72 °C com carga mais pesada (Blender, provavelmente bem acima de 39 W). Este PC chega a 95 °C com 39 W: a diferença de **mais de 20 °C com menos carga** só se explica por transferência de calor ruim. Ordem provável das causas (da mais provável para a menos): (1) pasta térmica seca ou mal aplicada, ou cooler mal assentado/parafusos desiguais; (2) dissipador entupido de poeira; (3) ventoinha que não acelera (fixa em ~1.900-1.975 RPM em qualquer temperatura); (4) gabinete quente (placa ~63 °C e SSD ~63 °C no jogo indicam ar interno quente, que piora tudo).
- 72 °C com 4 % de carga também é anormal para um processador que, parado, consome poucos watts; isso reforça a hipótese de contato/pasta ruim (temperatura sobe muito com pouca energia). Ressalva: abaixo de ~20-25 W os sensores de Ryzen antigos podiam dar leituras estranhas (Tom's Hardware, sobre o 1500X), mas 72 °C constantes não se explicam por isso.
- RPM fixo em ~1.900-1.975: se o máximo real do Stealth for ~2.700-2.800 RPM, a ventoinha **não está acelerando** (modo Silent, curva personalizada baixa ou modo DC/PWM errado). Se o máximo da unidade for ~2.000 RPM (loja), ela já está no máximo e a causa principal é contato/pasta/poeira. Teste simples para separar: colocar "Full Speed" na BIOS e ver se o RPM sobe.
- Ganho esperado de consertar a refrigeração: voltar a ~3,6-3,7 GHz sustentados (+25-30 % de clock). Em cenas limitadas pela CPU (que é onde estão 294 de 295 travadas > 100 ms medidas), o FPS na mesma arquitetura sobe aproximadamente na proporção do clock; esse é provavelmente o maior ganho de custo zero ou quase zero disponível.
- Ação de baixo custo sugerida (para a pessoa decidir): limpar poeira, trocar a pasta (pasta comum de boa marca), reapertar o Stealth em X; se a temperatura continuar alta, um cooler de torre simples de 120 mm (classe ~150 W) resolve com folga um processador de 65 W.

### Gaps
- Não achei ficha oficial da AMD (amd.com deu timeout) com "Max. Operating Temperature" do 1600 AF; os 95 °C vêm do padrão do Ryzen 2000 sem "X" (Guru3D e fórum) e do próprio "Thermal Limit 100 %" medido no HWiNFO.
- Não achei medição publicada de quanto clock o Zen+ perde por grau acima do limite; o número do PC (2,76 GHz) é a melhor evidência.
- Não achei temperatura parada (idle) de referência publicada para 1600 AF + Stealth.
- RPM máximo oficial do Wraith Stealth não confirmado (1900 vs ~2700-2800 RPM nas fontes).

## 2. Controle de ventoinhas na BIOS da A320M-HD e conectores de ventoinha

### Takeaway
A A320M-HD tem 3 conectores de ventoinha: CPU_FAN1 (4 pinos), CHA_FAN1 (4 pinos) e CHA_FAN2 (3 pinos). Na BIOS, em H/W Monitor, "CPU Fan 1 Setting" permite escolher um modo pronto ou "Customize" com 5 pontos de temperatura e velocidade; o gabinete pode receber ventoinhas nos dois conectores CHA_FAN.

### Cited Findings
- Layout oficial: CPU_FAN1 (nº 2), CHA_FAN2 (nº 15) e CHA_FAN1 (nº 20); 2 slots DDR4 (DDR4_A1, DDR4_A2) — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- Tipos de conector: "4-pin CHA_FAN1", "3-pin CHA_FAN2", "4-pin CPU_FAN1"; a placa tem conector de CPU de 4 pinos ("Quiet Fan") e uma ventoinha de 3 pinos deve ser ligada nos pinos 1-3 — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- Tela "Hardware Health Event Monitoring" (aba H/W Monitor): "CPU Fan 1 Setting — Select a fan mode for CPU Fan 1, or choose Customize to set 5 CPU temperatures and assign a respective fan speed for each temperature"; o mesmo para "Chassis Fan 1 Setting"; há "Chassis Fan 1 Temp Source" (escolher qual sensor comanda a ventoinha do gabinete) e "Over Temperature Protection" (desliga o PC se a placa superaquecer) — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- O manual recomenda ligar uma ventoinha de gabinete em CHA_FAN1 ou CHA_FAN2 "para um ambiente térmico melhor" — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- Barra de menus da BIOS: Main, OC Tweaker, Advanced, Tool, H/W Monitor, Boot, Security, Exit — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).

### Inferences
- O manual de 2017 não lista os nomes exatos dos modos prontos; nas BIOS ASRock dessa geração costumam ser Silent / Standard / Performance / Full Speed / Customize, e pode existir "CPU Fan 1 Control Mode" (Auto/PWM/DC) em BIOS mais novas como a P10.08. Isso deve ser conferido na tela da própria BIOS (só leitura antes de mudar).
- Passos práticos (a pessoa executa): H/W Monitor > CPU Fan 1 Setting > **Full Speed** (teste) ou **Customize** com curva agressiva (ex.: 50 °C → 50 %, 60 °C → 70 %, 70 °C → 85 %, 75 °C → 100 %). Se a ventoinha do Stealth é de 4 pinos, o modo deve ser PWM/Auto. Anotar o valor antigo antes (regra de backup do projeto; foto da tela serve).
- Gabinete quente (placa e SSD a ~63 °C): no mínimo 1 ventoinha puxando ar frio na frente e 1 jogando ar quente para fora atrás, ligadas em CHA_FAN1/CHA_FAN2 com curva pela temperatura da CPU.

### Gaps
- Não foi possível abrir a página oficial nem as notas da BIOS P10.08 para conferir se a tela de ventoinhas mudou desde o manual de 2017 (site da ASRock com verificação anti-robô).

## 3. Quanto o Fortnite depende da CPU e quanto o estrangulamento custa (Zen+ vs Zen 2/Zen 3/X3D)

### Takeaway
Em ajustes competitivos (1080p, baixo/Performance), o Fortnite é muito limitado pela CPU: a TechSpot mediu o Ryzen 5 5600 **56 % mais rápido** que o Ryzen 5 3600 no Fortnite (1080p). Como o 1600 AF ≈ Ryzen 5 2600 (abaixo do 3600), um Zen+ a apenas 2,76 GHz está muito longe de 120 FPS estáveis em cenas pesadas. Não achei teste confiável e recente (era UE5) do Fortnite com Ryzen 1000/2000 lado a lado com Zen 3.

### Cited Findings
- Ryzen 5 5600 vs Ryzen 5 3600 no Fortnite em 1080p com RX 6950 XT: o 5600 foi **56 % mais rápido**; "títulos como Fortnite em ajustes competitivos ainda se beneficiam muito da CPU mais rápida"; a diferença diminui em 1440p porque a placa de vídeo passa a limitar — [TechSpot, 5600 vs 3600](https://www.techspot.com/review/2482-ryzen-5600-vs-ryzen-3600/) (resumo do buscador; página 403).
- Em outro teste da TechSpot, o Ryzen 5 5600 ficou limitado a **178 FPS em 1080p, com 1 % low de 100 FPS** no Fortnite; o autor diz que a média é ok, mas os 1 % lows "são um problema real" — [TechSpot, upgrade para Ryzen 5600](https://www.techspot.com/review/2478-amd-ryzen-5600-upgrade/) (resumo do buscador).
- Ryzen 5 3600 no Fortnite: "bem acima de 250 FPS de média, com 1 % lows acima de 160 FPS" (ajustes e placa diferentes, não comparável diretamente) — [TechSpot, 5600 vs 3600](https://www.techspot.com/review/2482-ryzen-5600-vs-ryzen-3600/).
- X3D: o 5600X3D foi um pouco mais rápido que o 5700X3D na média (clock maior), mas ficou atrás nos 1 % lows — [TechSpot, 5800X3D vs 5700X3D vs 5600X3D](https://www.techspot.com/review/2808-amd-ryzen-x3d-versus/).
- Agregadores de baixa confiabilidade: HowManyFPS mostra no Fortnite o 5600 levemente à frente do 5700X3D (1 % low ~158 vs ~150 FPS) — [HowManyFPS 5600 vs 5700X3D](https://howmanyfps.com/processors/comparisons/ryzen-5-5600-vs-ryzen-7-5700x3d/fortnite); e o Ryzen 5 1600 a 150 FPS contra 157 do 5700X — [HowManyFPS 1600 vs 5700X](https://howmanyfps.com/processors/comparisons/ryzen-5-1600-vs-ryzen-7-5700x). Esses números contradizem os testes controlados da TechSpot e não devem ser usados para decisão.
- Gamers Nexus: 1600 AF ≈ Ryzen 5 2600 em jogos — [Gamers Nexus](https://gamersnexus.net/hwreviews/3547-amd-r5-1600-af-cpu-review-best-cpu-under-100).

### Inferences
- Escada aproximada para Fortnite limitado pela CPU (mesma placa de vídeo forte, 1080p competitivo): 1600 AF ≈ 2600 < 3600 < 5600 (+56 % sobre o 3600). Portanto um 5600 deve render, no gargalo de CPU, algo na casa de **+60 % a +90 % sobre um 1600 AF saudável** e bem mais sobre o 1600 AF estrangulado a 2,76 GHz. É estimativa por encadeamento, não medição direta.
- A 120 FPS de alvo, o Zen+ fica limitado pela CPU nas cenas pesadas (pouso, lutas com construções, final de partida). As medições do PC (294 de 295 travadas > 100 ms do lado da CPU) confirmam que hoje o gargalo é a CPU, agravado pelo estrangulamento térmico.
- Prioridade por custo: (1) consertar a refrigeração (custo ~zero, devolve ~25-30 % de clock); (2) RAM em dual channel de verdade; (3) troca de CPU. O ganho da troca de CPU fica limitado pela RX 570 4 GB quando a placa de vídeo virar o gargalo (assunto de outra frente).
- Entre 5600 e 5700X3D no Fortnite, a vantagem do X3D aparece mais nos 1 % lows do que na média e não é garantida; o 5600 é o melhor custo-benefício e é de 65 W (ver seção 5).

### Gaps
- Não encontrei teste controlado 2024-2026 (Fortnite UE5, modo Performance/DX12) com Ryzen 1000/2000 e Zen 3/X3D na mesma bancada; TechSpot 2825 ("Ryzen antigo com GPU moderna"), Igor's Lab e Fortnite.com responderam 403.
- Sem número publicado de FPS do Fortnite por GHz em Zen+.

## 4. RAM: dual channel vs flex/single channel, 2400 vs 3000/3200, suporte da A320M-HD

### Takeaway
O manual oficial da A320M-HD diz que, com Ryzen 2000 (Pinnacle Ridge, a mesma família do 1600 AF), a placa suporta DDR4 **3200+ (OC)**, mas a velocidade garantida sem overclock é **2667 MHz** com pentes single rank e **2400 MHz** com dual rank. Dual channel exige **dois pentes idênticos**; 4 GB + 8 GB não cumpre isso. Um kit 2x8 GB DDR4-3200 CL16 (single rank) é a correção de memória mais lógica, mas 3200 é overclock de memória (perfil XMP/DOCP), sem garantia de estabilidade nesta placa.

### Cited Findings
- Especificação oficial: "Dual Channel DDR4 Memory Technology", "2 x DDR4 DIMM Slots"; "AMD Ryzen series CPUs (Pinnacle Ridge) support DDR4 3200+(OC)/2933/2667/2400/2133 ECC & non-ECC, un-buffered memory"; Summit Ridge: 3200+(OC)/2933(OC)/2667/2400/2133 — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- Tabela oficial de frequência máxima, Pinnacle Ridge: 1 pente SR = 2667, 1 pente DR = 2400, 2 pentes SR+SR = 2667, 2 pentes DR+DR = 2400 MHz (SR = single rank 1Rx8/1Rx4; DR = dual rank 2Rx8/2Rx4) — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- "For dual channel configuration, you always need to install identical (the same brand, speed, size and chip-type) DDR4 DIMM pairs" e "não é possível ativar Dual Channel com apenas um pente" — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- Na BIOS, OC Tweaker tem "DRAM Voltage", "+1.8 Voltage" e "VDDP" (manual de 2017; menu de frequência/perfil não aparece no trecho) — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- A Gamers Nexus testou o 1600 AF com G.Skill Trident Z 4x8 GB **3200 CL14 com XMP ligado** (placa de bancada, não A320) — [Gamers Nexus](https://gamersnexus.net/hwreviews/3547-amd-r5-1600-af-cpu-review-best-cpu-under-100).
- Ryzen 5 1600X/1500X (2017): ganho de **12-14 % em jogos indo de 2133 para 3200 MHz**; de 2400 para 3200 o ganho foi desprezível nos testes que não eram jogos e em Ghost Recon Wildlands — [PCPer, review Ryzen 5](https://pcper.com/2017/04/the-ryzen-5-review-1600x-and-1500x-take-on-core-i5/2/).
- A Guru3D recomenda no mínimo 2667 MHz CL16 para Ryzen 5, diz que 2133 e 2400 "prejudicam o desempenho em jogos" e recomenda 2933 ou, se possível, 3200 — [Guru3D, Ryzen 5 1500X/1600X](https://www.guru3d.com/review/amd-ryzen-5-1500x-and-1600x-review/page-29/).
- Em APU (2400G, vídeo integrado, mais sensível), 2400 → 3200 deu 10-15 % em jogos — [PCPer 2400G](https://pcper.com/2018/02/amd-ryzen-5-2400g-memory-speed-performance-analysis/) (superestima o caso de placa de vídeo dedicada).
- Fortnite, single vs dual channel (DDR5, Ryzen 7 9700X + RTX 5070, fev/2026): single channel sempre teve 1 % lows menores e às vezes travadas; a média melhorou pouco com pente único maior, mas seguiu atrás do dual channel — [NoobFeed](https://www.noobfeed.com/hardware/single-dual-ddr5-gaming-performance).
- TechSpot (DDR5, Ryzen): dual channel deu até **+51 %** em um teste (não é Fortnite) — [TechSpot, pente único vs dual channel](https://www.techspot.com/article/3066-single-stick-vs-dual-channel-ram/).

### Inferences
- Com 4 GB + 8 GB, só parte da memória (no máximo 2 × 4 GB) pode trabalhar intercalada; o resto funciona como canal único. Quando o Fortnite e o Windows usam a parte "single", a banda cai pela metade. Isso afeta mais os **1 % lows** e as travadas (exatamente o problema medido) do que a média.
- Ganho esperado de 2400 CL17 "meio single" → 2x8 GB 3200 CL16 dual channel no Fortnite limitado pela CPU: na faixa de **~10-20 % na média e mais nos 1 % lows** (combinação de dual channel completo + ~33 % mais frequência, que no Zen+ também acelera o Infinity Fabric). Estimativa a partir de dados antigos/indiretos; precisa de medição antes e depois.
- 12 GB está apertado para Fortnite + Windows 11 + apps em segundo plano; 16 GB (2x8) é o mínimo sensato; 2x16 GB dá folga (dual rank é mais difícil de rodar a 3200 nesta placa, segundo a tabela oficial que garante só 2400 para DR+DR).
- Caminho seguro: kit 2x8 GB DDR4-3200 CL16 single rank, ligar o perfil XMP/DOCP na BIOS (a pessoa faz), testar estabilidade; se falhar, baixar para 2933 ou 2667 (2667 é garantido pela ASRock para SR+SR). Isso é configuração de memória pela BIOS do fabricante, não "overclock automático" da CPU.
- Se ainda for usar o PC com o kit atual: o pente de 4 GB poderia ser retirado e testado só com 8 GB (single channel puro, menos RAM) — provavelmente pior por falta de memória; não recomendado sem medição.

### Gaps
- Não consegui abrir a QVL de memória oficial nem a página de especificação atual da ASRock (verificação anti-robô); o nome exato da opção de perfil de memória na BIOS P10.08 (ex.: "DRAM Profile"/"Load XMP Setting"/"DRAM Frequency") não foi confirmado.
- Não achei teste específico de Fortnite em Zen+ com 2400 vs 3200 nem com 4+8 GB.
- Velocidade de memória oficial da AMD para o 1600 AF não confirmada (amd.com com timeout).

## 5. Upgrade de CPU suportado pela A320M-HD com BIOS P10.08 e limite do VRM

### Takeaway
O manual oficial da A320M-HD diz **"7 Power Phase design" e "Supports CPU up to 65W"**. Por isso, a escolha segura são os Ryzen 5000 de 65 W: **Ryzen 5 5600** (melhor custo por FPS), 5600X ou 5700X. O 5700X3D e o 5800X3D são de 105 W: a ASRock anunciou suporte a Ryzen 5000 "incluindo 5800X3D" para suas A320 em geral, mas não confirmei que o 5700X3D/5800X3D esteja na lista oficial da A320M-HD; com o limite de 65 W do manual, o VRM simples e a fonte desconhecida (eventos Kernel-Power 41), é risco não recomendado.

### Cited Findings
- Especificação oficial: "Digi Power design | 7 Power Phase design | **Supports CPU up to 65W**"; chipset "AMD Promontory A320"; suporte original a Bristol Ridge, Summit Ridge, Raven Ridge e Pinnacle Ridge — [Manual ASRock A320M-HD v1.0, 2017](https://download.asrock.com/Manual/A320M-HD.pdf).
- A ASRock declarou que suas placas A320 suportariam Ryzen 5000/4000 "incluindo o Ryzen 7 5800X3D", e listou BIOS **A320M-HD L7.03** (beta) nessa página; a lista geral AM4 da ASRock cita 5800X3D, 5600X e 5700X3D, mas o resumo não mostra a placa exata — [ASRock, microsite AMD 1207 para série 300](https://www.asrock.com/microsite/AMD1207for300/); [ASRock, CPU Support List AM4](https://www.asrock.com/support/cpu.asp?s=AM4) (via resumo do buscador; site com verificação anti-robô).
- A ASRock liberou BIOS beta com suporte a Ryzen 5000 para X370, B350 e A320 — [Wccftech](https://wccftech.com/asrock-amd-ryzen-5000-cpu-bios-support-on-x370-b350-a320-motherboards/); um Ryzen 9 5900X foi visto rodando numa A320 da ASRock — [Notebookcheck](https://www.notebookcheck.net/AMD-Ryzen-9-5900X-spotted-running-on-an-ASRock-A320-mobo-Fine-wine-A320M-and-X370-boards-could-support-Ryzen-5000-despite-AMD-s-claims-to-the-contrary.502795.0.html).
- BIOS: coleção comunitária lista **10.08 de 02/02/2024** para a A320M-HD sem versão mais nova — [botflakes ASRock wiki](https://botflakes.de/asrockwiki/bios/amd/); Softpedia lista a 10.08 como beta de fev/2024 — [Softpedia](https://drivers.softpedia.com/get/BIOS/Asrock/ASRock-A320M-BIOS-10-08-Beta.shtml); contradição: um relatório CPU-Z de uma A320M-HD mostra BIOS **P10.41 (abril de 2025)** — [valid.x86.fr](https://valid.x86.fr/ukjhla).
- Na família irmã A320M-HDV, o suporte a Ryzen 5000 entrou na **P7.30** (AGESA 1.2.0.7) e a P10.08 passou para **AGESA 1.2.0.B** com correções de segurança (Inception, LogoFAIL) — [flashmyboard A320M-HDV](https://flashmyboard.com/mb/ASRock_A320M-HDV). Usuário com A320M-HDV + Ryzen 5 5600: precisa da P7.30; a atualização remove suporte a APUs Bristol Ridge; ele chama o VRM 4+2 de "definitivamente de entrada" — [AMD Community](https://community.amd.com:443/t5/pc-processors/safe-settings-for-ryzen-5-5600-on-a320m-hdv-board/td-p/703416).
- Lista de terceiros (não oficial) para a **A320M-HDV R4.0** (outra placa): 5800X3D desde P7.20, 5600X desde P7.10, 5700X3D desde L8.01 — [Pangoly](https://pangoly.com/en/compatibility/asrock-a320m-hdv-r4-0/cpu).
- Em outra marca, a ASUS PRIME A320M-A tem o 5700X3D como suportado a partir da BIOS 6042 — [iTechGuides](https://www.itechguides.com/can-the-asus-prime-a320m-a-run-the-amd-ryzen-7-5700x3d/).
- VRM de A320: o Igor's Lab conclui que uma A320 pode bastar para escritório e tarefas leves com CPUs "não muito grandes", não para um PC de jogo "de verdade" (trecho do buscador; artigo 403) — [Igor's Lab, quantos watts uma A320 aguenta](https://igorslab.de/en/how-much-watts-can-an-a320-motherboard-really-handle-in-practice-and-which-cpu-should-be-used-maximally-practical-test-and-vrm-analysis/2); relatos de VRM de A320M ASRock a 102-112 °C sob estresse (site de FAQ de baixa qualidade, sem modelo de CPU) — [GamePP](https://gamepp.com/en/faqs/performance-evaluation/horizon-zero-dawn-asrock-a320m-hdv-r4-0-12383.html).
- A A320M-HDV (irmã) não tem BIOS Flashback: se a BIOS não suporta a CPU nova, é preciso uma CPU antiga para atualizar — [Linus Tech Tips fórum](https://linustechtips.com/topic/1195071-ryzen-3500-on-asrock-a320m-hdv/).
- Limites de fábrica: 65 W TDP → 88 W PPT; 105 W → 142 W PPT — [Tom's Hardware](https://www.tomshardware.com/news/amd-corrects-socket-am5-for-ryzen-7000-power-specs-230w-peak-power-170w-tdp).

### Inferences
- A BIOS P10.08 já instalada é posterior à P7.30 (que trouxe Ryzen 5000 nas irmãs), então **qualquer Ryzen 5000 que a A320M-HD suporte já deve funcionar sem atualizar a BIOS**, e o 1600 AF atual continua servindo de "CPU para atualizar" se necessário. Confirmar na lista oficial antes de comprar.
- Recomendação por custo/benefício e segurança, para o Fortnite:
  1. **Ryzen 5 5600 (65 W, 32 MB L3)**: melhor ganho por real; dentro do "up to 65W" do manual; PPT 88 W, igual ao 1600 AF atual.
  2. Ryzen 5 5600X / Ryzen 7 5700X (65 W): ganho pequeno sobre o 5600 no Fortnite (que não usa bem 8 núcleos); só vale se o preço for quase igual.
  3. Ryzen 5 5500 (65 W, só 16 MB L3, base Cezanne): mais barato, mas o cache menor prejudica jogos; inferior ao 5600 no Fortnite.
  4. **5700X3D / 5800X3D (105 W, PPT 142 W)**: maior teto em 1 % lows em alguns jogos, mas acima do "65W" do manual, com VRM de entrada sem garantia, fonte desconhecida com histórico de Kernel-Power 41 e uma RX 570 que limita antes. Não recomendado nesta placa sem confirmação oficial na lista da A320M-HD; o ganho no Fortnite sobre o 5600 é incerto.
- Qualquer upgrade de CPU só rende se a refrigeração for corrigida antes: um 5600 com o mesmo cooler mal assentado e gabinete quente também vai estrangular. O Wraith Stealth atual é de 65 W e serve para um 5600 se estiver bem montado.
- Fonte: Kernel-Power 41 com +12 V lido a 11,56 V. A norma ATX costuma tolerar ±5 % (11,40-12,60 V), então 11,56 V ainda está dentro, mas perto do limite inferior, e sensores de placa são imprecisos. Com fonte desconhecida, evitar CPU de 105 W. (Tolerância ATX não foi verificada nesta pesquisa.)

### Gaps
- **Lista oficial de CPUs da A320M-HD (com versão de BIOS) não foi lida**: a página da ASRock exige verificação anti-robô, que não foi contornada. Ação para a pessoa: abrir no navegador `asrock.com/mb/AMD/A320M-HD/index.asp#CPU` e conferir se 5600/5700X3D/5800X3D aparecem e a partir de qual BIOS. Também conferir na aba BIOS se existe versão mais nova que a P10.08 (há indício de P10.41 de abril/2025).
- Não confirmei se a página atual da ASRock ainda diz "Supports CPU up to 65W" ou se foi atualizada.
- Não achei teste de 5700X3D/5800X3D numa A320M-HD com temperatura de VRM; não confirmei se a placa tem dissipador no VRM.
- Não confirmei a revisão da placa (a A320M-HD pode ter revisões; conferir a etiqueta na placa).

## 6. PBO, overclock e Ryzen Master na A320

### Takeaway
O manual da A320M-HD mostra uma aba "OC Tweaker" com ajustes de tensão de memória, e a ASRock anuncia memória "3200+(OC)", então **overclock de memória (perfil XMP) existe nesta placa**. Não encontrei fonte oficial sobre PBO ou Ryzen Master funcionando em A320. Não é recomendado mexer em overclock de CPU aqui (placa de 65 W, VRM simples, CPU já estrangulando por temperatura).

### Cited Findings
- "OC Tweaker — For overclocking configurations", com "DRAM Voltage", "+1.8 Voltage" e "VDDP"; o manual também traz o aviso de risco de overclock "applying Untied Overclocking Technology, or using third-party overclocking tools" — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- Memória "3200+(OC)" para Pinnacle Ridge na especificação oficial — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- Usuário de A320M-HDV com Ryzen 5 5600 pediu "safe settings" e destacou o VRM de entrada — [AMD Community](https://community.amd.com:443/t5/pc-processors/safe-settings-for-ryzen-5-5600-on-a320m-hdv-board/td-p/703416).

### Inferences
- PBO e overclock de CPU não trazem ganho real enquanto a CPU estiver presa a 95 °C; com refrigeração boa, o 1600 AF já sustenta ~3,67 GHz de fábrica. Pelas regras do projeto, overclock automático fica fora.
- Ryzen Master: útil só como leitura de temperatura/clock; a medição pode continuar com HWiNFO, que já funciona neste PC.

### Gaps
- Não encontrei documento oficial da AMD sobre suporte a overclock de CPU/PBO no chipset A320 nem sobre Ryzen Master em A320 (páginas da AMD com timeout). Não afirmar nada sobre isso no relatório sem fonte.
