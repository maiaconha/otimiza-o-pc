# FASE 2 (e): Drivers de dispositivo

Data: 2026-11-09. Tudo foi feito só com leitura. Nada foi baixado, instalado, removido ou alterado.
Critério pedido pela pessoa: só vale atualizar se houver ganho de desempenho ou correção de travadas/estabilidade relevante para Fortnite em DirectX 12 numa RX 570. Se não houver, manter.

## Resumo em uma frase
Os drivers que importam para o Fortnite (vídeo e chipset) **já estão na versão mais recente que a AMD oferece**. Rede e áudio usam drivers genéricos da Microsoft, mas não há evidência de problema nem ganho de FPS esperado. **Recomendação geral: manter tudo como está.** O ganho de desempenho tem que vir de outras frentes (calor da CPU, RAM, SSD, configurações).

## 1. Tabela: instalado x mais recente

| Driver | Instalado (em uso) | Mais recente oficial | Fonte e data da consulta | Situação |
|---|---|---|---|---|
| Vídeo RX 570 (pacote "Polaris e Vega") | AMD Software 26.5.2, driver 31.0.21925.1001 de 20/05/2026, versão interna 23.19.25.01 | Adrenalin 26.5.2 (WHQL Recommended), 623 MB, 21/05/2026 | Página oficial da RX 570 e notas RN-RAD-WIN-26-5-2-POLARIS-VEGA, lidas em 09/11/2026 | **Igual. Atualizado.** |
| Chipset AMD (A320) | AMD Chipset Software 8.09.28.1124 (instalado em 06/11/2026) | 8.09.28.1124, 79 MB, 21/10/2026 | Página oficial A320 e notas RN-RYZEN-CHIPSET-8-09-28-1124, lidas em 09/11/2026 | **Igual. Atualizado.** |
| AMD PCI | 1.0.0.90 | 1.0.0.90 | Notas do chipset 8.09.28.1124 | Igual |
| AMD GPIO2 | 2.2.0.137 | 2.2.0.137 | idem | Igual |
| AMD GPIO do chipset A320 ("PT GPIO", Promontory) | 3.0.5.0 | 3.0.5.0 (Windows 11) | idem | Igual |
| AMD PSP | 5.46.0.0 | 5.46.0.0 | idem | Igual |
| AMD SMBus | 5.12.0.44 | 5.12.0.44 | idem | Igual |
| AMD Ryzen Power Plan (plano "AMD Ryzen Balanced") | 8.0.1.13 | 8.0.1.13 | idem | Igual |
| Gerenciamento de energia da CPU (amdppm) | Driver do próprio Windows (`cpu.inf`, 10.0.28000.1) | A AMD não publica amdppm separado para Ryzen 1000 | Notas do chipset (o "PPM Provisioning" é para outras CPUs) | Normal |
| Rede Realtek PCIe GbE (PCI\VEN_10EC&DEV_8168, rev. 11; o manual da ASRock cita RTL8111GR) | Driver genérico da Microsoft `rt640x64.inf` 9.1.412.2015, de **31/03/2015** | Realtek: "Win10/Win11 Auto Installation Program (NDIS)" 10.80.50, 5 MB, 05/10/2026, ou "Win11 (NetAdapterCx)" 11.031.50, 3 MB, 05/10/2026 | realtek.com, Download/List?cate_id=584, lida em 09/11/2026 | Antigo, mas sem problema medido |
| Áudio da placa (Realtek ALC887) | Driver genérico da Microsoft "High Definition Audio Device" (`hdaudio.inf` 10.0.28000.1) | Página da ASRock **não confirmada** (veja a nota abaixo). Placas irmãs (A320M, A320M-HDV R4.0) listam o Realtek 6.0.9231.1 para Windows 11 | Busca no asrock.com; a página da A320M-HD pediu verificação humana | Genérico, funciona |
| Áudio HDMI da placa de vídeo | AMD 10.0.1.30 (07/2025) + barramento AMD 25.30.0.1 (08/2025) | Vem junto do pacote de vídeo | pnputil e registro | Ok (veja o achado 6) |
| Bluetooth (adaptador TP-Link, chip Realtek) | Realtek 1.9.1051.3009 (09/2023) | Fora do foco (não afeta o jogo) | pnputil | Não avaliado |

