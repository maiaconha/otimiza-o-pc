# FASE 2 (c) Disco: relatório

Data: 2026-11-09. Tudo medido **sem administrador e sem alterar nada**. Prioridade: desempenho (Fortnite primeiro, depois o PC em geral).
Dados brutos: `medicoes\fase2_c_pastas_C.csv`, `medicoes\fase2_c_pastas_D.csv` e o CSV do HWiNFO (`medicoes\hwinfo_sessao_ANTES.CSV`, que continuou gravando até 15:39).

Windows e Fortnite já estão no SSD (`C:`). Se algum dos dois estivesse no HD, mudar isso seria a prioridade número 1. Aqui não é o caso, e **nada de jogo, paginação ou cache deve ir para o `D:`**, que está falhando.

## 1. O que importa para o desempenho (resumo)

1. **A paginação é quem mais grava no SSD durante o jogo.** Quando a memória comprometida (commit) passa de uns 23 GB, o SSD grava de 30 a 100 GB por hora; com uns 21 GB, grava cerca de 6 GB por hora (números na seção 2).
2. **A memória virtual chegou ao limite.** Às 14:52 o commit bateu 30,0 GB, que é o teto (11,9 GB de RAM + 18 GB de paginação). O arquivo de paginação teve que crescer (de 18.432 para 18.983 MB). O Windows mostrou o aviso "Virtual Memory Minimum Too Low" **9 vezes entre 05/11 e 09/11**. Nesse aviso o próprio Windows diz que pedidos de memória de alguns programas podem ser negados durante o crescimento.
3. **O SSD está quase cheio e gasto.** Livre: 14,3 GB (6,4%) às 17:26. O A400 não tem memória DRAM própria e usa o espaço livre como área rápida de gravação. Com o disco cheio, a gravação fica muito mais lenta. Isso combina com os 185 ms de latência nas 2 maiores travadas do benchmark. Vida restante: 16%. Desde o boot (11:19) até 15:39, o Windows gravou **91 GB** no `C:`, cerca de 21 GB por hora.
4. **Dá para chegar a 27-29 GB livres só com sobras de programas e caches** (seção 3), e a 35-45 GB se a pessoa desinstalar o que não usa. Meta: **pelo menos 30 GB livres; o ideal são 40 a 45 GB (cerca de 20%)**.
5. **Arquivo de paginação: NÃO diminuir e NÃO trocar para "gerenciado pelo sistema" agora** (seção 4). O que reduz a paginação é baixar o commit: fechar programas antes de jogar (e, no futuro, mais RAM).

## 2. Paginação e gravações no SSD durante o jogo

Contador do Windows "Gravar total" do `C:` (via HWiNFO), junto com o commit e o uso do arquivo de paginação:

| Período | Situação | Commit | RAM livre | Paginação em uso | Gravado no SSD |
|---|---|---|---|---|---|
| 13:27 a 13:44 | parado (Opera, Claude, Discord etc.) | 15-16 GB | 2,8-3,9 GB | 20% | 3,4 GB em 17 min (cerca de 12 GB/h) |
| 13:44 a 13:52 | Fortnite abrindo | 16,3 → 22,2 GB | 2,8 → 0,5 GB | 20% → 29% | **5,2 GB em 8 min** |
| 14:02 a 14:09 | benchmark | 23,3 GB | 1,2-1,3 GB | 38-39% | 1,1 GB em 7 min |
| 14:37 a 14:59 | jogo com vários agentes do Claude abertos | 18,5 → 28,7 GB (pico 30,0 às 14:52) | 0,4-2,9 GB | até 60% | **23,7 GB em 22 min (cerca de 65 GB/h; picos de 3,6 GB em 2 min)** |
| 15:13 a 15:39 | jogo, commit estável | cerca de 21 GB | 0,7-1,3 GB | 28% | 2,5 GB em 26 min (cerca de 6 GB/h) |

Conclusões:
- Durante o jogo, as gravações sobem junto com o commit e o uso da paginação. Quando o Fortnite abre, a memória dos programas de fundo é jogada para o arquivo de paginação (1,6 GB a mais nos 8 minutos de abertura e 3,5 GB até o fim do benchmark).
- Parado e sem pressão de memória, a paginação gravou 0 páginas/s (amostra de 40 s às 14:3x). Nessa hora o SSD gravava 2,3 MB/s, por causa dos programas.

