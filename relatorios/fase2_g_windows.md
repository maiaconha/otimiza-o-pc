# FASE 2, frente (g): Configurações do Windows (foco: desempenho)

Data: 2026-11-09. Tudo foi lido sem administrador e sem mudar nada. O PowerShell desta sessão está fora de pacote (GetCurrentPackageFullName = 15700), então o HKCU lido é o real.
Status: **leitura sem administrador concluída**. Os scripts `fase2_g_leitura_admin.ps1`, `fase2_g_aplicar.ps1` e `fase2_g_reverter.ps1` foram criados (UTF-8 com BOM, sintaxe conferida com o Parser, 0 erros) e **nenhum foi executado**. Falta rodar a parte que exige administrador.
Prioridade definida pela pessoa: desempenho, primeiro do Fortnite e depois do PC em geral. Privacidade e propaganda ficam numa linha no fim, porque aqui quase não gastam recursos.

---

## 1. Os 5 achados de maior impacto no desempenho

1. **Memória sem compressão.** O SysMain está **Desativado** (Start=4) e o processo "Memory Compression" não existe. Parado, o PC já usa 17,6 GB de memória comprometida para 12 GB de RAM; o excesso vai para o arquivo de paginação, num SSD com 16% de vida. No benchmark, as 2 maiores travadas (186 e 165 ms) bateram com picos de 47 mil páginas/s. Religar o SysMain e a compressão é a mudança desta frente com mais chance de reduzir travadas (seção 3).
2. **Plano de energia prende a CPU no máximo.** "Desempenho Máximo" (ativo) e "Alto desempenho" têm estado mínimo = 100% e boost "Agressivo". O "Equilibrado" deste PC foi alterado para mínimo de 80% (o padrão do Windows é 5%); o "AMD Ryzen Balanced" usa 90%. Nenhum plano proíbe o repouso dos núcleos (IDLEDISABLE=0). Então o C6 quase zerado (0,2%) vem provavelmente da BIOS e/ou do hipervisor, não do plano. A/B proposto na seção 2.
3. **Modo de Jogo desligado e gravação ligada sem a Game Bar.** AutoGameModeEnabled=0. GameDVR_Enabled=1, mas a Xbox Game Bar **não está instalada**. Resultado: **126 erros DCOM 10010** em 30 dias ("PresenceWriter da GameBar não se registrou"), 2 deles hoje às 13:48 e 13:51, ao abrir o Fortnite (seção 4).
4. **Agendamento de GPU por hardware não existe para esta placa.** dxdiag: `DriverSupportState:AlwaysOff`, `Block List: DISABLE_HWSCH`. Não há o que ligar, e não se deve forçar. Outro achado do dxdiag: as telas estão em **modo Clone** (monitor AOC por DisplayPort + tela SAMSUNG por HDMI). Vale testar o jogo com uma tela só (seção 4).
5. **A imagem X-Lite desligou coisas que pioram o desempenho com o tempo.** A **manutenção automática está desligada** (`MaintenanceDisabled=1`): a otimização e o TRIM agendados do SSD **nunca rodaram**. O **FontCache** está desativado (apps abrem mais devagar). O **aviso de pouco espaço** foi desligado (`NoLowDiskSpaceChecks=1`). E há 3 apps do ChatGPT instalados ao mesmo tempo (4,7 GB no `C:`, que está quase cheio).

---

## 2. Plano de energia (destaque)

### Leitura (`powercfg /qh <plano> SUB_PROCESSOR`, só leitura, valores na tomada)
| Configuração | Desempenho Máximo (ativo) | Alto desempenho | Equilibrado | AMD Ryzen Balanced |
|---|---|---|---|---|
| GUID | 6b4d2de9-36ab-49d9-930e-3bcfeb956228 | 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c | 381b4222-f694-41f0-9685-ff5bb260df2e | 9897998c-92de-4669-853f-b7cd3ecb2790 |
| Estado mínimo (PROCTHROTTLEMIN) | **100%** | **100%** | **80%** (padrão do Windows: 5%) | **90%** (padrão da AMD) |
| Estado máximo (PROCTHROTTLEMAX) | 100% | 100% | 100% | 100% |
| Modo de boost (PERFBOOSTMODE) | 2 (Agressivo) | 2 | 2 | 2 |
| Política de boost (PERFBOOSTPOL) | 100 | 100 | 60 | 60 |
| Preferência energia/desempenho (PERFEPP) | 0 | 0 | 25 | 25 |
| Desativar ociosidade (IDLEDISABLE) | 0 (repouso permitido) | 0 | 0 | 0 |
| Estado máximo de ociosidade (IDLESTATEMAX) | 0 (sem limite) | 0 | 0 | 0 |
| Núcleos mínimos sem estacionar (CPMINCORES) | 100% | 100% | 100% | 100% |
| Desligar disco após | nunca | 20 min | 20 min | 20 min |
| Desligar vídeo após | 15 min | 15 min | nunca (alterado) | nunca |
| PCIe ASPM | desligado | desligado | desligado | desligado |

