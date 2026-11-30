# FASE 2 (b): software da placa-mãe, periféricos e drivers utilitários

Status: **final**. Tudo foi lido em modo somente leitura em 2026-11-09 (boot às 11:19:35), sem nada elevado e sem mudar nada no sistema. Nenhum script foi executado.
Prioridade pedida: desempenho, Fortnite primeiro. Por isso os itens estão em ordem de impacto medido em RAM, CPU, kernel e travadas. O que não muda desempenho está só no fim, uma linha por item.

## Resumo
- Não há software de ASRock, MSI, RGB, Logitech ou Razer, nem drivers famosos por problema (WinRing0, AsrDrv, RTCore64, GLCKIO2, inpoutx64).
- O maior peso do meu escopo é o **Riot Vanguard** (anti-cheat do League of Legends): **104 MB de kernel** sempre carregados (34% de todos os 309 MB de drivers carregados) e é o **único filtro de arquivos de terceiros** do PC, ou seja, toda leitura e gravação de arquivo passa por ele.
- Em segundo lugar, o **Medal** gravando durante as partidas (não estava aberto no benchmark "antes"; a VRAM já está quase cheia).
- O resto (ScpToolkit, HidCerberus, Parsec, Sunshine) soma uns **72 MB de RAM** e quase zero de CPU.
- Os drivers e programas do meu escopo **não explicam** o kernel de 22 a 27% no Fortnite: a parte de DPC (onde drivers de dispositivo aparecem) foi só 1,6 a 1,7%.

## Achados em ordem de impacto no desempenho

### 1. Riot Vanguard (vgk): 104 MB no kernel e filtro em toda E/S de arquivo
Evidência
- Driver `C:\Program Files\Riot Vanguard\vgk.sys` 1.19.1 (01/10/2026), assinatura válida "Riot Games", início "System" (carrega no boot, antes do logon), rodando o tempo todo, inclusive no Fortnite.
- Tamanho carregado no kernel: **106.440 KB** (lido com NtQuerySystemInformation). Todos os 234 módulos de kernel somam 309 MB; o vgk sozinho é 34% disso. O segundo maior de terceiros é o filtro Bluetooth Realtek, com 848 KB.
- Registrado como **minifiltro de sistema de arquivos** (altitude 138080). É o único de terceiros; todos os outros 24 são da Microsoft. Cada abertura e leitura de arquivo do Fortnite (que lê muito do SSD) passa por ele.
- Bandeja `vgtray.exe`: 9,5 MB de RAM em uso, 25,8 MB privados, 7,6 s de CPU em 3 h. Serviço `vgc` manual.
- Contador agora (sem jogo): pool não paginado 375 MB; código de driver paginável 99 MB (45 MB na RAM).
- Necessário para League of Legends e TFT, que estão instalados.

Ação proposta (decisão da pessoa, **sem script**, porque é anti-cheat): teste A/B.
1. Desinstalar pelo desinstalador oficial: `C:\Program Files\Riot Vanguard\uninstall.exe` (ou Configurações > Aplicativos > Riot Vanguard). Reiniciar.
2. Repetir o mesmo benchmark do Fortnite e comparar kernel, 1% low e RAM livre.
3. Se a pessoa quiser jogar LoL/TFT de novo, o Riot Client reinstala o Vanguard e pede reinício.

Ganho estimado: até cerca de 100 a 130 MB de RAM livre no jogo (o quanto fica fixo na RAM só se confirma como administrador). Efeito em kernel e travadas: **não medido**; só o teste A/B mostra. Em um jogo com RAM livre mínima de cerca de 1 GB e travadas maiores coincidindo com paginação de 47 mil páginas/s, cada 100 MB conta.
Contrapartida: para jogar LoL/TFT precisa reinstalar e reiniciar.
Risco: baixo para o Fortnite e para o Windows. Não mexe no Easy Anti-Cheat.

