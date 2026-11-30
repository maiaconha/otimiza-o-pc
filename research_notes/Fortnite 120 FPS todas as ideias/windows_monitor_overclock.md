# Windows 11 + overclock do monitor: catálogo para reduzir travadas, CPU em segundo plano e latência no Fortnite (Ryzen 5 1600 AF, RX 570 4 GB, AOC 1970W 60 Hz)

Notas de pesquisa (nov/2026). Convenção: **[MEDIDO]** = número de teste com fonte; **[ESTIMATIVA]** = cálculo ou dedução minha, sem medição; **[MITO/PROIBIDO]** = fica fora pelas regras do projeto ou pelas evidências. Todas as ações que mexem no sistema seguem as regras do projeto: o Claude prepara o script com backup, `-DryRun` e reversão, e a pessoa executa.

Contexto que muda a priorização: 294 das 295 travadas acima de 100 ms medidas são do lado da CPU, provavelmente compilação de shader/PSO no DX12 ou streaming. Por isso, ajustes de GPU e tela (HAGS, MPO, sync) **não atacam a causa principal**. O que pesa mais é reduzir o trabalho de CPU em segundo plano, cuidar do cache de shader e do SSD quase cheio e, talvez, decidir sobre VBS e sobre o build Insider.

---

## 1. Ajustes do Windows 11: o que reduz travadas, CPU em segundo plano e latência (e o que não ajuda)

### Takeaway
Neste PC nenhum ajuste do Windows é uma "bala de prata". Os itens de maior impacto provável são: (1) confirmar e decidir sobre o **build 28000 (26H1, canal Canary/Insider)**; (2) **VBS/Integridade de memória**, com 8–10% de FPS medido em outros PCs (decisão só da pessoa); (3) **liberar espaço no SSD**, hoje ~92% cheio; (4) **cortar a CPU em segundo plano** (Spotify/Spicetify, Defender durante o jogo) com ferramentas oficiais. HAGS não existe para Polaris, "Otimizações para jogos em janela" não afeta DX12, e MPO, Game Mode e limpeza da standby list têm efeito pequeno ou incerto.

### Cited Findings