Nota sobre a ASRock: a página oficial da A320M-HD (asrock.com) abriu uma verificação "Imperva, Additional security check" para provar que é uma pessoa. Eu não tentei passar por essa verificação. Se quiser confirmar as versões de rede e áudio da ASRock, abra você mesmo `https://www.asrock.com/mb/AMD/A320M-HD/index.asp#Download`, escolha Windows 11 64 bits e anote as linhas "Realtek LAN driver" e "Realtek High Definition Audio Driver". Isso não muda a recomendação abaixo.

## 2. Achados em ordem de impacto (com evidência)

### Achado 1. Vídeo: o driver já é o mais recente para a RX 570. Não há o que atualizar.
- Registro (`HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-...}\0001`): `RadeonSoftwareVersion = 26.5.2`, `DriverVersion = 31.0.21925.1001`, `ReleaseVersion = 23.19.25.01-260423a-201039C-AMD-Software-Adrenalin-Edition`, INF `oem7.inf`, seção `ati2mtag_Polaris10`.
- Uninstall: "AMD Software 26.5.2", "AMD Settings 2026.0423.1222.1996", "AMD DVR64 1.0.2", "AMD WVR64 1.0.2", "Branding64", "RyzenMasterSDK 1.2.3.5" (instalados em 06/11/2026).
- Site da AMD (Windows 11 64 bits): Adrenalin 26.5.2, 623 MB, 21/05/2026, arquivo `whql-amd-software-adrenalin-edition-26.5.2-win11-may-vega-polaris.exe`.
- Notas oficiais: a versão traz uma única correção ("travamento ocasional do Apex Legends em RX 400/500"). Nenhum problema conhecido listado. Nada específico de Fortnite ou DirectX 12.
- A RX 570 está no ramo "Polaris e Vega", que recebe só correções pontuais. Não há otimizações novas de jogo para essa placa. **Ganho de FPS por driver: nenhum disponível.**
- Estabilidade: nenhum evento de "driver de vídeo parou de responder e foi recuperado" (Display 4101) em 30 dias.
- **Recomendação: manter.**

### Achado 2. Chipset: já é o mais recente. O plano "AMD Ryzen Balanced" vem do pacote atual, não de um antigo.
- Uninstall: "AMD Chipset Software 8.09.28.1124" e seus componentes, instalados em 06/11/2026 às 15:26 (confirmado no `C:\Windows\INF\setupapi.dev.log`).
- Todos os drivers em uso batem com a tabela das notas oficiais 8.09.28.1124 (PCI, GPIO2, PT GPIO, PSP, SMBus, Ryzen Power Plan).
- A suposição de que o plano "AMD Ryzen Balanced" indicava chipset antigo **não se confirma**: ele é criado pelo componente "AMD Ryzen Power Plan 8.0.1.13", que continua no pacote atual.
- Atenção: as notas da AMD marcam "1st Gen AMD Ryzen Desktop Processors" como **sem suporte oficial no Windows 11** (só Windows 10). Funciona, mas a AMD não testa essa combinação. Mais um motivo para não ficar trocando versões.
- O que o pacote traz de útil para um Ryzen 1000: o plano "AMD Ryzen Balanced" e drivers de manutenção (PSP, SMBus, GPIO, PCI). Nenhum deles muda FPS. O driver de energia da CPU (amdppm) é o do próprio Windows, e isso é o normal.
- Ligação com outra frente: o PC usa o plano "Desempenho Máximo", que deixa a CPU travada em 3,5 GHz e contribui para os 95 °C no jogo. A escolha do plano é assunto da frente de energia e temperatura (2d) e da FASE 3, não de driver.
- **Recomendação: manter.**

### Achado 3. Rede: driver genérico de 2015, reconhecido só por uma linha "genérica".
- Dispositivo: `PCI\VEN_10EC&DEV_8168&SUBSYS_81681849&REV_11`, driver `rt640x64.inf` 9.1.412.2015 (31/03/2015), fornecido pela Microsoft dentro do Windows. Esse INF não lista a revisão 11 de forma explícita: o chip é aceito pela linha genérica `PCI\VEN_10EC&DEV_8168`.
- O driver da Realtek atual é 10.80.50 (NDIS, 05/10/2026). A diferença é de 11 anos de correções.
- Evidência de problema: **nenhuma**. Em 30 dias não há eventos de queda de link do `rt640x64`. Os erros de "portas efêmeras esgotadas" (Tcpip 4227/4231/4266) não vêm do driver da placa de rede: são de algum programa abrindo conexões demais (frente f).
- Desempenho no Fortnite: o jogo usa pouca banda de rede. A troca de driver não muda FPS. Poderia, no máximo, ajudar em quedas de conexão ou picos de ping, que **não foram medidos** até agora.
- Opções avançadas atuais (registro): `*InterruptModeration=1`, `*FlowControl=3`, `*SpeedDuplex=0` (automático), `ASPM=0`. O driver de 2015 nem mostra opções de economia como "Green Ethernet" ou "EEE".
- **Recomendação: manter.** Só considerar o Realtek 10.80.50 se a FASE 3 medir quedas de conexão ou picos de ping que apontem para a placa de rede. Risco baixo e fácil de reverter.

