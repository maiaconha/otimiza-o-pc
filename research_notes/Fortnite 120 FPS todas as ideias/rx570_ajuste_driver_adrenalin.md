# RX 570 4 GB (MSI, Polaris 20, subsistema 1462:341B): overclock, undervolt, VRAM, power limit, versão de driver e opções do Adrenalin para o Fortnite

Data da pesquisa: 10/11/2026. Este arquivo complementa `Fortnite 120 FPS no RX 570\amd_polaris_features_framegen.md` e não repete o que já está lá: AFMF, RSR, Anti-Lag 2 e HYPR-RX não existem na Polaris; RIS funciona em DX12/Vulkan; o 26.5.2 é o último WHQL do ramo; e há relatos de undervolt de ~1040-1050 mV a 1290 MHz.

Muitas páginas de review deram 403 ou tempo esgotado na leitura direta: TechPowerUp, Guru3D, OC3D, bit-tech e o artigo AMD DH3-012. Nesses casos o dado veio do resumo da busca e está marcado "(via resumo de busca)". "Estimativa" quer dizer que é conta minha, não uma medição publicada.

Dados medidos neste PC, usados como referência: no jogo, clock mediano de 1.227 MHz (p95 de 1.313 e máximo de ~1.338), tensão mediana de 1,01 V, VRAM a 1.750 MHz, GPU a 86 °C com ventoinha a 98% PWM, GPU 80-88% ocupada, "GPU core power" mediano de ~67 W e 2,9-3,6 GB de VRAM em uso. Depois da limpeza, a GPU fica a 53 °C parada. Há desligamentos Kernel-Power 41 durante jogo.

---

## 1. Folga de overclock (núcleo e VRAM), ganho de FPS por clock e efeito do undervolt sozinho

### Takeaway
Nas reviews, o overclock manual de RX 570 (núcleo e memória juntos) rende **+5% a +8% de desempenho**. Em vários exemplares instabiliza logo, porque a Polaris "raramente faz overclock impressionante". Subir a memória de 1.750 para ~1.900-2.000 MHz é a alavanca com melhor custo/risco, porque não pede tensão do núcleo, mas o ganho em jogo não foi medido isoladamente. No estado atual (86 °C com ventoinha a 98% e desligamentos), overclock do núcleo não é viável. O ganho realista vem de **recuperar clock perdido**: undervolt com o mesmo clock, depois da limpeza.