**Build do Windows (achado importante para a priorização)**
- O build 10.0.28000 é o Windows 11 **26H1**. Ele saiu no **Canary Channel (Insider)** em 7/11/2025 e tem builds seguintes como 28000.1199 e 28000.1340 (KB5072032). — [Pureinfotech](https://pureinfotech.com/windows-11-26h1-build-28000/); [Windows Insider Blog](https://blogs.windows.com/windows-insider/2025/11/07/announcing-windows-11-insider-preview-build-28000-canary-channel/)
- O 26H1 é um lançamento de plataforma para chips novos (Qualcomm/NVIDIA Arm). As fontes discordam se ele chega a PCs x86: uma diz que não, outra diz que o build pode ser instalado em x86. O desenvolvimento de recursos continua no ramo 25H2, e a próxima atualização "de verdade" é o 26H2. — [The Register](https://www.theregister.com/2025/11/10/microsoft_breaks_new_ground_with/); [Windows Central](https://www.windowscentral.com/microsoft/windows-11/microsoft-confirms-windows-11-version-26h1); [PCWorld](https://www.pcworld.com/article/2965923/its-official-windows-11-26h1-isnt-for-you.html)
- O primeiro build 28000 trazia "um pequeno conjunto de melhorias e correções" e problemas conhecidos no Menu Iniciar e em Energia e bateria. — [Pureinfotech](https://pureinfotech.com/windows-11-26h1-build-28000/)

**Bugs de travada conhecidos no 24H2/25H2 (2025–2026)**
- KB5066835 (14/10/2025, builds 26100.6899/26200.6899): quedas de FPS confirmadas pela NVIDIA **só em placas GeForce RTX**. A correção veio pelo driver hotfix 581.94 da NVIDIA, e a Microsoft não reconheceu o problema. — [Windows Latest](https://www.windowslatest.com/2025/12/01/gamers-confirm-frame-drops-after-windows-11-update-that-microsoft-wont-acknowledge-but-nvidia-has-fixed-it); [TweakTown](https://www.tweaktown.com/news/108977/nvidia-releases-geforce-hotfix-driver-for-windows-11-bug-that-causes-gaming-performance-to-tank/index.html)
- KB5077181 (10/02/2026, 26100.7840/26200.7840): relatos no Reddit de travada "rítmica" em jogos. Não encontrei reconhecimento da Microsoft. — [Notebookcheck](https://www.notebookcheck.net/Reddit-erupts-over-KB5077181-New-update-triggers-rhythmic-gaming-stutter.1228602.0.html)
- KB5127648 (13/10/2026, 24H2/25H2/26H2): a nota diz que corrige "travada na entrada do mouse em alguns jogos", sem dizer quais jogos nem a causa. A fonte é um único blog e precisa ser confirmada nas notas oficiais. — [BottleneckPC](https://bottleneckpc.com/blog/windows-11-mouse-stutter-games-kb5127648)
- Tópico na Microsoft Tech Community perguntando se a travada em jogos no 25H2 é comum. São relatos, não um bug confirmado. — [Microsoft Tech Community](https://techcommunity.microsoft.com/discussions/windowsinsiderprogram/is-gaming-stutter-on-windows-11-25h2-a-common-issue-or-an-individual-case/4491730)

**Agendamento de GPU acelerado por hardware (HAGS)**
- A AMD liberou o HAGS no Adrenalin 23.12.1 (dez/2023) só para a série RX 7000, sem a RX 7600 no lançamento. A Tom's Hardware supôs que placas mais antigas dependeriam de terem um processador de agendamento em hardware. — [Tom's Hardware](https://www.tomshardware.com/pc-components/gpu-drivers/amd-finally-adds-hardware-accelerated-gpu-scheduling-support-to-some-of-its-gpus-three-years-after-the-feature-first-debuted-in-windows); [Neowin](https://www.neowin.net/news/amd-finally-brings-windows-hardware-accelerated-gpu-scheduling-to-rx-7900-7800-7000-series/)
- Em 2020, as RX 5600/5700 (RDNA1) tiveram HAGS em driver beta. — [Windows Report](https://windowsreport.com/radeon-gpu-scheduling-drivers/)
- Não encontrei nenhuma fonte dizendo que Polaris (RX 400/500) tem HAGS. — (busca sem resultado; ver Gaps)

**Driver AMD neste PC**
- O Adrenalin 26.5.2 é um lançamento do **ramo legado Polaris/Vega**. Segundo a cobertura, ele não traz mudanças em relação ao 25.8.1 (ago/2025), fora uma correção. O ramo segue um ritmo de manutenção desde 2023, e o lançamento legado anterior foi o 26.1.1. — [PCGH](https://www.pcgameshardware.de/Grafikkarten-Grafikkarte-97980/News/AMD-Radeon-Adrenalin-Edition-26-5-2-Polaris-Vega-Treiber-1536146/); [WhatPSU](https://es.whatpsu.com/articles/2849-AMD-Releases-Adrenalin-Edition-2652-Driver-Update-for-Polaris-and-Vega-GPUs); [Notas AMD 25.8.1 Polaris/Vega](https://www.amd.com/en/resources/support-articles/release-notes/RN-RAD-WIN-25-8-1-POLARIS-VEGA.html)

**"Otimizações para jogos em janela" e otimizações de tela inteira (FSO)**
- Fonte oficial: a função leva jogos **DirectX 10 e 11** em modo janela ou janela sem borda do modelo antigo "blt" para o modelo "flip". Isso reduz a latência de quadro e habilita Auto HDR e VRR. Liga globalmente ou por jogo em Configurações > Sistema > Tela > Gráficos. Se o Auto HDR estiver ligado, ela liga junto e só pode ser desligada depois de desligar o Auto HDR. — [Microsoft Support](https://support.microsoft.com/en-us/topic/3f006843-2c7e-4ed0-9a5e-f9389e535952)
- Jogos DX12 já usam o modelo flip, então a função mira títulos mais antigos. Um guia de terceiros diz que ela também vale para DX12, o que contradiz a descrição da Microsoft. — [Neowin](https://www.neowin.net/news/windows-11-insiders-now-have-optimizations-for-legacy-games-running-in-windowed-mode/); [DirectX Dev Blog](https://devblogs.microsoft.com/directx/?p=5822); [ghacks](https://www.ghacks.net/?p=180430)
- A Microsoft, sobre FSO: jogos em tela cheia exclusiva passam a rodar como janela sem borda otimizada, e "quase todos os usuários" com FSO têm desempenho igual ao da tela cheia exclusiva. — [DirectX Dev Blog, Demystifying FSO (2019, antigo)](https://devblogs.microsoft.com/directx/demystifying-full-screen-optimizations/)
- O modelo flip com "Independent Flip" manda os quadros direto para a tela, com a mesma eficiência da tela cheia exclusiva. — [DirectX Dev Blog: DXGI flip model](https://devblogs.microsoft.com/directx/dxgi-flip-model/); [Microsoft Learn: use DXGI flip model](https://learn.microsoft.com/en-ie/Windows/Win32/direct3ddxgi/for-best-performance--use-dxgi-flip-model)

**Multiplane Overlay (MPO)**
- Contorno comunitário: DWORD `OverlayTestMode = 5` em `HKLM\SOFTWARE\Microsoft\Windows\Dwm`, com reinício. Apagar o valor restaura o MPO. **Não é um ajuste suportado pela Microsoft.** A NVIDIA publica `mpo_disable.reg` e `mpo_restore.reg`. — [TecnoBits](https://tecnobits.net/disable-mpo-windows-11/); [macmyths](https://macmyths.com/how-to-disable-mpo-multiplane-overlay-in-2025/)
- Relatos: desligar o MPO resolveu cintilação e travada **na área de trabalho** com uma RX 6900 XT (Reddit, 2022). Um comentário avisa que isso pode quebrar parte das otimizações de tela cheia. Em 2025, um usuário de iGPU AMD resolveu travadas no Obsidian (Electron) desligando o MPO ou a aceleração de hardware. — [Reddit r/Amd (espelho)](https://lr.vern.cc/r/Amd/comments/yvyqc7/disabling_multiplane_overlay_mpo_fixed_all/); [Fórum Obsidian](https://forum.obsidian.md/t/stuttering-obsidian-on-amd-igpu-if-enabled-1-windows-multiplane-overlay-mpo-2-hardware-acceleration/98629); [Neowin](https://neowin.net/news/microsoft-amd-nvidia-are-all-sleeping-on-windows-11-mpo-display-issues)

**Modo de Jogo (Game Mode)**
- [MEDIDO] MakeUseOf, Ryzen 5 5600 + RX 5600 XT (AM4, preso na CPU): no AC Black Flag Resynced, Game Mode **desligado** deu 52,4 FPS de média e 36,8 FPS no 1% low; **ligado** deu 49,8 e 33,3. No Warzone foi o contrário, um pouco melhor ligado. O próprio autor diz que 3 jogos em um PC não viram regra. — [windowsnews.ai (resume o teste da MakeUseOf)](https://windowsnews.ai/article/windows-11-game-mode-can-hurt-performance-in-cpu-heavy-games-tests-show-try-this-alternative.441277)
- [MEDIDO] Outro autor testou 40 jogos e achou 1–2% de diferença na média. Testes antigos da Maximum PC: sem mudança quando preso na GPU e alguma queda quando preso na CPU (resultado histórico). — [maximumpcguides](https://www.maximumpcguides.com/blog/windows-11-game-mode-on-or-off/); [allthings.how](https://allthings.how/windows-11-game-mode-on-or-off-in/)
- Manchete do WindowsForum: "Game Mode aumenta o 1% low, não a média" (página bloqueada, não consegui ler os números). — [WindowsForum](https://windowsforum.com/news/windows-11-game-mode-raises-1-lows-not-average-fps.437707/)

**VBS / Integridade de memória (HVCI): decisão só da pessoa (regra 3)**
- [MEDIDO] ComputerBase, Windows 11 24H2, Ryzen 7 5800X3D: cerca de **8% menos FPS** com Integridade de memória ligada. — [Neowin](https://neowin.net/news/microsofts-vbshvci-still-hurts-windows-11-performance-even-on-latest-versions)
- [MEDIDO] Tom's Hardware: o VBS padrão deixa jogos **até 10% mais lentos**, mesmo com RTX 4090. — [Tom's Hardware](https://www.tomshardware.com/news/windows-vbs-harms-performance-rtx-4090)
- [MEDIDO] PCWorld, na época do lançamento do Windows 11: 10 jogos, resultado "empate" na maioria (anterior ao 24H2). — [PCWorld](https://www.pcworld.com/article/541137/tested-does-windows-11-nuke-gaming-performance.html)
- A Microsoft reconhecia "impacto de desempenho em alguns cenários e configurações de jogos" com Integridade de memória/VMP (documento depois removido). — [Windows Tweaks](https://www.windows-tweaks.info/en/?p=16704)

**CPU em segundo plano: EcoQoS / Modo de eficiência, indexação**
- O Modo de eficiência do Gerenciador de Tarefas reduz a prioridade do processo e aplica EcoQoS. A Microsoft relatou ganho de **14% a 76% na responsividade do app em primeiro plano**, em carga sintética pesada de CPU, sem garantia em jogos. Processos com a opção esmaecida são do Windows. — [Microsoft Performance Diagnostics blog](https://devblogs.microsoft.com/performance-diagnostics/reduce-process-interference-with-task-manager-efficiency-mode/); [Windows Latest](https://windowslatest.com/2022/02/22/interesting-details-of-windows-11s-performance-feature-efficiency-mode-revealed); [TechRepublic](https://www.techrepublic.com/article/ecoqos-gives-windows-11-apps-better-battery-life/)
- Indexação: "Respeitar configurações de energia ao indexar" (Configurações > Privacidade e segurança > Pesquisando no Windows; registro `RespectPowerModes` em `HKLM\SOFTWARE\Microsoft\Windows Search\Gather\Windows\SystemIndex`) faz o indexador recuar em economia de energia e no **modo de jogo**. As fontes divergem sobre o padrão e não há benchmark. — [ElevenForum](https://elevenforum.com/t/turn-on-or-off-respect-power-settings-when-indexing-in-windows-11.2960/); [NinjaOne](https://www.ninjaone.com/blog/manage-respect-power-settings-when-indexing/)

**Exclusão da pasta do Fortnite no Defender (ação só da pessoa)**
- Não encontrei benchmark rigoroso e independente. A única cifra ("Defender custa 1–3% de FPS em 12 jogos", atribuída a Tom's/PC Gamer 2026) vem de um blog de loja, sem método, e não consegui confirmá-la. — [Evetech](https://www.evetech.co.za/best-free-antivirus-gaming-2026/e/4026)
- Método sugerido para provar o efeito: ver se o "Antimalware Service Executable" ainda dá picos de CPU ou disco nos carregamentos e nas áreas novas. — [Kudu](https://usekudu.com/guides/gaming/fix-high-cpu-usage-during-gaming-from-antivirus-scanning)

**Limpeza da standby list (ISLC e similares)**
- A origem foi um problema do Windows 10 por volta do 1809: memória liberada ficava como standby e não era reaproveitada direito. O ISLC limpa a lista quando ela passa de 1024 MB. — [AddictiveTips](https://www.addictivetips.com/windows-tips/run-games-more-smoothly-clear-memory-standby-list-windows-10)
- A visão de "placebo" diz que o bug da era 2018 foi corrigido no Windows e que limpar deixa as cargas frias mais lentas. Também diz que o ISLC é desnecessário com 16 GB ou mais. — [Compy](https://compy-bd6.pages.dev/ram-cleaners.html); [Joltfly](https://joltfly.com/intelligent-standby-list-cleaner-settings-guide-max-fps)
- Não existe teste A/B medido, só relatos. — [Fórum Bitsum](https://community.bitsum.com/forum/index.php?msg=30475)

**Cache de shader (DX12)**
- Artigo oficial da Epic: às vezes o Fortnite **recompila os shaders DirectX sem parar** no DX12 e trava muito. A correção sugerida é apagar o conteúdo da pasta DXCache, e **a primeira partida depois disso ainda trava**, porque o cliente compila os shaders de novo. — [Epic Games Help (DX12 stutter)](https://www.epicgames.com/help/fortnite-battle-royale-c-202300000001636/technical-support-c-202300000001719/fortnite-stutters-heavily-and-has-below-expected-performance-on-directx-12-a202300000018050) (página bloqueou o fetch; conteúdo lido no trecho da busca)
- Unreal Engine: o PSO precaching (UE 5.1+) pode pular o desenho de um objeto em vez de esperar a compilação. Mesmo assim, alguns PSOs ainda causam "travadas raras, de uma vez só, no primeiro uso". — [PC Gamer](https://pcgamer.com/hardware/graphics-cards/epic-talks-shop-about-stuttering-in-games-that-use-its-unreal-engine-and-offers-solutions-to-the-problem); [DSOGaming](https://www.dsogaming.com/news/epic-games-adds-new-pso-precaching-mechanism-to-unreal-engine-5-1-to-reduce-shader-compilation-stutters)
- Relato não confirmado: a Epic trabalha no DirectX 12 Advanced Shader Delivery (shaders pré-compilados) para o UE5. — [TweakTown](https://www.tweaktown.com/news/111209/unreal-engine-5-may-be-getting-microsofts-directx-12-advanced-shader-delivery/index.html)

**SSD quase cheio (240 GB, 18 GB livres = ~92% ocupado)**
- Mecanismo: com menos espaço livre, o controlador tem menos área para coleta de lixo e para o cache SLC, e a queda de velocidade de escrita vem mais cedo. — [How-To Geek](https://www.howtogeek.com/165542/why-solid-state-drives-slow-down-as-you-fill-them-up/); [Digital Citizen](https://www.digitalcitizen.life/why-your-ssd-slows-down-when-its-almost-full-and-how-controllers-manage-it/)
- Números sem dados de teste citados (**baixa confiança**): de 70% a 85% cheio o impacto é mínimo; de 85% a 95%, a escrita pode cair 20–50%. Um SATA a 90% cheio faria cerca de 200–350 MB/s, contra 550 MB/s vazio. As fontes também divergem sobre onde a queda começa (50%? 75%?). — [GSE](https://www.gse.kz/en/blog/ssd-performance-degradation-when-disk-fills); [storagediskprices](https://storagediskprices.com/why-is-my-ssd-so-slow-when-almost-full/)
- Over-provisioning de fábrica costuma ficar entre 7% e 10% da capacidade. — [GameMax](https://gamemaxpc.com/en/cooler/6226.html); [Seagate](https://seagate.com/blog/ssd-over-provisioning-benefits-master-ti)

**Latência de DPC (LatencyMon)**
- Resplendence: se o LatencyMon mostrar tempos de DPC/ISR altos, olhe os drivers responsáveis. Drivers de hardware e de áudio podem causar travadas e estalos. — [Resplendence, guia do LatencyMon](https://resplendence.com/latencymon_using)
- Rode o LatencyMon **enquanto o problema acontece**. Um usuário viu leituras ruins só porque o LatencyMon estava rodando durante o jogo. — [Digital Citizen](https://www.digitalcitizen.life/how-to-diagnose-and-fix-high-dpc-latency-in-windows/); [Microsoft Q&A](https://learn.microsoft.com/en-us/answers/questions/5519676/high-dpc-latency-issues-in-online-games-ntoskrnl-e)

### Inferences

**Catálogo do Windows priorizado para este PC (ganho esperado / custo / risco / reversão)**

| # | Ajuste | Ganho esperado | Custo | Risco | Reversível? |
|---|---|---|---|---|---|
| 1 | **Confirmar se o PC está no Insider Canary (build 28000 / 26H1)** em Configurações > Windows Update > Programa Windows Insider e no `winver`. Se estiver, avaliar voltar para o 25H2 estável | [ESTIMATIVA] desconhecido. Builds de pré-lançamento costumam ter mais telemetria e bugs, e não recebem as correções do 24H2/25H2 (como a KB5127648 da travada do mouse) pelo mesmo caminho | Alto: provavelmente exige reinstalação limpa (não verificado) | Médio (reinstalar) | Parcial |
| 2 | **Liberar espaço no SSD** de ~18 GB para 35–40 GB livres (≥15%), com as regras de Lixeira e caches só por ferramenta oficial | [ESTIMATIVA] menos risco de queda de escrita, de falta de espaço para o arquivo de paginação e para o cache de shader. Afeta travadas de streaming e compilação | Baixo | Baixo | Sim |
| 3 | **VBS/Integridade de memória**: só a pessoa decide (regra 3) | [MEDIDO em outros PCs] 8% (5800X3D, 24H2) a 10% (RTX 4090). Em CPU antiga e cenário preso na CPU, [ESTIMATIVA] pode ser igual ou maior | Segurança menor contra drivers maliciosos | Médio (segurança) | Sim (alternar e reiniciar) |
| 4 | **Spotify/Spicetify**: fechar durante o jogo ou tirar o Spicetify; ou aplicar o Modo de eficiência (EcoQoS) pelo Gerenciador de Tarefas | [ESTIMATIVA] tira ~61 consultas DNS/s e as ativações de CPU associadas. Pequeno em FPS, possível nas travadas | Zero | Nenhum | Sim |
| 5 | **Exclusão do Defender para a pasta do Fortnite** (só a pessoa, e só se a medição mostrar picos do MsMpEng alinhados com as travadas) | [ESTIMATIVA] tira os picos de até 165% de um núcleo durante o streaming de assets. Sem benchmark confiável. Custo de segurança: uma pasta excluída não é escaneada | Baixo | Médio (segurança) | Sim |
| 6 | **Cache de shader**: manter a pasta DXCache e o cache AMD **intactos** no dia a dia. Limpar só por ferramenta oficial ("Reset Shader Cache" do Adrenalin ou "Cache de sombreador do DirectX" na Limpeza de Disco), e só se houver recompilação sem fim (sintoma do artigo da Epic) ou depois de trocar de driver | [ESTIMATIVA] limpar sem motivo **piora** a primeira partida (a Epic confirma) | Zero | Baixo | — |
| 7 | **Indexação**: ligar "Respeitar configurações de energia ao indexar" | [ESTIMATIVA] pequeno (<1% de CPU em média), sem benchmark | Zero | Nenhum | Sim |
| 8 | **Game Mode**: já está ligado. Fazer um teste A/B (PresentMon, mesma rota de replay) porque em CPU AM4 ele piorou o 1% low em 1 de 3 jogos | [MEDIDO em outros PCs] −5% a +2% | Zero | Nenhum | Sim |
| 9 | **MPO (`OverlayTestMode=5`)**: só se aparecer cintilação, tela preta ou travada de área de trabalho com vídeo ou Discord por cima do jogo | [ESTIMATIVA] ~0 para as travadas de CPU medidas | Baixo | Baixo/médio (pode afetar FSO) | Sim (apagar o valor) |
| 10 | **LatencyMon** (diagnóstico, só leitura): uma sessão de 10 min parado e outra durante o problema, sem rodar junto com o jogo de forma contínua | Diagnóstico: só serve se aparecer driver com DPC alto (áudio, rede, storport do HDD que está falhando) | Zero | Nenhum | — |
| 11 | **HAGS** | 0: sem suporte em Polaris (ver Gaps). Se o botão não aparece em Configurações > Sistema > Tela > Gráficos > Configurações padrão, não há nada a fazer | — | — | — |
| 12 | **Otimizações para jogos em janela** | 0 no Fortnite DX12. [ESTIMATIVA] pode valer se o Fortnite rodar no modo "Desempenho" (baseado em DX11, não confirmado aqui) em janela sem borda | Zero | Nenhum | Sim |
| 13 | **Desligar FSO pelo exe do Fortnite** (aba Compatibilidade) | [ESTIMATIVA] ~0 (a Microsoft diz que é igual à tela cheia exclusiva). **Evitar**: mexe em flags de compatibilidade do exe protegido pelo anti-cheat (espírito da regra 7) | — | Médio | Sim |
| 14 | Notificações e Foco, OneDrive pausado durante o jogo, Otimização de Entrega limitada, apps em segundo plano, efeitos visuais | [ESTIMATIVA] cada um <1% de CPU em média. Só vale se a amostragem de processos mostrar atividade deles durante o jogo | Zero | Nenhum | Sim |

- O HDD D: está falhando. Se qualquer coisa do jogo, do cache, do Spotify ou de downloads apontar para ele, os timeouts de disco viram travadas do lado da CPU. [ESTIMATIVA] Vale conferir no `storport`/LatencyMon e nos caminhos de cache.
- Como as travadas são de CPU e o 1600 AF tem 6 núcleos e 12 threads, o mais provável é que compilação de PSO, streaming e cargas pesadas em segundo plano (Defender, Spotify) disputem os mesmos núcleos nos momentos de pico. Isso é inferência, compatível com os picos medidos do MsMpEng.
- Arquivo de paginação: com 12 GB de RAM e 18 GB livres, um arquivo gerenciado pelo sistema pode não ter espaço para crescer. [ESTIMATIVA] Manter "gerenciado pelo sistema" e garantir espaço livre (item 2) é mais seguro do que fixar um tamanho pequeno.

### Gaps
- **HAGS em Polaris:** nenhuma fonte confirma nem nega de forma oficial. A ausência do botão no Configurações deste PC (ou `HwSchMode` em `HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers`) resolve a questão localmente.
- **Build 28000 neste x86:** não confirmei se o PC está no Canary ou em outro canal, nem o procedimento exato para voltar ao estável (em geral exige instalação limpa, não verificado). Também não achei medições de desempenho de jogos no 26H1 em comparação com o 25H2.
- **VBS em Zen+ (1600 AF):** não encontrei medição em Zen+. Acredito que a falta de GMET (o equivalente AMD do MBEC) em CPUs anteriores ao Zen 2 deixe o HVCI mais caro, mas **não verifiquei nesta pesquisa**.
- **Exclusão do Defender:** nenhum benchmark independente e confiável.
- **KB5127648:** só uma fonte secundária. Confirmar nas notas oficiais da Microsoft.
- **OneDrive, Otimização de Entrega, notificações, efeitos visuais:** não encontrei medições de impacto em jogos. Ficam como estimativas.
- **Artigo da Epic:** o fetch foi bloqueado (403), então os passos exatos (caminho da DXCache, passos AMD) vieram só do trecho da busca.

---

## 2. Modo Clonar com a TV Samsung (HDMI) junto com o AOC

### Takeaway
Clonar quase não custa renderização na GPU, porque o jogo é desenhado uma vez. Os custos reais são três: **as duas telas são forçadas a um modo comum** (resolução e taxa); **o jogo tende a cair de "Independent Flip" para "Composed: Flip"** (passa pelo DWM, com alguns ms a mais ou bem mais em casos ruins); e **o modo Clonar impede usar 75 Hz** no AOC se a TV não aceitar 75 Hz. Recomendação: durante o jogo, usar Win+P em "Somente tela do PC" (ou Estender) e voltar a Duplicar só para assistir na TV.

### Cited Findings
- No modo Clonar a GPU usa uma taxa que as duas telas suportam. Relato: "o clone funciona, mas o monitor principal agora está em 60 Hz". — [Blur Busters Forum (clone e refresh)](https://forums.blurbusters.com/viewtopic.php?p=65638); [Blur Busters Forum](https://forums.blurbusters.com/viewtopic.php?p=115462)
- No modo Clonar, a tela cuja taxa foi alterada por último vira a "mestre" (confirmado por um usuário com CSV do PresentMon). Ele também viu mais planos MPO e quadros do DWM com tempos estranhos. — [Blur Busters Forum (independent vs composed flip)](https://forums.blurbusters.com/viewtopic.php?p=123497)
- [MEDIDO, relato de um usuário] Desligar a segunda tela mudou a apresentação de **Composed: Flip** para **Independent Flip**. Com duas telas ativas a latência subiu cerca de **3 ms** ("overhead do DWM, praticamente desprezível"). — [Blur Busters Forum](https://forums.blurbusters.com/viewtopic.php?p=123497)
- [MEDIDO, relato de um desenvolvedor] Em algumas máquinas presas em "Composed: Flip", a latência foi cerca de **25–30 ms maior**, e com composição a latência mínima vira 2 quadros. É outro cenário (não é clone), mas mostra o pior caso. — [GameDev.net](https://www.gamedev.net/forums/topic/686507-windows-10-dx12-low-latency-tearing-free-rendering/5335807/)
- Clonar impediu jogos em janela sem borda de terem tearing, o que aumenta um pouco o input lag. EDIDs diferentes podem causar atraso em "dente de serra". O input lag a mais em 1080p é disputado e não há medição controlada. — [Blur Busters Forum (cloning e input lag)](https://forums.blurbusters.com/viewtopic.php?p=99657); [Blur Busters Forum](https://forums.blurbusters.com/viewtopic.php?p=102975)
- TVs podem voltar sozinhas para taxas baixas (29 Hz) ao reconectar o HDMI, deixando a área de trabalho travando. — [Intel Community](https://community.intel.com/t5/Graphics/Integrated-UHD-630-Graphics-Duplicated-Displays-Lag/m-p/649722/highlight/true)
- Glossário do PresentMon: "Composed: Flip" quer dizer modelo flip **composto pelo DWM**. "Independent Flip" quer dizer que o app ganhou um plano de hardware e o DWM é contornado. — [Blur Busters Forum](https://forums.blurbusters.com/viewtopic.php?p=123497)

### Inferences
- [ESTIMATIVA] Custo de FPS de clonar: ~0–2%, porque só a saída de vídeo é duplicada, não a renderização. Custo de latência: de +1 quadro (~16,7 ms a 60 Hz) até ~3 ms, conforme o modo de apresentação. Dá para verificar sem custo: a coluna `PresentMode` nos CSVs do PresentMon já capturados mostra "Composed: Flip" ou "Hardware: Independent Flip".
- [ESTIMATIVA] O Clonar com a TV também pode ser fonte de travadas pequenas, se as taxas das duas telas não forem exatamente iguais (por exemplo 60,00 contra 59,94 Hz).
- Para o overclock do monitor (seção 3), o Clonar **precisa** estar desligado: TVs normalmente aceitam 50/60 Hz, e o Windows procuraria um modo comum ou mandaria 75 Hz para a TV ("sinal não suportado").
- Teste A/B barato e reversível: mesma rota de replay, uma vez com "Duplicar" e outra com "Somente tela do PC", comparando o 1% low, o frametime e o PresentMode.

### Gaps
- Não encontrei medição controlada (câmera de alta velocidade) comparando Clonar e uma tela só em AMD Polaris.
- Não confirmei se o driver AMD mantém o Independent Flip em clone quando as duas telas têm exatamente o mesmo timing.

---

## 3. Overclock do AOC 1970W (18,5", 1366x768, 60 Hz) para 70–75 Hz

### Takeaway
É viável, de baixo risco e fácil de reverter. Os monitores AOC de 18,5" da mesma linha anunciam faixa vertical de **50–76 Hz**, e o pixel clock de 1366x768 a 75 Hz (~91–107 MHz) fica **bem abaixo** de qualquer limite da AMD (165 MHz). Por isso **o patcher de pixel clock da AMD NÃO é necessário**. Comece pelo método oficial (Custom Resolutions do Adrenalin), use o CRU como plano B e valide com o teste de frame skipping do TestUFO com câmera. O ganho é de latência e fluidez (+25% de quadros mostrados, −3,3 ms por refresh), **não** resolve travadas de CPU.

### Cited Findings
**Monitor**
- Não encontrei ficha técnica do "AOC 1970W" nem nenhum relato de overclock específico desse modelo. — (buscas sem resultado)
- Modelo irmão AOC E970SWN (18,5", TN, 1366x768, 60 Hz, 5 ms, **só D-SUB/VGA**): frequência de varredura **30–80 kHz horizontal / 50–76 Hz vertical**. — [AOC E970SWN](https://www.aoc.com/ee/monitors/e970swn)
- Modelo AOC E970SWHEN: entradas VGA e HDMI, ideal 1366x768 a 60 Hz. — [AOC ME E970SWHEN](https://me.aoc.com/product/E970SWHEN)
- Muitos painéis AOC de 60 Hz baratos chegam a 75 Hz (exemplo: AOC I2269VWM 1080p a 75 Hz "de primeira"). Não é garantido: alguns param em 74 Hz. — [Blur Busters Forum (AOC 24E1Q 60→75)](https://forums.blurbusters.com/viewtopic.php?p=44181); [Blur Busters Forum (Can I OC my AOC)](https://forums.blurbusters.com/viewtopic.php?p=4254)
- O "OverClock" oficial da AOC existe só em modelos AOC Gaming/AGON, não nesta linha. — [AOC](https://www.aoc.com/uk/gaming/blog/how-to-enable-overclock-on-your-aoc-gaming-monitor)

**Método A: AMD Software (oficial, já instalado)**
- AMD DH3-032 (atualizado em 20/06/2025): em Display > Custom Resolutions, clique em "Create New". O perfil abre já preenchido com as configurações atuais. Depois de "Create", o modo é aplicado pelas Configurações de Tela do Windows ou pelo menu do jogo. Se houver mais de uma tela, escolha qual. — [AMD DH3-032](https://amd.com/en/resources/support-articles/faqs/DH3-032.html); [AMD DH-032](https://www.amd.com/en/resources/support-articles/faqs/dh-032.html)
- Relatos na comunidade AMD: o Adrenalin às vezes recusa um modo que "o monitor não suporta". Uma dica de terceiros (não oficial) é voltar o Windows para 60 Hz antes de criar o modo. — [AMD Community](https://community.amd.com:443/t5/general-discussions/custom-resolution-amp-refresh-rate/td-p/597390); [thetoolstrunk](https://thetoolstrunk.com/amd-can-t-create-custom-resolution/)

**Método B: CRU (Custom Resolution Utility, monitortests.com, origem oficial)**
- Versão atual **CRU 1.5.3** (tópico editado em 26/01/2026). Prefira "Detailed resolutions", porque a primeira é tratada como a nativa. — [monitortests.com CRU](https://www.monitortests.com/forum/Thread-Custom-Resolution-Utility-CRU)
- Timings: a opção "LCD standard" virou **Automatic (PC)/Automatic (HDTV)** na versão 1.5, e o "LCD reduced" foi removido (use **"Exact reduced"**, que baixa o pixel clock quando possível). CVT-RB2 tem blanking horizontal menor. "Exact" gera taxas inteiras exatas. — [monitortests.com CRU](https://www.monitortests.com/forum/Thread-Custom-Resolution-Utility-CRU)
- AMD: exige o driver AMD instalado (o Microsoft Basic Display não aceita override de EDID). **Às vezes a maior taxa precisa ser a primeira "detailed resolution"**, senão o driver ignora. GPUs AMD antigas precisam de blanking vertical "Automatic PC/HDTV" ou CVT-RB para baixar o clock de memória parado. — [monitortests.com CRU](https://www.monitortests.com/forum/Thread-Custom-Resolution-Utility-CRU)
- Limites de pixel clock da AMD: DVI single-link 165 MHz, dual-link 330 MHz. O HDMI é tratado como single-link DVI sem o bloco "HDMI support". GPUs HD 7000 ou mais novas sem HDMI 2.0 chegam a 297 MHz, e as com HDMI 2.0 a 600 MHz (340 MHz em HDMI 1.x). Adaptador passivo DP→HDMI fica em 165 MHz. O **AMD/ATI Pixel Clock Patcher** existe para passar desses limites. — [monitortests.com CRU](https://www.monitortests.com/forum/Thread-Custom-Resolution-Utility-CRU)
- Reversão: `restart64.exe` reinicia o driver. Se a imagem não voltar em **15 s**, aperte **F8** (modo de recuperação, que descarrega os overrides sem apagá-los). `reset-all.exe` restaura tudo (funciona em Modo de Segurança) e depois é preciso reiniciar. Sem imagem nenhuma: Modo de Segurança pela recuperação (segurar o botão de energia no boot duas vezes > Solução de problemas > Opções avançadas > Configurações de inicialização). — [monitortests.com CRU](https://www.monitortests.com/forum/Thread-Custom-Resolution-Utility-CRU)

**Teste de frame skipping**
- TestUFO oficial: **fotografe com câmera** (print não serve), exposição de **1/10 s ou mais**, espere o "READY", sem popups. Se a câmera não fizer exposição longa, baixe o ISO ou o brilho do monitor. Quadrados contínuos = OK, falhas = o monitor está pulando quadros. — [TestUFO Frame Skipping](https://www.testufo.com/frameskipping)
- A checagem só no navegador (testufo.com/refreshrate) confirma a taxa, mas não detecta frame skipping. Suba em passos de 1–5 Hz. Uma travada do navegador pode ser do PC, não do monitor. — [Digital Trends](https://digitaltrends.com/computing/how-to-overclock-your-monitor); [Blur Busters Forum](https://forums.blurbusters.com/viewtopic.php?p=26939); [Tier1Settings](https://tier1settings.com/how-to-overclock-your-monitor-refresh-rate/)

**Riscos**
- Guias gerais falam em instabilidade de sinal, possível encurtamento da vida útil do painel "ao longo de anos" (sem dados) e **possível perda de garantia**. A Corsair recomenda não fazer se a garantia importar. Mudar o refresh no Windows é obrigatório para aplicar o overclock. — [Corsair](https://www.corsair.com/tw/bp/explorer/gamer/monitors/how-to-overclock-a-monitor/); [Guiding Tech](https://www.guidingtech.com/how-to-overclock-a-monitor); [Evetech](https://evezone.evetech.co.za/performance-pulse/overclock-monitor-risks-rewards-guide)

### Inferences
- **Pixel clock (cálculo, [ESTIMATIVA]):** o modo VESA DMT de 1366x768 a 60 Hz usa 85,5 MHz com total de 1792x798 (valor de referência que conheço, não buscado aqui). Mantendo os totais a 75 Hz: 1792 × 798 × 75 ≈ **107 MHz**, com horizontal de 798 × 75 ≈ **59,9 kHz**. Com blanking reduzido (CVT-RB, ~1528 × ~796): ≈ **91 MHz**, ~59,7 kHz. Tudo fica bem abaixo de 165 MHz e dentro da faixa de 30–80 kHz / 50–76 Hz do E970SWN. **Conclusão: patcher desnecessário.** Ele também mexe em arquivos de driver, o que seria risco à toa.
- **Conexão:** RX 570 de referência e a maioria das placas parceiras não têm saída analógica (DVI-D, HDMI, DP). Se o AOC estiver em **VGA**, há um adaptador ativo HDMI/DP→VGA no meio. Adaptadores ativos têm DAC próprio (normalmente até ~165 MHz) e alguns recusam modos fora do padrão. [ESTIMATIVA] Se 75 Hz falhar em VGA, tentar HDMI (se o 1970W tiver) ou outro adaptador. Conferir a porta e o adaptador no PC antes.
- **Procedimento sugerido para este PC** (a pessoa executa; o CRU grava override de EDID no registro, então pela regra do projeto vale backup e reversão):
  1. Win+P > "Somente tela do PC" (sai do Clonar).
  2. Método A: Adrenalin > Tela > Resoluções personalizadas > Criar: 1366x768, 70 Hz, timing CVT ou CVT-RB > Criar. Escolher 70 Hz em Configurações > Tela > Configurações de vídeo avançadas.
  3. TestUFO /refreshrate (taxa) e /frameskipping (foto com câmera). Se passar, repetir em 72, 75 e 76 Hz.
  4. Se o Adrenalin recusar: CRU 1.5.3, adicionar detailed resolution 1366x768 a 75 Hz com "Automatic (PC)" ou "Exact reduced", colocá-la **em primeiro**, rodar restart64.exe e repetir os testes.
  5. Reverter: escolher 60 Hz no Windows / apagar o perfil no Adrenalin / rodar reset-all.exe no CRU e reiniciar.
- **Ganho esperado ([ESTIMATIVA], cálculo):**
  - O período de refresh cai de 16,67 ms para 13,33 ms (−3,33 ms).
  - Com VSync desligado, a espera média até a próxima varredura cai cerca de 1,7 ms.
  - Com VSync ou Enhanced Sync, cada quadro na fila custa 3,3 ms a menos.
  - Com o jogo entre 60 e 120 FPS, a tela mostra até 75 quadros distintos em vez de 60 (+25%) e o tearing fica menos visível.
  - Não altera o FPS nem as travadas de CPU. Ganho em FPS: 0%.
- **Interação com limite de FPS:** a 75 Hz, um limite de 75 (ou 150) casa com a taxa. [ESTIMATIVA] Se o menu do Fortnite não tiver 75, usar o limitador do Adrenalin (FRTC ou Radeon Chill com mín = máx), se existir no driver legado (ver Gaps).
- **Desligar o modo Clonar é obrigatório** para manter 75 Hz no AOC (seção 2).

### Gaps
- Nenhum relato público de overclock do **AOC 1970W** especificamente. Também não achei a ficha oficial com faixa de varredura nem as entradas (VGA e/ou HDMI) do 1970W. Os números vêm do irmão E970SWN.
- Não verifiquei se o CRU 1.5.3 tem assinatura digital ou SHA-256 publicado (a regra 6 exige essa checagem depois do download).
- Não confirmei se o menu de limite de FPS do Fortnite tem 75, nem se o FRTC ou o Chill existem no Adrenalin 26.5.2 legado para a RX 570.
- Não há dado quantitativo sobre vida útil do painel com overclock leve (60→75). As fontes que falam disso são guias de baixa qualidade.

---

## 4. Truques de latência em 60 Hz: VSync, Enhanced Sync, limite de FPS, Anti-Lag, "baixa latência" do Fortnite

### Takeaway
Na RX 570 o kit possível é: **VSync desligado** (menor latência, com tearing), **Radeon Anti-Lag do driver (v1)**, que tira ~2 ms só quando o jogo está preso na **GPU**, e/ou **Enhanced Sync** (bem melhor que VSync ligado, mas é número da AMD). **Anti-Lag 2 não roda em Polaris** (exige RDNA1 ou mais nova), e a opção de "baixa latência" do Fortnite é **NVIDIA Reflex**, sem efeito em AMD. Como o gargalo aqui é a CPU, o maior ganho prático de latência vem de **subir o monitor para 75 Hz** e de manter o frametime estável com um **limite de FPS** realista.

### Cited Findings
- [MEDIDO] TechSpot: Radeon Anti-Lag (v1) reduziu a latência em cerca de **2,3 ms com VSync desligado** e cerca de 2 ms com FreeSync. **Nenhuma diferença com VSync ligado.** Em outro teste a diferença foi ~4 ms, chamada de "não significativa". O benefício é de no máximo ~1 quadro quando o jogo está preso na GPU. — [TechSpot (Anti-Lag)](https://www.techspot.com/article/1879-amd-radeon-anti-lag/); [TechSpot (news)](https://www.techspot.com/news/81058-testing-amd-new-radeon-anti-lag-feature.html)
- [MEDIDO pela AMD, número de fabricante] Enhanced Sync: até **51% menos latência** comparado a **VSync ligado** (Halo Infinite, RX 6750 XT, 1080p, Adrenalin 22.8.1). Não é comparação com VSync desligado. Não suporta OpenGL. — [AMD Enhanced Sync](https://www.amd.com/en/products/software/adrenalin/software-enhancedsync.html)
- O Enhanced Sync chegou no Radeon Software 17.7.2 (2017, era Polaris). — [TechSpot](https://www.techspot.com/news/75212-amd-unveils-enhanced-sync-adrenaline-v-1772.html); [TechPowerUp](https://techpowerup.com/review/amd-radeon-crimson-17-7-2-preview/4.html)
- Anti-Lag 2 exige **produtos AMD baseados em RDNA 1 (RX 5000) ou mais novos** e integração no jogo. Os jogos citados são CS2, Valorant, Apex, CoD e Marvel Rivals, e não encontrei confirmação de Anti-Lag 2 no Fortnite. — [AntiLag2 SDK (GitHub/GPUOpen)](https://github.com/GPUOpen-LibrariesAndSDKs/AntiLag2-SDK); [GPUOpen](https://gpuopen.com/anti-lag-2/); [Tom's Hardware](https://www.tomshardware.com/pc-components/gpu-drivers/amd-introduces-radeon-anti-lag-2-with-full-integration-for-counter-strike-2-the-nvidia-reflex-alternative-shouldnt-trigger-cheating-bans-this-time)
- Fortnite: a opção é **NVIDIA Reflex Low Latency** (Vídeo → Gráficos avançados), disponível de GTX 900 em diante e "On + Boost" só em RTX. — [NVIDIA](https://www.nvidia.com/en-us/geforce/news/reflex-low-latency-apex-legends-valorant-fortnite-cs2/)
- Metodologia da Blur Busters: medir VSync OFF pela "primeira reação na tela" pode exagerar a redução de input lag, principalmente em taxas baixas. Limitar o FPS abaixo do refresh evita o lag de fila do VSync (contexto G-SYNC). — [Blur Busters G-SYNC 101 (método)](https://static.blurbusters.com/gsync/gsync101-input-lag-tests-and-settings/3); [Blur Busters (VSync vs FPS limit)](https://static.blurbusters.com/gsync/gsync101-input-lag-tests-and-settings/7)

### Inferences
- **Configuração sugerida para teste A/B** ([ESTIMATIVA]; cada item é um clique no Adrenalin ou no jogo, e reverter é trivial):
  1. **Competitivo:** VSync desligado no jogo, Enhanced Sync desligado, Anti-Lag ligado, monitor a 75 Hz, limite de FPS no valor que o 1% low sustenta (por exemplo 75 ou 90). O frametime estável ajuda mais que o pico de FPS quando a CPU limita.
  2. **Sem tearing:** Enhanced Sync ligado com VSync do jogo desligado, ou limite de FPS um pouco abaixo do refresh (por exemplo 73 a 75 Hz).
  3. Evitar VSync tradicional ligado: é o modo com mais latência (a AMD mesma compara o Enhanced Sync com ele).
- Anti-Lag v1 em cenário preso na CPU: [ESTIMATIVA] ~0 ms de ganho, pela própria lógica do teste da TechSpot (o benefício aparece quando a GPU limita). Pode valer manter ligado; medir com PresentMon (MsBetweenPresents e, se disponível, latência de clique-a-foto).
- Ganho de 75 Hz contra 60 Hz: ver seção 3 (−3,3 ms por refresh). É o "truque de latência" com melhor custo-benefício para este PC.

### Gaps
- Não encontrei teste de câmera combinando Anti-Lag, Enhanced Sync, VSync off e limite de FPS em Polaris.
- Não confirmei se o Adrenalin 26.5.2 legado ainda mostra Anti-Lag (v1), Enhanced Sync, FRTC e Chill para a RX 570. O Igor's Lab lista o Fortnite como compatível com o Anti-Lag original, mas o artigo não tem data. — [Igor's Lab](https://www.igorslab.de/en/rdna-3-gpus-amd-reactivates-anti-lag-for-reduced-latency/)
- Relatos de travada ou tela preta com Enhanced Sync em drivers antigos não foram pesquisados.

---

## 5. Mitos e itens proibidos que apareceram (com evidência quando existe)

### Takeaway
Os "tweaks" de internet relevantes aqui ou são proibidos pelas regras do projeto, ou não têm efeito comprovado neste hardware.

### Cited Findings
- **Limpeza de standby list (ISLC, "limpadores de RAM"):** o bug que a motivava foi corrigido no Windows, e limpar pode deixar as cargas mais lentas. Não há teste A/B. **Proibido pela regra 5** (limpadores de RAM). — [Compy](https://compy-bd6.pages.dev/ram-cleaners.html); [Joltfly](https://joltfly.com/intelligent-standby-list-cleaner-settings-guide-max-fps)
- **"Otimizações para jogos em janela" no DX12:** a Microsoft descreve a função só para DX10/11, e o DX12 já usa flip. Ganho nulo no Fortnite DX12. — [Microsoft Support](https://support.microsoft.com/en-us/topic/3f006843-2c7e-4ed0-9a5e-f9389e535952)
- **Desligar FSO:** a Microsoft diz que quase todos têm desempenho igual à tela cheia exclusiva. — [DirectX Dev Blog](https://devblogs.microsoft.com/directx/demystifying-full-screen-optimizations/)
- **HAGS em RX 570:** o recurso só foi liberado pela AMD em RDNA1 (beta) e RX 7000. — [Tom's Hardware](https://www.tomshardware.com/pc-components/gpu-drivers/amd-finally-adds-hardware-accelerated-gpu-scheduling-support-to-some-of-its-gpus-three-years-after-the-feature-first-debuted-in-windows)
- **Anti-Lag 2 / Reflex na RX 570:** não se aplicam (exigem RDNA1 ou mais nova / GPU NVIDIA). — [AntiLag2 SDK](https://github.com/GPUOpen-LibrariesAndSDKs/AntiLag2-SDK); [NVIDIA](https://www.nvidia.com/en-us/geforce/news/reflex-low-latency-apex-legends-valorant-fortnite-cs2/)
- **AMD Pixel Clock Patcher:** só serve para passar de 165/297 MHz. 1366x768 a 75 Hz usa ~91–107 MHz, então é desnecessário e mexe em arquivos de driver. — [monitortests.com CRU](https://www.monitortests.com/forum/Thread-Custom-Resolution-Utility-CRU)

### Inferences
- **Process Lasso e "prioridade forçada" no exe do jogo:** proibido pela regra 7. Alternativa oficial e segura: Modo de eficiência (EcoQoS) só em processos de segundo plano (Spotify, navegador), nunca no Fortnite nem no EAC.
- **Desligar FSO pelo exe do Fortnite:** além do ganho ~0, mexe em flags de compatibilidade do exe protegido. Fica fora pelo espírito da regra 7.

### Gaps
- Itens já proibidos pelas regras 3 e 8 (bcdedit useplatformclock/disabledynamictick/HPET, ferramentas de timer resolution, desligar mitigações Spectre/Meltdown, desligar paginação, Nagle/TCP, debloaters, desativar serviços em massa) **não foram pesquisados de novo nesta rodada**. Não coletei evidência nova; continuam proibidos pelas regras do projeto.