### Achado 4. Áudio da placa: driver genérico da Microsoft. Funciona e não pesa.
- Codec Realtek ALC887 (`HDAUDIO\FUNC_01&VEN_10EC&DEV_0887&SUBSYS_1849D887`) com o driver genérico da Microsoft. Nenhum driver Realtek de áudio instalado.
- A pessoa usa também um headset USB "fifine" e fones Bluetooth "Redmi Buds 6 Lite", que têm drivers próprios do Windows e não dependem do Realtek.
- O driver Realtek traria o "Realtek Audio Console" (detecção de conector frontal, efeitos) e mais um serviço rodando (RtkAudUService). Para jogo, isso não aumenta FPS e acrescenta um processo.
- **Recomendação: manter o genérico.** Só instalar o Realtek se houver defeito no conector frontal ou no microfone da placa.

### Achado 5. atieclxx.exe (AMD External Events): a "muita E/S" não é gravação em disco. Impacto pequeno.
- Contadores do processo (6,1 horas ligado): 19.154 MB "lidos" e 19.159 MB "escritos", com só 140 operações de escrita, além de 1,41 milhão de "outras operações".
- Medição de 1 minuto (amostra a cada 2 s): o atieclxx "escreve" 0,93 MB/s constantes com **0 operações de escrita por segundo** e 67 "outras operações" por segundo. Nas mesmas amostras, o SSD `C:` gravava só 0,49 a 0,6 MB/s no total, e o HD `D:` gravava 0. Como o processo "escreveria" mais do que o disco inteiro gravou, esses bytes **não vão para o disco**. São chamadas ao driver de vídeo (cerca de 67 por segundo, com uns 14 KB cada), que o Windows conta como E/S.
- CPU: 1,7% de um núcleo em média (pico 2,3%). Isso dá cerca de 0,15% da CPU inteira (12 threads). O RadeonSoftware.exe usou 0,4%.
- Interpretação: parece uma consulta contínua ao driver (por exemplo, métricas de desempenho do AMD Software). Ver se alguma métrica ou sobreposição do Adrenalin está ligada é tarefa da FASE 3 (configurações do Adrenalin).
- O atieclxx faz parte do próprio driver de vídeo (serviço "AMD External Events Utility"). **Não desativar**: ele cuida de eventos de tela e de teclas de atalho do AMD Software. Ganho possível: menos de 1% de um núcleo.

### Achado 6. Restos de um pacote de vídeo do ramo errado (30/10) e cópias antigas no repositório. Sem efeito no desempenho.
- Histórico no `setupapi.dev.log`:
  - 28/07/2026: Windows instalado; o Windows Update instalou o vídeo 31.0.12027.9001; depois um AMD Software foi instalado.
  - 30/10/2026 às 13:32: o vídeo foi removido. Às 13:49–13:53 foi instalado um pacote da AMD com drivers de áudio para notebooks e APUs (`C:\AMD\WRLDSLDKWME\Packages\SBDrv\Audio\...`). Isso indica o Adrenalin principal, que não é o da RX 570. No mesmo segundo (13:52:55) há 576 eventos Kernel-PnP 225 (o `audiodg.exe` impediu a troca do barramento PCI), por causa dessa instalação.
  - 06/11/2026 às 14:54: o vídeo foi removido de novo. Às 15:09 foi instalado o 26.5.2 correto e às 15:26 o chipset 8.09.28.1124.