O "Equilibrado" deste PC **foi alterado** (mínimo 80%, vídeo nunca desliga). "Desempenho Máximo" e "Alto desempenho" são iguais na parte da CPU; só muda o desligamento do disco.

### Por que a CPU fica fixa em 3,5 GHz parada e quase sem C6
1. **Clock alto: vem do plano.** Com mínimo 100%, o Windows pede sempre o estado de desempenho mais alto (P0, 3,2 GHz de base). Com boost agressivo, o Precision Boost leva todos os núcleos acordados a cerca de 3,4 a 3,5 GHz.
2. **C6 quase zero (0,2%): não vem do plano.** Os planos permitem o repouso (IDLEDISABLE=0 e IDLESTATEMAX=0 em todos). Num Ryzen, a economia parado vem do C6 (o núcleo dorme), não do clock baixo. Causas prováveis fora do plano:
   - **BIOS** (frente d): tensão fixa de 1,2 V com todos os núcleos em 3,5 GHz parece ajuste manual (multiplicador e tensão fixos). Também pode ser "Global C-State Control" desligado ou "Power Supply Idle Control" em "Typical".
   - **Hipervisor** (Hyper-V/VBS ativos): o repouso dos núcleos passa a ser gerido pelo hipervisor, o que pode reduzir ou esconder o C6 visto pelo HWiNFO. É hipótese; só um teste confirma.
   - **Carga de fundo**: 207 processos e 6,8% de CPU parado acordam os núcleos o tempo todo (frente a).
3. **Consequência**: 1,2 V constantes e 78 °C parado. No jogo, 95 °C o tempo todo e corte de clock para 2,9 GHz (cerca de 17% a menos).

### A/B proposto para o benchmark (nada aplicado)
Ordem: fazer **depois** que a frente d decidir sobre a BIOS. Com clock e tensão fixos na BIOS, os planos mudam pouco, e o A/B teria de ser refeito.

Procedimento para cada plano:
1. A **pessoa** ativa o plano com `powercfg /setactive <GUID>` (não precisa de administrador).
2. Esperar 2 minutos.
3. Medir 5 minutos parado com o HWiNFO: clock efetivo, residência C6, CPU PPT, Tctl e ventoinha.
4. Rodar 3 vezes o mesmo replay e trecho do benchmark "antes".

| Rodada | Plano | Mínimo | O que se espera |
|---|---|---|---|
| A (já medido) | Desempenho Máximo | 100% | 63,3 FPS, 1% low 33,6, 95 °C, 2,9 GHz no jogo |
| B | Alto desempenho | 100% | Quase igual ao A (CPU igual); pode ser pulado se faltar tempo |
| C | Equilibrado (como está) | 80% | Parado, o clock pode cair para o P-state intermediário (cerca de 2,8 GHz); no jogo, pouca diferença |
| D | AMD Ryzen Balanced | 90% | Feito para Ryzen de 1ª geração: clock alto, conta com o C6 para economizar parado |
| E (opcional, precisa de aprovação: cria um plano) | Cópia do Equilibrado com mínimo 5% (`powercfg /duplicatescheme` + ajuste) | 5% | Menor tensão e temperatura parado, se a BIOS deixar |

Regra de decisão: escolher o plano com **menor temperatura no jogo**, desde que o FPS médio e o 1% low fiquem dentro de ±5% do melhor resultado. Com a CPU em limite térmico, um plano mais frio pode até segurar clock mais alto.
Ganho esperado: no jogo, pequeno, porque o gargalo do FPS é a GPU (97%). Parado, pode ser de vários °C a menos, se o C6 funcionar.
Voltar ao atual: `powercfg /setactive 6b4d2de9-36ab-49d9-930e-3bcfeb956228`.

