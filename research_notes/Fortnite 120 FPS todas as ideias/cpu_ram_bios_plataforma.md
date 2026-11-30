# CPU, RAM, BIOS e plataforma: catálogo de ajustes para Ryzen 5 1600 AF + ASRock A320M-HD (BIOS P10.08) + 12 GB DDR4-2400 CL17 (4+8, flex)

Notas de método (2026-11-10):
- Constrói sobre `research_notes\Fortnite 120 FPS no RX 570\cpu_ram_cooling_platform.md` (manual oficial da A320M-HD, tabela de memória SR/DR, 3 conectores de ventoinha, "up to 65W", Wraith Stealth ~72 °C num 2600, escada de CPUs para upgrade). Isso não é repetido aqui; só citado quando necessário.
- asrock.com continua bloqueado para acesso automático (a página de BIOS da A320M-HD voltou vazia). TechPowerUp, Guru3D (página de RAM) e Microsoft/AMD (FAQ PA-400) deram 403 ou timeout. Vários dados abaixo vêm do **resumo do buscador** sobre páginas oficiais; isso está marcado.
- Legenda: **[MEDIDO-FONTE]** = número medido por terceiro (com data); **[MEDIDO-PC]** = medido neste PC (dados passados pela pessoa); **[RELATO]** = relato de usuário/fórum; **[ESTIMATIVA]** = conta minha, sem medição.
- Medido neste PC (dados recebidos, 2026-11-10): antes da limpeza Tctl 95 °C, "Thermal Limit" 100 %, ~2,76 GHz no jogo, PPT ~39 W; depois da limpeza ~58 °C parado no Windows e ~3,45-3,66 GHz; ventoinha da CPU ~1.950 RPM no máximo em Standard/Performance/Full Speed; +12 V 12,09-12,14 V parado (BIOS); Kernel-Power 41 bugcheck 0, último em 2026-11-10 14:30 (antes da limpeza).

## 1. Atualizações de BIOS depois da P10.08 (P10.41, P10.43, P10.50): o que mudam e se valem a pena

### Takeaway
Todas as versões posteriores à 10.08 que aparecem para as placas A320 irmãs da ASRock são **Beta de segurança/compatibilidade** (AGESA 1.2.0.E e 1.2.0.F, correções de SMM/Sinkclose, fTPM e chaves Secure Boot 2023). Nenhuma nota cita ganho de desempenho, compatibilidade de memória ou melhoria para Zen+. Ganho esperado de FPS: **~0 %**. Riscos: Beta, **não dá para voltar à BIOS anterior**, todas as configurações voltam ao padrão e mudança de fTPM pode pedir a chave do BitLocker. A correção famosa da "travada do fTPM" (AGESA 1.2.0.7) **já está dentro da P10.08 instalada**.

