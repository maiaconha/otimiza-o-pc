# Otimização do PC (Windows + Fortnite)

Objetivo (reforçado pela pessoa): o único foco é desempenho, do Fortnite em primeiro lugar e do PC em geral. Ordene tudo pelo impacto medido em FPS, travadas, CPU, RAM e disco; o que não afeta desempenho vira uma linha no fim. Fale em português simples, mostre números reais e só aplique o que a pessoa aprovar. Retome sempre a partir de `PROGRESSO.md`.

Estrutura: `scripts\`, `backups\`, `logs\`, `medicoes\`.

## Regras inegociáveis
1. Diagnóstico sempre só leitura. Nenhuma mudança sem aprovação de uma lista clara.
2. Antes de aplicar: ponto de restauração, backup do estado anterior (reg export, início dos serviços, tarefas, Fortnite, Adrenalin) e script de reversão.
3. Não mexer em: Defender/antivírus, firewall, UAC, SmartScreen, VBS/Integridade de memória, Windows Update (não desativar), certificados, BitLocker, Set-ExecutionPolicy. Se algo exigir isso: explicar custo e benefício, passar o comando, e a pessoa executa.
4. Nunca apagar de forma definitiva. Arquivos vão para a Lixeira, conferindo a entrada `$I` em `C:\$Recycle.Bin\<SID>`. Caches regeneráveis só pelas ferramentas oficiais. Nada de dentro do OneDrive vai para a Lixeira.
5. Nada de scripts "milagrosos" (debloaters, pacotes de FPS, otimizadores de rede, limpadores de registro ou RAM). Pode ler como referência e aplicar só a parte segura por meios oficiais.
6. Downloads só de origem oficial. Antes: nome, origem e tamanho. Depois: SHA-256 publicado (se houver) e assinatura digital.
7. Anti-cheat (EAC e BattlEye): não tocar em serviços, drivers ou pastas. Não modificar arquivos do jogo. Nada de injeção, leitura de memória, hook, IFEO ou prioridade forçada. Medição só passiva (PresentMon console, ETW). Reparo só pelo "Verificar" da Epic.
8. Mitos proibidos: desligar paginação, bcdedit (useplatformclock, disabledynamictick, HPET), desligar mitigações Spectre/Meltdown, "timer resolution", desativar serviços em massa, tweaks de TCP/Nagle, .ini somente leitura, overclock automático. Fora disso, só com evidência medida e decisão da pessoa.
9. Medir antes e depois de cada etapa. Parado: CPU total, kernel, RAM livre, processos, disco livre, temperatura. No jogo: FPS médio, 1% low, frametime, CPU por thread, GPU, VRAM, temperaturas.

## Limite do Claude
Mudanças de configuração do sistema (registro, serviços, plano de energia, políticas, BIOS): o Claude prepara o script com backup, `-DryRun` e reversão, e a pessoa executa e clica "Sim" no UAC. O Claude lê o log e confere. Credenciais nunca são digitadas pelo Claude.

## Armadilhas técnicas
- Pedir permissão para cada comando que muda algo e dizer por quê. Nunca pedir para desligar as confirmações na sessão inteira.
- Scripts elevados: `Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "<script>"'`. Todo script grava em `logs\` com Start-Transcript e termina com `FIM OK` ou `FIM ERRO`. Instaladores silenciosos com log. Instalador travado: ler o texto das janelas (EnumWindows/GetWindowText).
- Usar a ferramenta PowerShell ou um `.ps1`. No Git Bash, `$` e parâmetros com barra (`/s`) quebram.
- App MSIX: conferir `GetCurrentPackageFullName` (15700 = fora de pacote). Dentro do pacote, HKCU cai numa cópia virtual: conferir o real via WMI StdRegProv (`root/default`). Script que grava no registro aborta se estiver dentro do pacote. HKLM, serviços, tarefas e powercfg não são afetados.
- Salvar todo `.ps1` em UTF-8 COM BOM. Scripts elevados rodam no PowerShell 5.1.
- Contadores NESTE PC (medido): quase todos em inglês (`\Processor(_Total)\% Processor Time`, `\Memory\Available MBytes`, `\PhysicalDisk(*)\% Idle Time`, `\Process(*)\% Processor Time`, `\GPU Engine(*)\Utilization Percentage`). Só `\Informações do Processador(_Total)\...` está em português.
- WMI NESTE PC (medido): faltam classes `StdRegProv`, `WmiMonitorID`, `MSFT_PhysicalDisk`, `MSFT_NetAdapter` e o namespace DeviceGuard. Por isso `Get-Disk`, `Get-Volume`, `Get-PhysicalDisk` e `Get-NetAdapter` falham. Usar `Win32_DiskDrive`, `Win32_LogicalDisk`, .NET e registro. Fora de pacote, ler HKCU direto.
- PowerShell 5.1: `ConvertTo-Json -InputObject @(lista)` quebra (usar `.ToArray()`); `Sort-Object -Unique` com scriptblock deduplica pela chave; `$args` é reservado; `Test-Path x -or ...` precisa de parênteses; `-match 'FIM'` casa com "fim" (usar `-cmatch`); com `$ErrorActionPreference='Stop'`, `reg.exe ... 2>&1` vira exceção até no sucesso (usar `2>$null` e conferir `$LASTEXITCODE`); se o programa nativo escrever no stderr (ex.: `reg export` de chave inexistente), vira exceção mesmo com `2>$null`: rodar nativos com `$ErrorActionPreference='Continue'`.
- HWiNFO 8.34 neste PC: o log por linha de comando (`-l`) não gerou arquivo. Iniciar pelo botão "Início do registro". Ler o CSV só com `scripts\ler_hwinfo.ps1`, que corrige nomes de sensor com vírgula.
- Temperatura: WMI não serve em desktop. Usar Ryzen Master ou HWiNFO (com aprovação) e métricas do Adrenalin. Nunca ferramentas com driver WinRing0.
- Consultas WMI e contadores custam CPU. Medir parado e, no jogo, no máximo uma amostra a cada 2 segundos.

## Método
Respostas da pessoa só priorizam, nunca limitam a análise. FASE 2 usa um time de agentes, um por frente, com escopos que não se sobrepõem. Se algo falhar: dizer claramente, explicar a causa e não repetir o erro.

## Projetos de recompilação (desde 2026-11-24)
O foco atual da pessoa inclui o Zelda OOT recompilado ("Hookshot" = Longshot v3.2.0). Estado em `PROJECT_STATUS.md`,
detalhes em `HOOKSHOT_PROGRESS.md`, números em `BENCHMARKS.md`, mudanças em `CHANGELOG.md`.
- Testes do Longshot só pelo `longshot_env.txt` (via `scripts\longshot_teste.ps1`), com o jogo fechado. Nunca editar arquivos do jogo.
- Log do jogo passa de 25 MB: usar `scripts\longshot_analisar_log.ps1` ou `Select-String`, nunca ler inteiro.
- O PC foi formatado (Windows 10 Pro 22H2 19045): regras "NESTE PC" sobre WMI e contadores acima vieram da imagem antiga; medir de novo antes de confiar.