### Cited Findings
- **MSI RX 570 Gaming X 4G (bit-tech):** o overclock manual melhorou o desempenho "entre 5% e 8%". — [bit-tech, MSI RX 570 Gaming X 4G](https://www.bit-tech.net/reviews/tech/graphics/msi-radeon-rx-570-gaming-x-4g-review/10/) (via resumo de busca; leitura direta deu 502)
- **Guru3D, RX 570:** com núcleo a 1.425 MHz, memória a 8.400 MHz efetivos (2.100 MHz) e power limit +50%, a placa ficou ~6% mais rápida que no clock padrão (~11% acima de uma RX 480 de referência). — [Guru3D, Sapphire RX 570 Nitro 4GB, página de overclock](https://www.guru3d.com/review/sapphire-radeon-rx-570-nitro-4gb-review/page-37/) (via resumo de busca; 403 na leitura)
- **Hexus, Sapphire RX 570 Pulse OC:** núcleo a 1.310 MHz e memória a 7.800 MHz efetivos (1.950 MHz) deram "um pequeno aumento" de desempenho. — [Hexus](https://m.hexus.net/tech/reviews/graphics/108460-sapphire-radeon-rx-570-pulse-oc-4gb/?page=13) (via resumo de busca)
- **HotHardware, RX 570 de referência:** ficou instável com qualquer aumento de clock da memória, e subir o núcleo "só alguns por cento" também causou instabilidade. Ou seja, há exemplares sem folga nenhuma. — [HotHardware, RX 580/570](https://hothardware.com/reviews/amd-radeon-rx-580-and-rx-570-mainstream-gpu-reviews?page=7) (via resumo de busca)
- **bit-tech, Aorus RX 570:** "os chips Polaris raramente fazem overclock impressionante"; na maioria dos casos o limite é o próprio chip, não o cooler nem a placa. — [bit-tech, Aorus RX 570](https://bit-tech.net/reviews/tech/graphics/aorus-radeon-rx-570-review/10) (via resumo de busca)
- **OC3D, MSI RX 570 Armor 8 GB (2019):** fala em "potencial de overclock excelente" e diz que a placa usa só um conector PCIe de 8 pinos. Os números de clock não apareceram no trecho. — [OverClock3D](https://overclock3d.net/reviews/gpu_displays/amd-rx570-2019-review-vs-gtx-1650-cards/2/) (via resumo de busca; 403 na leitura)
- **Especificação de fábrica da MSI RX 570 Armor OC:** base de 1.168 MHz, boost de 1.268 MHz e memória a 1.750 MHz. A fonte é uma cópia da base de especificações da TechPowerUp, então é secundária. — [cópia da ficha TPU (blog)](https://crowderdinduch.blogspot.com/2022/07/msi-radeon-rx-570-armor-4gb.html). A base de BIOS da TechPowerUp lista o subsistema **1462 341B** como "MSI RX 570 8 GB". Há várias versões de BIOS para esse ID, entre elas uma de 1.268/1.750 MHz marcada como "não verificada" e uma Armor OC Samsung de 2020. — [TPU VGA BIOS 203119](https://techpowerup.com/vgabios/203119/203119); [TPU VGA BIOS 268597](https://techpowerup.com/vgabios/268597/268597) (via resumo de busca; 403 na leitura)
- **Escala da memória (RX 580, sintético):** no Furmark, subir a memória de 2.000 para 2.200 MHz deu cerca de +10% (8.219 contra 7.481 pontos), quase proporcional ao clock. — [OpenBenchmarking/Phoronix 1901184](https://openbenchmarking.org/result/1901184-SK-RX580444728&export=csv-all) (via resumo de busca). É teste sintético, não jogo.
- **RX 580 MSI Mech 2 (TechPowerUp):** núcleo a 1.540 MHz e memória a 2.250 MHz (+13%) deram **+10,6%** no Unigine Heaven. É núcleo e memória juntos. — [TechPowerUp](https://techpowerup.com/review/msi-rx-580-mech-2/35.html) (via resumo de busca; 403 na leitura)
- **Guru3D, RX 580 com memória a 2.250 MHz e núcleo mais alto:** cerca de 7% acima da RX 580 de referência, média de 4 jogos em WQHD. — [Guru3D (página de OC de review de RX 580)](https://guru3d.com/review/asrock-phantom-gaming-x-radeon-rx580-8g-oc-review/page-35) (via resumo de busca; não ficou claro se é a review da ASRock ou da MSI Gaming X)
- **Contra-relato:** um usuário de fórum diz que qualquer aumento acima de ~2.150 MHz na memória da RX 580 **baixou** o FPS. — [Overclockers UK, "Overclocking RX 580 8GB"](https://forums.overclockers.co.uk/threads/overclocking-rx-580-8gb.18904304) (via resumo de busca; atribuição ao tópico incerta)
- **Perfis de mineração da RX 570** (servem como referência de onde a memória costuma chegar, não de estabilidade em jogo): memória a ~1.900-2.150 MHz com núcleo baixo (1.150-1.190 MHz) e tensão reduzida. — [Kryptex, RX 570 medium OC](https://www.kryptex.com/overclocking/amd-rx-570-medium-overclock)
- **Igor's Lab (RX 580/590, 22/11/2018):** a RX 580 testada só funcionou até 1.450 MHz. A 1.200 MHz, as duas placas chegaram à menor tensão utilizável; abaixo disso houve instabilidade e **perda de desempenho**. O teste foi feito em passos de 50 MHz, com a placa aquecida e o WattMan automático como base. Os resultados numéricos estão na página 2, que não foi lida. — [Igor's Lab](https://www.igorslab.de/en/effizenzvergleich-between-amd-radeon-rx-590-and-rx-580-with-interesting-findings-at-undervoltage-igorslab/)

### Inferences
- **Ganho de FPS por clock (estimativa):** com a GPU como gargalo total, o FPS cresce com o clock do núcleo numa razão de ~0,7-0,9. Aqui a GPU está 80-88% ocupada, então parte do tempo o gargalo é a CPU e o ganho real fica abaixo disso. Na prática: cada +5% de clock sustentado vale ~+2-4% de FPS. É estimativa, sem teste do Fortnite.
- **Memória (estimativa):** de 1.750 para 1.900 MHz (+8,6%), algo como +1-4% de FPS. A 768p o Fortnite é menos limitado por banda que a 1080p, e o ganho sintético de ~10% para +10% de clock não se repete em jogo. A memória não usa a tensão do núcleo, mas na Polaris a GDDR5 tem correção de erro (EDC). Por isso, passar do ponto estável costuma **baixar** o FPS em vez de travar, o que bate com o contra-relato acima. Subir em passos de 25 MHz e medir o FPS a cada passo, não só a estabilidade.
- **Núcleo:** o clock mediano medido (1.227 MHz) está **abaixo do boost de catálogo (1.268 MHz)**, enquanto o p95 (1.313) e o máximo (~1.338) estão acima dele. Isso indica que o estado 7 desta BIOS é maior que 1.268 MHz, ou que o perfil do Adrenalin já tem algum ajuste, e que a placa passa muito tempo em estados mais baixos. **É preciso ler a tabela de estados no Adrenalin (Tuning > Manual > Avançado) antes de qualquer conta.** Recuperar a diferença entre a mediana e o p95 (~7%) por undervolt e temperatura daria ~+3-5% de FPS (estimativa). Sem subir tensão, não há mais que isso.
- **Overclock do núcleo acima do estado 7 de fábrica exige, em geral, mais tensão.** Isso está **PROIBIDO pela pessoa** enquanto houver desligamentos e calor.

### Gaps
- Não achei teste do Fortnite com overclock ou undervolt de RX 570, nem teste que isole memória e núcleo em jogos na Polaris.
- Não consegui ler a página de overclock de nenhuma review da MSI RX 570 Armor (todas deram 403). Os clocks máximos típicos da Armor em particular não foram confirmados. Pelas fontes de RX 570 lidas, o núcleo fica entre ~1.310 e 1.425 MHz e a memória entre ~1.950 e 2.100 MHz, variando muito por chip e por fabricante da memória.
- A tensão de fábrica do estado 7 desta placa continua desconhecida: ler no Adrenalin.

---

## 2. Como a Polaris decide o clock: power limit, temperatura, curva de ventoinha e "Power Limit +50%"

### Takeaway
Na RX 570, o clock sustentado depende do **limite de energia da placa e da refrigeração**. Placas com power limit alto e ventoinhas fortes seguram o boost. Placas com cooler mais fraco cortam clock para controlar a temperatura: uma Aorus caía de 1.244 para ~1.150 MHz. Power Limit +50% **não sobe tensão**, mas deixa a placa gastar mais energia e gerar mais calor. Num PC com desligamentos sob carga e PSU desconhecida, isso fica para depois. Aqui a ventoinha já está a 98%, então uma curva mais agressiva não tem o que ganhar.

### Cited Findings
- **Tom's Hardware, Asus Strix RX 570 OC:** segura o boost de 1.300 MHz "principalmente graças a um power limit maior e refrigeração mais agressiva". No teste de estresse, as ventoinhas vão ao limite para manter 75 °C em gabinete fechado, e o teste chega ao limite de 200 W. — [Tom's Hardware, RX 570 4GB](https://www.tomshardware.com/reviews/amd-radeon-rx-570-4gb,5028-16.html) (via resumo de busca; a leitura direta veio vazia)
- **bit-tech, Aorus RX 570:** o boost de 1.244 MHz se mantém no começo e depois cai para ~1.150 MHz em média. O motivo é um limite de ventoinha que parece fixo, então a única forma de controlar a temperatura é baixar o clock. — [bit-tech](https://bit-tech.net/reviews/tech/graphics/aorus-radeon-rx-570-review/10) (via resumo de busca)
- **AnandTech (lançamento RX 580/570, 2017):** com TBP maior, as RX 580/570 "estrangulam por energia com menos frequência" que as RX 480/470. — [AnandTech](https://at-web1.www.anandtech.com/show/11278/amd-radeon-rx-580-rx-570-review/16) (via resumo de busca)
- **Tom's Hardware, RX 470:** um power limit "muito restritivo" mantinha a placa bem abaixo de 150 W em qualquer teste. — [Tom's Hardware, RX 470](https://www.tomshardware.com/uk/reviews/amd-radeon-rx-470,4703-7.html) (via resumo de busca)
- **Dono de MSI RX 570:** só alcançava o boost com power limit +50%, e aí a GPU passava de 80 °C com as ventoinhas a ~3.500 RPM. — [Tom's Hardware Forum, "Why doesn't my GPU reach max boost speed"](https://forums.tomshardware.com/threads/why-doesnt-my-gpu-reach-max-boost-speed.3477476/) (via resumo de busca)
- Um usuário de RX 570 Gigabyte relata power limit a 135% no WattMan, rodando a 1.244 MHz "sem problemas". — [TechPowerUp Forums](https://www.techpowerup.com/forums/threads/gigabyte-rx570-not-running-at-max-clock-speed.258377/) (via resumo de busca)
- **Power limit não acrescenta tensão:** um guia de modificação de Polaris diz que essas opções "NÃO adicionam tensão extra". — [Winraid/Level1Techs, guia Polaris](https://winraid.level1techs.com/t/guide-how-to-modify-a-polaris-radeon-rx-series-gpu/34520) (via resumo de busca)
- **Undervolt com power limit alto (guia de Vega, outra arquitetura):** se o clock oscila muito depois do undervolt, suba o power limit; o autor usa +50% para evitar oscilação. — [Overclockers UK, guia Vega 64](https://www.overclockers.co.uk/forums/threads/vega-64-overclocking-undervolting-information-guide.18793012/) (via resumo de busca)

### Inferences
- **Diagnóstico deste PC (estimativa):** o "GPU core power" mediano de ~67 W é baixo para uma RX 570. O power limit de fábrica dessas placas costuma ficar bem acima disso (valor da BIOS não confirmado). Junto com 86 °C e ventoinha a 98%, o limitador mais provável era a **temperatura**, não a energia. Outra causa provável é a **carga incompleta** (GPU 80-88% ocupada): a Polaris desce de estado de DPM quando a GPU não está 100% ocupada, o que também explica a tensão mediana baixa (1,01 V). Depois da limpeza, medir de novo antes de mexer em qualquer coisa.
- **Power Limit +50%:** só ajuda se a placa estiver batendo no limite de energia. Com 67 W, provavelmente não está. Ele **aumenta consumo, calor e carga na fonte**, o que vai contra o problema dos desligamentos. Recomendação: não mexer até achar a causa do Kernel-Power 41. Depois disso, se o undervolt fizer o clock oscilar, um power limit de +10-20% junto com o undervolt é a combinação citada nos guias. Pela regra da pessoa sobre tensão, isso fica a critério dela.
- **Power limit negativo (−10 a −20%)** é o caminho inverso: menos calor e menos pico de energia, com perda pequena de clock. É uma opção para **testar se os desligamentos são da fonte**. Se eles somem com −20%, o suspeito é a PSU ou o calor (estimativa).
- **Curva de ventoinha:** com 98% de PWM, não sobra margem. "Zero RPM" só atua parado, sem efeito no FPS. Os 53 °C parada depois da limpeza podem ser só a ventoinha desligada em repouso (não confirmado). Vale conferir se a Armor tem modo de ventoinha parada.

### Gaps
- Não achei documento da AMD sobre a lógica do PowerTune da Polaris (temperatura-alvo, máxima e prioridade entre energia e temperatura), nem o power limit em watts da BIOS da MSI RX 570 Armor 4G.
- Os campos de temperatura-alvo e temperatura máxima do Adrenalin atual para Polaris não foram confirmados. Ler na aba Tuning.

---

## 3. Memory Timing (Nível 1/2) e mods de BIOS (cópia de strap: PolarisBiosEditor/SRBPolaris)

### Takeaway
O **Memory Timing Nível 1/2** do Adrenalin é reversível e sem risco de hardware. Não achei nenhuma medição de FPS em jogo na RX 570/580. Um relato mostra que o Nível 2 **reduz o clock máximo estável da memória** (2.150 caiu para 2.000 MHz numa RX 580), ou seja, ele compete com o overclock de memória. O **mod de BIOS** (cópia de strap de timing) exige gravar a BIOS da placa e, nos drivers desde dez/2016, **contornar a checagem de assinatura da BIOS com um driver de kernel modificado**. Isso conflita com as regras do projeto (segurança do Windows, anti-cheat) e tem risco de inutilizar a placa. Classificação: **ALTO RISCO / PROIBIDO pelas regras**.

### Cited Findings
- **Nível 2 contra clock de memória:** um dono de XFX RX 580 era estável a 2.150 MHz com timing automático, mas com Nível 2 não passava de 2.000 MHz. Sem números de FPS. — [TechPowerUp Forums, "Overclocking RX 580 memory and adjusting timing"](https://techpowerup.com/forums/threads/overclocking-rx-580-memory-and-adjusting-timing.286441) (via resumo de busca; atribuição ao tópico provável, não confirmada)
- **Timing "rápido" em geração mais nova:** o preset Fast de timing numa RX 9070 XT teve diferença difícil de separar do erro de medição. Outra arquitetura; serve só como indício. — [HWCooling, RX 9070 XT](https://www.hwcooling.net/en/tuning-gigabyte-radeon-rx-9070-xt-performance-in-amd-software/9/) (via resumo de busca)
- **A AMD reativou a checagem de assinatura da BIOS** nos drivers ReLive (dezembro de 2016), bloqueando BIOS modificadas de Polaris. A checagem tinha sumido no Crimson 16.9.1. — [TechPowerUp, 09/12/2016](https://www.techpowerup.com/228536/amd-bios-signature-check-re-enabled-with-relive-locks-out-polaris-bios-modders) (via resumo de busca; 403 na leitura)
- **Contorno usado pela comunidade:** um driver de kernel modificado (atikmdag) sem a checagem de hash da BIOS, via "AMD/ATI Pixel Clock Patcher" da ToastyX. O autor incluiu a remoção da checagem, e renomear o executável para `atikmdag-patcher-bios.exe` aplica só essa parte. — [MonitorTests, AMD/ATI Pixel Clock Patcher](https://www.monitortests.com/forum/Thread-AMD-ATI-Pixel-Clock-Patcher?pid=15399) (via resumo de busca)
- **Patch temporário:** para devolver a placa ao estado normal é preciso regravar a BIOS certa. Um tópico de 2024 diz que o patcher deixou de funcionar em versões mais novas do driver. — [TechPowerUp Forums (post de 2024)](https://techpowerup.com/forums/goto/post?id=5005873) (via resumo de busca; 403 na leitura)
- **Risco de inutilizar a placa:** uma MSI RX 570 8 GB com memória Micron ficou inutilizada e precisou de outra VBIOS. — [Hiveon Forum](https://hiveon.com/forum/t/bricked-msi-rx-570-8gb-micron/25923). A BIOS precisa ser da mesma marca de memória: um usuário com MSI Micron não achou a BIOS certa. — [TechPowerUp Forums, VGA BIOS RX 570 8GB](https://www.techpowerup.com/forums/threads/vga-bios-for-radeon-rx-570-8gb.269886/) (via resumo de busca)
- **Ganho do ajuste de timing em Polaris já modificada:** "mínimo" (em Vega, grande). — já citado no arquivo anterior ([HiveOS](https://forum.hiveos.farm/t/amdmemtweak-polaris-vega-optimisation-support-settings/11600))

### Inferences
- **Memory Timing Nível 1/2:** ganho esperado de 0-2% (estimativa, sem medição). Testar Nível 1 com a memória de fábrica e comparar o 1% low com o PresentMon. Se houver artefatos ou reset do driver, voltar para Automático. O risco é só de travamento ou reset do driver, sem tensão extra. **Não somar com overclock de memória** sem medir as duas combinações.
- **Mod de BIOS:** o ganho típico citado em jogos é de alguns % (só conhecimento de treino, não verificado nesta pesquisa). Os custos:
  - gravar a BIOS (risco de inutilizar a placa, embora placas com dois chips de BIOS ou com recuperação por SPI permitam reverter);
  - **mexer no driver de kernel** (assinatura do driver);
  - possível conflito com o EAC/BattlEye.

  Fica fora pelas regras 3, 5 e 7 do projeto.

### Gaps
- Não confirmei nesta pesquisa se o atikmdag-patcher atual exige modo de teste ou desligar a imposição de assinatura de driver no Windows 11. Pelo conhecimento de treino, não verificado, o EAC recusa rodar com o modo de teste ligado. De qualquer forma, isso mexe na segurança do Windows: **proibido pela regra 3**.
- Não achei medição de FPS em jogo (antes e depois) de mod de strap em RX 570.
- Não confirmei se a MSI RX 570 Armor 4G tem chave de BIOS dupla.

---

## 4. Escolha da versão do driver e reversão limpa

### Takeaway
Não há evidência de que drivers antigos (22.x a 24.x) sejam mais rápidos no Fortnite em Polaris. O único teste recente (NJ Tech, maio de 2026, RX 580) achou o 26.5.2 **igual ao 26.1.1 em 9 de 10 jogos**, com uma exceção: CS2 deu +16 FPS médios e +7 no 1% low com o 26.1.1. O Fortnite não foi testado. O driver antigo tem custos: avisos da Epic ("Known issues with graphics driver"), perda de correções de segurança e o histórico de que a Epic já mandou **voltar** versões ruins (22.5.1/22.6.1 → 22.2.2). Fica no 26.5.2. Se a pessoa quiser testar outra versão, use o AMD Cleanup Utility oficial.

### Cited Findings
- **NJ Tech, 26.5.2 contra 26.1.1 numa RX 580 8 GB (Noticias3D, 30/05/2026):** médias iguais ou ±1 FPS em Death Stranding 2, RE Requiem, ARC Raiders, Marvel Rivals, R6 Siege X, Warframe, Clair Obscur, Wukong e Cyberpunk 2077. A exceção é o **CS2: +16 FPS médios e +7 FPS no 1% low com o 26.1.1**. A conclusão é que o 26.5.2 não traz ganho relevante. Fortnite não testado. — [Noticias3D](https://www.noticias3d.com/noticia/100375/amd-drivers-26-5-2-frente-26-1-1-radeon-rx-580-8-gb.html)
- O mesmo canal comparou 24.9.1 com 25.3.1 numa RX 580 (março de 2025). O trecho não trouxe os números. — [Noticias3D](https://www.noticias3d.com/noticia/97165/radeon-rx-580-8-gb-drivers-25-3-1.html)
- **Separação dos ramos:** em 08/11/2023 a AMD pôs Polaris e Vega numa "trilha de atualização mais lenta". — [TechPowerUp, 2023](https://techpowerup.com/315547/amd-puts-radeon-vega-and-polaris-gpus-on-a-slower-driver-update-track) (via resumo de busca)
- **Histórico de pouco ganho de driver em Polaris:** o Adrenalin 17.12.1 trouxe "ganhos mínimos" para RX Vega 64 e RX 580. — [TechPowerUp](https://techpowerup.com/review/amd-radeon-software-adrenalin-edition/2.html) (via resumo de busca)
- **Epic e drivers AMD:** a Epic registrou problemas de desempenho no Fortnite com os AMD 22.5.1 e 22.6.1 e orientou voltar ao 22.2.2 (2022). — [Epic Help, "Rolling back AMD drivers"](https://help.epicgames.com/help/en-US/c-Category_EpicGamesStore/c-EpicGamesStore_LauncherSupport/rolling-back-amd-drivers-a000085216) (via resumo de busca). O aviso "Known issues with graphics driver" aparece quando o driver está desatualizado, e a correção é instalar o mais recente. — [Fortnite Help](https://fortnitehelp.epicgames.com/help/en-US/c-Category_TechnicalSupport/c-Trending_0/warning-known-issues-with-graphics-driver-error-a000088559) (via resumo de busca)
- **Remoção limpa oficial:** o AMD Cleanup Utility (artigo GPU-601, atualizado em 29/09/2025) remove drivers e software gráfico e de áudio da AMD sem mexer no driver do chipset. A AMD recomenda rodar em Modo de Segurança, e é preciso reiniciar depois. — [AMD GPU-601](https://www.amd.com/cleanuninstall) (via resumo de busca). O artigo PDH-UNINSTALL manda tentar primeiro "Aplicativos e recursos" e deixar o Cleanup Utility para conflitos. — [AMD PDH-UNINSTALL](https://www.amd.com/en/resources/support-articles/faqs/pdh-uninstall.html) (via resumo de busca)

### Inferences
- A diferença no CS2 sugere que o pacote "26.1.1" usado pelo NJ Tech **não é o mesmo código** do 26.5.2. Ele pode ser um driver de outro ramo ou um pacote modificado; não confirmei. O arquivo anterior mostrou que o 26.5.2 é igual ao 25.8.1, mais a correção do Apex. **Não dá para concluir que o 26.1.1 é melhor no Fortnite.** Se a pessoa quiser testar, é um teste A/B de baixo risco e reversível (restauração + Cleanup Utility + 26.5.2), mas só com download da AMD oficial (regra 6), nunca de pacote "modded" (regra 5).
- O ganho esperado de trocar de driver no Fortnite é 0 ± 2% (estimativa). Fica no fim da fila de prioridades.

### Gaps
- Não achei nenhum teste do Fortnite (DX12 ou modo Desempenho) comparando versões de driver em Polaris entre 2024 e 2026.
- Não confirmei se o "26.1.1" do teste é um lançamento oficial do ramo Polaris/Vega.
- Não achei versão mínima de driver exigida pelo Fortnite ou pelo EAC.

---

## 5. Opções "escondidas" do Adrenalin e efeito no FPS

### Takeaway
A AMD descreve três overrides com possível efeito em FPS:
- **Qualidade de Filtragem de Textura** (Padrão/Alta/Desempenho);
- **Otimização de Formato de Superfície**, que pode "melhorar o desempenho e reduzir uso de VRAM";
- **Modo de Tesselação**, que limita x2-x64.

Em DX12 esses overrides costumam não valer, e o Fortnite não usa tesselação pesada. O ganho esperado fica em 0-2%. Para limitar FPS, o limitador do próprio jogo tem menos latência que os do driver. Entre os do driver, o Chill tem menos latência que o FRTC (relatos). O Chill vai até 300 FPS.

### Cited Findings
- **Artigo AMD DH3-012:**
  - **Qualidade de Filtragem de Textura:** "controla o ponto de otimização da filtragem de textura: Padrão, Alta ou Desempenho; Padrão oferece a melhor mistura".
  - **Otimização de Formato de Superfície:** "permite que o driver mude formatos de superfície de renderização quando aplicável, o que pode melhorar o desempenho e reduzir o uso de memória de vídeo".
  - **Modo de Tesselação:** com "substituir configurações do aplicativo", o nível máximo vai de x2 a x64; níveis menores reduzem custo em jogos com tesselação pesada.

  — [AMD DH3-012](https://www.amd.com/en/resources/support-articles/faqs/dh3-012.html) (via resumo de busca; leitura direta deu tempo esgotado 2 vezes)
- Guias de terceiros concordam que a Filtragem de Textura tem efeito pequeno em imagem e desempenho; uns recomendam Desempenho, outros Padrão. — [MakeTechEasier](https://maketecheasier.com/amd-radeon-global-graphics-settings); [Tier1Settings 2026](https://tier1settings.com/best-amd-adrenalin-settings-for-gaming/) (via resumo de busca; fontes secundárias)
- **Limitadores de FPS:** relatos no Blur Busters dizem que o Chill tem menos latência que o FRTC no mesmo limite. O teto do Chill é 300 FPS; o FRTC passa disso. O limitador do jogo tem em geral "1/2 a 1 quadro" a menos de latência que os externos, que em troca têm frametime mais estável. — [Blur Busters, Chill acima de 300](https://forums.blurbusters.com/viewtopic.php?p=119201); [Blur Busters, Chill/FRTC/limites](https://forums.blurbusters.com/viewtopic.php?p=127247) (via resumo de busca; relatos, sem teste controlado)

### Inferences
Ganho esperado por opção, em ordem (estimativas, exceto onde citado):
- **Limitador de FPS:** usar o do Fortnite. Chill só como alternativa (menos latência que o FRTC, por relatos). Com monitor de 60 Hz sem FreeSync, um limite um pouco acima de 60 ou "ilimitado" com VSync desligado dá a menor latência, com tearing. Enhanced Sync é a alternativa sem tearing, a testar. Wait for Vertical Refresh: "Sempre desligado" ou "a cargo do aplicativo" com o VSync do jogo desligado.
- **Qualidade de Filtragem de Textura = Desempenho:** 0-1%.
- **Otimização de Formato de Superfície = Ligada:** 0-1%; em DX12 provavelmente não se aplica. Pode ajudar o uso de VRAM no modo Desempenho, se ele for DX11 (ver seção 8).
- **Tesselação "Otimizado pela AMD" ou x8:** ~0% no Fortnite.
- **Cache de shader:** deixar Ligado ou "Otimizado pela AMD". "Redefinir" só depois de troca de driver ou de travadas novas. O primeiro jogo depois de redefinir vai ter mais travadas de compilação.
- **MLAA e AA forçado:** custam FPS. Desligar.
- **Formato de pixel de 10 bits:** desligado (sem ganho; pode dar problema em tela de 8 bits).
- **Triple buffering do OpenGL:** irrelevante.
- **"GPU Workload: Gráficos x Computação":** deixar em Gráficos. Computação só serve para mineração. Não confirmei se a opção ainda existe no 26.5.2.
- **RIS:** não dá FPS. Serve para compensar uma escala 3D menor (já coberto no arquivo anterior). Atenção: se o modo Desempenho do Fortnite for DX11, **o RIS da Polaris não age nele**, porque ele só funciona em DX12/Vulkan na RX 570.

### Gaps
- Não consegui ler o DH3-012 completo para ver as limitações de API de cada opção (por exemplo, se FRTC e Surface Format funcionam em DX12).
- Não achei medição de FPS de nenhuma dessas opções na Polaris ou no Fortnite.
- Não achei medição de latência do Enhanced Sync na Polaris a 60 Hz.

---

## 6. Resoluções personalizadas, VSR (super-resolução virtual) e o monitor de 1366x768 a 60 Hz

### Takeaway
O **VSR** funciona na série RX 500. Usuários com tela de 1366x768 conseguem 1600x900 e 1920x1080, mas alguns recebem "fora de faixa" ou "entrada não suportada". O VSR **custa FPS**, porque renderiza mais pixels. Só faz sentido para qualidade de imagem, combinado com escala 3D menor no Fortnite: renderizar ~1366x768 reais dentro de uma saída de 1080p reduzida para a tela. Para FPS, o caminho é o contrário: resolução nativa com escala 3D menor e RIS (em DX12). As **Resoluções Personalizadas** do Adrenalin existem, mas há relatos de falhas por HDMI e conflito com "Escala da GPU". Tentar 65-75 Hz no monitor é possível, sem garantia, e é reversível.

### Cited Findings
- A AMD lista a série RX 500 entre as placas com VSR, e 5K na RX 400 e mais novas. — [AMD VSR](https://www.amd.com/en/products/graphics/ecosystems/vsr.html); [AMD DH3-010](https://www.amd.com/en/resources/support-articles/faqs/DH3-010.html) (via resumo de busca). A AMD ampliou o VSR da Polaris sem anunciar. — [PCGH](https://www.pcgameshardware.de/Polaris-Codename-265453/News/VSR-Faehigkeiten-5K-1208554/)
- **Tela de 1366x768:** um usuário diz que o VSR permite até 1920x1080. Outro, com o mesmo painel, não conseguia ativar 1600x900 nem 1920x1080 ("fora de faixa"), e outro tópico relata "input not supported" no monitor. — [Tom's Forum, VSR 1600x900/1920x1080](https://forums.tomshardware.com/threads/amd-vsr-can-set-screen-resolution-to-2560-x1440-but-not-1920-x1080-or-1600-x-900.3670426); [Tom's Forum, VSR resolution option problem](https://forums.tomshardware.com/threads/vsr-resolution-option-problem.3448066/) (via resumo de busca). Resoluções de VSR sumiram depois de uma atualização de driver. — [AMD Community](https://community.amd.com/t5/pc-drivers-software/vsr-missing-resolutions/m-p/374544/highlight/true)
- **Resoluções personalizadas:**
  - relatos de que deixaram de funcionar com drivers novos — [AMD Community](https://community.amd.com/t5/pc-drivers-software/custom-resolution-does-not-work-with-new-drivers/m-p/460705/highlight/true);
  - pedido de recurso para funcionar "mesmo com Escala da GPU ligada" (hoje há conflito) — [AMD Community](https://community.amd.com/t5/pc-drivers-software/feature-request-custom-resolutions-even-with-gpu-scaling-enabled/m-p/628857);
  - por HDMI, uma resolução entrelaçada foi rejeitada ("não compatível com esta tela") e a progressiva funcionou — [AMD Community](https://community.amd.com:443/t5/graphics-cards/how-to-create-custom-interlaced-resolution-for-2nd-display/td-p/581500).

### Inferences
- **Refresh personalizado (60 → 65-75 Hz):** se o painel aceitar, mais FPS visíveis e menos latência de exibição. Ganho só de fluidez, não de FPS do jogo (estimativa). Risco baixo: o monitor mostra "fora de faixa" e o Windows ou o Adrenalin volta sozinho em ~15 s. Painéis de 1366x768 baratos muitas vezes não passam de ~65 Hz ou pulam quadros. Conferir com o teste de pulo de quadros do Blur Busters (passivo, no navegador).
- **VSR para qualidade (estimativa):** 1600x900 VSR com escala 3D de ~85% renderiza perto do custo de hoje e pode ficar mais nítido que 768p nativo com TSR, porque a redução para a tela tem mais amostras. Custo extra pequeno. Prioridade baixa para quem busca FPS.
- A RX 570 não tem saída VGA analógica nativa. Se o monitor estiver em VGA, é por adaptador ativo, o que limita as resoluções personalizadas. Isso é conhecimento geral sobre as saídas da Polaris, não confirmado para a Armor nesta pesquisa.

### Gaps
- Não confirmei as saídas exatas da MSI RX 570 Armor 4G OC nem qual cabo o monitor usa.
- Não achei o artigo oficial da AMD sobre "Custom Resolutions" com os requisitos (HDMI, DVI, DP e escala da GPU).

---

## 7. Limpeza, troca de pasta e de pads (MSI RX 570 Armor)

### Takeaway
Não há espessura de pad confirmada para a MSI RX 570 Armor. A resposta "solução" no Tom's é genérica ("quase tudo que já mexi era 1 mm"). Outra RX 570 (Gigabyte Aorus) usa 0,5 mm na VRAM e 1,5 mm no VRM. Pad grosso demais pode descolar o dissipador do chip: um dono de Gigabyte RX 570 viu a temperatura disparar com pads de 1 mm. Regra: **medir os pads antigos com paquímetro ou reaproveitá-los**. O ganho de temperatura da pasta nova é de 5-15 °C quando a original está seca, ~0 quando está boa (já no arquivo anterior).

### Cited Findings
- **MSI RX 570 Armour 4G OC:** o dono hesitava entre 0,5, 1 e 1,5 mm. A resposta marcada como solução, de 06/11/2021, diz "quase tudo que já mexi em GPU era 1 mm", sem dado específico da placa nem resultado de temperatura. — [Tom's Forum](https://forums.tomshardware.com/threads/msi-rx-570-armour-4g-oc-thermal-pads-thickness.3733008)
- **Gigabyte RX 570 Aorus:** VRM com 1,5 mm e VRAM com 0,5 mm. Outro comentário fala em 0,5 mm (VRAM) e 2 mm (MOSFETs), sem verificação. — [Tom's Forum, pads Gigabyte RX 570](https://forums.tomshardware.com/threads/thermal-pad-thickness-of-gigabyte-rx-570-gaming-gv-rx570gaming-4gd.3736389) (via resumo de busca)
- **Erro de espessura:** um dono de Gigabyte RX 570 8 GB comprou pads de 1 mm e a temperatura "disparou". — [Tom's Forum](https://forums.tomshardware.com/threads/thermal-pad-thickness-of-gigabyte-rx-570-8-gb-i-bought-1mm-and-the-temperature-sky-rocketed-need-help.3769842)
- **Pad grosso demais** pode impedir o contato do dissipador com o chip (outra placa MSI). — [GamersNexus, MSI RX 5700 XT Evoke](https://www.gamersnexus.net/guides/3504-fixing-msi-rx-5700-xt-evoke-thermal-pads) (via resumo de busca)
- **Cooler limitado segura o clock só cortando frequência** (Aorus RX 570: 1.244 → ~1.150 MHz). — [bit-tech](https://bit-tech.net/reviews/tech/graphics/aorus-radeon-rx-570-review/10) (via resumo de busca)

### Inferences
- Ordem de custo e risco:
  1. Limpar o dissipador da placa com ar comprimido, segurando as ventoinhas. Risco baixo; feito em parte.
  2. Medir no jogo depois da limpeza. Se a GPU continuar acima de ~80 °C com ventoinha alta, aí vale a pasta.
  3. Trocar a pasta mantendo os pads originais, se estiverem inteiros.
  4. Trocar os pads só se rasgarem, com espessura medida no pad antigo.
- **Ganho de FPS (estimativa):** se a temperatura cair ~10 °C e a placa parar de cortar clock, a mediana pode subir de 1.227 para perto do p95 (~1.300 MHz, +6%), ou seja ~+3-5% de FPS. Também reduz um suspeito dos desligamentos.
- **Risco:** abrir a placa pode quebrar lacre de garantia (para uma placa desta idade, a garantia provavelmente já acabou). Rasgar os pads da VRAM ou do VRM deixa a memória ou o VRM sem contato e superaquecendo.

### Gaps
- Não há medição de antes e depois nem espessura confirmada para a MSI RX 570 Armor 4G.

---

## 8. Outros truques e mitos da Polaris (ULPS, MPO, Resizable BAR/SAM, PCIe, API do modo Desempenho)

### Takeaway
**Resizable BAR/SAM não existe na RX 570.** A AMD limitou o SAM à série RX 6000 e mais novas. ULPS só importa em CrossFire. O modo Desempenho do Fortnite tem API **controversa**: guias dizem DX11, outra fonte diz DX12. Isso muda quais recursos do driver valem (RIS só em DX12/Vulkan; overrides do driver valem mais em DX11). Verificar no próprio PC de forma passiva.

### Cited Findings
- **SAM:** no lançamento, ficou restrito às Radeon RX 6000, e as placas Radeon mais antigas não tinham suporte. Tecnicamente é o Resizable BAR do PCIe; a restrição foi decisão de produto. — [PC Gamer](https://pcgamer.com/amd-ryzen-3000-cpus-get-go-ahead-for-performance-boosting-smart-access-memory); [PCGH](https://www.pcgameshardware.de/Radeon-RX-6800-Grafikkarte-276952/News/SAM-nicht-proprietaer-1362043/) (via resumo de busca). Não achei fonte dizendo que a Polaris ganhou Resizable BAR depois.
- **API do modo Desempenho do Fortnite:** guias dizem que ele usa DX11 e desliga Nanite e Lumen. — [esports.net](https://www.esports.net/wiki/guides/fortnite-low-vs-performance-mode); [setup.gg](https://www.setup.gg/game/fortnite/performance-mode/). Outra fonte diz que o modo atual usa DX12, citando o rótulo "Performance – Lower Graphical Fidelity" da Epic. — [iTechGuides](https://www.itechguides.com/?p=328641) (via resumo de busca; conflito não resolvido)

### Inferences
- **Verificar a API passivamente (estimativa de método):** ler `GameUserSettings.ini` do Fortnite em `%LOCALAPPDATA%\FortniteGame\Saved\Config\WindowsClient\` (só leitura; o .ini não é alterado), na seção `[D3DRHIPreference]`. Pelo conhecimento de treino, o modo Desempenho usa o nível de recursos "ES3_1" (renderizador mobile). Não verificado nesta pesquisa. Não ler a memória nem os módulos do processo do jogo (regra 7).
- **ULPS:** desligar não tem efeito com uma GPU só (conhecimento geral, não verificado aqui). Ignorar.
- **PCIe:** conferir no GPU-Z (aba "Bus Interface", com o teste de carga do próprio GPU-Z) se o link fica em **x16 3.0** sob carga. A Polaris baixa para 1.1 parada para economizar energia, e isso é normal. Se ficar em x8 ou x4 sob carga, investigar o encaixe ou o slot. Ganho só se houver defeito (estimativa).
- **MPO (Multiplane Overlay):** não achei fonte específica de Polaris ligando o MPO a FPS ou travadas nesta pesquisa. Não mexer; desativar o MPO é um ajuste de registro do Windows sem evidência aqui.
- **"Memory voltage" do WattMan/Adrenalin na Polaris:** pelo conhecimento de treino (não verificado nesta pesquisa), esse campo é o **piso de tensão do núcleo**, não a tensão da memória. Num undervolt, se ele ficar acima da tensão do estado 7, o núcleo não desce. Conferir na prática (HWiNFO, tensão do núcleo) ao aplicar o undervolt.

### Gaps
- Não achei fonte sobre MPO em Polaris, nem documento da Epic que defina a API atual do modo Desempenho.

---

## 9. Catálogo consolidado: opções da RX 570 em ordem de impacto esperado no Fortnite

### Takeaway
Somando tudo, ajuste de GPU e driver na RX 570 dá **no máximo ~+5-10% de FPS** no melhor caso (de 64 para ~67-70 FPS). **Não leva a 120 FPS**: isso depende das configurações do jogo e da CPU. A ordem segura é:
1. medir depois da limpeza;
2. undervolt com o mesmo clock;
3. memória +100-250 MHz;
4. Memory Timing Nível 1;
5. ajustes de Adrenalin.

Tudo que sobe energia ou tensão espera o fim dos desligamentos.

### Cited Findings
- As fontes de cada linha estão nas seções 1 a 8. Os ganhos medidos publicados são: +5-8% (bit-tech, MSI RX 570 Gaming X, overclock completo); ~+6% (Guru3D, RX 570, 1.425/2.100 MHz e +50% de power); +10,6% (TPU, RX 580, Heaven, 1.540/2.250 MHz). Todos são de núcleo e memória juntos e nenhum é do Fortnite. — [bit-tech](https://www.bit-tech.net/reviews/tech/graphics/msi-radeon-rx-570-gaming-x-4g-review/10/); [Guru3D](https://www.guru3d.com/review/sapphire-radeon-rx-570-nitro-4gb-review/page-37/); [TechPowerUp](https://techpowerup.com/review/msi-rx-580-mech-2/35.html) (via resumo de busca)

### Inferences
Tabela de ganho, custo, risco e reversão. Os ganhos são **estimativas**, salvo onde a seção indicada cita medição.

| # | Opção | Ganho de FPS esperado | Custo | Risco | Reversível? | Situação pelas regras |
|---|---|---|---|---|---|---|
| 1 | Medir de novo depois da limpeza (clock, temperatura, power, FPS e 1% low) | 0 (diagnóstico); define o resto | Tempo | Nenhum | — | Fazer primeiro |
| 2 | Undervolt com o mesmo clock (estados 6-7 a ~1.050 mV, passos de 25 mV) | +0-5% se houver corte de clock por temperatura; senão 0 (seções 1, 2 e 7) | Teste longo | Reset do driver ou tela preta; sem dano | Sim (perfil padrão) | Permitido (**baixa** tensão) |
| 3 | Pasta nova, mantendo os pads (se ainda passar de ~80 °C) | +0-5% indireto, por menos corte de clock | Pasta, abrir a placa | Médio (pads, lacre) | Parcial | Decisão da pessoa |
| 4 | Memória 1.750 → 1.850-2.000 MHz (passos de 25 MHz, medindo o FPS) | +1-4% (estimativa; o sintético dá ~+10% para +10% de clock) | Teste | Artefatos ou reset; FPS cai se passar do ponto (EDC) | Sim | Permitido (não sobe tensão do núcleo) |
| 5 | Memory Timing Nível 1 (depois Nível 2) | 0-2% (sem medição publicada) | Teste | Artefatos; reduz a folga do overclock de memória | Sim | Permitido |
| 6 | Limitador de FPS do jogo; VSync desligado; Chill só como alternativa | Latência menor; FPS igual | — | Tearing | Sim | Permitido |
| 7 | Filtragem de Textura = Desempenho; Formato de Superfície = Ligado; Tesselação = AMD/x8 | 0-2% somados (mais provável em DX11 que em DX12) | — | Nenhum | Sim | Permitido |
| 8 | RIS em DX12, junto com escala 3D menor (ver arquivo anterior) | Indireto: permite escala menor com nitidez | ~1% | Nenhum | Sim | Permitido |
| 9 | Refresh personalizado 65-75 Hz | 0 FPS; mais fluidez e menos latência de exibição se o painel aceitar | — | "Fora de faixa" (volta sozinho) | Sim | Permitido |
| 10 | VSR 1600x900/1080p + escala 3D menor | Negativo para FPS; ganho de imagem | −2-10% FPS | Resolução recusada pelo monitor | Sim | Opcional, só para imagem |
| 11 | Trocar de driver (por exemplo, 26.1.1) | 0 ± 2% (sem teste do Fortnite; CS2 +16 FPS num teste) | Tempo, reinstalação | Aviso da Epic; menos segurança | Sim (Cleanup Utility) | Só download oficial; prioridade baixa |
| 12 | Power Limit +20/+50% | 0 se a placa não bate no limite de energia (67 W sugere que não bate) | — | **Mais calor, mais energia e mais carga na PSU** | Sim | **Adiar** até resolver os desligamentos |
| 13 | Overclock do núcleo acima do estado 7 | +2-4% por +5% de clock, se estável | — | Precisa de tensão maior | Sim | **PROIBIDO agora** (sobe tensão) |
| 14 | Mod de BIOS (strap) + patch do driver | Alguns % (não verificado) | Gravar BIOS | Inutilizar a placa; driver de kernel modificado; anti-cheat | Difícil | **PROIBIDO** (regras 3, 5 e 7) |
| — | Sem efeito no desempenho: ULPS, triple buffering do OpenGL, 10 bits, Zero RPM, SAM/ReBAR (não suportado), MPO (sem evidência) | 0 | — | — | — | Não mexer |

- Teste útil para os desligamentos: **Power Limit −20% por algumas partidas**. Se os Kernel-Power 41 sumirem, o suspeito é energia ou calor. Custa ~3-6% de FPS durante o teste (estimativa) e reverte num clique.

### Gaps
- Nenhum ganho desta tabela foi medido no Fortnite em RX 570. Tudo precisa de A/B com PresentMon (FPS médio, 1% low, frametime) na mesma cena, com amostragem de no máximo uma leitura a cada 2 s.
