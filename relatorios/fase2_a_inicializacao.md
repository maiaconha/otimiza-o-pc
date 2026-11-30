# FASE 2 (a): inicialização e segundo plano

Data: 2026-11-09. Tudo foi lido em modo somente leitura, sem nada elevado e sem nenhuma mudança no sistema.
Boot do PC: 09/11 às 11:19:35. `GetCurrentPackageFullName` = 15700 (fora de pacote): o HKCU lido é o real.
Medições: memória por `Win32_Process` (WS = memória física em uso; "privado" = memória reservada só do app); CPU por amostra de 20 s com `Get-Process` (em % da CPU inteira, 12 threads); VRAM por uma amostra de `\GPU Process Memory(*)\Dedicated Usage`. Números da FASE 0 (12:47) aparecem como comparação.

## Por que isto importa para o Fortnite
No benchmark, a RAM livre caiu para cerca de 1 GB e a paginação chegou a 47 mil páginas/s. As 2 maiores travadas (186 ms e 165 ms) coincidem com esse pico e com o SSD 97% ocupado. Cada app que fica aberto em segundo plano ocupa RAM, e o Windows precisa jogar essa memória para o disco durante o jogo. A CPU também está no limite de temperatura (95 °C), então qualquer uso de CPU em segundo plano vira calor e perda de clock. A VRAM está quase cheia (3,7 de 4 GB).

## Achados em ordem de impacto medido

### 1. Opera GX aberto: o maior consumidor em segundo plano (ação da pessoa)
- Medido agora: 20 processos, **1.839 MB** em uso (privado 2.270 MB) e **17,5% de CPU** com a janela parada. Uma aba sozinha usa 9,4% de CPU e 936 MB; o processo de GPU do Opera usa 6%. Na FASE 0 eram 2.124 MB.
- Causa do alto uso de CPU: a **aceleração de hardware está desligada** (`%APPDATA%\Opera Software\Opera GX Stable\Local State`: `hardware_acceleration_mode.enabled=false`; todos os renderizadores rodam com `--disable-gpu`). Vídeo e animação são desenhados pela CPU.
- GX Control: limitadores de RAM, CPU e rede **desligados** (`Default\Preferences`: `gx.limiters.ram.enabled=false`, limite 12.288 MB).
- O Opera **não** fica rodando depois de fechado (`profile.info_cache.Default.background_apps=false`). Hoje foi aberto pela pessoa às 12:14 (processo pai explorer.exe, sem `--autostart`).
- **O que a pessoa faz no app:**
  - Fechar o Opera antes de jogar. É o maior ganho isolado: cerca de 1,8 a 2,1 GB de RAM e até 17% de CPU.
  - Se precisar dele aberto durante o jogo, ligar o limitador de RAM do GX Control (por exemplo 1,5 a 2 GB, com "limite rígido") e o limitador de CPU.
  - No uso diário, testar religar a aceleração de hardware (Configurações > Sistema > "Usar aceleração de hardware quando disponível"). **Contrapartida:** isso tira trabalho da CPU, que está quente, mas usa um pouco de GPU e VRAM. Por isso o melhor é fechar o Opera antes de jogar.
- **O que um script pode fazer:** só tirar o Opera do logon (item 6). O uso pesado vem do uso normal, e nenhum script deve mexer nisso.