- O que sobrou da instalação de 30/10: o barramento de áudio HDMI da placa (`PCI\VEN_1002&DEV_AAF0`) usa `amdafd` 25.30.0.1 do ramo principal, em vez de uma versão do pacote Polaris. Também ficaram o `amdhdaudbus` 10.0.0.35 e o `amdisp` (ponte de câmera de notebook, assinada só pela AMD), que não são usados. Isso afeta só o áudio pela saída HDMI da placa de vídeo, e o monitor AOC 1970W não usa isso.
- Pacotes antigos duplicados no repositório: `oem3.inf` amdpsp 4.4.0.0 (2017), `oem5.inf` amdgpio3 2.0.1.0 (2016), `oem2.inf` amdpcidev 1.0.0.83 (2021), `oem1.inf` smbusamd 5.12.0.31 (2015), `oem11.inf` amdafd 24.10.0.1 (2024). Juntos ocupam cerca de 3 MB e não são usados por nenhum dispositivo.
- Na classe Vídeo existem só o driver atual (`oem7.inf`, 1.122 MB) e o Parsec (`oem21.inf`). O 31.0.12027.9001 do Windows Update já não está no repositório.
- **Recomendação: manter.** Remover esses restos não dá ganho de desempenho.

### Achado 7. Dispositivos com problema (só lista)
- Presente e com erro: "Nefarius Virtual Gamepad Emulation Bus" (`ROOT\SYSTEM\0001`), código 22 (desativado). Há dois pacotes ViGEmBus (1.17.333.0 e 1.21.442.0) e o HidGuardian 1.9.0.0. É driver de software (frente b).
- Sem driver: 3 serviços Bluetooth de um celular pareado (`BTHENUM\{0000FD2D-...}`, `{DF21FE2C-...}`, "Spp1"). Inofensivo.
- 183 dispositivos fantasmas (não presentes), restos da imagem do Windows: placa de vídeo do VirtualBox (`PCI\VEN_80EE&DEV_BEEF`), controladores Intel de máquina virtual (`VEN_8086&DEV_2829/2668/1237/7000`) e 8 entradas de CPU "AMD Ryzen 7 5700U". Inofensivos e não pesam no desempenho.
- `pnputil /enum-devices /problem`: nenhum dispositivo com problema. `Win32_PnPSignedDriver` falha ("Classe inválida", WMI danificado), por isso usei `pnputil` e o registro.
- Parsec Virtual Display: 64 avisos "WUDFRd ao carregar ... 0xC0000365" (frente b).