### 2. Medal gravando durante o Fortnite
Evidência
- O log `%APPDATA%\Medal\.logs\discord-rpc.log` mostra "Clipping Fortnite" em 13 sessões, de 03/10 a 04/11/2026.
- Abre no logon (`launchAutomatically=true`, HKCU Run `Medal`). Hoje abriu às 11:20:23 e o gravador fechou às 11:20:43. **Não estava aberto no benchmark "antes"**: numa partida real com o Medal gravando, o custo dele se soma ao que foi medido.
- O Medal injeta overlay no jogo (`overlayInjectedModeEnabled=true`) e grava continuamente o "replay" para salvar clipes.
- No benchmark a VRAM já estava em **3,7 de 4 GB** e a GPU em 97%. A captura usa VRAM e GPU; com a VRAM no limite, o risco é o driver mandar texturas para a RAM e causar travadas.
- Biblioteca de clipes em `D:\medal2`: **9,75 GB** (213 arquivos), no HD com aviso SMART e só 7 GB livres. Mais 54 MB em `C:\Users\Admin\Videos\Medal` e 1,3 GB em `D:\Medal`.

Ação proposta (dentro do próprio Medal, sem script): desligar "abrir com o Windows" e a gravação automática do Fortnite; abrir o Medal só quando quiser gravar. Se for manter, mudar a pasta de clipes para fora do D:. A abertura no logon também está no relatório da frente (a).
Ganho estimado: não medido. Para medir: uma rodada extra do benchmark com o Medal gravando, comparando FPS, 1% low e VRAM.
Contrapartida: sem clipes automáticos das jogadas.
Risco: nenhum para o sistema.

### 3. Programas de controle e acesso remoto parados no fundo: cerca de 72 MB de RAM
| Item | Medido agora | De onde abre | Uso real |
|---|---|---|---|
| ScpToolkit (`ScpTrayApp.exe`) | 15 MB em uso, **46,5 MB privados**, 5,9 s de CPU em 3 h | Atalho na pasta Inicializar comum | Nenhum DualShock 3 conectado. O serviço `Ds3Service` nunca funcionou (falta o driver `ScpVBus`) |
| Tarefa `\ScpUpdater` | Roda todo dia às 11:00 (`ScpUpdater.exe /silent`); último resultado 0x800710E0 (falhou) | Agendador | Procura atualização de um projeto abandonado em 2016 |
| `HidCerberus.Srv` | 5,8 MB em uso, **23,5 MB privados**, 1,9 s de CPU | Serviço automático, LocalSystem, `.exe` no D: e sem assinatura | O driver `HidGuardian` dele **não está carregado** e o BetterJoy está com `UseHIDG=false`: o serviço roda à toa |
| Parsec (`pservice.exe` + driver `parsecvusba`) | 1,5 MB em uso, 1,9 MB privados; driver de 280 KB no kernel | Serviço automático | Último uso em 13/08/2026 (`%APPDATA%\Parsec\log.txt`). O app já não abre no logon |
| Sunshine (`SunshineService`) | Liga em todo boot, testa os codificadores de vídeo da GPU por cerca de 25 s (com erros de AMF) e fica na bandeja | Serviço automático | Nos 6 últimos boots foi fechado pela bandeja sem nenhuma conexão de cliente |

Ação proposta: script `scripts\fase2_b_aplicar.ps1` (ver tabela de ações).
Ganho estimado: cerca de 70 MB de RAM privada a menos (0,6% dos 12 GB), menos trabalho no boot e um serviço SYSTEM a menos. CPU no jogo: quase zero.
Contrapartida: perde o uso desses programas (todos sem uso recente).
Risco: baixo (detalhes na tabela).

### 4. HWiNFO durante as medições (ferramenta deste projeto)
- Driver `HWiNFO_214` carregado de `%LOCALAPPDATA%\Temp\HWiNFO_x64_214.sys` (assinatura WHQL válida).
- `HWiNFO64.exe`: 173 s de kernel e 258 s de usuário até agora (0,12% da CPU total), 68 MB privados.
- Estava gravando durante o benchmark "antes". Ação: no "depois", manter o HWiNFO igual (mesmo intervalo de leitura e mesmos sensores) para a comparação ser justa, e fechá-lo quando não estiver medindo.

### 5. Ryzen Master SDK (sensores da CPU para o AMD Software)
- Driver `AMDRyzenMasterDriverV20` (`C:\Windows\System32\AMDRyzenMasterDriver.sys`, 52 KB no kernel) e `CPUMetricsServer.exe` aberto pela tarefa `\AMDRyzenMasterSDKTask` no logon: 5,7 s de CPU desde 11:20 e 3 MB privados.
- Peso medido desprezível. Ação: manter (serve para ver a temperatura da CPU no Adrenalin, útil por causa do calor de 95 °C).