### 2. WhatsApp e WebView2: abre no logon e era o maior consumidor de CPU parado (script ou app)
- **Os 6 a 9 processos `msedgewebview2` são todos do WhatsApp.** Linha de comando: `--webview-exe-name=WhatsApp.Root.exe --edge-webview-is-background`; o processo pai é `WhatsApp.Root.exe` (PID 12076); os dados ficam em `%LOCALAPPDATA%\Packages\5319275A.51895FA4EA97F_cv1g1gvanyjgm\LocalCache\EBWebView`. Nenhum outro app usa WebView2 agora.
- Medido: WhatsApp.Root 112 MB + WebView2 210 MB (privado 658 MB) agora. Na FASE 0 eram 152 + 556 MB e **3,8% de CPU** (o maior consumidor de CPU com o PC parado). Agora está em 0,01%: o uso de CPU vem em picos (sincronização ou mensagens). VRAM: 34 MB.
- Por que volta: a tarefa de inicialização do app da Store está **ligada**: `HKCU\Software\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\AppModel\SystemAppData\5319275A.51895FA4EA97F_cv1g1gvanyjgm\bbd6ee4f-235e-4606-b78f-271df15efeca`, `State=2`. Foi aberto pelo sihost.exe às 11:21, ou seja, pelo logon.
- **Na mão:** Configurações do Windows > Aplicativos > Inicialização > WhatsApp > Desativado (ou a opção de iniciar com o Windows dentro do WhatsApp). Antes de jogar, fechar o WhatsApp pela bandeja.
- **Script:** item `WhatsApp` (`State` passa de 2 para 1, o mesmo valor que a tela de Configurações grava).
- Ganho: 0,3 a 0,7 GB de RAM e picos de até 3,8% de CPU. Contrapartida: sem notificação do WhatsApp até a pessoa abrir o app. Risco: baixo.

### 3. Spotify: abre minimizado no logon (script ou app)
- Medido: 8 processos, **557 MB** (privado 1.062 MB) e 1,4% de CPU agora; na FASE 0 eram 663 MB e 0,4%.
- Por que volta: `HKCU\...\Run\Spotify` = `Spotify.exe --autostart --minimized`, com StartupApproved `02` (ligado). Iniciado às 11:20:35 pelo explorer, com `--autostart`. No `%APPDATA%\Spotify\prefs` está `app.autostart-configured=true` e não há `app.autostart-mode`, ou seja, o padrão "minimizado". Se a opção continuar ligada no app, o Spotify grava a entrada Run de novo, mas o StartupApproved desligado continua valendo.
- **Na mão:** Spotify > Configurações > "Inicialização e comportamento da janela" > abrir automaticamente após o login = **Não**. Se não for ouvir música jogando, fechar pelo menu (Arquivo > Sair), não pelo X, porque o X pode só minimizar para a bandeja.
- **Script:** item `Spotify` (StartupApproved `03`).
- Ganho: cerca de 0,55 a 0,65 GB de RAM e 0,4 a 1,4% de CPU. Contrapartida: abrir à mão quando quiser música. Se a pessoa ouve música enquanto joga, o ganho no jogo some.
- Cache: `%LOCALAPPDATA%\Spotify` ocupa 499 MB (a pasta Browser sozinha, 212 MB). Não muda o desempenho; é assunto da frente de disco.

### 4. ChatGPT: volta pelo atalho na pasta Inicializar (script)
- Medido: 11 ChatGPT.exe com 237 MB (privado 876 MB), mais codex.exe (33 MB) e codex-computer-use-swift (8 MB). Na FASE 0 eram 442 MB. Iniciado às 11:22:09 pelo explorer.
- Por que volta: o atalho `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\ChatGPT.lnk` (criado em 29/09/2026) aponta para `OpenAI.Codex_2p2nqsd0c76g0!App`. A tarefa de inicialização do próprio app já está **desligada pelo usuário** (`State=1`), mas o atalho continua abrindo o app. Não há entrada para ele em `StartupApproved\StartupFolder`, então ele está ligado.
- **Na mão:** Gerenciador de Tarefas > Aplicativos de inicialização > ChatGPT > Desabilitar.
- **Script:** item `ChatGPT` (valor `ChatGPT.lnk` = `03` em `StartupApproved\StartupFolder`, sem apagar o atalho).
- Ganho: cerca de 0,3 a 0,45 GB de RAM e cerca de 0,9 GB de memória reservada. Contrapartida: abrir à mão. Risco: baixo.
- O serviço `CodexSandboxService.OpenAI.Codex` (automático, 3 MB) é desprezível.