### Inicialização rápida e hibernação
- HiberbootEnabled = 0 (inicialização rápida **desligada**). HibernateEnabled = 0 (sem `hiberfil.sys`). A imagem mudou as duas (padrão: ligadas).
- `powercfg /a`: só existe Espera S3. A Suspensão Híbrida aparece como indisponível ("O hipervisor não dá suporte").
- Proposta: **deixar como está**. Isso poupa cerca de 4,8 GB no `C:` e dá boot limpo; custa só alguns segundos a mais de boot.

---

## 3. Memória: compressão e SysMain (destaque)

Estado lido:
- SysMain: Start=4 (**Desativado**), parado. A imagem mudou (padrão: Automático).
- Processo "Memory Compression": **ausente**. O `Get-MMAgent` exige administrador (pendente).
- `EnablePrefetcher = 3`, mas sem o SysMain o prefetch não funciona.
- Agora, parado: RAM disponível 3,4 GB de 12 GB; memória comprometida 17,6 GB (limite 30,6 GB); cache em espera 3,3 GB.
- No benchmark: RAM livre mínima cerca de 1 GB, média de 1.950 páginas/s e pico de 47 mil, SSD a 97% ocupado com latência de 185 ms nas 2 maiores travadas. Paginação fixa de 18 a 36 GB (o tamanho é com a frente c).

**Proposta** (decisão separada, fora do `fase2_g_aplicar.ps1`, exige administrador):
```
Set-Service -Name SysMain -StartupType Automatic
Start-Service -Name SysMain
Enable-MMAgent -MemoryCompression     # só se o Get-MMAgent mostrar MemoryCompression = False
# reiniciar o PC
```
Reverter: `Disable-MMAgent -MemoryCompression; Stop-Service SysMain; Set-Service SysMain -StartupType Disabled`
- **Ganho esperado**: parte das páginas que hoje vão para o SSD fica comprimida na RAM. Isso deve reduzir picos de paginação e as travadas de mais de 100 ms ligadas a eles, e também a gravação no SSD (hoje cerca de 19 GB/h). Os programas também devem abrir um pouco mais rápido, porque o prefetch volta. O FPS médio não deve mudar (o gargalo é a GPU).
- **Contrapartida**: um pouco de CPU para comprimir (normalmente menos de 1 a 3%, em rajadas) e algumas leituras de prefetch em segundo plano.
- **Risco**: baixo e reversível.
- **Como medir**: Pages/s, tamanho do processo "Memory Compression", GB/h gravados no `C:` e quadros acima de 100 ms no mesmo replay.
- Observação: a compressão ajuda, mas não substitui fechar programas pesados antes de jogar (Claude 2,8 GB, Opera 2,1 GB, Discord 1,1 GB: frente a).

### Serviços desativados que atrapalham o desempenho
Há 18 serviços desativados. Não proponho desativar nada. Dos desativados, só estes atrapalham:

| Serviço | Padrão do Windows | Efeito | Proposta |
|---|---|---|---|
| SysMain | Automático | Sem compressão de memória nem prefetch | **Religar** (acima) |
| FontCache (Windows Font Cache Service) | Automático | Cada programa monta o cache de fontes sozinho, e os apps abrem mais devagar | Religar (Automático), ganho pequeno |
| W32Time (Windows Time) | Manual (início por gatilho) | A hora não sincroniza; hora errada pode quebrar login, certificados e anti-cheat | Religar (Manual), junto com a frente f |

Os outros (DiagTrack, dmwappushservice, WerSvc, AppVClient, UevAgentService, shpamsvc, RemoteRegistry, RemoteAccess, ssh-agent, MsKeyboardFilter, DialogBlockingService, RpcLocator) não afetam o desempenho. Os ligados à segurança (webthreatdefsvc, webthreatdefusersvc, BDESVC) são da frente f e não devem ser mexidos aqui.

### Indexação (WSearch)
Automático, rodando, 12 MB de RAM agora. Proposta: **manter** (a pesquisa do Iniciar depende dele). O tamanho do índice sai com administrador; se for grande, reduzir as pastas indexadas em Configurações > Privacidade e segurança > Pesquisando no Windows.

---

## 4. Jogo: Modo de Jogo, gravação, agendamento de GPU (destaque)