Quem mais grava fora da paginação (estimativa):
- `Win32_Process.WriteTransferCount` desde o boot. **Atenção: esse número inclui rede e comunicação entre processos, não só disco.** WebView2 do **WhatsApp** 15,7 GB gravados e 48,7 GB lidos; `atieclxx.exe` (AMD) 9,9 GB (leitura e gravação iguais, o que indica comunicação interna e não disco); Claude 4,6 GB; Opera 3,7 GB; Epic Launcher 0,9 GB; Spotify 0,9 GB; Discord 0,6 GB.
- Arquivos alterados em 30 minutos: o banco de dados do WhatsApp (`genericStorage.db` com 35 MB, mais os arquivos `-wal`) é o que mais muda. O DxcCache da AMD gravou 558 MB no benchmark (é o cache de shader, normal e útil). Os logs do Windows mudam pouco (Ntfs Operational 32 MB, Hyper-V VmSwitch 24 MB).
- O contador exato por processo, só de disco (`FileSystem Disk Activity`), precisa de administrador: está no script de leitura (seção 6).

Como reduzir as gravações (por ordem de efeito):
1. **Antes de jogar, fechar programas pesados.** Memória privada medida às 17:26: Claude 2,5 GB, Spotify 1,2 GB, Discord 0,9 GB, ChatGPT/Codex 0,9 GB, Telegram 0,4 GB, mais o Opera (2,1 GB na FASE 0) e o WhatsApp. Somados, são 6 a 8 GB de commit a menos. Isso tira o pico de 28-30 GB e traz para a faixa de 21-23 GB, onde o SSD gravou cerca de 6 GB/h em vez de 30-100 GB/h. É a medida de maior efeito e não muda nada no sistema.
2. **Não deixar o WhatsApp Desktop aberto durante o jogo**: ele é o maior gravador contínuo identificado.
3. **Liberar espaço (seção 3)**: não diminui a quantidade gravada, mas devolve ao SSD a área rápida de gravação e reduz a latência quando a paginação acontece.
4. Compressão de memória: a FASE 0 indicou que pode estar desligada (o processo "Memory Compression" não aparece). Ligada, ela comprime na RAM em vez de gravar no disco, ao custo de um pouco de CPU, e a CPU já está no limite térmico. O estado será confirmado pelo `Get-MMAgent` no script de administrador; a decisão fica para a FASE 3, com medição.
5. Definitivo (outra frente): 16 GB de RAM em dois pentes iguais.

Conta aproximada de vida útil (o indicador do fabricante não é linear, então é só uma ordem de grandeza): 84% da vida gasta com 162 TB gravados na memória NAND dá cerca de 31 TB restantes. Com o uso de hoje (cerca de 150 GB por dia em 7 horas de uso), isso daria uns 5 meses. Com cerca de 6 GB/h, mais de um ano. **Fazer backup do que importa no `C:` também** (seção 8).

## 3. Espaço livre: plano em ordem

Situação: 223,5 GB no total, **14,3 GB livres às 17:26**. Varredura completa: 217 GB legíveis em 629 mil arquivos.

**Como a Lixeira funciona aqui:** a Lixeira do `C:` fica no próprio `C:`. Mandar algo para a Lixeira **não libera espaço** até a pessoa esvaziar esses itens. Além disso, a Lixeira do `C:` tem limite de 13.488 MB; se passar dele, o Windows apaga de vez os itens mais antigos que já estão lá. Por isso o script envia em rodadas: para antes do limite, a pessoa esvazia esses itens e roda de novo.