### 5. Discord aberto à mão (ação da pessoa, sem script)
- Medido: 6 processos, **623 MB** (privado 883 MB), 0,2% de CPU e **73 MB de VRAM** (o terceiro maior uso de VRAM depois de dwm e Claude). Na FASE 0 eram 1.096 MB.
- Não abre sozinho: `Discord` no Run está **desligado** desde 07/09/2026 (StartupApproved `03`). Hoje foi aberto à mão às 12:25.
- `%APPDATA%\discord\settings.json` não tem `enableHardwareAcceleration`, então a aceleração de hardware está **ligada** (padrão). Os módulos de sobreposição estão instalados (`discord_overlay2`, `discord_hook`). O único registro de sobreposição achado (`"legacyEnabled":true`) está num arquivo de 28/07, então **não dá para confirmar** se ela está ligada hoje.
- **Na mão:**
  - Se não usa o Discord para voz durante o jogo, fechar pela bandeja antes de jogar (ganho de 0,6 a 1,1 GB).
  - Se usa: Configurações do usuário > Sobreposição do jogo (ou Jogos) > desligar a sobreposição. Ela injeta código no jogo e desenha por cima de cada quadro.
  - Aceleração de hardware (Configurações > Avançado): desligar libera cerca de 73 MB de VRAM, mas passa o desenho para a CPU, que já está quente. Só vale testar se a VRAM continuar estourando; medir antes e depois.
- Nenhum script: a decisão depende de como a pessoa usa o Discord.

### 6. Edge: Inicialização rápida mantém o Edge aberto sem uso (script e app)
- Medido: 8 msedge.exe com **144 MB** (privado 243 MB) e 0,4% de CPU. Estão rodando desde 11:50 com `--no-startup-window`, mas a janela do Edge foi aberta pela última vez em 08/11 às 18:00 (`startup_boost.last_browser_open_time`).
- Por que volta: `HKCU\...\Run\MicrosoftEdgeAutoLaunch_5EFC0ECB77A7585FE9DCDD0B2E946A2B` = `msedge.exe --no-startup-window --win-session-start`, StartupApproved `02` (ligado). É a "Inicialização rápida" (padrão: `startup_boost.default_last_launch=true`); não há política do Edge. A Inicialização rápida também reabre o Edge escondido depois que ele é fechado.
- **Na mão (resolve tudo):** Edge > Configurações > Sistema e desempenho > desligar **"Inicialização rápida"** e **"Continuar executando extensões e aplicativos em segundo plano quando o Microsoft Edge estiver fechado"**.
- **Script:** item `EdgeAutoLaunch` (StartupApproved `03`). Isso só cobre o logon, não a reabertura depois de fechar o Edge. Por isso a configuração no app é o caminho principal.
- Ganho: cerca de 0,15 GB e 0,4% de CPU. Risco: baixo. Contrapartida: o Edge abre um pouco mais devagar.

### 7. Epic Games Launcher depois do jogo (ação da pessoa)
- Medido às 13:44: EpicGamesLauncher + EpicWebHelper (3) + EpicOnlineServicesUserHelper (2) = cerca de 130 MB (privado cerca de 520 MB) e 0,5% de CPU, além de 12 MB de VRAM. A entrada de logon já está desligada desde 29/07.
- O launcher é necessário para abrir o Fortnite, então deve ficar aberto durante o jogo. **Depois de jogar,** fechar pela bandeja (Sair). Nada de script. EAC e EOS não foram tocados.

### 8. Ubisoft Connect: atualização diária às 21:55, horário de jogo (script, precisa de administrador)
- Tarefa `\Ubisoft\Ubisoft Connect Background Update`: gatilho diário às 21:55 (última execução em 08/11 às 21:55:31), executa `upc.exe -upc_scheduled_task update`.
- Impacto: não foi medido. Ela pode baixar e gravar no SSD (que já está gasto e engasga) bem no horário em que a pessoa costuma jogar (o replay do benchmark é de 05/11 às 21:52).
- **Script:** item `UbisoftTarefa` (desativa a tarefa, sem apagar; precisa rodar elevado).
- Contrapartida: o Ubisoft Connect se atualiza quando for aberto. Risco: baixo.

### 9. Medal (gravador de clipes): abre em todo logon (script ou app)
- `HKCU\...\Run\Medal`, StartupApproved `02` (ligado). No app, `%APPDATA%\Medal\store\settings.json` tem `launchAutomatically=true`.
- Medido: hoje abriu às 11:20:23 e saiu às 11:20:43 (`lastSafeStart` e `lastSafeQuit`). Nesses 20 segundos atualizou o gravador, a pasta `HookDLL` e os caches de GPU, disputando disco e CPU com o início do Windows. Não está residente agora; a conta é de convidado.
- **Na mão:** nas configurações do Medal, desligar a opção de iniciar com o Windows. Se não usa o Medal, desinstalar em Configurações > Aplicativos: ele tem uma DLL de captura que entra nos jogos.
- **Script:** item `Medal`. Ganho: pequeno no dia a dia (menos disco e CPU no logon) e evita que um gravador fique ativo junto com o Fortnite.