## Kernel alto no jogo (22 a 27%): o que os números mostram
- Benchmark "antes": tempo privilegiado total 21,4 / 27,3 / 22,9%, mas **DPC só 1,6 a 1,7%**. Drivers de dispositivo, de controle e de periféricos pesam em DPC/interrupção, e isso está baixo.
- Rodada 2: o Fortnite usou 47,7% da CPU total (572,9% de 1.200%), para 69,5% de CPU total. Quer dizer que **cerca de 22% da CPU foi usada fora do processo do Fortnite** durante o teste.
- Kernel acumulado desde o boot (3,3 h): processo System 3.633 s (2,6% da CPU total). Itens do meu escopo: atieclxx 206 s (frente e), HWiNFO 173 s, GameInput 44 s; cada um 0,15% ou menos.
- WMI-Activity (1.547 entradas, de 04/11 a 09/11): nenhum cliente de fabricante, de RGB ou de controle. Os erros vêm de codex, ChatGPT, Spotify, Opera, svchost e `cncmd.exe` da AMD (frente e).
- Hipóteses que cabem no meu escopo:
  1. **vgk como filtro de arquivos**: o Fortnite lê muitos arquivos durante a partida e cada operação passa pelo filtro do Vanguard. Sinal: é o único filtro de terceiros. Teste: A/B do item 1.
  2. **Medal** quando grava (captura e overlay injetado). Não afetou o "antes", afeta partidas reais.
  3. Drivers de controle (ViGEmBus, HidGuardian, Parsec USB): improvável; o HidGuardian nem está carregado e o DPC está baixo.
- Sugestão de medição barata (sem xperf/WPR) para o "depois" ou para uma rodada extra: incluir `\Process(*)\% Privileged Time` e `\Process(*)\% Processor Time` de todos os processos, uma amostra a cada 2 s. Assim dá para ver quem usa os 22% fora do Fortnite.

## Ações propostas
| Item no script | O que faz | Ganho | Contrapartida | Risco |
|---|---|---|---|---|
| `ScpToolkit` | Backup; muda `Ds3Service` para Desativado; desinstala o ScpToolkit pelo MSI oficial (`msiexec /x {1EA84ED4-28D4-4836-BF8B-0E31BF1704C5}`); confere se a tarefa `ScpUpdater` e o atalho sumiram | 46,5 MB privados; acaba o erro 7003 em todo boot e a tarefa diária | Perde o ScpToolkit (sem uso; para DualShock 3 o substituto atual é o DsHidMini) | Baixo. Se o MSI falhar, o `Ds3Service` já fica desativado |
| `HidCerberus` | Backup; muda `HidCerberus.Srv` para Desativado e para o serviço | 23,5 MB privados; um serviço SYSTEM sem assinatura a menos | Nenhuma (o BetterJoy está com `UseHIDG=false`) | Muito baixo: o driver HidGuardian já não carrega |
| `Parsec` | Backup; abre os 3 desinstaladores oficiais (Parsec, Parsec Virtual Display Driver, Parsec Virtual USB Adapter Driver), um de cada vez, e espera cada um terminar | Cerca de 2 MB e um driver no kernel a menos; somem a 2ª "placa de vídeo" virtual e os 53 erros de boot | Perde o Parsec (sem uso desde 13/08) | Baixo. Pode pedir reinício |
| `SunshineManual` | Backup; muda `SunshineService` de Automático para Manual | Tira o teste de codificadores da GPU do boot | Para usar o Sunshine, abrir pelo menu Iniciar | Muito baixo |
| `HidGuardianCompleto` (opcional, fora do padrão) | Roda os passos do desinstalador oficial do BetterJoy (`HidCerberus.Srv.exe uninstall`, `devcon remove Root\HidGuardian`, `devcon classfilter HIDClass upper !HidGuardian`) | Desempenho: nenhum. Tira um filtro abandonado da classe de teclado/mouse/controle | Nenhuma | Médio: mexe na classe HID e usa arquivos do D: (HD com defeito). Só com ponto de restauração |
| Vanguard (sem script) | Teste A/B com o desinstalador oficial | Até 100 a 130 MB de RAM; kernel a medir | LoL/TFT exigem reinstalar | Baixo |
| Medal (sem script) | Desligar abertura automática e gravação no próprio Medal | A medir | Sem clipes automáticos | Nenhum |