| Ordem | O que | GB | Como (ferramenta) | Contrapartida | Risco |
|---|---|---|---|---|---|
| 1 | Codex: 6 pastas `codex-runtime-install-*` (sobras de instalação de 15/08 a 25/10) | 6,9 | script, item `codex_instalacoes` → Lixeira → pessoa esvazia | nenhuma (o Codex atual roda do pacote da Loja) | baixo |
| 2 | Codex: 9 cópias de versões anteriores (`codex-primary-runtime.previous-*`) | 2,2 | script, `codex_anteriores` | perde a volta para a versão anterior do runtime | baixo |
| 3 | Ubisoft Connect: 6 atualizações antigas do launcher em `ProgramData\Ubisoft\...\patch` (mantém a 13416) | 3,4 | script, `ubisoft_patches_antigos` (2ª rodada) | nenhuma; o launcher baixa de novo se precisar | baixo |
| 4 | Roblox: 1 versão antiga no perfil (mantém a que o atalho usa) | 0,35 | script, `roblox_versao_antiga` | nenhuma | baixo |
| 5 | Caches de apps pela opção oficial: Opera GX 0,8 (Cache 0,22 + Code Cache 0,25 + Service Worker 0,32), Steam 0,4, Spotify 0,2 | 1,4 | no próprio app (passos impressos pelo script) | páginas e lojas recarregam | nenhum |
| 6 | Limpeza de Disco (oficial): `%TEMP%` 0,22, miniaturas 0,12, relatórios de erro, Otimização de Entrega (tamanho só com admin) | 0,3 ou mais | script `-LimpezaDoDisco` (abre o `cleanmgr`; a pessoa marca) | nenhuma | nenhum |
| 7 (opcional) | Roblox `rbx-storage` 2,9; caches do Discord e Discord PTB 0,43; webcache da Epic 0,09 | 3,4 | script, `roblox_cache`, `discord_cache`, `epic_webcache` | recarregam na primeira vez | baixo |
| 8 (decisão da pessoa) | Jogos Steam duplicados: Brawlhalla 1,46 e Vampire Survivors 1,1 aparecem nas duas bibliotecas; Sky 4,4 (sem registro de uso) | até 7 | Steam > Configurações > Armazenamento | reinstalar se quiser | nenhum |
| 9 (decisão da pessoa) | Desinstalar o que não usa: Adobe Photoshop 2026 (9,6 no total), Roblox antigo em `Program Files` (5 versões, 1,7, a última de 23/10; o Roblox atual fica no perfil), Discord PTB instalado 2 vezes (1,4 com dados), FL Studio 2,0, Minecraft 1,9, CapCut 1,9 | até 18 | Configurações > Aplicativos > Desinstalar | precisa reinstalar para usar | nenhum |
| 10 (depois do backup) | Arquivos pessoais pesados: `Documents\Codex` 5,3, `Documents\VampireSurvivorsModding` 5,9, `.codex\sessions` 1,8 (um só arquivo de 1,5 GB), `Desktop\tranqueira` 1,5 | até 14 | copiar para um disco externo, conferir e só então mandar para a Lixeira | ficam fora do PC | perda, se não houver backup |

Projeção: 14,3 → **23,5 GB** (itens 1-2) → **27,3 GB** (3-4) → **cerca de 29 GB** (5-6) → 32 GB (7) → 35 a 45 GB conforme os itens 8-9.

Não mexer (custam espaço, mas ajudam o desempenho ou são do jogo):
- `AppData\Local\AMD\DxcCache` (2,1 GB): limpar faria o Fortnite recompilar shaders e travar mais nas primeiras partidas.
- `FortniteGame\Saved\PersistentDownloadDir` (6,2 GB: conteúdo baixado pelo jogo), Logs (0,5 GB), Demos (0,6 GB; o replay do benchmark fica), arquivos do Easy Anti-Cheat: regra 4, não tocar.
- `C:\Windows\Installer` (2,0 GB), `ProgramData\Package Cache` (0,9 GB), WinSxS: só por ferramenta oficial; o tamanho real do WinSxS sai no script de administrador.
- `ProgramData\Epic\EpicGamesLauncher\Data\Update` (0,9 GB, de hoje): atualização pendente da Epic; o próprio launcher aplica.

Não existem neste PC: `Windows.old`, `$Windows.~BT`, `$Windows.~WS`, `C:\ESD`, minidumps e `MEMORY.DMP` (o despejo de memória está desligado, `CrashDumpEnabled=0`), logs CBS, `hiberfil.sys` (a hibernação está desligada). `SoftwareDistribution\Download`: 1 MB.