| Item | Chave / valor lido | A imagem mudou? | Proposta |
|---|---|---|---|
| Modo de Jogo | `HKCU\Software\Microsoft\GameBar` AutoGameModeEnabled = 0, AllowAutoGameMode = 0 | **Sim** (padrão: ligado) | **Ligar** (=1) e medir sozinho |
| Gravação de jogos | `HKCU\System\GameConfigStore` GameDVR_Enabled = 1 | Não | **Desligar** (0) |
| Captura / gravar em segundo plano | `HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR` AppCaptureEnabled e HistoricalCaptureEnabled **não definidos** | — | Definir os dois = 0 |
| Política de gravação | `HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR` não existe | — | `AllowGameDVR=0` (política documentada "Windows Game Recording and Broadcasting") |
| Xbox Game Bar | Pacote Microsoft.XboxGamingOverlay **não instalado** | **Removido** | Nada. Por isso surgem os erros DCOM 10010 (126 em 30 dias, cerca de 4 por dia, ao abrir jogos) |
| Agendamento de GPU por hardware | dxdiag (`medicoes\dxdiag.txt`): `Hardware Scheduling: DriverSupportState:AlwaysOff Enabled:False`, `Block List: DISABLE_HWSCH`, WDDM 3.1; HwSchMode não definido | Não | **Nada.** O Windows não oferece a opção para a RX 570 (Polaris). Não forçar pelo registro |
| Otimizações para jogos em janela | `HKCU\Software\Microsoft\DirectX\UserGpuPreferences` sem `DirectXUserGlobalSettings` (vale o padrão) | Não | Nada para o Fortnite: no DirectX 12 ele já usa o modelo moderno de apresentação. Opcional para jogos antigos em janela: Configurações > Sistema > Tela > Gráficos |
| Preferência de GPU por app | Fortnite: `GpuPreference=2` (alto desempenho) | — | Nada: só há uma GPU real |
| Prioridades MMCSS | `...\Multimedia\SystemProfile` SystemResponsiveness = 1 (efetivo 10; padrão 20); tarefa "Games": Priority 6, Scheduling Category High, SFIO High (padrão: 2 / Medium / Normal) | **Sim** | Nada agora: o Fortnite não usa essa tarefa e não há evidência medida |
| Tela | dxdiag: `Display Topology: Clone`; AOC 1970W (DisplayPort) + SAMSUNG (HDMI), ambas 1366x768 a 59,79 Hz | — | Para a FASE 3: jogar com "Mostrar somente em 1" (Win+P) e medir. O espelhamento obriga a GPU a alimentar 2 saídas e pode atrapalhar a apresentação direta dos quadros |

Ganho estimado:
- **Modo de Jogo**: de 0 a 3% no 1% low, em teoria, porque o jogo ganha prioridade sobre os apps de fundo (Opera, Discord, Spotify, Claude) e o Windows Update não instala drivers nem reinicia durante a partida. Precisa ser medido **sozinho**, porque o benchmark "antes" foi com ele desligado. Para isso, o script tem a opção `-PularModoDeJogo`. Contrapartida: em alguns PCs ele piora gravação e streaming; aqui não há gravação.
- **Gravação desligada**: 0 FPS (a Game Bar nem está instalada). Esperado: os erros DCOM 10010 ao abrir jogos somem ou diminuem. Para conferir, contar os eventos depois.
- Risco: muito baixo e reversível.

---

## 5. Apps pré-instalados (a pessoa escolhe)

A imagem X-Lite já removeu quase todos os apps de fábrica (Fotos, Calculadora, Xbox, Xbox Game Bar, Clipchamp, Teams, Outlook, Widgets, Copilot e outros). O usuário tem 108 pacotes; a maioria é do sistema (não removível) ou biblioteca.

**Consumo de recursos agora**: os pacotes de sistema e da Microsoft quase não gastam nada. Gaming Services: 17 MB de RAM e 0 s de CPU. GameInput: 7 MB. Indexador: 12 MB. TextInputHost: 18 MB. O que pesa são apps da pessoa: ChatGPT (`OpenAI.Codex`, 13 processos, 296 MB), WhatsApp Beta (118 MB) e Claude (1,5 GB nesta medição). O ganho de remover pacotes, portanto, é principalmente de **disco**. A lista de pacotes provisionados (para novos usuários) só sai com administrador.