### Cited Findings
- Página oficial da **A320M** (não "-HD"): **10.41 [Beta], 2025/4/23**, "AMD AM4 AGESA Combo V2 PI **1.2.0.E**"; aviso de que **não é possível voltar** à BIOS anterior depois de atualizar — [ASRock A320M BIOS](https://www.asrock.com/mb/amd/A320M/bios.html) (via resumo do buscador; site com anti-robô).
- **A320M-HDV R4.0**: 10.41 [Beta], 2025/4/9, mesmo AGESA 1.2.0.E; "todas as configurações voltam ao padrão"; sem suporte a Bristol Ridge — [ASRock A320M-HDV R4.0 BIOS](https://www.asrock.com/mb/AMD/A320M-HDV%20R4.0/bios.html) (via resumo do buscador). O mesmo resumo diz que a página da R4.0 lista uma **10.66** com AGESA 1.2.0.Cc (numeração diferente; revisões R3.0/R4.0 têm históricos próprios).
- **A320M-HDV**: **10.43 [Beta], 2025/9/9**, AGESA ComboAM4v2 **1.2.0.F** + atualização de fTPM; não dá para voltar; sem Bristol Ridge — [ASRock A320M-HDV BIOS](https://www.asrock.com/mb/amd/A320M-HDV/bios.html) (via resumo do buscador).
- **A320M-HDV R3.0**: 10.41 [Beta]; a página recomenda **fazer backup da chave do BitLocker** antes de atualizar — [ASRock A320M-HDV R3.0 BIOS](https://www.asrock.com/mb/amd/A320M-HDV%20R3.0/bios.html) (via resumo do buscador).
- Histórico da A320M segundo o FlashMyBoard (o próprio site diz que o texto é **resumo gerado por IA**; confiabilidade baixa): **10.50 (2026-04-08)** "Update Secure Boot Key (2023 KEK/DB/PK)"; **10.43 [Beta]** AGESA 1.2.0.F, corrige vulnerabilidades SMM restantes e atualiza fTPM "para Windows 11 e compatibilidade com anti-cheat"; **10.41 [Beta]** AGESA 1.2.0.E; **10.31 [Beta]** AGESA 1.2.0.Cc, corrige "Sinkclose" (SMM Lock Bypass); **10.08 [Beta]** AGESA 1.2.0.B, Inception e LogoFAIL; **7.20** AGESA 1.2.0.7, "resolve stuttering do fTPM no Windows", adiciona Ryzen 5000; **2.60** melhora compatibilidade/estabilidade de memória; **2.00** "ajuste de Precision Boost em passos de 25 MHz e controle de tensão DDR4 via Ryzen Master" — [FlashMyBoard ASRock A320M](https://flashmyboard.com/mb/ASRock_A320M).
- Não existe página da A320M-HD no FlashMyBoard (404) — [FlashMyBoard A320M-HD](https://flashmyboard.com/mb/ASRock_A320M-HD).
- Indício (pesquisa anterior) de que a própria A320M-HD tem P10.41 (relatório CPU-Z com "P10.41", abril/2025) — [valid.x86.fr](https://valid.x86.fr/ukjhla); coleção comunitária listava 10.08 (02/02/2024) como a mais nova — [botflakes ASRock wiki](https://botflakes.de/asrockwiki/bios/amd/).

### Inferences
- Para desempenho do Fortnite, atualizar a BIOS **não é prioridade**: AGESA 1.2.0.B → 1.2.0.E/F é manutenção de segurança da plataforma AM4; não há nota de mudança em memória, boost ou Zen+. [ESTIMATIVA: 0 % de FPS; não há medição publicada.]
- Motivos reais para atualizar mais tarde (não de desempenho): correções de segurança (Sinkclose/SMM) e a **10.50 com chaves Secure Boot 2023**, se existir também para a A320M-HD. Isso é assunto de segurança/compatibilidade, fora do foco "só desempenho"; vira linha no fim.
- Para estabilidade dos desligamentos (Kernel-Power 41, bugcheck 0): nenhuma nota de BIOS posterior cita correção de desligamento sob carga; atualizar **não** deve ser usado como "tentativa de conserto" agora, porque muda várias variáveis ao mesmo tempo e não tem volta.
- Se um dia atualizar: conferir na página oficial da **A320M-HD** (a pessoa abre no navegador) a versão, o SHA-256 e a revisão da placa; anotar/fotografar todas as telas da BIOS antes (vai tudo para o padrão); ter a chave do BitLocker à mão; nunca atualizar durante instabilidade elétrica (o PC desligando sozinho durante o flash pode inutilizar a placa).

### Gaps
- Lista oficial de BIOS **da A320M-HD** não lida (asrock.com bloqueado/vazio). Não confirmado se a A320M-HD recebeu 10.31, 10.41, 10.43 ou 10.50, nem datas.
- Não confirmado (sem fonte nesta pesquisa) o motivo da atualização de chaves Secure Boot 2023 (provável expiração dos certificados de 2011 da Microsoft em 2026) — verificar antes de citar.
- Nenhuma fonte com medição de desempenho Zen+ entre AGESA 1.2.0.B e 1.2.0.E/F.

## 2. O que a BIOS da A320M-HD deixa mudar (OC Tweaker / Advanced / H/W Monitor) e o que ajuda em jogo ou estabilidade

### Takeaway
Na A320 a **CPU não tem overclock nem, em geral, ajuste de tensão de CPU pela BIOS**; o que existe com segurança é **memória** (frequência, timings, tensão DRAM/VDDP), ventoinhas (curva "Customize" de 5 pontos), "Power Supply Idle Control" e opções gerais (C-state, SMT, SVM, CSM). Dessas, só **memória** e **ventoinhas/refrigeração** têm efeito mensurável em FPS; "Typical Current Idle" e C-state são de estabilidade em repouso, não de jogo.

### Cited Findings
- Manual oficial: aba "OC Tweaker" com "DRAM Voltage", "+1.8 Voltage" e "VDDP"; H/W Monitor com "CPU Fan 1 Setting" (modos prontos ou Customize de 5 temperaturas), "Chassis Fan 1 Setting", "Chassis Fan 1 Temp Source" e "Over Temperature Protection" — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf) (já na pesquisa anterior).
- Tabela de chipsets AM4 da ASUS: overclock **X370 = sim, B350 = sim, A320 = não** — [ASUS ROG, guia AM4 X370/B350/A320](https://rog.asus.com/articles/technologies/your-guide-to-the-ryzen-am4-platform-and-its-x370-b350-and-a320-chipsets).
- [RELATO] Usuário de **ASRock A320M-HDV**: "não há opção de mudar a tensão da CPU na BIOS", e o Ryzen Master não passa de 3,7 GHz — [Tom's Hardware fórum](https://forums.tomshardware.com/threads/can-a-ryzen-a320-motherboard-be-oc-using-ryzen-master.3460879) (via resumo do buscador).
- [RELATO] Em 2018 usuários pediram à ASRock uma BIOS que liberasse overclock de CPU na A320M-DGS; o tópico não tem resposta da ASRock nem informa menus — [Fórum ASRock, A320M-DGS](https://forum.asrock.com/printer_friendly_posts.asp?TID=8569).
- [RELATO] "Memory OC é oficialmente suportado na A320" (Reddit, 2018) — [r/Amd](https://lr.eu.psf.lt/r/Amd/comments/7ymewv/overclocking_ryzen_3_on_a320_board); a própria ASRock anuncia DDR4 "3200+(OC)" para Pinnacle Ridge nesta placa — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).
- [RELATO] Em uma placa MSI A320, uma BIOS com suporte a Raven Ridge permitiu overclock de Ryzen 3 1200 a 3,8 GHz; no ASRock A320 os usuários relatam que não há opções de CPU — [r/Amd 2018](https://lr.eu.psf.lt/r/Amd/comments/7ymewv/overclocking_ryzen_3_on_a320_board).
- **Power Supply Idle Control / Typical Current Idle**: fica em Advanced > AMD CBS (o caminho varia); serve para fontes antigas/baratas que desligam com consumo muito baixo em repouso; vários usuários relatam fim de **travamentos em repouso** em Ryzen 1000 (ex.: 1800X um ano sem travar). Um comentário diz que não deveria ser necessário depois da série 1000, "mas não faz mal". Não há documento oficial da AMD explicando a opção — [Fórum ASRock TID 7890](https://forum.asrock.com/printer_friendly_posts.asp?TID=7890); [Ubuntu bug 1690085](https://bugs.launchpad.net/ubuntu/+source/linux/+bug/1690085/comments/389); [Unraid fórum](https://forums.unraid.net/topic/84707-ryzen-5-3600-build-freezes-daily/); [Level1Techs PSA](https://forum.level1techs.com/t/psa-testing-for-and-solving-random-freezes-on-ryzen/133239/36) (via resumo do buscador).
- **Global C-state Control**: conselhos conflitantes e quase todos sobre X3D/AM5 (Enabled em vez de Auto para não atrapalhar o CPPC; minoria sugere Disabled). Teste da Neowin num 9950X3D: alternar "não fez diferença" no AIDA64. Desligar aumenta consumo e temperatura em repouso — [Neowin](https://www.neowin.net/news/some-amd-ryzen-users-can-get-free-windows-performance-boost-with-this-simple-system-tweak/); [TechPowerUp fórum](https://techpowerup.com/forums/threads/should-global-c-state-be-enabled-instead-of-auto-on-am5-x3d-processors.332247/unread) (via resumo do buscador).
- O driver de chipset da AMD 3.10.08.506 (out/2021) restaura o comportamento do **CPPC2 "preferred core"** no Windows 11 para Zen+ e mais novos (ver seção 5) — [Winaero](https://winaero.com/amd-released-new-chipset-driver-to-fix-windows-11-cppc-issues).
- FlashMyBoard (resumo por IA, baixa confiabilidade) diz que a BIOS 2.00 da A320M adicionou "ajuste de Precision Boost em passos de 25 MHz" e "tensão DDR4 via Ryzen Master" — [FlashMyBoard ASRock A320M](https://flashmyboard.com/mb/ASRock_A320M).

### Inferences
- Mapa de utilidade das opções (para a pessoa conferir na tela, só leitura, antes de mudar):
  - **DRAM Frequency / DRAM Timing Configuration / DRAM Voltage / VDDP / SOC (se existir)**: único grupo com ganho de FPS possível (seção 3). Ajustar frequência/timings **sem subir tensão** é permitido pelas regras atuais; subir DRAM/SOC está proibido agora.
  - **Atenção a "Auto"**: em placas AM4, deixar SOC/VDDP/DRAM em Auto ao subir a frequência da memória pode fazer a BIOS **subir tensões sozinha** [ESTIMATIVA/conhecimento geral, não verificado na A320M-HD]. Para respeitar a regra "não subir tensão", anotar o valor lido em Auto antes e conferir no HWiNFO depois (SoC voltage, DRAM voltage).
  - **CPU Frequency/Voltage, PBO, CPB off/on**: sem overclock na A320; CPB (Core Performance Boost) deve ficar **ligado/Auto** (desligar tira o boost; custa clock). [ESTIMATIVA]
  - **Typical Current Idle**: só faz sentido se houver travamento **em repouso**. Os desligamentos medidos são **sob carga de jogo**, então não é o conserto esperado; custo ~0, reversível, ganho de FPS 0 %. Pode ser aplicado como higiene se a pessoa quiser, mas muda uma variável durante o diagnóstico de crash; melhor depois.
  - **Global C-state**: deixar em **Auto/Enabled**. Desligar não tem evidência de ganho em Zen+ e aumenta temperatura parada (ruim enquanto a refrigeração ainda está em observação).
  - **SMT**: deixar ligado (6 núcleos/12 threads; Fortnite + Windows usam mais de 6 threads). [ESTIMATIVA: sem fonte nesta pesquisa]
  - **SVM, CSM, Spread Spectrum, PCIe Gen**: sem efeito esperado em FPS. CSM desligado é exigido para Secure Boot/UEFI; Spread Spectrum só importa em overclock de BCLK (não existe aqui). [ESTIMATIVA]
  - **Ventoinhas**: a curva da CPU já está no teto (~1.950 RPM em todos os modos = esse é o máximo físico dessa unidade do Stealth). Ganho só virá de **ventoinhas de gabinete** em CHA_FAN1/CHA_FAN2 com curva pela temperatura da CPU (seção 6).

### Gaps
- Não foi possível ver a lista exata de itens do OC Tweaker/AMD CBS da P10.08 (asrock.com bloqueado; manual de 2017 só mostra parte). Confirmar na própria BIOS se existem "DRAM Frequency", "DRAM Timing Configuration", "VDDCR SOC", "CPU Voltage/Offset", "Power Supply Idle Control", "Global C-state Control", "CPPC/CPPC Preferred Cores", "Spread Spectrum".
- Nenhuma medição encontrada de C-state, SMT, Spread Spectrum ou CSM em jogos para Zen+.

## 3. RAM: 2400 → 2666/2933/3000 com o kit misto 4+8 GB, timings, flex vs dual channel real, tirar o pente de 4 GB

### Takeaway
Com tensão travada no padrão (1,20 V), o kit misto 2400 CL17 tem chance razoável de rodar **2666 com timings mais folgados** e pouca chance de 2933/3000; ganho esperado no Fortnite limitado pela CPU: **~2-5 % (estimativa)** para 2666, mais nos 1 % lows. Medições antigas em Ryzen 1000/2000: **2400 → 2933 ≈ +5-7 %** e **2400 → 3200 ≈ +10-15 %** em jogos (APU, superestima) e 2133 → 3200 +12-14 % (CPU com placa dedicada). Ajustar timings pode render tanto quanto frequência (TechSpot, Zen 2: +38 % no 1 % low com timings manuais). Tirar o pente de 4 GB para ficar em 8 GB single channel **deve piorar** (menos memória e banda ainda menor). A correção grande continua sendo **2x8 GB 3200 CL16** (pesquisa anterior), que depende de XMP a 1,35 V, hoje bloqueado pela regra de tensão.

### Cited Findings
- No Zen/Zen+, o Infinity Fabric roda na **metade da taxa de dados**: DDR4-2666 → 1333 MHz; DDR4-3200 → 1600 MHz — [PurePC, Ryzen 5 2600 com DDR4 2133-3400, 24/12/2018](https://www.purepc.pl/jakie-pamieci-do-procesora-amd-ryzen-5-2600-test-ddr4-2133-3400). O teste da PurePC usou 2133/2400/2666/3000/3200/3400 a 15-15-15-36 com o 2600 a 4,0 GHz; o autor conclui que "RAM rápida dá asas ao Ryzen". Os números por jogo ficam nas páginas seguintes e **não foram obtidos**.
- [MEDIDO-FONTE, PCPer, fev/2018, Ryzen 5 2400G com vídeo integrado] 2400 → 2933: **+5-7 %** em jogos; 2400 → 3200: **+10-15 %** — [PCPer 2400G](https://pcper.com/2018/02/amd-ryzen-5-2400g-memory-speed-performance-analysis/). APU é mais sensível que CPU com placa dedicada (superestima o caso deste PC).
- [MEDIDO-FONTE, Tom's Hardware, 2018, 2400G] 2400 → 3200: ~+15 % (The Witcher 3); acima de 2933 os ganhos diminuem, exceto 2933 CL14 → 3200 — [Tom's Hardware, memory scaling Raven Ridge](https://www.tomshardware.com/reviews/raven-ridge-memory-scaling-benchmarks,5489.html) (via resumo do buscador).
- [MEDIDO-FONTE, PCPer, abr/2017, Ryzen 5 1600X/1500X] 2133 → 3200: +12-14 % em jogos; 2400 → 3200 desprezível em Ghost Recon Wildlands — [PCPer Ryzen 5](https://pcper.com/2017/04/the-ryzen-5-review-1600x-and-1500x-take-on-core-i5/2/) (pesquisa anterior).
- [MEDIDO-FONTE, Guru3D, 2017, Ryzen 7 1700] 2933 CL16 → 3200 CL14: Deus Ex 1080p **+9 FPS** — [Guru3D, memória e ajustes no Ryzen 7](https://www.guru3d.com/review/amd-ryzen-7-memory-and-tweaking-analysis-review/page-10/) (via resumo do buscador).
- [MEDIDO-FONTE, TechSpot, Ryzen 3000/Zen 2, 2019] ajuste manual de timings deu **+38 % no 1 % low e +15 % na média**; DDR4-3000 de baixa latência fica um pouco atrás de 3200-3800 com XMP, "principalmente no 1 % low" — [TechSpot, Ryzen memory performance scaling](https://www.techspot.com/review/1891-ryzen-memory-performance-scaling/) (via resumo do buscador; atribuição exata ao artigo 1891 não confirmada, plataforma diferente).
- [MEDIDO-FONTE, espanhol "Benchmark", dez/2018, Ryzen 5 2600] Shadow of the Tomb Raider, 2133 vs 3000: ~20-30 FPS de diferença, picos de 50 FPS em algumas cenas (página não aberta; dado do resumo do buscador, sem link verificável).
- Flex mode: com 4 GB + 8 GB, **4 GB de cada pente (8 GB) trabalham em dual channel e os 4 GB restantes do pente de 8 GB em single channel** — [Tom's Hardware fórum, 2x4 dual vs 12 GB flex](https://forums.tomshardware.com/threads/2x4-dual-channel-vs-12gb-flex.3388280/); [artigo sobre flex mode](https://tpongo-afk.github.io/posts/2026/01/13/how-does-flex-memory-mode-compare-to-dual-channel-mode/) (fonte fraca).
- [RELATO] Em flex, um usuário viu os pentes rodando em **CAS 18 em vez de CAS 16** (a placa usa o timing do pente mais lento) — [Tom's Hardware fórum](https://forums.tomshardware.com/threads/2x4-dual-channel-vs-12gb-flex.3388280/) (via resumo do buscador).
- Flex vs pares iguais: "não dá desempenho igual ao de dois pentes iguais"; comparação 4 GB vs 4+8 GB mostrou médias parecidas mas efeito visível do pente misto — [TechBuyersGuru, 4 vs 8 vs 16 GB](https://techbuyersguru.com/?p=221709) (via resumo do buscador; metodologia não verificada).
- [MEDIDO-FONTE, LaptopMedia, notebook] 24 GB dual channel vs 8 GB single channel: **~12 % mais FPS em média** (mistura efeito de capacidade e de canal) — [LaptopMedia, 8 GB vs 24 GB](https://laptopmedia.com/comparisons/gaming-on-8gb-ram-vs-24gb-ram-how-much-ram-do-you-need/).
- [RELATO] Overclock de memória misto em A320: XMP "é acerta-e-erra com pentes misturados" (testar primeiro sem XMP); usuário de **Ryzen 5 2600 numa A320M** estabilizou a **3000 MT/s afrouxando CL em 2 ciclos**; outro ficou estável a **2800 MHz afrouxando um passo**; outro rodou kits diferentes a 3000 por um ano; recomendação de testar com TestMem5/MemTest86/HCI MemTest — [Fórum ASRock TID 7789](https://forum.asrock.com/printer_friendly_posts.asp?TID=7789); [Tom's Hardware, A320M-HDV 2x8 3000](https://forums.tomshardware.com/threads/asrock-a320m-hdv-am4-amd-with-8x2-ddr4-3000ghz.3147880); [Tom's Hardware, Gigabyte A320M-H 2666→3200](https://forums.tomshardware.com/threads/can-i-overclock-my-hyperx-fury-8gb-2666mhz-ram-to-3200mhz-on-a-gigabyte-a320m-h-mobo.3577494) (via resumo do buscador; atribuição de cada relato à página exata não confirmada).
- [RELATO, contraditório] Num tópico, alguém afirma que o 1600 AF "só vai até 2667"; outros discordam — [Tom's Hardware fórum](https://forums.tomshardware.com/threads/does-my-pc-support-3200mhz-ram.3845971) (via resumo do buscador). A tabela oficial da ASRock garante 2667 SR+SR e anuncia 3200+(OC) para Pinnacle Ridge — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf).

### Inferences
- **Escada de tentativas sem subir tensão** (a pessoa faz na BIOS; anotar valores originais; testar cada degrau com TestMem5/MemTest86 + 1 partida e conferir WHEA no Visualizador de Eventos):
  1. Manter 2400, apertar só o que não exige tensão: Command Rate 1T se estiver 2T, tRFC menor (ex.: valor Auto em ns convertido), tRC = tRAS + tRP. [ESTIMATIVA: +0-2 %; sem medição para Zen+ nesta pesquisa]
  2. **2666 (IF 1333 MHz) com CL18-19 e tRCD/tRP 19**, DRAM 1,20 V fixo, SOC no valor que já estava. Garantido pela ASRock para SR+SR; o pente de 8 GB pode ser DR (conferir rank no CPU-Z/HWiNFO: se for 2Rx8, o garantido cai para 2400). [ESTIMATIVA: +2-5 % na média em cena limitada pela CPU, mais no 1 % low; ~1/3 do ganho 2400→3200 medido em APU]
  3. 2933 a 1,20 V com pentes 2400 CL17 genéricos: chance baixa [ESTIMATIVA]; se precisar de 1,35 V, fica **bloqueado** pela regra atual.
- **Fazer RAM só depois de fechar o diagnóstico dos desligamentos** (seção 7): instabilidade de memória gera WHEA/BSOD e confunde a investigação.
- Flex 4+8 vs 8 GB sozinho: o 8 GB sozinho perde a parte intercalada (8 GB em dual) e fica com menos memória; com Windows 11 + Fortnite (que costuma passar de 8 GB de uso do sistema) a falta de RAM gera paginação e travadas. [ESTIMATIVA: pior que o flex atual; medir só se quiser confirmar]. Um 2x4 GB dual real teria mais banda na parte usada, mas só 8 GB; também não recomendado.
- "Ryzen DRAM Calculator": os perfis "SAFE/FAST" pressupõem tensões de DRAM/SOC acima do padrão e chips conhecidos (Samsung B-die etc.); com tensão travada e pentes genéricos mistos, a utilidade é baixa. Pode servir só como referência de timings secundários (ler, não aplicar em bloco). [ESTIMATIVA; ferramenta não pesquisada nesta rodada]
- O caminho de maior ganho de memória segue o da pesquisa anterior: **kit 2x8 GB 3200 CL16 single rank** (dual real + IF 1600 MHz), com XMP 1,35 V testado **quando** os desligamentos estiverem resolvidos e a regra de tensão for liberada pela pessoa; plano B 2933/2667 com o kit novo.

### Gaps
- Não obtive os números por jogo da PurePC (2600, 2018) nem teste Fortnite (UE5) com Zen+ em 2400 vs 2666/2933/3200.
- Velocidade oficial de memória do 1600 AF na AMD (provável DDR4-2933, mas **não verificado**; busca não achou a página da AMD).
- Nenhuma medição controlada de flex 4+8 vs 2x4/2x8 em CPU com placa dedicada; fontes de flex são blogs/fórum.
- Não confirmado se o pente de 8 GB atual é single ou dual rank, nem os chips (afeta muito a chance de 2666/2933).
- Sem medição de Command Rate 1T/2T, GearDown e tRFC para Zen+ em jogos.

## 4. Undervolt do 1600 AF na A320 (BIOS offset ou Ryzen Master)

### Takeaway
Em placas A320 a BIOS normalmente **não oferece tensão de CPU nem offset**; um usuário de ASRock A320M-HDV confirma "sem opção de tensão da CPU", e num Asus A320M-K com 1600 AF a resposta foi "a placa não permite overclock, provavelmente nem VCore". Ryzen Master em A320 é de suporte incerto. Como a temperatura caiu para ~58 °C parado e o clock voltou a ~3,45-3,66 GHz, o ganho de um undervolt seria pequeno e com risco de **perda escondida de desempenho** (clock stretching).

### Cited Findings
- [RELATO] ASRock A320M-HDV: "não há opção de tensão da CPU na BIOS"; Ryzen Master não passa de 3,7 GHz — [Tom's Hardware fórum](https://forums.tomshardware.com/threads/can-a-ryzen-a320-motherboard-be-oc-using-ryzen-master.3460879) (via resumo do buscador).
- [RELATO] 1600 AF numa Asus Prime A320M-K: **1,4 V a 3,2 GHz em Auto**; respostas: a placa não permite overclock e provavelmente nem mudar VCore; Ryzen pede tensões altas (até ~1,5 V em alguns modelos) em cargas leves para estabilidade, e a tensão **cai** sob carga pesada em todos os núcleos; recomendaram deixar em AUTO e **melhorar a refrigeração** em vez de undervolt — [Tom's Hardware fórum, 1600 AF high voltage](https://forums.tomshardware.com/threads/ryzen-5-1600-af-high-voltage-in-stock.3717155/).
- [RELATO] Ryzen 5 1600 (original) numa ASUS B350-F com undervolt na BIOS: ~**1,238 V** em todos os núcleos até 3,592 GHz, contra ~1,36 V de fábrica — [Overclockers UK](https://forums.overclockers.co.uk/threads/checking-my-undervolting-figures-on-a-ryzen-5-1600.18874965/) (via resumo do buscador; placa B350, não A320).
- [MEDIDO-FONTE, Gamers Nexus, 2019, Ryzen 3000] tensão baixa demais pode **reduzir bastante o desempenho** enquanto o HWiNFO mostra clocks e temperaturas "melhores" (clock efetivo cai) — [Gamers Nexus, undervolt Ryzen 3000](https://gamersnexus.net/guides/3494-amd-ryzen-3000-undervolting-offset-override) (via resumo do buscador).
- ASUS: A320 sem overclock — [ASUS ROG guia AM4](https://rog.asus.com/articles/technologies/your-guide-to-the-ryzen-am4-platform-and-its-x370-b350-and-a320-chipsets). Não achei documento oficial da AMD listando chipsets suportados pelo Ryzen Master.

### Inferences
- **Provável conclusão para esta placa**: undervolt **não disponível** pela BIOS. A pessoa pode confirmar só olhando (OC Tweaker → procurar "CPU Voltage", "VDDCR CPU Offset", "CPU Frequency and Voltage Change"); não mudar nada nessa busca.
- Se aparecer offset negativo: usar passos pequenos (-0,025 V, -0,050 V), medir **desempenho** (Cinebench/benchmark curto + clock efetivo no HWiNFO "Effective Clock"), não só temperatura. [ESTIMATIVA: -3 a -8 °C sob carga, ganho de FPS ~0-3 % só se ainda houver estrangulamento térmico]
- Ryzen Master: usar no máximo para **leitura**. Não verificado nesta pesquisa se a versão atual exige desligar VBS/Integridade de memória (regra 3 do projeto proíbe mexer); se exigir, descartar.
- Alternativas que reduzem calor sem tensão nenhuma (permitidas, mas custam desempenho): limitar FPS no jogo, estado máximo do processador 99 % (desliga o boost; **perde clock**, só serve como teste de diagnóstico térmico, não como otimização).

### Gaps
- Não confirmei se a P10.08 da A320M-HD mostra offset de VCore ou PPT/TDC/EDC.
- Sem medição de undervolt específica do 1600 AF (12 nm) com temperatura e clock sustentado.
- Não verificado o requisito atual do Ryzen Master em relação a VBS/HVCI.

## 5. Plano de energia do Windows 11 no Zen+ (Equilibrado, AMD Ryzen Balanced, Alto desempenho, Desempenho Máximo), CPPC e agendador 24H2/25H2

### Takeaway
A AMD manda os donos de **Zen+ (Ryzen 2000, onde o 1600 AF se encaixa)** e Zen 2 no Windows 11 instalarem o driver de chipset 3.10.08.506 ou mais novo (corrige o **CPPC2/"preferred core"**) e usarem o plano **"AMD Ryzen Balanced"**. Não achei nenhum teste de FPS controlado entre planos num Zen+; há relato de que no "Equilibrado" o 2600 oscila 1,5-3,9 GHz e no "Alto desempenho" fica fixo em 3,7 GHz. Ganho esperado: **0-3 % (estimativa)**, talvez mais nos 1 % lows.

### Cited Findings
- AMD lançou o driver de chipset **3.10.08.506 (outubro/2021)** que corrige o CPPC2 no Windows 11; recomenda a donos de **Zen+ e Zen 2** usar o plano **AMD Ryzen Balanced** depois de instalar; no Windows 11 o driver só é compatível com Zen+ e mais novos; Zen 3+ usa um pacote de provisionamento (AMD.Power.Processor.Settings ≥ 7.0.3.5) — [Winaero](https://winaero.com/amd-released-new-chipset-driver-to-fix-windows-11-cppc-issues); [Neowin](https://neowin.net/news/amds-latest-chipset-driver-fixes-windows-11-cppc2-issues-on-ryzen); [AMD FAQ PA-400](https://www.amd.com/en/resources/support-articles/faqs/pa-400.html) (página oficial deu timeout; conteúdo via resumo do buscador).
- O problema original: o Windows 11 não agendava as tarefas nos núcleos mais rápidos por falha no CPPC — [Windows Central](https://www.windowscentral.com/amd-fixes-bug-causing-performance-drops-windows-11).
- [RELATO] Elevenforum lista driver de chipset WHQL **8.05.04.516 (18/05/2026)**; ASUS/MSI tinham versões ligeiramente mais novas que a do site da AMD — [Elevenforum](https://www.elevenforum.com/t/latest-amd-chipset-drivers-for-windows-11.1307/post-48596) (não verificado no site da AMD).
- [RELATO] Overclock.net: o pacote de provisionamento às vezes não instala sozinho com o instalador — [Overclock.net](https://www.overclock.net/threads/new-amd-chipset-drivers-revision-4-03-03-431.1797423/?u=648440).
- [RELATO] Ryzen 5 2600: no "Equilibrado" o clock varia de 1500 a 3900 MHz; no "Alto desempenho" fica 3700-3725 MHz o tempo todo; sem números de FPS — [Guru3D fórum](https://forums.guru3d.com/goto/post?id=5548009) (via resumo do buscador).
- [RELATO] Tom's Hardware fórum: para Ryzen de gerações anteriores, usar o "Ryzen Balanced" do pacote de chipset — [Tom's Hardware, melhor plano para 2600](https://forums.tomshardware.com/threads/best-power-plan-for-ryzen-5-2600.3778524).
- [RELATO] Bitsum: "Alto desempenho raramente traz ganho perceptível", só mais consumo e calor — [Bitsum fórum](https://community.bitsum.com/forum/index.php?msg=67223). Guias que prometem "+2-5 %" não mostram teste — [Evetech](https://evezone.evetech.co.za/game-desk/best-power-plan-settings-for-gaming-on-windows-11).

### Inferences
- Ordem prática (a pessoa aprova; o Claude prepara com backup `powercfg /export` e reversão):
  1. Conferir a versão do driver de chipset AMD instalada e se existe o plano "AMD Ryzen Balanced" (`powercfg /list`, só leitura).
  2. Testar A/B no **mesmo trecho do jogo** com PresentMon: plano atual vs AMD Ryzen Balanced vs Alto desempenho. Decidir pelo 1 % low, não pela média.
  3. Ajustes finos dentro do plano escolhido (permitidos, reversíveis): "estado mínimo do processador" e "core parking" só se a medição mostrar quedas de clock no jogo. [ESTIMATIVA: 0-3 %]
- "Desempenho Máximo" (Ultimate) não tem medição para Zen+ nesta pesquisa; mais calor parado sem ganho provado. Com a refrigeração ainda em observação, **Alto desempenho/Ultimate aumentam a temperatura em repouso** (clock fixo alto); acompanhar.
- CPPC na BIOS (se existir "CPPC"/"CPPC Preferred Cores"): deixar **Auto/Enabled**. [ESTIMATIVA]

### Gaps
- Nenhum teste de FPS controlado entre planos em Zen+ no Windows 11.
- Não achei fonte sobre problemas específicos do agendador do Windows 11 24H2/25H2 com Ryzen 1000/2000 (nem sobre a atualização de "branch prediction" de 2024 afetar Zen+). Lacuna.
- Não confirmei se o build atual deste PC (10.0.28000) ainda mostra o "AMD Ryzen Balanced" ou se o driver novo o remove.

## 6. Refrigeração além da limpeza: pasta nova, ventoinhas de gabinete, curva, cooler torre, teste com tampa aberta

### Takeaway
Como a ventoinha do Stealth já está no máximo (~1.950 RPM em todos os modos, medido), a curva da CPU **não tem mais o que render**. Os próximos ganhos vêm de: (1) **pasta nova** (a velha secou junto com o tapete de poeira); (2) **1 ventoinha de entrada + 1 de exaustão** nos conectores vazios CHA_FAN1/CHA_FAN2 (testes de fluxo mostram que configurações equilibradas funcionam e que exaustão perto do cooler da CPU ajuda); (3) cooler torre de 120 mm. Medição de terceiro (com outro processador): torre Thermalright tipo Peerless Assassin a ~58 °C contra ~82 °C do Wraith Stealth.

### Cited Findings
- [MEDIDO-FONTE, TechSpot, 2018] Ryzen 5 2600 com Wraith Stealth: ~72 °C de fábrica; 87 °C com OC a 4 GHz e ventoinha ~2700 RPM; a TechSpot recomenda trocar o cooler do 2600 para melhor desempenho térmico — [TechSpot, coolers Wraith comparados](https://www.techspot.com/review/1635-amd-wraith-coolers-compared) (via resumo do buscador; já parcialmente na pesquisa anterior).
- [MEDIDO-FONTE, outro CPU] Torre **Thermalright Peerless Assassin 120 SE**: pico de ~**58 °C** contra ~**82 °C** com o Wraith Stealth, num **Ryzen 5 5600X** — resultado do buscador, provavelmente da [PC Gamer, review Peerless Assassin 120 SE](https://www.pcgamer.com/hardware/cooling/thermalright-peerless-assassin-120-se-review) (atribuição exata **não confirmada**; modelo diferente do Assassin X 120 R SE, que é menor).
- [RELATO] Fórum TechPowerUp: um Thermalright Assassin 120 é "mais que suficiente" (sem números) — [TechPowerUp fórum](https://techpowerup.com/forums/goto/post?id=5418408).
- [MEDIDO-FONTE, KitGuru] Teste de pressão no be quiet! Pure Base 500DX: configurações **equilibrada, levemente negativa ou levemente positiva** dão bons resultados; **só entrada** ou **só exaustão** extremos esquentam mais — [KitGuru, airflow positivo/negativo](https://www.kitguru.net/components/cases/james-dawson/positive-negative-airflow-testing-with-be-quiet-pure-base-500dx/).
- [MEDIDO-FONTE, bit-tech] "Big Air Cooling Investigation": melhores resultados com **exaustão perto do cooler da CPU**; entrada frontal sozinha teve dificuldade em mover ar suficiente — [bit-tech](https://bit-tech.net/reviews/tech/the-big-cooling-investigation/9/).
- A ASRock recomenda ligar ventoinha de gabinete em CHA_FAN1/CHA_FAN2; há "Chassis Fan 1 Temp Source" para comandar pela CPU — [Manual ASRock A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf) (pesquisa anterior).
- Gamers Nexus avisa que padronizar ventoinhas de gabinete às vezes **piora** em relação ao padrão de fábrica (depende do gabinete) — [Gamers Nexus, metodologia de ventoinhas](https://gamersnexus.net/guides/3477-case-fan-standardization-tests-noise-normalized-thermals).

### Inferences
- **Ordem por custo/ganho** [ESTIMATIVAS, sem medição neste modelo]:
  1. **Teste da tampa lateral aberta** (custo 0, 20 min de jogo, medir Tctl/clock com HWiNFO a cada 2 s): se a CPU cair ≥5 °C com a tampa aberta, o gabinete está sufocando e ventoinhas de gabinete são a prioridade; se não mudar, a limitação é o cooler/pasta.
  2. **Pasta térmica nova** (custo baixo, reversível): com pasta seca há anos, ganho típico estimado de **3-10 °C** sob carga [ESTIMATIVA; nenhuma medição de "pasta velha vs nova no Stealth" encontrada]. Limpar com álcool isopropílico; não usar pasta metálica/líquida.
  3. **2 ventoinhas de 120 mm** (entrada na frente → CHA_FAN1 4 pinos; exaustão atrás, alinhada ao cooler → CHA_FAN2 3 pinos), com curva pela temperatura da CPU. Também derruba a temperatura da placa (VRM) e do SSD (~63 °C medidos antes). [ESTIMATIVA: 3-8 °C na CPU dependendo do gabinete]
  4. **Cooler torre 120 mm** (classe Assassin X 120 R SE / Peerless Assassin): resolve com folga um 65 W e prepara para um Ryzen 5000 de 65 W; conferir altura no gabinete e compatibilidade AM4 (normalmente usa a placa traseira do AM4). [ESTIMATIVA: −15 a −25 °C sob carga vs Stealth, pela medição acima em outro CPU]
- Ganho de FPS da refrigeração agora: depois da limpeza o clock voltou a ~3,45-3,66 GHz. O 1600 AF sustenta ~3,67-3,7 GHz quando frio (GN, pesquisa anterior). Se no jogo o clock ficar abaixo de ~3,6 GHz ou Tctl acima de ~85 °C, ainda há ganho de **até ~5 %** a recuperar com pasta/ventoinhas [ESTIMATIVA]. Se já ficar em 3,6-3,7 GHz e < 80 °C, o ganho de FPS de mais refrigeração é ~0 % (só margem e silêncio).
- Medir **no jogo** (PresentMon + HWiNFO a 2 s): Tctl, "Thermal Limit", clock efetivo por núcleo, PPT. Os 58 °C parados ainda são altos para quase sem carga (um Stealth limpo com pasta boa costuma ficar abaixo disso) — reforça trocar a pasta. [ESTIMATIVA]

### Gaps
- Nenhuma medição publicada de troca de pasta envelhecida no Wraith Stealth.
- Nenhum teste direto do **Assassin X 120 R SE** contra o Stealth num Ryzen 2000/1600 AF; não verificada a folga do cooler com o primeiro slot de RAM/VRM da A320M-HD nem a altura máxima do gabinete da pessoa.
- Sem dado de quanto 1 ou 2 ventoinhas de gabinete mudam a temperatura num micro-ATX genérico.

## 7. Fonte e estabilidade: desligamento térmico vs proteção da fonte (Kernel-Power 41, bugcheck 0), THERMTRIP, "Over Temperature Protection"

### Takeaway
Bugcheck 0 no Kernel-Power 41 significa que **o Windows não chegou a gerar tela azul**: a energia caiu de repente. As causas mais comuns citadas são **fonte (OCP/OPP/transientes)**, e depois superaquecimento e RAM. O desligamento térmico do processador (THERMTRIP) é uma proteção de último recurso que desliga o PC em ~500 ms; antes dele, a CPU estrangula (o que foi medido aqui: 95 °C com clock caindo), o que torna o THERMTRIP uma explicação **menos provável** para os desligamentos. A forma de separar é **repetir a carga agora que a CPU está fria**: se o PC continuar desligando com a CPU bem abaixo de 90 °C, a CPU térmica está descartada e a fonte vira o principal suspeito.

### Cited Findings
- Bugcheck 0 no evento 41: "o Windows não gerou BSOD; o sistema perdeu energia abruptamente", apontando para fonte, problema elétrico ou superaquecimento — [OnlyErrorCodes, Event ID 41](https://onlyerrorcodes.pages.dev/operating-systems/windows/errors/event-id-41-kernel-power/) (fonte secundária).
- Resposta na Microsoft Q&A: Kernel-Power 41 com bugcheck 0 "geralmente é problema de fonte", e RAM defeituosa também já causou; sugere testar com outra fonte ou fonte de maior potência — [Microsoft Q&A, Kernel-Power 41](https://learn.microsoft.com/en-gb/answers/questions/4279552/kernel-power-event-41-issue) (via resumo do buscador; atribuição à página exata não confirmada; resposta de comunidade, não da Microsoft).
- Reinícios sob carga de jogo apontam para superaquecimento ou fonte; registrar temperaturas de CPU e GPU com HWiNFO durante o jogo; olhar no Visualizador de Eventos os erros **imediatamente antes** do evento 41 — [MundoBytes, Kernel Power 41](https://mundobytes.com/en/blue-screen-kernel-power-41/) (fonte secundária).
- [RELATO] Citando orientação da Seasonic: falha total da fonte apaga tudo (inclusive LEDs/RGB); travamento da placa de vídeo ou OCP pode só apagar a tela — [Intel Community](https://community.intel.com/t5/Processors/Weird-crash-and-after-moment-system-restarted-on-9900K-and-2080/m-p/734793) (via resumo do buscador; anedota).
- [RELATO] CPU/GPU em 90+ °C normalmente **estrangulam e baixam FPS**, não desligam — mesma discussão (via resumo do buscador).
- **THERMTRIP** (documento técnico AMD sobre Zen 4, explicado pelo Igor's Lab): o pino THERMTRIP_L é a proteção final; o processador o aciona quando passa de um limite pré-definido, os clocks param e o sistema deve ir para **S5 (desligado) em até 500 ms**; usa o mesmo sensor do Tctl — [Igor's Lab, Tctl e monitoramento Zen 4](https://www.igorslab.de/en/amds-new-cpus-and-apus-for-socket-am5-zen4-tctl-and-temperature-monitoring-in-detail-explanation-exclusive/) (Zen 4, não Zen+).
- [RELATO] Ryzen sem "X" estrangula a **95 °C reais**; com offset de +20 °C, os "X" mostram 115 °C — [Fórum ASRock TID 6682](https://forum.asrock.com/printer_friendly_posts.asp?TID=6682).

### Inferences
- **Antes da limpeza** a CPU estava **regulando** a 95 °C (Thermal Limit 100 %, clock caindo para 2,76 GHz, PPT só 39 W). Esse é o comportamento de throttling funcionando; o THERMTRIP fica acima do ponto de throttling, então um desligamento por THERMTRIP exigiria a temperatura escapar do controle. Isso torna a **fonte** (ou a placa de vídeo puxando picos) a hipótese mais forte para o crash de 2026-11-10 14:30. [ESTIMATIVA/raciocínio]
- Outra hipótese a considerar: **VRM da placa** (A320 de entrada, 65 W) superaquecendo com o gabinete quente; a "Over Temperature Protection" da ASRock desliga o PC quando a **placa** superaquece (manual). Limite exato desconhecido. Ventoinhas de gabinete ajudam as duas hipóteses térmicas.
- **Protocolo de diagnóstico** (só leitura + uso normal; a pessoa decide): 
  1. Jogar como antes, com HWiNFO registrando a cada 2 s (Tctl, VRM/placa se houver sensor, +12 V, GPU power/temp). Se desligar: o último registro do CSV mostra o estado 2 s antes.
  2. Observar **como** desliga: tudo apaga (LEDs/ventoinhas) e precisa apertar o botão → proteção (fonte OCP/OPP/OTP ou THERMTRIP→S5); reinicia sozinho → mais típico de queda de tensão/transiente ou watchdog.
  3. Visualizador de Eventos: procurar **WHEA-Logger 18/19** (erros de CPU/barramento/memória) e **6008** perto do 41.
  4. Teste de carga reduzida da GPU **sem tensão nenhuma**: baixar o limite de potência da RX 570 no Adrenalin (ex.: −20 %) ou limitar FPS; se os desligamentos somem, aponta para fonte/transientes. (Reduzir potência é permitido; aumentar não.)
  5. Ler o +12 V **sob carga** (HWiNFO); os 12,09-12,14 V parados não dizem nada sobre carga. Queda abaixo de ~11,6 V sob carga sugere fonte fraca [ESTIMATIVA; tolerância ATX ±5 % não verificada nesta pesquisa].
- **Ordem de execução recomendada**: diagnóstico de estabilidade → refrigeração (pasta/ventoinhas) → plano de energia → memória. Mexer em RAM antes de resolver os desligamentos mistura causas.
- "Over Temperature Protection" deve ficar **Enabled** (regra da pessoa e do projeto).

### Gaps
- **Temperatura de THERMTRIP do Zen+** não encontrada em fonte confiável (o valor ~115 °C circula em fóruns como ponto de offset/throttling dos "X", não como THERMTRIP).
- Limite da "Over Temperature Protection" da ASRock A320M-HD não documentado nas fontes acessíveis.
- Modelo e potência da fonte da pessoa desconhecidos; sem dados de transiente da RX 570 nesta pesquisa (outra frente).
- Tolerância oficial ATX do +12 V não verificada nesta rodada.

## 8. Catálogo consolidado de ajustes de plataforma (ordem por impacto esperado no Fortnite)

### Takeaway
O que mais pode render agora é **manter a CPU fria sob carga** (pasta + ventoinhas de gabinete) e, depois de resolver os desligamentos, **memória** (2666 com tensão padrão no kit atual; ou kit 2x8 3200 no futuro). Plano de energia/CPPC é ajuste pequeno e barato. BIOS nova, C-state, Typical Current Idle, SMT, Spread Spectrum, CSM e SVM têm ganho de FPS ~0 %. Overclock/undervolt de CPU não existem nesta placa na prática.

### Cited Findings
- Base das linhas abaixo: seções 1-7 deste arquivo e a pesquisa anterior ([cpu_ram_cooling_platform.md](file:///C:/OtimizacaoPC/research_notes/Fortnite%20120%20FPS%20no%20RX%20570/cpu_ram_cooling_platform.md)); cada número tem a fonte na seção correspondente.
- Ganhos de memória de referência: 2400→2933 +5-7 %, 2400→3200 +10-15 % (APU, PCPer 2018) — [PCPer](https://pcper.com/2018/02/amd-ryzen-5-2400g-memory-speed-performance-analysis/); timings manuais +38 % 1 % low / +15 % média (Zen 2, TechSpot 2019) — [TechSpot](https://www.techspot.com/review/1891-ryzen-memory-performance-scaling/).
- AMD recomenda AMD Ryzen Balanced + driver ≥ 3.10.08.506 no Win11 para Zen+ — [Winaero](https://winaero.com/amd-released-new-chipset-driver-to-fix-windows-11-cppc-issues).

### Inferences
Tabela (ganho = FPS/1 % low no Fortnite em cena limitada pela CPU; [E] = estimativa, [M] = medido por terceiro em outro sistema):

| # | Ajuste | Onde / quem faz | Ganho esperado | Custo | Risco | Reversível | Situação pelas regras atuais |
|---|---|---|---|---|---|---|---|
| 1 | Diagnóstico dos desligamentos (HWiNFO 2 s, eventos WHEA/6008, GPU −20 % potência no Adrenalin) | Pessoa joga; Claude lê logs | Estabilidade (pré-requisito) | 0 | Nenhum | Sim | Liberado |
| 2 | Teste tampa lateral aberta | Pessoa | Diagnóstico; separa gabinete vs cooler | 0 | Nenhum | Sim | Liberado |
| 3 | Pasta térmica nova no Stealth | Pessoa (hardware) | [E] −3 a −10 °C; até ~+5 % se ainda estrangula | Baixo | Baixo | Sim | Liberado |
| 4 | 2 ventoinhas de gabinete (entrada + exaustão) em CHA_FAN1/2 com curva pela CPU | Pessoa (hardware + BIOS) | [E] −3 a −8 °C CPU; VRM e SSD mais frios; ajuda hipótese de VRM | Baixo | Baixo | Sim | Liberado |
| 5 | Cooler torre 120 mm (Assassin X 120 R SE / Peerless Assassin) | Pessoa (compra) | [M outro CPU] ~58 vs ~82 °C; FPS só se ainda estrangula | Médio | Baixo (conferir folga) | Sim | Liberado (compra = decisão da pessoa) |
| 6 | Driver de chipset AMD atual + plano AMD Ryzen Balanced (CPPC2) | Claude prepara; pessoa aprova | [E] 0-3 %; corrige agendamento se faltar | 0 | Baixo | Sim (`powercfg /import`) | Liberado com backup |
| 7 | Plano Alto desempenho (A/B medido) | Claude prepara | [E] 0-3 %, mais calor parado | 0 | Baixo | Sim | Liberado com medição |
| 8 | RAM 2400: apertar só timings secundários (1T, tRFC, tRC) sem tensão | Pessoa na BIOS | [E] 0-2 % | 0 | Médio (instabilidade) | Sim (Load Defaults) | Só depois do item 1 |
| 9 | RAM 2666 CL18-19, 1,20 V fixo, SOC fixo no valor atual | Pessoa na BIOS | [E] +2-5 % média, mais no 1 % low | 0 | Médio | Sim | Só depois do item 1 |
| 10 | RAM 2933/3000 no kit misto | Pessoa na BIOS | [E] +4-8 % se estável | 0 | Alto (provável precisar de tensão) | Sim | Bloqueado se exigir > 1,20 V |
| 11 | Kit 2x8 GB 3200 CL16 SR (XMP 1,35 V) | Compra + BIOS | [E] +10-20 % média, mais nos 1 % lows (pesquisa anterior) | Médio | Médio | Sim | Compra liberada; XMP 1,35 V bloqueado até liberar tensão |
| 12 | Tirar o pente de 4 GB (8 GB single) | Pessoa | [E] negativo (menos RAM e banda) | 0 | Baixo | Sim | Não recomendado |
| 13 | BIOS 10.41/10.43/10.50 | Pessoa (flash) | ~0 % FPS; segurança | 0 | Médio (Beta, sem volta, reset, BitLocker) | **Não** | Linha de fim; não agora |
| 14 | Power Supply Idle Control = Typical Current Idle | Pessoa na BIOS | 0 % FPS; só travamento em repouso | 0 | Baixo | Sim | Opcional, depois do item 1 |
| 15 | Global C-state Disabled | BIOS | Sem evidência em Zen+; mais calor parado | 0 | Baixo | Sim | Não recomendado |
| 16 | SMT off, CPB off | BIOS | [E] negativo | 0 | Baixo | Sim | Não fazer |
| 17 | Spread Spectrum, CSM, SVM, PCIe Gen | BIOS | ~0 % | 0 | Baixo | Sim | Linha de fim |
| 18 | Undervolt CPU (offset) | BIOS/Ryzen Master | [E] −3 a −8 °C; provável indisponível na A320; risco de clock stretching | 0 | Médio | Sim | Permitido (baixar), se a opção existir |
| 19 | Overclock CPU / PBO / overclock automático | — | — | — | — | — | **Proibido** (regra + A320 sem suporte) |
| 20 | Subir DRAM/SOC/VDDP/VCore | — | — | — | — | — | **Proibido agora** (regra da pessoa) |
| 21 | bcdedit (useplatformclock, disabledynamictick, HPET), timer resolution, desligar mitigações Spectre/Meltdown, desligar paginação, desativar serviços em massa | — | Mito | — | — | — | **Proibido** (regra 8) |

### Gaps
- Todos os ganhos marcados [E] precisam de medição antes/depois neste PC (PresentMon no mesmo trecho, HWiNFO a 2 s).
- Resizable BAR/Smart Access Memory não pesquisado nesta rodada (a combinação Zen+ + RX 570 provavelmente não é suportada; confirmar antes de citar).
- Sem dados de Fortnite (UE5, DX12/Performance) específicos para qualquer ajuste de plataforma em Zen+.