**Fato observado durante a análise:** por volta de 14:21, as pastas `C:\AMD` (5,0 GB, pacote extraído do instalador do driver) e `C:\AMD-ID` (0,24 GB) sumiram. Não foi este agente. O espaço livre subiu cerca de 5 GB, o que indica que a maior parte foi apagada de vez. Na Lixeira ficou o item `$RREYQU1` (122 MB, `Chipset_Software`) **sem a entrada `$I`**: ele não aparece direito para ser restaurado. Convém perguntar à pessoa se foi ela.

## 4. Arquivo de paginação: recomendação

- Configuração real: **tamanho personalizado, inicial 18.432 MB e máximo 36.864 MB** (o PROGRESSO dizia "fixo"; ele pode crescer). Hoje está com 18.983 MB, porque cresceu às 14:52. Pico de uso 11,0 GB; uso atual 5,1 GB.
- Commit: pico de 30,0 GB (no limite), 23-24 GB no benchmark, 14-17 GB parado.
- **Diminuir o tamanho:** pioraria. Os avisos de memória virtual baixa ficariam mais frequentes e haveria mais crescimento do arquivo durante o jogo.
- **"Gerenciado pelo sistema":** o arquivo começa menor e cresce sob demanda (o máximo seria cerca de 28 GB, 1/8 do volume). Com picos de 30 GB de commit, ele cresceria durante o jogo do mesmo jeito, e com o disco cheio o crescimento pode falhar. Hoje não traz ganho de desempenho, só risco.
- **Recomendação:** manter como está (inicial 18 GB, máximo 36 GB, no `C:`). Não desligar e não mover para o `D:`. Atacar a causa: commit alto (fechar programas antes de jogar). Se, depois disso e com 35 GB ou mais livres, o aviso "Virtual Memory Minimum Too Low" continuar aparecendo (log Sistema, ID 26), vale testar inicial de 22.528 MB (custa mais 4 GB de disco). Essa mudança exige administrador e reinício e fica para a FASE 3/4.
- O tamanho do arquivo não muda a quantidade de gravações. O que muda é a pressão de memória.

## 5. Maiores consumidores do C: (GB, tamanho dos arquivos)

| Pasta | GB |
|---|---|
| `C:\Users\Admin` (AppData 40,7: Local 30,2 e Roaming 10,1; Documents 11,5; `.cache` 10,4; `.codex` 3,2; Desktop 1,8; Downloads 0,8) | 71,4 |
| `C:\Program Files\Epic Games\Fortnite` | 41,0 |
| Steam (`Program Files (x86)\Steam` 12,8 + `C:\SteamLibrary` 11,7) | 24,5 |
| `C:\pagefile.sys` | 18,5 |
| `C:\Windows` (WinSxS 6,9 contando hard links em dobro, System32 5,2, Installer 2,0) | 18,8 |
| `C:\Users\Admin\.cache\codex-runtimes` | 10,4 |
| Adobe (Photoshop 5,5 + ProgramData 2,3 + Common Files 1,8) | 9,6 |
| `AppData\Local\FortniteGame\Saved` | 7,3 |
| Roblox (perfil 4,1 + `Program Files` 1,7) | 5,8 |
| `Program Files (x86)\Microsoft` (Edge, EdgeCore e WebView2) | 4,5 |
| `ProgramData\Ubisoft` (patches) | 3,9 |
| `C:\Games` | 2,7 |
| `AppData\Local\AMD` (DxcCache 2,1) | 2,3 |
| `AppData\Roaming\eden` (cache de shader do emulador) / `Azahar` (texturas) | 2,2 / 1,9 |
| FL Studio / Minecraft / CapCut | 2,0 / 1,9 / 1,9 |

## 6. O que precisa de administrador

O script `scripts\fase2_c_leitura_admin.ps1` é **SÓ DE LEITURA** e não foi executado. A pessoa roda assim:
`Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_c_leitura_admin.ps1"'`
O resultado fica em `logs\fase2_c_leitura_admin_*.log`, com FIM OK ou FIM ERRO. Ele lê:
1. Espaço das cópias de sombra (`vssadmin list shadowstorage`) e pontos de restauração.
2. Compressão de memória (`Get-MMAgent`) e configuração da paginação.
3. TRIM do SSD (`fsutil behavior query DisableDeleteNotify`) e a tarefa de otimização agendada.
4. Tamanho de pastas protegidas: `Windows\Temp`, LiveKernelReports, Prefetch, Otimização de Entrega, WER, Defender, índice de pesquisa, todas as Lixeiras, System Volume Information, Roblox em `Program Files`.
5. `DISM /Online /Cleanup-Image /AnalyzeComponentStore` (só análise, para saber o tamanho real do WinSxS).
6. Bytes **gravados e lidos em disco por processo** (`FileSystem Disk Activity`), com 60 s de amostra, mais paginação e disco no mesmo período. Isso confirma se o WhatsApp e o `atieclxx` gravam de fato no disco e mostra **quem lê o HD `D:`** (29,4 GB lidos desde o boot).