### Podem ser removidos com segurança, se não forem usados (Remove-AppxPackage, só do usuário)
| Pacote | Nome | Tamanho | Observação |
|---|---|---|---|
| OpenAI.CodexBeta | ChatGPT (Beta) | 1.901 MB | Duplicado; instalado em 22/09; não está rodando |
| OpenAI.ChatGPT-Desktop | ChatGPT Classic | 349 MB | Duplicado; instalado em 23/09; não está rodando |
| MICROSOFT.MINECRAFTUWP + Microsoft.4297127D64EC6 | Minecraft for Windows + Launcher | 1.890 MB | Só se ninguém joga Minecraft |
| UnityTechnologies.UnityHub | Unity Hub | 595 MB | Só se não desenvolve com Unity |
| AppleInc.iTunes | iTunes | 490 MB | Só se não usa iPhone/iPod |
| Microsoft.Edge.GameAssist | Edge Game Assist | 2 MB | Não funciona sem a Game Bar |
| Microsoft.Ink.Handwriting.* (pt-BR) | Escrita à mão | < 1 MB | Só serve para caneta |

Os 2 ChatGPT duplicados somam **2,25 GB** no `C:`. Se o Minecraft, o Unity Hub e o iTunes também não forem usados, chega a cerca de **5,1 GB**.

### Depende do uso
- **Microsoft.GamingServices** (239 MB, 2 serviços automáticos, 17 MB de RAM): necessário para o Minecraft da Loja, Game Pass e jogos da Xbox no PC. O Fortnite (Epic) **não** precisa dele. Se o Minecraft sair e não houver Game Pass, pode sair também.
- WhatsApp Beta e Telegram Desktop: uso pessoal.

### NÃO remover
Microsoft Store, StorePurchaseApp, App Installer (winget), Winget.Source, todas as VCLibs, UI.Xaml, NET.Native, WindowsAppRuntime (1.6, 1.8, 2, Main.2, Singleton), DirectXRuntime, **LanguageExperiencePack pt-BR** (o idioma do Windows), SecHealthUI (Segurança do Windows), Microsoft Edge, AMD Radeon Software (`AdvancedMicroDevicesInc-RSXCM`, parte do driver), **Claude** (este app), Ferramenta de Captura (ScreenSketch, usada no Win+Shift+S), os codecs (AV1, HEVC, VP9, MPEG2, WebMedia, HEIF, WebP, Raw: pequenos e necessários para vídeos e fotos), as extensões de menu (Mp3tag, TreeSize, WinRAR: saem com o próprio programa) e todos os pacotes com NonRemovable=True.

Como remover depois da escolha (sem administrador, só do próprio usuário), por exemplo:
`Get-AppxPackage -Name OpenAI.CodexBeta | Remove-AppxPackage`

---

## 6. Hyper-V e VBS (só relato; decisão da pessoa)
Estado lido:
- Hipervisor presente (`HypervisorPresent = True`). Processo "Secure System" rodando. `DeviceGuard\Scenarios\KeyGuard\Status`: IsSecureKernelRunning = 1, KeyGuardEnabled = 1, CredGuardEnabled = 0. Integridade de memória desligada.
- Serviços: vmms (Automático, rodando), vmcompute, HvHost, hns e nvagent rodando. Adaptador "vEthernet (Default Switch)" presente.
- Uso: **nada rodando agora**. Não há WSL instalado, nem Docker, nem Sandbox, nem processos vmmem/vmwp. Há sinais de **emuladores Android** usados antes: `D:\LDPlayer\LDPlayer9`, mais registros de GPU do LDPlayer 14 e do Google Play Games Developer Emulator (pastas já removidas). As VMs do Hyper-V e os recursos opcionais saem no script de administrador.

Custo e benefício:
- Custo do hipervisor em jogos: em geral de 0 a 5%, mais visível em travadas do que no FPS médio. A Microsoft, no artigo "Options to optimize gaming performance in Windows 11", sugere desligar a Integridade de memória e a Plataforma de Máquina Virtual quando o foco é jogo. Aqui a GPU está a 97%, então o ganho em FPS médio tende a ser pequeno. O Hyper-V também pode ser uma das causas do C6 quase zerado (seção 2).
- Atenção: a VBS (Secure Kernel/KeyGuard) também usa o hipervisor. Sem teste, não dá para saber se, desligando o Hyper-V, (a) o hipervisor continua por causa da VBS, e o ganho fica perto de zero, ou (b) o hipervisor some e a VBS para junto, o que reduz a proteção. A VBS é intocável pela regra; por isso a decisão e a execução são da pessoa.
- Benefício de manter: emuladores Android modernos e qualquer VM futura.