### 10. Google Play Games Services: serviço sempre rodando sem o app principal (ação da pessoa; script opcional)
- `GooglePlayGamesServices-26.10.318.0`: inicialização automática, rodando, **43 MB** (privado 72 MB), 0% de CPU. O app Google Play Games **não está instalado** e o Chrome também não. Há um resto de `C:\ProgramData\Google\Play Games Developer Emulator` (14/09). O serviço se atualizou sozinho em 30/10.
- **Na mão (preferível):** se não joga jogos do Google Play no PC, desinstalar pelo desinstalador oficial: `C:\Program Files\Google\Play Games Services\26.10.318.0\Uninstaller\GooglePlayGamesServicesUninstaller.exe`.
- **Script opcional, fora do padrão:** item `GooglePlayGames` (passa o serviço de automático para manual, sem parar nem apagar; precisa de administrador). Atenção: o nome do serviço muda a cada versão, então uma atualização pode criar um serviço novo como automático.
- Ganho: cerca de 43 a 72 MB.

### 11. Riot Vanguard (anti-cheat da Riot; decisão da pessoa, sem script)
- `HKLM\...\Run\Riot Vanguard` (vgtray, 9 MB) está ligado. O serviço `vgc` é manual (2 erros 7023 em 30 dias). O driver de kernel do Vanguard carrega em todo boot, mesmo sem jogar Valorant ou LoL. O Riot Client fica no HD `D:`, que está falhando.
- Impacto medido no Fortnite: nenhum identificado. Se a pessoa não joga mais jogos da Riot, desinstalar "Riot Vanguard" em Configurações > Aplicativos e reiniciar. Por ser anti-cheat, não entra em script.

### 12. Opera GX no logon (script, ganho incerto)
- `HKCU\...\Run\Opera GX Stable --autostart` (`02`) e `Opera GX Browser Assistant --autostart` (`02`). O assistente roda no logon (`assistant.log` às 11:20:41, só com falhas de envio de estatísticas) e sai.
- Hoje o navegador não ficou aberto desde o logon: o `lockfile` é das 12:14, quando a pessoa o abriu. Ganho medido: pequeno. Os dois itens entram no script porque desligar não tem custo.
- As tarefas `Opera GX scheduled Autoupdate` (logon + 5 min e diária) ficam como estão: são atualizações de segurança do navegador.

## Já está certo (não mexer)
- Já desligados no logon (StartupApproved `03`, com a data): Steam (29/07), Epic (29/07), Riot Client (29/07), CurseForge (13/08), Parsec (13/08), RadminVPN (13/08), DiscordPTB (22/08), Roblox (22/08), Discord (07/09), Music Presence (25/10), UrbanVPN (25/10), Tailscale.lnk (25/10).
- Apps da Store em segundo plano: `HKCU\...\BackgroundAccessApplications\GlobalUserDisabled=1`, já desligados para todos. Não há política `LetAppsRunInBackground`. Isso não vale para o WhatsApp desktop (item 2), que abre pela tarefa de inicialização.
- Serviços de Steam, Epic (Updater e EOS) e Ubisoft (UpcElevation) são manuais e estão parados. Os serviços GoogleUpdater são automáticos, mas estão parados.

## Sem efeito de desempenho (uma linha)
Não estão instalados ou não estão rodando: OneDrive, Wallpaper Engine e Lively. O serviço `LDPlayerENSvr` está órfão (automático, aponta para `D:\LDPlayer\LDPlayer14`, que não existe; nenhum erro registrado em 30 dias). As tarefas `PlatformExperiencesHelper` do Edge (diária, métricas e ao desbloquear) são curtas. O assistente do Opera faz só envio de estatísticas.

