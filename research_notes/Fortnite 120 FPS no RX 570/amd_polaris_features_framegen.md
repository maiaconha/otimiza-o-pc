# Recursos do AMD Adrenalin, ajuste manual da RX 570 (Polaris/GCN 4) e geração de quadros de terceiros para Fortnite

Contexto usado só para relevância: RX 570 MSI 4 GB, driver 26.5.2 (31.0.21925.1001), Windows 11, Fortnite DX12 a 1366x768, monitor de 60 Hz sem FreeSync, GPU a 84-88 °C com ventoinha ~96% PWM e 80-88% ocupada, média de 64 FPS. Meta: 120 FPS (menos atraso de entrada). Nada que injete, faça hook ou leia memória do jogo (EAC + BattlEye).

Data da pesquisa: 10/11/2026. Várias páginas da AMD (notas do 26.5.2, página de requisitos do AFMF, página "gaming-details") deram tempo esgotado ou 403 na leitura direta; nesses casos o dado veio do resumo da busca e está marcado.

---

## 1. Situação do driver Polaris em 2025-2026 (ramo, "modo manutenção", otimizações para jogos)

### Takeaway
A RX 570 está num ramo separado do driver ("Polaris/Vega"), que recebe atualizações raras e pequenas. O 26.5.2 (maio de 2026, WHQL) é o mais recente encontrado e corrige um único travamento (Apex Legends). Não traz otimizações para jogos novos nem para o Fortnite. As melhorias de Fortnite do ramo principal (por exemplo, menos travadas no DX12 no 24.7.1) não aparecem nas notas do ramo Polaris.