Comandos para a **pessoa** rodar, se quiser (PowerShell como administrador; o Claude não executa):
```
# ver o estado
Get-WindowsOptionalFeature -Online | Where-Object { $_.FeatureName -match 'Hyper-V|VirtualMachinePlatform|HypervisorPlatform|Containers|Subsystem-Linux' } | Format-Table FeatureName, State
# desligar o Hyper-V (reiniciar depois)
Disable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -NoRestart
# voltar
Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All -All -NoRestart
```
Antes: liberar espaço no `C:` e criar o ponto de restauração. Depois: conferir se o processo "Secure System" ainda existe, medir de novo parado (C6, temperatura) e no jogo.

---

## 7. Outras mudanças da imagem X-Lite que afetam o desempenho
- `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance` **MaintenanceDisabled = 1**: manutenção automática desligada. A tarefa `\Microsoft\Windows\Defrag\ScheduledDefrag` (otimização e TRIM do SSD) **nunca rodou** (última execução "30/11/1999", ou seja, nunca). Sem TRIM periódico, um SSD quase cheio e gasto grava mais devagar. Repasse para a **frente c** (rodar "Otimizar unidades" e decidir sobre a manutenção).
- `HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer` **NoLowDiskSpaceChecks = 1**: o aviso de pouco espaço foi desligado. É por isso que o `C:` chegou a 1,8% livre sem alerta (frente c).
- `HKCU\Control Panel\Desktop` AutoEndTasks = 1, WaitToKillAppTimeout = 2500, HungAppTimeout = 2500: no desligamento, os apps são fechados à força depois de 2,5 s (risco de perder trabalho não salvo; não muda o desempenho).
- `HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications` GlobalUserDisabled = 1: apps da Loja não rodam em segundo plano. Isso economiza recursos, mas WhatsApp e Telegram da Loja podem não avisar mensagens com o app fechado (frente a).

## 8. Efeitos visuais e transparência (impacto pequeno)
`VisualFXSetting = 3` (personalizado pela imagem): animações já desligadas (MinAnimate=0, TaskbarAnimations=0, EnableAeroPeek=0, MenuShowDelay=0). Só a transparência está ligada (`EnableTransparency = 1`). No Fortnite em tela cheia, o ganho é ~0. Opcional: desligar a transparência em Configurações > Personalização > Cores.

## 9. Segurança alterada pela imagem (só relato, para a frente f; nada a fazer aqui)
`FeatureSettingsOverride = 3` e `FeatureSettingsOverrideMask = 3` (mitigações Spectre v2/Meltdown desligadas: é um dos "mitos proibidos", e a imagem já veio assim), `CI\Config VulnerableDriverBlocklistEnable = 0`, política `EnableSmartScreen = 0`, `Lsa RunAsPPL = 0`, serviços webthreatdefsvc e WerSvc desativados.

---

## 10. O que precisa de administrador
Script **somente leitura**, ainda não executado: `C:\OtimizacaoPC\scripts\fase2_g_leitura_admin.ps1`. Ele lê:
- `Get-MMAgent` (compressão de memória) e o tipo de início dos serviços SysMain, FontCache, W32Time e WerSvc;
- pacotes provisionados (`Get-AppxProvisionedPackage -Online`) e pacotes de todos os usuários;
- recursos opcionais (Hyper-V, Plataforma de Máquina Virtual, Plataforma do Hipervisor, WSL, Sandbox, Containers, Recall) e VMs do Hyper-V;
- `bcdedit /enum {current}` (só leitura: hypervisorlaunchtype e se a imagem mexeu em useplatformclock/disabledynamictick);
- pasta Prefetch, tamanho do índice de pesquisa, `powercfg /requests` e estado do TRIM (informação para a frente c).

Execução (pela pessoa; clicar "Sim" no UAC):
`Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_g_leitura_admin.ps1"'`
O resultado vai para `logs\fase2_g_leitura_admin_<data>.log` (termina com FIM OK ou FIM ERRO).