O padrão do script (sem `-Itens`) é `ScpToolkit`, `HidCerberus`, `Parsec`, `SunshineManual`. Antes de aplicar: ponto de restauração da FASE 4 (o C: precisa de espaço livre antes).

## Precisa de administrador para confirmar
Script só de leitura, não executado: `scripts\fase2_b_leitura_admin.ps1`.
- `fltmc filters` e `fltmc instances`: confirmar em quais volumes o vgk está preso como filtro e em que altitude.
- `pnputil /enum-drivers` e `pnputil /enum-devices /problem`: pacotes de driver de terceiros guardados (HidGuardian `oem25.inf`, Parsec, ViGEm, Apple) e dispositivos com problema.
- Trechos de `C:\Windows\INF\setupapi.dev.log` sobre HidGuardian, ScpVBus, Parsec e ViGEm: por que o HidGuardian não carrega e por que o ScpVBus nunca foi instalado.
- Quanto do vgk fica fixo na RAM: não há ferramenta nativa sem download (RAMMap/poolmon), então fica como estimativa.

## Sem efeito de desempenho (uma linha cada)
- HidGuardian: filtro na classe HID com driver de 2020 que não carrega; serviço `HidCerberus.Srv` sem assinatura no D:, em pasta onde qualquer usuário pode gravar (risco de segurança).
- `Ds3Service`: 35 erros 7003 em 30 dias (resolvido pelo item `ScpToolkit`).
- Parsec Virtual Display: erro 219 `0xC0000365` em todo boot, 53 em 30 dias (resolvido pelo item `Parsec`).
- ViGEm Bus instalado duas vezes (1.17.333 e 1.22.0); um dos dois barramentos está desativado (código 22). Usado pelo BetterJoy e pelo Sunshine. Deixar como está.
- Ryzen Master SDK: driver versão de arquivo 2.0.0.0; há uma falha pública para versões "antes da 2.2.0.0" (CVE-2020-12928), sem confirmação de que se aplica a este arquivo.
- Lista de bloqueio de drivers vulneráveis da Microsoft desligada nesta imagem (`CI\Config\VulnerableDriverBlocklistEnable=0`). É ajuste de segurança: só informo.
- Apple (`AppleKmdfFilter`, `AppleLowerFilter`, `AppleSSD`, do Windows Update em 24/10, usados pelo iloader/3uTools): parados, só carregam com iPhone conectado.
- TP-Link UB5A Bluetooth (`RtkBtFilter`, 848 KB), Steam Streaming Speakers, Radmin e Tailscale (frente f): drivers de dispositivo ou de rede, fora do meu escopo.
- BIOS: **não há tabela ACPI WPBT** (21 tabelas lidas) nem `wpbbin.exe`. A BIOS P10.08 desta placa não instala programas no Windows. A opção "Auto Driver Installer" da ASRock aparece em placas mais novas (B560, AM5); não achei registro dela em placas A320. Se aparecer depois de atualizar a BIOS, procurar no menu "Tool" e deixar em "Disabled".
- Nenhum programa da ASRock ou da MSI e nenhum `AsrDrv*`, `WinRing0`, `RTCore64`, `GLCKIO2`, `inpoutx64`, `NTIOLib` ou `MsIo` (busca por .sys em `C:\Windows`, `Program Files`, `ProgramData` e `AppData`; o D: não foi varrido inteiro para poupar o HD).
- Chave vazia `Services\Apple Mobile Device Service` (só `Parameters`): resto inofensivo.

## Fronteiras com outras frentes
- Frente (a): abertura do Medal e do Vanguard no logon, `LDPlayerENSvr` órfão e Google Play Games Services (não incluí no meu script para não mexer duas vezes no mesmo item).
- Frente (e): `atieclxx.exe` (540 s de kernel até as 17 h), tarefas `StartCN`, `StartDVR`, `StartCNHealth`, `AMDInstallLauncher`, `AMDLinkUpdate` e o `cncmd.exe`.
- GameInput e Xbox Service (Microsoft, assinados): cerca de 91 s de CPU em 3 h, quase tudo em kernel; são da Microsoft, ficam como estão.