### Cited Findings
- O Adrenalin 26.5.2 para Polaris/Vega saiu em 23/05/2026, com certificação WHQL. Os arquivos são "separados" do driver das GPUs RDNA atuais. Corrige uma só falha: travamentos intermitentes do Apex Legends em GPUs Polaris. Não adiciona suporte a jogos novos e não melhora o desempenho de nenhum outro jogo. A matéria diz que ele veio "após uma pausa bastante longa". — [Lowyat.NET, 2026](https://www.lowyat.net/2026/393620/amd-releases-whql-drivers-for-older-radeon-polaris-and-vega-gpus/)
- GPUs suportadas pelo 26.5.2: RX 400, RX 500/500X, RX Vega, Radeon VII e Radeon Pro Duo. — [Lowyat.NET](https://www.lowyat.net/2026/393620/amd-releases-whql-drivers-for-older-radeon-polaris-and-vega-gpus/); notas oficiais: [AMD RN-RAD-WIN-26-5-2-POLARIS-VEGA](https://www.amd.com/en/resources/support-articles/release-notes/RN-RAD-WIN-26-5-2-POLARIS-VEGA.html) (página não abriu: tempo esgotado)
- Segundo o resumo da busca, que provavelmente vem da PCGH e da AMD: o 26.5.2 tem versão interna "23.19.25.01", corrige só a falha do Apex em RX 400/500 e, fora isso, é igual ao 25.8.1 de agosto de 2025. — [PCGH](https://www.pcgameshardware.de/Grafikkarten-Grafikkarte-97980/News/AMD-Radeon-Adrenalin-Edition-26-5-2-Polaris-Vega-Treiber-1536146/) (403 na leitura direta; dado tirado do resumo da busca); versão anterior: [AMD RN-RAD-WIN-25-8-1-POLARIS-VEGA](https://www.amd.com/en/resources/support-articles/release-notes/RN-RAD-WIN-25-8-1-POLARIS-VEGA.html)
- Pelo mesmo resumo de busca: o ramo Polaris/Vega segue um ritmo de "manutenção" desde a separação dos ramos no fim do verão (hemisfério norte) de 2023. Recebe atualizações de segurança e alguns recursos ou ajustes que a AMD escolhe trazer do ramo principal. — [PCGH](https://www.pcgameshardware.de/Grafikkarten-Grafikkarte-97980/News/AMD-Radeon-Adrenalin-Edition-26-5-2-Polaris-Vega-Treiber-1536146/) (via resumo); contexto de 2023: [TweakTown, 2023](https://www.tweaktown.com/news/94268/own-an-amd-polaris-or-vega-gpu-these-graphics-cards-just-took-step-closer-to-retirement/index.html)
- A polêmica de fim de 2025 sobre "modo manutenção" das RX 5000/6000 (RDNA 1/2) é outro assunto. A AMD recuou do termo para essas placas, e isso não mudou o ramo Polaris/Vega. — [heise](https://heise.de/-10966044); [PCWorld](https://www.pcworld.com/article/2958799/radeon-6000-gpus-were-brand-new-3-years-ago-amds-already-dropping-support.html); [PCWorld (caminho otimizado RX 5000/6000)](https://www.pcworld.com/article/2959622/amd-older-rx5000-rx6000-cards-will-have-an-optimized-driver-path.html)
- O Adrenalin 24.7.1 do ramo principal (julho de 2024) listou "melhorias nas travadas ao jogar Fortnite com DirectX 12". — [HotHardware](https://hothardware.com/news/amd-adrenalin-24-7-1)

### Inferences
- O número de versão do PC (31.0.21925.1001) bate com a versão interna "23.19.25.01". Isso indica que o driver da RX 570 é a base de código de 2023 com correções pontuais. Não se deve esperar ganho de FPS no Fortnite vindo de driver novo, nem correções de travada do ramo principal (como a do 24.7.1).
- Manter o 26.5.2 é o certo: é o último WHQL do ramo e o único que recebe correções de segurança. Não há motivo de desempenho para trocar de driver.

### Gaps
- Não consegui abrir as notas oficiais do 26.5.2 (tempo esgotado) para confirmar o texto exato sobre segurança e "manutenção", nem a lista de problemas conhecidos.
- Não achei teste comparando o FPS do Fortnite entre o ramo Polaris e um driver do ramo principal. O ramo principal não instala em Polaris, então essa comparação nem é possível hoje.

---

## 2. Quais recursos do Adrenalin funcionam na RX 570 (Polaris/GCN 4) e o efeito de cada um

### Takeaway
Os recursos "modernos" de FPS da AMD não existem na RX 570: AFMF/AFMF 2 (geração de quadros), RSR, Anti-Lag 2 e HYPR-RX exigem RDNA ou RDNA 2/3. Na Polaris restam Radeon Image Sharpening (DX12/Vulkan), Radeon Boost (RX 400+, só em jogos selecionados), Anti-Lag 1 (no driver), Chill e os ajustes de Tuning manual. Nenhum desses aumenta muito o FPS médio. O Boost só sobe o FPS em movimento porque reduz a resolução.

### Cited Findings
- **AFMF (Fluid Motion Frames):** a prévia começou só na RX 7000 e depois foi estendida às "Radeon RX 6000 Series Desktop". — [Tom's Hardware](https://www.tomshardware.com/news/amd-adds-fluid-motion-frames-support-for-rx-6000-gpus); [HotHardware](https://hothardware.com/news/afmf-rdna2-support-driver); [PC Gamer](https://pcgamer.com/amds-fluid-motion-frames-tech-now-works-in-any-dx11-and-dx12-game-with-any-rx-7000-and-rx-6000-series-graphics-card)
- **AFMF 2:** suportado em soluções gráficas "AMD RDNA 2 e mais novas". — [HWCooling](https://hwcooling.net/en/afmf-2-universal-frame-generation-has-better-quality-performance). Não achei nenhuma fonte que liste Polaris (RX 400/500) para qualquer versão de AFMF. Página oficial (não abriu: tempo esgotado): [AMD AFMF](https://amd.com/en/products/software/adrenalin/afmf.html)
- **HYPR-RX:** a AMD diz que funciona em "Radeon RX 7000 Series e mais novas" ou APUs Ryzen 7040 com RDNA 3. Para RX 6000 há só a ativação manual do AFMF. — [AMD HYPR-RX](https://www.amd.com/en/products/software/adrenalin/hypr-rx.html) (texto via resumo de busca)
- **RSR (Radeon Super Resolution):** "suportado em hardware gráfico desktop com arquitetura AMD RDNA e mais novo". Polaris e Vega ficaram de fora. Em 2022 a AMD disse estar "avaliando" a RX 580, e não achei confirmação posterior de suporte. — [TechPowerUp, revisão do RSR](https://techpowerup.com/review/amd-radeon-super-resolution-rsr); [TechPowerUp, anúncio](https://techpowerup.com/293006/amd-unveils-radeon-super-resolution-brings-performance-improvements-to-thousands-of-games); [PC Gamer, 2022](https://www.pcgamer.com/radeon-super-resolution-amd-rx-580)
- **FSR (o recurso dentro do jogo, não o RSR)** funciona nas placas Polaris quando o jogo tem suporte. — [PCGH (FSR em RX 480/470)](https://www.pcgameshardware.de/Grafikkarten-Grafikkarte-97980/News/AMD-Fidelity-FX-Super-Resolution-Support-Radeon-RX-480-RX-470-1373321/)
- **Radeon Image Sharpening (RIS):** "suportado em Radeon RX 590, RX 580, RX 570, RX 480 e RX 470 ... para aplicações DirectX 12 e Vulkan", a partir do driver 19.9.2. A imprensa notou que essas placas não têm suporte a DX9. — [AMD DH-010](https://www.amd.com/en/resources/support-articles/faqs/DH-010.html); [PCWorld](https://www.pcworld.com/article/398046/amd-adds-radeon-image-sharpening-to-some-radeon-rx-400-and-500-series-graphics-cards.html)
- **Radeon Boost:** compatível com "Radeon RX 400 e mais novas", Windows 7/10/11, "somente em títulos selecionados". — [AMD Legal Claims, gaming-details](https://www.amd.com/en/legal/claims/gaming-details.html) (texto via resumo de busca; a página deu tempo esgotado duas vezes). O 21.3.1 adicionou DX12 com Variable Rate Shading ao Boost "em títulos selecionados". — [Neowin](https://www.neowin.net/news/amd-radeon-2131-driver-adds-support-for-rx-6700-xt-boost-and-anti-lag-on-dx12-plus-more/); [TechPowerUp](https://techpowerup.com/279897/amd-releases-radeon-software-adrenalin-21-3-1)
- **Anti-Lag 2:** exige "AMD RDNA e acima" (RX 5000 ou mais novas) e integração no jogo. — [AMD Anti-Lag 2](https://www.amd.com/antilag); [GPUOpen Anti-Lag 2](https://gpuopen.com/anti-lag-2/). Detalhes na seção 3.
- **Radeon Chill:** a AMD só diz que ele entra no HYPR-RX Eco e que o AFMF 2.1 funciona junto com ele. — [AMD HYPR-RX](https://www.amd.com/en/products/software/adrenalin/hypr-rx.html). Não achei fonte atual que liste quais gerações têm Chill (ver Gaps).
- **Memory Timing (Tuning de VRAM):** a AMD descreve os níveis assim: "Memory Timing reduz a latência da memória conforme o nível escolhido. Um nível de latência menor pode melhorar o desempenho em algumas aplicações." Um artigo antigo da AMD lista Automático, Nível 1 e Nível 2 para "Radeon RX 500 Series e RX 400 Series". Um artigo novo diz que as opções variam por GPU (Padrão/Rápido a partir da RX 5000). — artigos de suporte da AMD [DH-020](https://www.amd.com/en/resources/support-articles/faqs/DH-020.html) e [DH-026](https://www.amd.com/en/resources/support-articles/faqs/dh-026.html) (o resumo da busca não deixou claro qual artigo diz o quê)

### Inferences
- Para a meta de 120 FPS, nada do Adrenalin dá "FPS grátis" na RX 570. O que sobra:
  - **RIS:** custo de desempenho pequeno. Serve para compensar nitidez se a resolução de renderização do jogo for reduzida (por exemplo, escala 3D ou TSR do Fortnite abaixo de 100%). É filtro do driver, não mexe no jogo.
  - **Boost:** sobe FPS só em movimento, com perda de resolução, e só "em títulos selecionados" (não confirmei se o Fortnite está na lista atual). Deixa a imagem instável e não ajuda o FPS médio parado.
  - **Chill:** limita FPS para economizar energia e calor. Vai contra a meta de 120 FPS, mas pode servir de limitador do lado do driver se o objetivo mudar para temperatura.
- A Polaris só tem upscaling dentro do jogo (TSR ou FSR, se o Fortnite oferecer). O RSR, que é o upscaling do driver, não existe nela.

### Gaps
- **Chill, Enhanced Sync, cache de shader, qualidade de filtragem de textura, modo de tesselação e Surface Format Optimization na Polaris:** não achei fontes atuais (2025-2026) com suporte nem efeito medido. O que segue é conhecimento de treino, NÃO verificado nesta pesquisa:
  - o Chill existe desde 2016 em GCN;
  - o Enhanced Sync existe desde 2017 em GCN;
  - em DX12 o modo de tesselação e o Surface Format Optimization do driver geralmente não se aplicam, porque são overrides de DX11 ou anteriores;
  - "qualidade de filtragem de textura = Desempenho" costuma valer menos de 1-2%.
- Lista atual de jogos do Radeon Boost: não confirmei se o Fortnite está nela.
- Página "gaming-details" da AMD: tempo esgotado em 2 tentativas. O texto de compatibilidade do Boost veio só do resumo da busca.
- Não achei medições de ganho do Memory Timing Nível 1/2 em RX 570 (ver seção 4).

---

## 3. Anti-Lag 1 e Anti-Lag 2: Fortnite, DX12 e Polaris

### Takeaway
O Anti-Lag 2 é impossível na RX 570: exige RDNA (RX 5000+) e integração no jogo, e não achei evidência de que o Fortnite o tenha. O Anti-Lag 1 (no driver) funciona em GCN/Polaris em DX9/DX11. O suporte a DX12 entrou no 21.3.1 (2021), mas não confirmei se vale para Polaris.

### Cited Findings
- O Anti-Lag 2 funciona em "placas de vídeo AMD RDNA selecionadas e acima, dedicadas e integradas". — [AMD Anti-Lag 2](https://www.amd.com/antilag). O SDK pede RDNA 1 (RX 5000) ou mais novo e driver 24.7.1 ou mais novo para DX12. — [GPUOpen](https://gpuopen.com/anti-lag-2/)
- O Anti-Lag 2 "exige suporte específico do jogo" e passou a ser integrado no jogo, não no driver. — [DSOGaming](https://www.dsogaming.com/news/amd-radeon-anti-lag-2-is-now-a-game-integrated-tech-and-not-an-in-driver-solution/)
- Jogos que a AMD lista com Anti-Lag 2: Counter-Strike 2, Dota 2 e Ghost of Tsushima. — [AMD Anti-Lag 2](https://www.amd.com/antilag); Dota 2 no 24.7.1: [HotHardware](https://hothardware.com/news/amd-adrenalin-24-7-1). Valorant ganhou em 2026, com ganho "muito pequeno" relatado em RDNA topo de linha. — [games.gg (pt-BR)](https://games.gg/pt-BR/news/suporte-ao-anti-lag-2-chega-ao-valorant-mas-usu%C3%A1rios-amd-podem-se-decepcionar/)
- A lista da comunidade AMD de jogos com FSR e Anti-Lag 2 (atualizada em 01/07/2025) não mostrou o Fortnite nos trechos vistos. — [AMD Community](https://community.amd.com:443/t5/gaming-discussions/latest-amd-fsr-2-amp-3-supported-games-list/td-p/549534)
- Um artigo antigo da Igor's Lab, sem data clara e sobre o Anti-Lag original e não o Anti-Lag 2, lista o Fortnite entre jogos com suporte ao Anti-Lag. — [Igor's Lab](https://www.igorslab.de/en/rdna-3-gpus-amd-reactivates-anti-lag-for-reduced-latency/)
- Anti-Lag 1 e GCN/Polaris: com o Adrenalin 2020, o Anti-Lag passou a suportar DX9 e foi estendido de RX 5000 para as GCN, Polaris e Vega. — [TechPowerUp](https://techpowerup.com/review/amd-radeon-software-adrenalin-2020-driver-update-performance/2.html); [HotHardware](https://hothardware.com/reviews/radeon-software-adrenaline-2020-edition)
- O suporte a DX12 do Anti-Lag 1 chegou no Adrenalin 21.3.1 (março de 2021). — [Neowin](https://www.neowin.net/news/amd-radeon-2131-driver-adds-support-for-rx-6700-xt-boost-and-anti-lag-on-dx12-plus-more/); [TechPowerUp](https://techpowerup.com/279897/amd-releases-radeon-software-adrenalin-21-3-1). Uma página da época diz que o Anti-Lag é compatível com DX9, DX11, DX12 e Vulkan. — [Planet3DNow](https://www.planet3dnow.de/cms/62110-amd-grafiktreiber-radeon-software-adrenalin-2020-edition-21-3-1-whql/)
- Histórico de banimentos: a matéria da Tom's sobre o Anti-Lag 2 diz que a alternativa ao Reflex "não deve disparar banimentos desta vez". "Desta vez" se refere ao Anti-Lag+ de 2023, que era só RDNA 3 e mexia em DLLs do jogo. — [Tom's Hardware](https://www.tomshardware.com/pc-components/gpu-drivers/amd-introduces-radeon-anti-lag-2-with-full-integration-for-counter-strike-2-the-nvidia-reflex-alternative-shouldnt-trigger-cheating-bans-this-time)

### Inferences
- Na RX 570 só existe o Anti-Lag 1, no driver. Ele age no ritmo da CPU, não injeta no jogo e nunca teve banimento associado nas fontes vistas. O problema de banimento foi do Anti-Lag+ (RDNA 3), que não existe na Polaris.
- O Anti-Lag 1 ajuda mais quando a GPU é o gargalo, que é o caso aqui (80-88% ocupada). O efeito em DX12 na Polaris precisa ser medido: ligar/desligar e comparar o frametime com o PresentMon, que é passivo.
- Se o Fortnite tiver a opção NVIDIA Reflex, ela não vale para AMD. O Anti-Lag 2 no Fortnite, se existir, também não vale para Polaris.

### Gaps
- Não confirmei nas notas oficiais do 21.3.1 se o Anti-Lag 1 em DX12 inclui Polaris ou só RDNA. O Adrenalin mostrar o botão no perfil do Fortnite é o teste prático.
- Não achei medição de latência do Anti-Lag 1 em Polaris com DX12, nem no Fortnite.
- Não achei fonte oficial de Epic ou AMD dizendo se o Fortnite integra o Anti-Lag 2.

---

## 4. Undervolt/underclock manual da RX 570, curva de ventoinha, VRAM e estrangulamento térmico

### Takeaway
Relatos de RX 570/580/480 mostram que o undervolt em torno de 1050 mV costuma baixar bastante consumo e temperatura (exemplo: ~70 W e 70 °C a 1290 MHz). O FPS sobe só se a placa estiver hoje perdendo clock por calor ou por limite de energia. A estabilidade varia por chip e precisa de teste longo. Não existe número oficial da AMD para o ponto de estrangulamento da RX 570. Relatos de usuários vão de ~71 °C a 90 °C, conforme o modelo e a configuração do WattMan/Tuning.

### Cited Findings
- **Undervolt, dado mais próximo de 1050 mV:** um usuário pôs o estado 6 a 1040 mV e o estado 7 a 1050 mV, clock máximo de 1290 MHz. Consumo em jogo de 69-81 W (média ~70 W), núcleo a ~70 °C. — [AnandTech Forums, "RX series undervolt"](https://forums.anandtech.com/threads/rx-series-undervolt-how-much-have-you-undervolted-it.2541872)
- **Estabilidade:** um usuário rodou cerca de 1000 unidades do Folding a 1050 mV sem erro aparente e depois descobriu falhas em unidades abortadas. Conselho dele: o programa não avisa os erros, então confira os logs. — [AnandTech Forums](https://forums.anandtech.com/threads/rx-series-undervolt-how-much-have-you-undervolted-it.2541872)
- **Nem sempre economiza:** um usuário do fórum Tom's relatou 112 W com o undervolt dele contra ~105 W de fábrica. Outro conseguiu 1455 MHz estável a 1140 mV, mas a placa "esquentou rápido", mesmo abaixo de 80 °C. — [Tom's Hardware Forum, "Help with undervolting RX570"](https://forums.tomshardware.com/threads/help-with-undervolting-rx570.3569018)
- **Motivo comum:** um usuário fez undervolt para manter a placa abaixo de 70 °C num quarto a 28-35 °C. — [AnandTech Forums](https://forums.anandtech.com/threads/rx-series-undervolt-how-much-have-you-undervolted-it.2541872); ver também [AnandTech, "Undervolting ... the RX 570"](https://forums.anandtech.com/threads/undervolting-the-beloved-and-raging-beast-known-as-the-rx-570.2573230)
- **RX 480 (mesma família Polaris):** a Legit Reviews mediu 10-30 W a menos na tomada com undervolt. — [Legit Reviews](https://www.legitreviews.com/?p=183699)
- **Clock sobe por causa da temperatura:** num teste com Vega 64 refrigerada a ar, todo o ganho de clock do undervolt veio da queda de temperatura. — [Tom's Hardware (Vega 64 undervolting)](https://www.tomshardware.com/uk/reviews/amd-radeon-rx-vega-64-undervolting,5234.html)
- **Ponto de estrangulamento (só relatos de fórum, sem número oficial):**
  - "90 °C causa desligamento ou queda de quadros";
  - "o limite de 75 °C dela aguenta até meados dos 80 / 90 °C antes de estrangular sozinha";
  - uma RX 570 começa a baixar o clock (1200, 1160 MHz) acima de ~71 °C;
  - uma RX 570 "chega no máximo a 89 °C" mesmo com ventoinhas a 2200 RPM e Power Limit em -20%;
  - quem usou Power Limit -10%, undervolt, temperatura máxima de 84 °C e ventoinha máxima de 3700 RPM viu menos estrangulamento.
  — [Tom's Hardware Forum, "RX 570 temps reach high 80s"](https://forums.tomshardware.com/threads/rx-570-temps-reach-high-80-degrees-when-gaming-is-that-ok.3668119); [Tom's Forum, "RX 570 not using maximum core clock"](https://forums.tomshardware.com/threads/rx-570-not-using-the-maximum-core-clock-speeds.3518158/?view=votes); [Tom's Forum, "Overheating RX 570 8GB OC"](https://forums.tomshardware.com/threads/overheating-rx-570-8gb-oc.3790627/latest); [Tom's Forum, "RX470 too hot throttling"](https://forums.tomshardware.com/threads/rx470-too-hot-throttling-problem.2967608). O resumo da busca não deixou claro qual citação vem de qual tópico.
- **Comparação com review:** a Guru3D mediu a MSI RX 570 MECH 2 estabilizando em ~75 °C sob carga, sem baixar o boost. — [Guru3D](https://www.guru3d.com/review/msi-radeon-rx-570-and-580-mech-2-8g-oc-review/page-7/)
- **Mesma linha de cooler MSI Armor:** uma MSI RX 580 Armor OC 4 GB chegou a 88-89 °C em jogo, nova, desde o primeiro dia. — [Tom's Hardware Forum](https://forums.tomshardware.com/threads/i-need-undervolt-underclock-guides-for-msi-rx-580-armor-oc-4gb-88c-89c-when-gaming.3790852)
- **Regra prática citada em fórum:** baixar tensão, energia e clock em ~5% "provavelmente reduz a temperatura em mais de 10%". Usuários também relatam que o WattMan às vezes reseta sozinho. — relatos agregados nos tópicos do Tom's acima (via resumo de busca)
- **Memory Timing na Polaris:** um usuário do HiveOS, testando com amdmemtweak (outra ferramenta, de mineração), disse que o ganho em Polaris já modificada é "mínimo", enquanto em Vega é grande. — [HiveOS Forum](https://forum.hiveos.farm/t/amdmemtweak-polaris-vega-optimisation-support-settings/11600). Há relato de artefatos e travamentos com timing "rápido" em placa AMD. — [Steam Community](https://steamcommunity.com/discussions/forum/11/3801650561762735852)

### Inferences
- A placa está a 84-88 °C com a ventoinha a ~96%, ou seja, sem margem de refrigeração. Nesse cenário é plausível que ela perca clock por temperatura ou energia. Isso só se confirma medindo o clock do núcleo no estado 7 durante a partida (HWiNFO pelo botão de registro, como já é feito neste PC) e vendo se ele fica abaixo do alvo.
- Se houver estrangulamento, um undervolt manual com clock igual ao de fábrica tende a:
  - (a) baixar 5-15 °C e 10-30 W, conforme os relatos de Polaris;
  - (b) manter o clock estável, recuperando o FPS perdido.

  O ganho esperado de FPS é pequeno, no máximo alguns %, porque não há aumento de clock. Ele não leva de 64 para 120 FPS.
- Se não houver estrangulamento, o undervolt reduz ruído e calor, mas não o FPS.
- Risco do undervolt (o "Tuning > Manual" do Adrenalin é reversível): tela preta, travamento ou reset do driver ("Driver timeout"). O Adrenalin costuma voltar ao padrão após um reset. Testar em passos de 25 mV, com sessões longas do próprio Fortnite, e guardar o perfil de fábrica.
- O Memory Timing Nível 1/2 é de baixo ganho e pode gerar artefatos. Fica por último e só com medição.
- Curva de ventoinha: a placa já está quase no máximo, então ela não tem mais o que ganhar. Um undervolt baixaria o ruído.

### Gaps
- Não achei a tensão de fábrica do estado 7 da MSI RX 570 Armor/Gaming 4 GB em fonte confiável. O valor costuma ser citado como ~1150 mV, mas não está verificado aqui. Ler no Adrenalin antes de qualquer mudança.
- Não achei teste controlado (mesmo jogo, antes e depois) de undervolt de RX 570 com FPS médio e 1% low. Os números acima são de fórum.
- Não achei documento oficial da AMD com a temperatura-alvo ou máxima da RX 570. Ela varia por modelo; ler os campos "Temperatura máx." e "Alvo" na aba Tuning do Adrenalin.
- Não achei medição do ganho de FPS do Memory Timing Nível 1/2 em RX 570 em jogos.

---

## 5. Limpeza e troca de pasta térmica (MSI RX 570 Armor/Gaming)

### Takeaway
Não achei medição de antes e depois específica da MSI RX 570 Armor. Guias e relatos falam em 5-15 °C a menos, mais quando a pasta original está ressecada. Num teste da Tom's com RX 470, trocar a pasta de fábrica por uma cara deu praticamente empate quando a original estava boa.

### Cited Findings
- Um guia (para RX 7800 XT, não RX 570) diz que trocar a pasta costuma baixar a GPU em 5-15 °C. — [Evetech](https://evezone.evetech.co.za/quick-bytes/how-to-repaste-thermal-compound-your-rx-7800-xt-step-by-step-guide)
- Um relato de fórum (placa não identificada no trecho) mostra máximo de 60 °C em carga total, 10 °C a menos que antes. — [TechPowerUp Forums](https://www.techpowerup.com/forums/threads/i-changed-the-thermal-paste-on-my-gpu.226255/)
- No guia de refrigeração da Tom's Hardware, na XFX RX 470, a pasta original contra uma pasta cara deu "mais ou menos um empate". — [Tom's Hardware, "Optimizing Your Graphics Card's Cooling"](https://www.tomshardware.com/reviews/optimizing-graphics-cooling,4838-3.html)
- MSI RX 580 Armor OC (mesmo cooler da família) a 88-89 °C nova. O dono trocou a pasta, mas o trecho não mostra o resultado. — [Tom's Hardware Forum](https://forums.tomshardware.com/threads/i-need-undervolt-underclock-guides-for-msi-rx-580-armor-oc-4gb-88c-89c-when-gaming.3790852)

### Inferences
- A placa tem anos de uso e roda a 84-88 °C com ventoinha ~96%. Poeira no dissipador e pasta seca são suspeitos plausíveis. Limpar a poeira (ar comprimido, segurando as ventoinhas) tem risco baixo. Trocar a pasta exige abrir a placa (parafusos, às vezes lacre de garantia). Numa placa antiga, o risco principal é rasgar os thermal pads da VRAM/VRM.
- Ganho de FPS: só existe se hoje há estrangulamento térmico (ver seção 4). Senão, o ganho é temperatura e ruído.

### Gaps
- Não há medição de antes e depois específica de MSI RX 570 Armor/Gaming nas fontes encontradas.
- Não achei informação sobre lacre de garantia ou espessura dos pads da MSI RX 570 Armor 4 GB.

---

## 6. Lossless Scaling (LSFG e LS1) e geração de quadros de terceiros: monitor de 60 Hz, latência, anti-cheat e custo na RX 570

### Takeaway
Num monitor de 60 Hz, geração de quadros não ajuda a meta de "120 FPS para menos atraso". A tela só mostra 60 imagens por segundo, os quadros gerados não respondem à entrada e o LSFG adiciona latência. Ele também consome GPU, que já está a 80-88%, e pede travar o FPS real em metade da taxa da tela (30 FPS a 60 Hz). Quanto ao anti-cheat, o Lossless Scaling captura a janela e não injeta. O próprio desenvolvedor diz que a comunidade o considera seguro, mas "não é garantido". Não há declaração da Epic nem relato específico do Fortnite.

### Cited Findings
- **Latência medida (CptTombstone, via Tom's Hardware e TweakTown):** com base de 40 FPS (28,47 ms), o LSFG 2 a 80 FPS medido deu 54,31 ms e o LSFG 3 a 80 FPS deu 41,70 ms. O LSFG 3 tem ~24% menos latência que o LSFG 2, medido com OSLTT. — [Tom's Hardware](https://www.tomshardware.com/video-games/pc-gaming/lossless-scaling-3-update-touts-greatly-improved-latency-and-performance-universal-frame-gen-tool-boasts-24-percent-reduced-latency); [TweakTown](https://www.tweaktown.com/news/102558/lossless-scaling-3-with-fg-released-20x-perf-boost-turns-geforce-gt-1030-into-rtx-5090/index.html). Nenhuma medição foi feita em tela de 60 Hz.
- **Travar em metade da taxa da tela:** em testes da era LSFG 2, a DSOGaming diz que o programa precisa do jogo travado na metade da taxa de atualização do monitor. Num painel de 60 Hz, isso é 30 FPS de base. — [DSOGaming](https://www.dsogaming.com/?p=177298)
- **Buffer e latência:** a documentação do Lossless Scaling diz que a captura com buffer pode aumentar a latência quando o FPS de base é instável. A fila de 1 mantém a latência baixa. — [losslessscaling.com, Adaptive Frame Generation](https://losslessscaling.com/adaptive-frame-generation/)
- **Relato de usuário:** um usuário no Steam diz que o LSFG acrescenta 1-3 quadros de buffer de latência de exibição e recomenda travar o FPS na metade do alvo no modo x2. — [Steam Community (Lossless Scaling)](https://steamcommunity.com/app/993090/discussions/0/4520010047764114314). Há consenso entre usuários de que não é recomendado para jogo competitivo. — mesma fonte (opinião)
- **Custo na GPU:** um guia do r/OptimizedGaming diz que o LSFG tem custo de desempenho e sugere compensar com o upscaling do próprio LS (LS1 ou SGSR). Ele também classifica a Polaris (RX 500) abaixo de várias placas novas em eficiência de LSFG. — [r/OptimizedGaming "Ultimate LSFG resource"](https://redlib.ssps.io/r/OptimizedGaming/comments/1jisc76/ultimate_lsfg_resource/mjpqu4v/?context=3). Um usuário relatou "queda de 30%" no x3 40/120 sem o modo desempenho, com escala LS1, GPU não identificada. — [Steam Community](https://steamcommunity.com/app/993090/discussions/0/598515617325152607). A Corsair sugere mirar 70-80% de uso da GPU antes de ligar a geração de quadros e travar o FPS de base. — [Corsair](https://www.corsair.com/us/fi/explorer/gamer/gaming-pcs/lossless-scaling-everything-you-need-to-know/)
- **Segunda GPU:** rodar o LSFG numa segunda GPU elimina o custo na GPU principal. — [Tom's Hardware](https://www.tomshardware.com/video-games/pc-gaming/offloading-lossless-scaling-frame-gen-to-secondary-gpu-eliminates-overhead)
- **Anti-cheat, posição do desenvolvedor:** a página do Steam diz que a comunidade considera o programa seguro com jogos online com anti-cheat, "porém isso não pode ser garantido e deve ser usado a critério do usuário". — [Steam Store, Lossless Scaling](https://store.steampowered.com/app/993090/Lossless_Scaling)
- **Anti-cheat, usuários:** dizem que ele só captura a janela e acrescenta quadros, como o OBS, sem tocar nos arquivos do jogo (opinião). Outro usuário alerta que anti-cheats como o do Valorant "poderiam" detectá-lo (não verificado). — [Steam Community](https://steamcommunity.com/app/993090/discussions/0/4039232337478889032); [Steam Community](https://steamcommunity.com/app/993090/discussions/0/6197594023012588573)
- **Epic:** diz que bane com base em evidência técnica, "não com base em suspeita". O anti-cheat combina o driver de kernel do EAC com análise estatística e aprendizado de máquina. — [Fortnite, "New Fortnite Anti-Cheat PC Requirements and Latest Legal Action"](https://www.fortnite.com/news/new-fortnite-anti-cheat-pc-requirements-and-latest-legal-action); [Fortnite Anti-Cheat Update, 27/02/2025](https://www.fortnite.com/news/fortnite-anti-cheat-update-february-27-2025). Não achei menção da Epic ao Lossless Scaling.
- **Outras editoras** (Blizzard e EA) responderam que o suporte não pode confirmar se o programa é permitido ou que "não recomendam" software de terceiros. — [Blizzard Forums (D4)](https://us.forums.blizzard.com/en/d4/t/can-lossless-scaling-give-a-ban/145894); [EA Forums (BF6)](https://forums.ea.com/discussions/battlefield-6-general-discussion-en/request-for-clarification-is-lossless-scaling-safe-to-use-with-ea-anticheat/12780739)
- **AFMF (geração de quadros da AMD no driver):** não existe na RX 570 (seção 2).

### Inferences
- **Física do 60 Hz:** o monitor mostra no máximo 60 quadros por segundo. Gerar 120 FPS "falsos" acima de 60 não aparece na tela. No esquema do LS, você trava o jogo em 30 FPS reais e gera 60, o que piora a latência em relação aos 64 FPS reais de hoje.
- O ganho real de latência vem de FPS reais mais altos. Mesmo acima de 60 Hz, com VSync desligado e aceitando tearing, a imagem mostrada é mais recente. Isso é conhecimento geral de pipeline de exibição, não medido nesta pesquisa. A geração de quadros faz o contrário: aumenta a latência.
- A RX 570 está a 80-88% de uso, sem margem. O LSFG tiraria FPS reais do jogo. Uma segunda GPU eliminaria o custo, mas exige hardware extra e não resolve a questão do 60 Hz.
- O LS1 (upscaling de janela) é um caminho possível para FPS reais: renderizar abaixo de 1366x768 e ampliar. Mas o Fortnite já tem upscaling interno (TSR/escala 3D), que tende a ser melhor por usar dados temporais e não depender de captura de janela. Para Fortnite, o upscaling interno é preferível, e sem risco de anti-cheat.
- Pelas regras do projeto (anti-cheat, nada que injete), o LS não injeta e usa captura de tela. Mas sem declaração da Epic e sem relatos específicos do Fortnite, o risco de banimento é "desconhecido, provavelmente baixo", não zero. Somado ao fato de não ajudar num monitor de 60 Hz, a recomendação natural é não usar.

### Gaps
- Não há medição de latência do LSFG em monitor de 60 Hz, nem no Fortnite.
- Não há medição do custo do LSFG/LS1 numa RX 570 (FPS de base antes e depois).
- Não há declaração oficial da Epic ou do EAC/BattlEye sobre o Lossless Scaling, nem relato de banimento ou bloqueio no Fortnite (procurei no Steam e no Reddit, sem resultado específico).
- Não consegui abrir a FAQ oficial do Lossless Scaling sobre anti-cheat. Usei o texto da página do Steam.