## 11. Scripts de aplicação e reversão (não executados)
- `C:\OtimizacaoPC\scripts\fase2_g_aplicar.ps1 [-DryRun] [-PularModoDeJogo] [-IncluirPrivacidade]`
- `C:\OtimizacaoPC\scripts\fase2_g_reverter.ps1 [-DryRun] [-Manifesto <caminho>]`

O que o script de aplicação faz:
- Exige administrador (por causa das políticas em HKLM). Com `-DryRun`, só mostra o que faria.
- Aborta antes de gravar no HKCU se GetCurrentPackageFullName for diferente de 15700, ou se o PowerShell elevado não for do mesmo usuário que está logado.
- Faz `reg export` de cada chave em `backups\g\<data>\` e grava o estado anterior de cada valor em `estado_antes.json`, que o reverter usa.
- Grava só o que estiver diferente.

**Padrão (desempenho):**
| # | Chave | Valor | Para quê |
|---|---|---|---|
| 1-2 | HKCU\Software\Microsoft\GameBar | AutoGameModeEnabled=1, AllowAutoGameMode=1 | Modo de Jogo ligado (pula com `-PularModoDeJogo`) |
| 3 | HKCU\System\GameConfigStore | GameDVR_Enabled=0 | Gravação de jogos desligada |
| 4-5 | HKCU\Software\Microsoft\Windows\CurrentVersion\GameDVR | AppCaptureEnabled=0, HistoricalCaptureEnabled=0 | Captura e gravação em segundo plano desligadas |
| 6 | HKLM\SOFTWARE\Policies\Microsoft\Windows\GameDVR | AllowGameDVR=0 | Política documentada de gravação |

**Só com `-IncluirPrivacidade`** (ganho de desempenho ~0; incluído porque estava no pedido original):
| # | Chave | Valor |
|---|---|---|
| 7 | HKCU\...\ContentDeliveryManager | SubscribedContent-338389Enabled=0 (dicas nas notificações) |
| 8-9 | HKCU\...\Explorer\Advanced | Start_IrisRecommendations=0, Start_AccountNotifications=0 (recomendações no Iniciar) |
| 10 | HKLM\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo | DisabledByGroupPolicy=1 |
| 11 | HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search | EnableDynamicContentInWSB=0 (destaques da pesquisa) |
| 12 | HKLM\SOFTWARE\Policies\Microsoft\Dsh | AllowNewsAndInterests=0 (Widgets; já está, só confere) |
| 13 | HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot | TurnOffWindowsCopilot=1 |
| 14-15 | HKCU e HKLM \Software\Policies\Microsoft\Windows\WindowsAI | DisableAIDataAnalysis=1 (Recall) |
| 16 | HKCU\Software\Policies\Microsoft\Windows\WindowsAI | DisableClickToDo=1 |
| 17 | HKLM\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization | DODownloadMode=0 (só HTTP, sem enviar a outros PCs; o Windows Update continua) |

Fora dos scripts, de propósito: plano de energia (A/B), remoção de apps (a pessoa escolhe), SysMain e compressão de memória, outros serviços, telemetria, Hyper-V, MMCSS e manutenção automática.
Depois de aplicar: sair da conta e entrar de novo (ou reiniciar). Para medir o Modo de Jogo separado, aplicar primeiro com `-PularModoDeJogo`, fazer o benchmark e depois rodar sem a opção.

---

## 12. Privacidade, propaganda, widgets, Copilot e telemetria (uma linha, como pedido)
Nada disso gasta recurso relevante neste PC. A imagem já desligou o DiagTrack, o ID de publicidade, quase todas as sugestões e os Widgets (pacote removido e política `AllowNewsAndInterests=0`). O Copilot não existe (`IsCopilotAvailable=0`). O Recall não roda (PC sem NPU). A Otimização de Entrega já está "CdnOnly" (0 bytes enviados no mês; DoSvc com 4,5 MB e 0% de CPU). Restam ligados só "dicas nas notificações" (338389=1) e "recomendações no Iniciar" (valor ausente = ligado); os dois são cosméticos. A telemetria está em "opcional" (AllowTelemetry=3), mas sem efeito prático com o DiagTrack desativado; o PC está no canal Canary do Insider, que exige esse nível (decisão da frente f). A única exceção que gasta recurso é a tarefa "Microsoft Compatibility Appraiser" (rodou hoje às 11:28), que costuma causar picos de CPU e disco por alguns minutos; só observar, não desativar.