Também precisam de administrador: remover o Roblox antigo de `Program Files` (fazer por Configurações > Aplicativos) e mudar a paginação.

## 7. Scripts (criados, NÃO executados; sintaxe conferida com `Parser.ParseFile`, 0 erros, UTF-8 com BOM)

- `scripts\fase2_c_aplicar.ps1 [-DryRun] [-Itens ...] [-LimpezaDoDisco]`. Sem administrador. O padrão são os itens 1 a 4 da seção 3.
  - Com `-DryRun`: lista o que faria, quantos GB e onde pararia pelo limite da Lixeira.
  - Sem `-DryRun`: manda cada item para a Lixeira pelo `Microsoft.VisualBasic` (com os avisos do Windows ligados; se aparecer "grande demais para a Lixeira", responder Não) e confere a entrada `$I` e a `$R` na pasta da Lixeira do usuário.
  - Recusa caminhos de Fortnite, FortniteGame (replays), Easy Anti-Cheat, BattlEye, OneDrive, Windows e Program Files. Pula o grupo se o programa estiver aberto. Confere se a Lixeira está ligada e para antes de 90% do limite.
  - Grava a lista em `backups\c\lixeira_*.csv` e o log em `logs\`, com FIM OK ou FIM ERRO.
  - Espera-se 2 rodadas: na 1ª vai o Codex; a pessoa esvazia esses itens da Lixeira; na 2ª vão Ubisoft e Roblox.
- `scripts\fase2_c_reverter.ps1 [-DryRun] [-Lista ...]`: restaura da Lixeira os itens da lista mais recente, pelo comando "Restaurar" do Windows, e confere se voltaram ao lugar. Item que a pessoa já esvaziou não tem mais volta; o script avisa.
- `scripts\fase2_c_leitura_admin.ps1`: seção 6.

## 8. Sem efeito direto no desempenho (uma linha)

Downloads (0,8 GB; 0,5 em MP3 e 0,27 em instaladores, item opcional `instaladores_downloads`), cache antigo do emulador Eden (`vulkan.fork-v53.bin`, 1,05 GB, se a versão nova já estiver em uso), texturas do Azahar (1,9 GB, conteúdo instalado), versões antigas do Claude Code em `.local\share\claude` (0,8 GB, ele mesmo gerencia), caches do Edge (0,1 GB), `.nuget`/`npm`/NuGet (0,5 GB).

**Aviso curto: HD `D:` está falhando** (13 setores pendentes e 13 incorrigíveis, 1.691 erros de paginação). Medidos 839 GB dos 924 GB usados, numa única leitura de metadados.
- Prováveis insubstituíveis: Imagens 8,5; vídeos e clipes (`Nova pasta (6)\Clips` 39,7, `medal2` 9,5, `Clips` 8,8, `videos` 7,1, vídeos soltos na raiz 16,6); músicas (`Músicas HDD` 21,3, `good shit` 5,6); as pastas `backup*` (cerca de 85 GB); Documents 2,7; ClaudeExports 2,8; trabalho de modding (VSLab 8,4, `vsworkspace backup` 4,4, workspace 3,5); saves do emulador em `yuzu\nand`.
- Rebaixáveis (sem backup): Roms 121, Riot Games 51,5, rocketleague 41,2, Games 29,9, Emuladores 27,8, steamapps 15, LDPlayer 6,4, `AMD-ID` 3,7.
- Destino: disco externo ou nuvem (o `C:` não tem espaço). Copiar uma vez só, do menor e mais importante para o maior.
- O `D:` ainda recebe arquivos novos hoje (`downloads 2026`, `medal2`, `emuladores sw2`, Documents). Parar de salvar no `D:`, principalmente clipes do Medal durante o jogo.