## Resumo do ganho do script (itens padrão)
| Item | RAM em uso agora / FASE 0 | CPU parado | Volta sozinho? |
|---|---|---|---|
| WhatsApp + WebView2 | 322 MB / 708 MB | 0,01% a 3,8% | só se religar no app |
| Spotify | 557 MB / 663 MB | 0,4% a 1,4% | Run regravado pelo app, mas StartupApproved segura |
| ChatGPT | 278 MB / 442 MB | cerca de 0 | não |
| Edge (logon) | 144 MB / 162 MB | 0,4% | reabre depois de fechar enquanto a Inicialização rápida estiver ligada |
| Opera GX, Assistente, Medal | só no logon | picos no logon | não |
| Tarefa Ubisoft | não medido | não medido | uma atualização da Ubisoft pode recriar a tarefa |
| **Total** | **cerca de 1,3 GB agora (cerca de 2,0 GB na FASE 0); cerca de 3 GB de memória reservada** | até cerca de 5% em picos | |

Somando o que só a pessoa pode fazer antes de jogar (fechar Opera e Discord), o total sobe para **cerca de 3,7 a 5 GB**. No jogo, a RAM livre hoje cai para cerca de 1 GB. O ganho real no jogo tem de ser medido de novo com o mesmo replay: o Windows já tira parte dessa memória do lugar durante o jogo, mas é justamente essa troca com o disco que coincide com as maiores travadas.

Efeito: só no próximo logon. O script não fecha nenhum programa aberto.

## Scripts (preparados, NÃO executados)
- `scripts\fase2_a_aplicar.ps1 [-DryRun] [-Itens ...]`
  - Itens padrão: `WhatsApp, Spotify, ChatGPT, EdgeAutoLaunch, OperaGX, OperaAssistente, Medal, UbisoftTarefa`. Opcional: `GooglePlayGames`.
  - Sem elevação, faz só a parte do HKCU e pula a tarefa da Ubisoft e o serviço (avisa no log).
  - Antes de mudar, faz backup em `backups\a\<data>\` (reg export, XML da tarefa, `sc qc` e `estado_antes.json`).
  - Aborta se `GetCurrentPackageFullName` for diferente de 15700 ou se o usuário não for "Admin".
- `scripts\fase2_a_reverter.ps1 [-DryRun] [-Pasta <backup>]`: restaura os valores originais a partir de `estado_antes.json`. Usa o backup mais recente se `-Pasta` não for informada.
- `scripts\fase2_a_leitura_admin.ps1`: só leitura e elevado. Lista as tarefas de `C:\Windows\System32\Tasks` com gatilho de logon ou boot, ou de terceiros (inclusive as escondidas sem elevação), e os arquivos de Prefetch dos apps citados (mostram quantas vezes cada um abriu). Grava em `logs\` e termina com FIM OK ou FIM ERRO.

## O que precisa de administrador para confirmar
1. Tarefas escondidas: `Get-ScheduledTask` falha ("A Classe especificada não existe", WMI danificado) e a pasta `C:\Windows\System32\Tasks` dá acesso negado sem elevação. O `schtasks` sem elevação mostrou só 13 tarefas fora de `\Microsoft\`, e nenhuma do EdgeUpdate ou do GoogleUpdater, que costumam existir. Confirmar com `fase2_a_leitura_admin.ps1`.
2. Prefetch, para saber se o Opera `--autostart` e o Medal abrem em todo logon.
3. Aplicar os itens `UbisoftTarefa` e `GooglePlayGames`.

## Para outras frentes (fora do meu escopo)
- **(b)** `AMDNoiseSuppression` no Run aponta para um exe que não existe. ScpToolkit Tray (15 MB) está na pasta Inicializar comum e a tarefa ScpUpdater falha. O serviço `HidCerberus.Srv` (BetterJoy) roda de `D:`, o HD que está falhando. Há tarefas da AMD StartCN, StartDVR e RyzenMasterSDK.
- **(f)** Serviços Tailscale, UrbanVPN, Radmin VPN e Parsec rodando; o Sunshine é automático, mas está parado. Há pastas do RustDesk dentro do cache do app ChatGPT (`LocalCache\Local\rustdesk`, com drivers).
- **(g)** MSMQ, NetTcp/NetPipe/NetMsmq Activator, XboxService e GameInputRedistService rodando.