### Achado 8. Travamentos fora do Fortnite e desligamentos inesperados (contexto)
- 17 falhas de `lichii.exe` (emulador em `D:\emuladores sw2\Fritchii-v5.5\`) dentro de `amdvlk64.dll` 31.0.21925.1001, o Vulkan da AMD. O Fortnite usa DirectX 12, não Vulkan, então isso não afeta o jogo. Não existe driver mais novo para corrigir.
- Fortnite: 2 falhas em 31/10 no próprio executável (endereço 0), não no driver.
- Kernel-Power 41 (desligamento sem desligar direito): 11 em 30 dias, **4 em 06/11 entre 17:35 e 18:40**, logo depois da troca de driver e chipset (15:09–15:26). Todos com `BugcheckCode=0`: não houve tela azul. Foi reset ou queda de energia, ou o PC congelou e foi reiniciado no botão. Não está provado que seja o driver. CPU a 95 °C e fonte também são suspeitos (frente de estabilidade). O script de administrador lê a pasta `LiveKernelReports` para ver se a placa de vídeo travou nesses horários.

### Achado 9. Windows Update não está trocando drivers agora
- `SearchOrderConfig = 0` (não busca drivers no Windows Update ao instalar dispositivo), `NoAutoUpdate = 1` e atualizações pausadas.
- Histórico de 28/07: o WU instalou vídeo 31.0.12027.9001 (mais velho que o atual), PSP 4.4.0.0 e SMBus. Falharam "System 1.0.0.83" (AMD PCI) e "System 2.0.1.0" (GPIO do chipset). As duas já foram superadas pelo chipset 8.09 (1.0.0.90 e 3.0.5.0).
- Nada a fazer (e nada foi mexido no Windows Update). Se um dia ele voltar a instalar drivers, basta conferir se a RX 570 continua em 31.0.21925.1001.

## 3. Recomendação por driver (critério: desempenho no Fortnite DX12)

| Driver | Decisão | Por quê | Ganho estimado | Contrapartida e risco |
|---|---|---|---|---|
| Vídeo RX 570 | **Manter** | Já é o mais recente (26.5.2). Não há outro para instalar. | 0 | — |
| Chipset AMD | **Manter** | Já é o mais recente (8.09.28.1124). Nenhum componente muda FPS em Ryzen 1000. | 0 | Reinstalar à toa pode trazer o mesmo plano de energia de volta |
| Rede Realtek | **Manter** (opcional depois) | Driver velho, mas sem queda de link nem problema medido. O Fortnite usa pouca rede. | 0 de FPS. Talvez ping mais estável, sem evidência. | Risco baixo. Trocar a pilha de rede pode exigir reconfigurar o adaptador; reversível |
| Áudio Realtek ALC887 | **Manter o genérico** | Sem defeito relatado. O driver Realtek adiciona serviço e painel. | 0 (talvez levemente negativo pelo processo a mais) | — |
| Áudio HDMI AMD / restos de 30/10 | **Manter** | Só afetam o áudio pela saída HDMI da placa de vídeo, que não é usado. | 0 | Limpar exigiria reinstalar o vídeo |
| Pacotes duplicados no repositório | **Manter** | Ocupam cerca de 3 MB e nenhum dispositivo usa. | 0 | `pnputil /delete-driver` em pacote errado pode tirar driver em uso |
| AMD Cleanup Utility | **Não usar agora** | Instalação de 06/11 está coerente, versão atual, sem nenhum TDR. | 0 | Veja a seção 4 |

## 4. AMD Cleanup Utility (oficial)
- Origem: página oficial da AMD (artigo GPU-601, atualizado em 29/09/2025). Download: `https://drivers.amd.com/drivers/amdcleanuputility.exe`, 2.621.712 bytes (cerca de 2,5 MB), data no servidor 26/01/2026. Obtive só o cabeçalho, sem baixar o arquivo.
- O que faz: remove todos os drivers e programas de vídeo e áudio da AMD. Não mexe no chipset. A AMD recomenda rodar em Modo de Segurança. Cria um ponto de restauração antes e exige reiniciar.
- Motivo para usar agora: **nenhum forte**. Os restos encontrados (achado 6) não afetam o jogo.
- Riscos: perde os perfis e as configurações do AMD Software. Fica com o "Vídeo Básico da Microsoft" até reinstalar o pacote de 623 MB. O ponto de restauração pode falhar porque o `C:` tem só cerca de 4 GB livres (e há erros Volsnap de cópia de sombra por falta de espaço). Também não pode rodar com o Windows Update instalando algo.
- Quando faria sentido: se aparecer TDR ou tela preta repetida no jogo, ou se o AMD Software parar de abrir. Nesse caso, primeiro liberar espaço no `C:`, depois rodar a ferramenta e reinstalar o 26.5.2.

## 5. Downloads possíveis (nenhum recomendado agora; a pessoa aprova antes)

| Item | Origem oficial | Arquivo | Versão | Tamanho |
|---|---|---|---|---|
| Vídeo (só para reinstalar, se precisar) | `https://www.amd.com/en/support/downloads/drivers.html/graphics/radeon-600-500-400/radeon-rx-500-series/radeon-rx-570.html` | `https://drivers.amd.com/drivers/whql-amd-software-adrenalin-edition-26.5.2-win11-may-vega-polaris.exe` | 26.5.2 (driver 31.0.21925.1001) | 623 MB |
| Chipset (só para reinstalar, se precisar) | `https://www.amd.com/en/support/downloads/drivers.html/chipsets/am4/a320.html` | `https://drivers.amd.com/drivers/amd_chipset_software_8.09.28.1124.exe` | 8.09.28.1124 | 79 MB |
| AMD Cleanup Utility | `https://www.amd.com/en/resources/support-articles/faqs/GPU-601.html` | `https://drivers.amd.com/drivers/amdcleanuputility.exe` | sem número publicado (arquivo de 26/01/2026) | 2,5 MB |
| Rede Realtek (opcional) | `https://www.realtek.com/Download/List?cate_id=584` | "Win10/Win11 Auto Installation Program (NDIS)" (link "Fast Download", id 3613) | 10.80.50 (05/10/2026) | 5 MB |

- SHA-256: nem a AMD nem a Realtek publicam hash nessas páginas. A conferência será pela assinatura digital (`Get-AuthenticodeSignature`): o assinante tem de ser "Advanced Micro Devices, Inc." ou "Realtek Semiconductor Corp." com status "Valid", e o `.inf` tem de vir assinado pelo "Microsoft Windows Hardware Compatibility Publisher" (WHQL).

## 6. Comandos silenciosos com log (só texto, NÃO executados)
Só para quando houver aprovação. Todos elevados, depois de criar o ponto de restauração. Conferir a sintaxe no artigo oficial do fabricante na hora de usar.

```powershell
# Vídeo AMD (reinstalação). O .exe extrai para C:\AMD\AMD-Software-Installer; depois:
& 'C:\AMD\AMD-Software-Installer\Setup.exe' -INSTALL -LOG 'C:\OtimizacaoPC\logs\amd_video_26.5.2_install.log'

# Chipset AMD (reinstalação)
& 'C:\OtimizacaoPC\downloads\amd_chipset_software_8.09.28.1124.exe' /S
#   o log do instalador fica em C:\AMD\Chipset_Software\ e no setupapi.dev.log

# Rede Realtek (opcional): se o pacote trouxer o .inf solto, instalar pelo pnputil, que grava no setupapi.dev.log
pnputil /add-driver 'C:\OtimizacaoPC\downloads\realtek_lan_10.80.50\<pasta>\rt640x64.inf' /install *> 'C:\OtimizacaoPC\logs\realtek_lan_install.log'
#   reversão: Gerenciador de Dispositivos > adaptador > Reverter driver, ou pnputil /delete-driver oemNN.inf /uninstall
```

## 7. O que precisa de administrador
- Script **somente leitura** (não executado): `C:\OtimizacaoPC\scripts\fase2_e_leitura_admin.ps1`. Salvo em UTF-8 com BOM, sintaxe conferida.
  - Lê `C:\Windows\LiveKernelReports` (travamentos de vídeo recuperados, para cruzar com os Kernel-Power 41 de 06/11), `MEMORY.DMP` e Minidump, relatórios do WER de kernel e vídeo, a lista do DISM (`/get-drivers`) e a versão e assinatura dos arquivos do driver de vídeo.
  - Grava em `C:\OtimizacaoPC\logs\fase2_e_leitura_admin_<data>.log` e termina com `FIM OK` ou `FIM ERRO`.
  - Comando: `Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_e_leitura_admin.ps1"'`
- Todo o resto foi lido sem administrador (pnputil, registro, setupapi.dev.log, logs de eventos, contadores).

## 8. Medição do atieclxx (2026-11-09, PC parado, com o Claude aberto)
- 4 minutos (120 amostras de 2 s): o atieclxx "escreveu" 218 MB e todos os discos gravaram 259 MB, com o atieclxx sempre perto de 0,9 MB/s.
- 1 minuto (30 amostras de 2 s, separado por disco): atieclxx 0,93 MB/s e 0 operações de escrita por segundo. SSD `C:` de 0,49 a 2,45 MB/s (na maior parte do tempo entre 0,5 e 0,6). HD `D:` 0,00.
- CPU (10 amostras de 2 s): atieclxx 1,71% de um núcleo; RadeonSoftware 0,39%; AMDRSServ 0%.
- Conclusão: o tráfego do atieclxx é comunicação com o driver, não desgaste do SSD.

## Fontes oficiais consultadas (09/11/2026)
- AMD, RX 570: https://www.amd.com/en/support/downloads/drivers.html/graphics/radeon-600-500-400/radeon-rx-500-series/radeon-rx-570.html
- AMD, notas 26.5.2 Polaris e Vega: https://www.amd.com/en/resources/support-articles/release-notes/RN-RAD-WIN-26-5-2-POLARIS-VEGA.html
- AMD, chipset A320: https://www.amd.com/en/support/downloads/drivers.html/chipsets/am4/a320.html
- AMD, notas do chipset 8.09.28.1124: https://www.amd.com/en/resources/support-articles/release-notes/RN-RYZEN-CHIPSET-8-09-28-1124.html
- AMD, Cleanup Utility (GPU-601): https://www.amd.com/en/resources/support-articles/faqs/GPU-601.html
- Realtek, PCIe GbE: https://www.realtek.com/Download/List?cate_id=584
- ASRock, A320M-HD: https://www.asrock.com/mb/AMD/A320M-HD/index.asp (a página pediu verificação humana; versões de rede e áudio da ASRock não confirmadas)

## Dados locais usados
`pnputil /enum-drivers`, `Get-PnpDevice`, `Get-PnpDeviceProperty`, registro (`Enum`, `Control\Class`, `Uninstall`, `DriverSearching`), `C:\Windows\INF\setupapi.dev.log`, `C:\Windows\INF\rt640x64.inf` e `rtcx21x64.inf`, logs Sistema e Aplicativo (30 dias), `Win32_Process` (contadores de E/S) e contadores de desempenho. `Win32_PnPSignedDriver` falhou ("Classe inválida").
