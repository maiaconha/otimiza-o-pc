# FASE 2, frente (d): memória, BIOS e refrigeração

Data: 2026-11-09. Investigação SOMENTE LEITURA: nada foi alterado no sistema, nada foi instalado, nada rodou como administrador. Quem mexe na BIOS e no hardware é a pessoa.

Foco pedido: desempenho (Fortnite primeiro). Por isso a ordem abaixo começa pelo que tira a CPU do limite de 95 °C e recupera clock, depois a memória. Upgrades ficam numa lista curta no fim.

## Resumo
1. A CPU passa o jogo inteiro no limite térmico (95 °C, picos de 100,5 °C) e perde clock (3,5 → 2,8-2,9 GHz). A ventoinha da CPU fica fixa em cerca de 1.930 RPM e não acelera. O cooler está perdendo a briga com apenas 40-46 W.
2. O gabinete está quente por dentro (placa-mãe 62-66 °C, SSD 61 °C, HD 59 °C, GPU 84-88 °C com ventoinha a 97%). Não há ventoinha de gabinete ligada na placa.
3. A CPU nunca descansa (Package C6 0% na sessão inteira). Já começa o jogo quente (78 °C parada).
4. Memória: 12 GB em modo misto (4+8). Faltou RAM no jogo (mínimo de 303 MB livres), e a compressão de memória está desligada (serviço SysMain desativado).
5. Os desligamentos bruscos (Kernel-Power 41) recentes acontecem com o Fortnite aberto. O padrão aponta para fonte ou calor. Os despejos de memória estão desligados, então uma tela azul também apareceria como "código 0".
6. O processador é o Ryzen 5 1600 "AF" (12 nm, Zen+). O 3,5 GHz parado não é overclock manual. A BIOS P10.08 é a penúltima; não atualizar agora.

---

## 1. Achados, em ordem de impacto no desempenho

### 1.1 CPU presa no limite térmico (maior impacto)
Fonte: `medicoes\hwinfo_sessao_ANTES.CSV` (HWiNFO, 13:27 a 16:28, cerca de 5.470 leituras a cada 2 s), lido com a lógica do `ler_hwinfo.ps1`.

| Trecho | Tctl média (mín-máx) | Ventoinha CPU1 | Potência CPU (PPT) | Clock médio | Thermal Limit |
|---|---|---|---|---|---|
| Parado 13:27:15-13:28:45 | 78,3 °C (71,8-88,2) | 1.925 RPM (1.914-1.931) | 39,5 W | 3.502 MHz | 81% |
| Benchmark 14:02-14:09:30 | 95,0 °C (94,9-95,1) | 1.933 RPM (1.912-1.965) | 39,8 W (máx 46,1) | 2.894 MHz | 100% |
| Depois do bench 14:12-14:23 | 93,4 °C (87,9-100,2) | 1.943 RPM | 42,5 W | 3.137 MHz | 98% |
| Resto da sessão 14:23-16:28 | 94,8 °C (90,1-**100,5**) | 1.937 RPM (1.898-1.976) | 39,6 W (máx 54,9) | 2.783 MHz | 99,8% |

O que isso mostra:
- **A ventoinha não reage ao calor.** De 72 °C a 100 °C ela ficou entre 1.882 e 1.976 RPM em 3 horas. Ou a curva da BIOS está fixa/baixa, ou a ventoinha já está no máximo dela (gasta, suja ou fraca). O teste na BIOS (seção 2, passo A) separa as duas coisas.
- **O cooler não dá conta de pouca potência.** O 1600 AF é um processador de 65 W e vem com cooler para 65 W. Aqui ele gasta só 40-46 W e mesmo assim bate 95-100 °C. Isso é sinal forte de troca de calor ruim: poeira no dissipador, pasta térmica seca ou cooler mal assentado.
- **O processador se protege baixando clock e tensão.** No jogo o multiplicador cai para 24-34 e o VID para 0,84-1,2 V. O clock médio cai de 3,5 GHz para 2,8-2,9 GHz (perda de 17 a 20%).
- **O gabinete está quente por dentro.** Placa-mãe 62-66 °C, SSD 61 °C, HD 59 °C, GPU 84-88 °C com a ventoinha a 97,6% de PWM. O HWiNFO só enxerga a ventoinha CPU1; os conectores CHA_FAN1 e CHA_FAN2 estão vazios. Pode haver ventoinha ligada direto na fonte, que a placa não vê; a pessoa precisa olhar.
- Efeito no FPS: o FPS médio é limitado pela placa de vídeo (GPU a 97%). Tirar a CPU do limite térmico ajuda principalmente o 1% low, as travadinhas nos trechos que pesam na CPU e a estabilidade. Também reduz o calor dentro do gabinete, o que ajuda a GPU.

### 1.2 A CPU nunca entra em economia (aquece parada)
- Package C6 = 0% em 100% das leituras. Core C6 médio de 0 a 0,2%, máximo de 11,8%.
- Parada, a CPU gasta 29-40 W e fica a 72-88 °C, com todos os núcleos em cerca de 3,5 GHz. Quando o jogo começa, ela já está quente e chega aos 95 °C rapidamente.
- Causas prováveis:
  - (a) Plano "Desempenho Máximo" com estado mínimo de 100%. Fica com a frente (g).
  - (b) Itens de economia da BIOS desligados (Global C-state Control, C6 Mode, Cool'n'Quiet). Conferir no passo B da seção 2.
  - (c) Hipótese não confirmada: o hipervisor (Hyper-V/VBS) ativo pode limitar os estados de economia. Não mexer nisso nesta frente.

### 1.3 O "3,5 GHz fixo" NÃO é overclock manual
- O multiplicador varia em passos de 0,25: de 34,25 a 35,5 parado, e de 24,25 a 34,3 no jogo. O VID varia de 0,84 a 1,23 V. Num overclock manual, multiplicador e tensão ficariam travados e não cairiam com o calor.
- Limites de potência calculados a partir das porcentagens do HWiNFO: PPT 88 W, TDC 60 A, EDC 90 A. São os valores padrão de um processador de 65 W.
- Barramento fixo em 100,0 MHz em todas as leituras.
- Conclusão: é o Precision Boost normal, puxado para cima pelo plano de energia. Mesmo assim, vale conferir na BIOS se "CPU Frequency and Voltage (VID) Change" está em Auto (passo B).

### 1.4 Memória: pouca RAM, modo misto e compressão desligada
Leitura (Win32_PhysicalMemory, tabela SMBIOS 3.3 do registro `mssmbios\Data`, HWiNFO):

| Slot | Capacidade | Tipo | Faces | Nominal / configurada | Tensão | Fabricante / modelo |
|---|---|---|---|---|---|---|
| P0 CHANNEL A, DIMM 0 | 4 GB | DDR4 DIMM | simples (1) | 2400 / 2400 | 1,2 V | "Unknown" (a BIOS não preenche) |
| P0 CHANNEL B, DIMM 0 | 8 GB | DDR4 DIMM | simples (1) | 2400 / 2400 | 1,2 V | "Unknown" |

- Temporização (HWiNFO): DDR4-2400 CL17-17-17-39, 1T, FCLK = UCLK = 1.200 MHz. É o padrão JEDEC. Sem ECC.
- **XMP:** sem indício de perfil desligado. A velocidade nominal dos pentes é 2400 e eles rodam a 2400.
- **Modo misto (flex):** 4 GB de cada pente (8 GB no total) podem trabalhar em dois canais. Os 4 GB que sobram no pente de 8 GB ficam só no canal B, com metade da banda. O manual pede pares idênticos para dual channel (manual A320M-HD, p. 21).
- **Quantidade é o problema maior:** no benchmark a RAM livre caiu a cerca de 1 GB e a paginação chegou a 47 mil páginas/s, junto com as 2 maiores travadas (186 e 165 ms). No resto da sessão (14:23-16:28) a RAM livre média foi 1,43 GB, com mínimo de **303 MB**.
- **Compressão de memória desligada:** o processo "Memory Compression" não existe e o serviço SysMain está Parado/Desativado. Sem compressão, o Windows manda mais páginas para o arquivo de paginação no SSD, e esse SSD está com 16% de vida restante. Religar o SysMain e a compressão é reversível, mas é mudança de serviço: decidir junto com a frente de serviços/RAM (lista de aprovação da FASE 3). A confirmação com `Get-MMAgent` está no script de administrador.

### 1.5 Kernel-Power 41: quedas bruscas, as recentes com o Fortnite aberto
Fonte: log do Sistema, 45 dias, 18 eventos 41 (11 nos últimos 30 dias). Em todos: BugcheckCode 0 e PowerButtonTimestamp 0. Nenhum evento WHEA (Kernel-WHEA/Errors vazio), nenhum Display 4101, nenhum BugCheck 1001, nenhum volmgr 46.

| Religou em (evento 41) | Última hora "viva" (evento 6008, aproximada) | O que acontecia antes |
|---|---|---|
| 12/10 15:46 | 12/10 06:09 | PC ligado de madrugada |
| 14/10 15:01 | 13/10 22:33 | sem eventos nas 12 h anteriores |
| 15/10 20:16 | 15/10 16:13 | reset de disco (storahci 129) e aviso SMART do HD às 15:54 |
| 23/10 12:12 | 22/10 22:49 | sem eventos nas 12 h anteriores |
| 25/10 21:12 | 25/10 20:53 | queda na volta da suspensão (Checkpoint 16) |
| 28/10 21:24 | 28/10 13:24 | instalação do DS4Windows/SCP |
| 31/10 21:27 | 31/10 21:24 | **Fortnite** (Anti-Cheat carregado às 21:18) e 2 resets de disco às 21:16 |
| 06/11 17:35 | 06/11 17:33 | **Fortnite** (Anti-Cheat às 17:17) |
| 06/11 17:43 | 06/11 17:38 | cerca de 3 min depois de religar |
| 06/11 17:57 | 06/11 17:51 | **Fortnite** (Anti-Cheat às 17:45) |
| 06/11 18:40 | 06/11 18:02 | **Fortnite** (Anti-Cheat às 18:02:08, queda segundos depois) |

- **Despejo de memória desligado:** `CrashDumpEnabled = 0` e `AutoReboot = 1` (registro `CrashControl`). Com isso, uma tela azul reinicia o PC em segundos sem gravar nada, e o evento 41 também fica com código 0. Não dá para descartar tela azul só pelo código 0.
- **+12V cai sob carga** (sensor da placa, aproximado): de 12,14 V parado para 11,56 V (−4,7%) às 13:50:36, com a GPU a 130 W. O mínimo permitido pelo padrão ATX é 5% abaixo (11,40 V). A carga total é modesta (CPU cerca de 45-55 W + GPU até 137 W).
- Leitura, seguindo a Microsoft ([Event ID 41, cenário 3](https://learn.microsoft.com/en-us/troubleshoot/windows-client/performance/event-id-41-restart)): código zero pode indicar problema de fonte; a Microsoft também manda verificar memória, superaquecimento e overclock. Suspeitos, em ordem:
  - (a) fonte fraca ou envelhecida desarmando no pico (as quedas vêm na abertura e no meio do jogo, e o 12 V cai);
  - (b) calor: CPU até 100,5 °C e placa até 66 °C, com a "Over Temperature Protection" da placa ligada;
  - (c) tela azul que não ficou registrada;
  - (d) travamento por disco: o HD com SMART ruim causou resets do controlador SATA antes de 2 das quedas.
- **Perguntas para a pessoa:**
  - Na queda, a tela fica preta e o PC reinicia sozinho? Ou trava, e você aperta o botão?
  - Qual a marca, o modelo e a potência da fonte?
- **Sugestão para a lista de aprovação (diagnóstico, reversível, não aplicada):** ligar "Despejo de memória pequeno" em Configurações avançadas do sistema > Inicialização e Recuperação, para a próxima queda deixar um código, se for tela azul.

### 1.6 O processador é o Ryzen 5 1600 "AF" (12 nm, Zen+)
- Registro `CentralProcessor\0`: "AMD64 Family 23 Model 8 Stepping 2". WMI ProcessorId ...00800F82. Microcódigo 0x0800820D.
- Modelo 8 = Pinnacle Ridge (o mesmo silício do Ryzen 2000). O 1600 original (Summit Ridge) é modelo 1 (00800F11).
- O que isso significa para este PC:
  - Precision Boost 2, com 3,2 GHz base e até 3,6 GHz.
  - Limite térmico de 95 °C, e a temperatura lida é a real (sem deslocamento).
  - Nesta placa, aceita até DDR4-2667 com dois pentes de face simples (tabela do manual, p. 21).
  - O cooler de caixa do 1600 AF é o Wraith Stealth (segundo a página de suporte da AMD vista no resultado da busca; a página da AMD não abriu aqui por tempo esgotado).

### 1.7 BIOS: P10.08 é a penúltima; a última é Beta
Fonte: [página de BIOS da ASRock A320M-HD](https://www.asrock.com/mb/AMD/A320M-HD/BIOS.html).

| Versão | Data no site | Tamanho | Arquivo | Notas oficiais |
|---|---|---|---|---|
| 10.31 [Beta] (última) | 22/10/2024 | 10,90 MB | `A320M-HD(10.31)ROM.zip` | AGESA ComboV2 PI 1.2.0.Cc; corrige a falha de segurança "SMM Lock Bypass"; sem volta para versão anterior |
| **10.08 [Beta] (instalada, P10.08)** | 31/01/2024 (SMBIOS: 22/01/2024) | 10,92 MB | `A320M-HD(L10.08)ROM.zip` | AGESA ComboV2 PI 1.2.0.B; corrige as falhas LogoFail |
| 7.30 | 08/11/2022 | 10,87 MB | `A320M-HD(7.30)ROM.zip` | AGESA 1.2.0.7; adiciona Renoir, Vermeer e Cezanne |

- A página diz: "If the system is working properly, we recommend keeping the current BIOS / firmware" (se o sistema funciona bem, a ASRock recomenda manter a BIOS atual). Também avisa que todas as configurações voltam ao padrão depois de atualizar.
- **Recomendação: NÃO atualizar agora.**
  - A 10.31 não traz ganho de desempenho nem de estabilidade, só uma correção de segurança, e ainda é Beta.
  - O PC está desligando sozinho sob carga. Uma queda durante a gravação da BIOS pode inutilizar a placa.
  - O fTPM está ativo (dispositivo "Trusted Platform Module 2.0"). Atualizar a BIOS pode mexer nele (BitLocker e PIN do Windows).
  - Reavaliar depois que as quedas sumirem, se a pessoa quiser a correção de segurança.

---

## 2. Passo a passo na BIOS (a pessoa faz)

Fontes dos nomes: manual oficial da [A320M-HD](https://download.asrock.com/Manual/A320M-HD.pdf) (v1.0, 2017, 67 páginas, cerca de 2,5 MB) e, para os menus mais novos, o manual oficial da irmã [A320M-HDV R4.0](https://download.asrock.com/Manual/A320M-HDV%20R4.0.pdf) (v1.0, outubro/2020, 83 páginas, cerca de 4,9 MB). A ASRock avisa que as telas mudam com a versão; na P10.08 os nomes podem variar um pouco.

**Antes de entrar**
1. Rodar o script de administrador (seção 6) e ver se o BitLocker do C: está ligado. Se estiver, guardar a chave de recuperação antes de mexer na BIOS (a própria pessoa consulta; o Claude não lê a senha).
2. Ter o celular à mão para fotografar cada tela antes de mudar algo. Assim dá para voltar exatamente ao que era.
3. Entrar na BIOS: ligar o PC e apertar **Del** ou **F2** (manual, p. 41).

**Passo A: ventoinha da CPU (o mais importante e grátis)**. Menu **H/W Monitor** (p. 55):
1. Ver "CPU Temperature" e "CPU Fan 1 Speed".
2. Em **CPU Fan 1 Setting**, escolher **Full Speed** por um momento e olhar "CPU Fan 1 Speed". Se a leitura não mudar, salvar com F10, entrar de novo e olhar.
   - Se subir bem acima de 1.930 RPM: a curva era o problema. Escolher **Performance Mode**, ou **Customize**, que define 5 temperaturas e a velocidade de cada uma. Sugestão inicial para ajustar pelo barulho: 50 °C → 40%, 60 °C → 50%, 70 °C → 65%, 80 °C → 85%, 85 °C → 100%.
   - Se continuar em cerca de 1.930 RPM: a ventoinha já está no máximo, ou gasta. Ir para as ações físicas (seção 3).
3. **CPU Fan 1 Temp Source** (se existir nesta versão): usar a temperatura da CPU ("Monitor Tctl"/"Monitor CPU"), não a da placa.
4. **Chassis Fan 1 Setting** e **Chassis Fan 1 Temp Source**: só quando houver ventoinha ligada no CHA_FAN1. Usar Standard ou Performance, com a temperatura da CPU como fonte.
5. **Over Temperature Protection**: deixar **Enabled**. Ela protege a placa.

**Passo B: devolver a CPU ao padrão e permitir economia**
- **OC Tweaker > CPU Configuration**:
  - "CPU Frequency and Voltage (VID) Change" = **Auto**.
  - "OC Mode Change Switch", se existir, no padrão.
  - Se algo estiver em Manual, fotografar e voltar para Auto.
- **OC Tweaker > DRAM Timing Configuration**:
  - "DRAM Frequency" = **Auto** (vai continuar a 2400, que é a velocidade dos pentes).
  - Abrir "DRAM Information" e fotografar: mostra fabricante e modelo dos pentes (SPD), útil para comprar memória igual.
  - Nesta placa não há item "A-XMP/DOCP" nos manuais, e os pentes são 2400 de fábrica: não há perfil para ligar.
- **Advanced > CPU Configuration**: "Cool'n'Quiet" = **Enabled**; "C6 Mode" = **Enabled** (aparece no manual de 2017; pode não existir na P10.08). Não mexer em "AMD fTPM switch" nem em "SVM Mode".
- **Advanced > AMD CBS > Zen Common Options**: "Core Performance Boost" = **Auto**; "Global C-state Control" = **Auto** (manual HDV R4.0, p. 60).
- **Exit > Save Changes and Exit** (ou F10).

**Passo C: Load UEFI Defaults (só se o passo B mostrar muita coisa mexida, ou se as quedas continuarem)**
1. **Exit > Load UEFI Defaults** (ou F9) (manual, p. 59).
2. ANTES de salvar, conferir e, se precisar, voltar a deixar como na foto:
   - **Advanced > CPU Configuration > AMD fTPM switch**: este PC usa o TPM 2.0 do processador. Se ficar desligado, o BitLocker (se ativo) pede a chave e o PIN do Windows pode parar de funcionar.
   - **Boot**: "Windows Boot Manager" em primeiro (o Windows está instalado em modo UEFI, disco GPT).
   - **Advanced > Storage Configuration > SATA Mode** = AHCI.
   - Refazer o passo A (a curva da ventoinha volta ao padrão).
3. **Save Changes and Exit**.
4. Se não ligar depois: limpar a CMOS pelo jumper CLRCMOS1. Com o PC desligado e o cabo de força tirado, esperar 15 s e fechar os pinos 2-3 por 5 s (manual, p. 25).

---

## 3. Refrigeração: ações físicas, da melhor relação custo-benefício para a pior
Não encontrei fonte confiável de preço, então não cito valores. Sempre com o PC desligado e fora da tomada.

1. **Curva da ventoinha na BIOS** (grátis): passo A acima.
2. **Inspeção** (grátis):
   - O cooler da CPU está firme? Os 4 parafusos estão apertados por igual?
   - O cabo da ventoinha está no conector **CPU_FAN1**?
   - A ventoinha gira livre, sem cabo encostando?
   - O gabinete não está fechado num móvel ou colado na parede?
   - Olhar se há ventoinha ligada direto na fonte.
3. **Limpeza** (custo baixo):
   - Ar comprimido ou pincel no dissipador da CPU, no dissipador da placa de vídeo, na entrada de ar da fonte e nos filtros do gabinete.
   - Segurar as hélices paradas enquanto sopra.
4. **Pasta térmica nova na CPU** (custo baixo):
   - Antes de tirar o cooler, usar o PC uns minutos para amolecer a pasta. Depois soltar os parafusos em cruz e **girar levemente** o cooler antes de puxar. No AM4, o processador pode sair grudado no cooler e entortar os pinos.
   - Limpar com álcool isopropílico, aplicar uma gota pequena no centro e reapertar em cruz.
5. **Ventoinhas de gabinete de 120 mm** (custo baixo a médio):
   - Uma na frente puxando ar para dentro (conector **CHA_FAN1**, 4 pinos) e uma atrás soprando para fora (**CHA_FAN2**, 3 pinos) (manual, p. 4 e p. 28).
   - Conferir quantos encaixes de 120 mm o gabinete tem.
   - A placa-mãe a 62-66 °C e os discos a cerca de 60 °C indicam ar quente parado lá dentro.
6. **Placa de vídeo**: se depois da limpeza continuar a 84-88 °C com a ventoinha a 97%, trocar a pasta térmica da GPU. É mais delicado; pode ficar com um técnico.
7. **Só se 1 a 5 não resolverem** (CPU ainda batendo 95 °C no replay): trocar o cooler por um de torre (ver upgrades).

- **Cooler original:** o 1600 AF vem com o AMD Wraith Stealth, cooler de 65 W. Não achei fonte oficial da AMD com a rotação máxima (a página da AMD não abriu). Anúncios de lojas dão de 1.900 a 2.800 RPM, então não dá para afirmar se 1.930 RPM já é o máximo. O teste "Full Speed" do passo A responde isso neste PC.
- **Meta para conferir no benchmark "depois":** CPU abaixo de 90 °C no replay, Thermal Limit abaixo de 100% e clock de volta a 3,4-3,5 GHz.

---

## 4. Memória: o que fazer
- **Sem gastar:**
  - Menos programas abertos durante o jogo (outra frente).
  - Avaliar religar o SysMain e a compressão de memória (reversível; lista de aprovação). Isso reduz a escrita no SSD, que está com 16% de vida.
  - Não fazer overclock de memória: os pentes são DDR4-2400.
- **Gastando (upgrade):** um par idêntico de 2×8 GB DDR4 (16 GB). Resolve ao mesmo tempo a falta de RAM e o modo misto.
  - A placa tem 2 slots e aceita até 32 GB (manual, p. 2).
  - Com o 1600 AF, o oficial é até DDR4-2667 com dois pentes de face simples (manual, p. 21).
  - Pentes mais rápidos funcionam, mas rodando no máximo que a placa e a CPU aceitam.
- **Para o Fortnite:** a quantidade pesa mais que o dual channel. Hoje o jogo usa cerca de 3,3 GB e o resto do sistema ocupa o que sobra dos 12 GB; quando falta, o Windows pagina no SSD, e isso coincidiu com as maiores travadas.

---

## 5. Como testar a estabilidade depois de mexer na BIOS
Só ferramentas oficiais ou já aprovadas.
1. Na própria BIOS (H/W Monitor): ver se a ventoinha sobe com a temperatura.
2. **Diagnóstico de Memória do Windows:** Iniciar > "Diagnóstico de Memória do Windows" (`mdsched.exe`) > "Reiniciar agora e verificar se há problemas".
   - Para um teste mais completo, apertar F1 durante o teste e escolher "Estendido".
   - O resultado aparece depois do login e no Visualizador de Eventos, log do Sistema, origem "MemoryDiagnostics-Results".
3. **Mesmo benchmark da FASE 1**, com o HWiNFO gravando ("Início do registro"). Conferir:
   - Tctl e Thermal Limit;
   - RPM da CPU1 subindo com a temperatura;
   - clock médio;
   - +12V mínimo;
   - temperatura da placa-mãe.
4. Usar normalmente por alguns dias e contar novos eventos Kernel-Power 41.

---

## 6. O que precisa de administrador
Script **somente leitura**, NÃO executado: `C:\OtimizacaoPC\scripts\fase2_d_leitura_admin.ps1` (UTF-8 com BOM, sintaxe conferida). Grava em `logs\fase2_d_leitura_admin_<data>.log` e termina com FIM OK ou FIM ERRO. Ele lê:
- `manage-bde -status C:`;
- só o **ID** do protetor de senha de recuperação (a saída bruta fica na memória e é filtrada; a senha numérica nunca é mostrada);
- `Get-Tpm`;
- `Get-MMAgent` (compressão de memória) e o estado do SysMain;
- a lista de `C:\Windows\LiveKernelReports` (negada sem administrador);
- `CrashControl`.

Como rodar: `Start-Process powershell.exe -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File "C:\OtimizacaoPC\scripts\fase2_d_leitura_admin.ps1"'`

---

## 7. Upgrades futuros (lista curta)
1. Memória: 2×8 GB DDR4 idênticos (16 GB).
2. Fonte de boa qualidade, se a pessoa confirmar que o PC desliga sozinho e a fonte for genérica ou antiga.
3. Cooler de torre, se a limpeza, a pasta e a curva não tirarem a CPU dos 95 °C.
4. Processador (só depois da GPU, que é o gargalo do FPS):
   - A placa aceita **até 65 W** (manual, p. 2).
   - A P10.08 já inclui as famílias Matisse (Ryzen 3000, desde a 5.40) e Vermeer, Cezanne e Renoir (Ryzen 5000, 5000G e 4000G, desde a 7.30), segundo as notas oficiais da página de BIOS.
   - Candidatos de 65 W: Ryzen 5 5600, 5600X, 5500, 5600G e Ryzen 7 5700X. **Confirmar cada modelo na lista oficial de CPUs da placa**: a aba de CPU do site da ASRock não carregou aqui, e posts de fórum divergem sobre a BIOS mínima.
   - Fora por passar de 65 W: 5800X, 5800X3D, 5900X e 5950X.

---

## Fontes
- ASRock, BIOS da A320M-HD: https://www.asrock.com/mb/AMD/A320M-HD/BIOS.html
- ASRock, manual da A320M-HD (v1.0, 2017): https://download.asrock.com/Manual/A320M-HD.pdf (especificações p. 2-5; memória p. 21-22; conectores de ventoinha p. 28; UEFI p. 41-59)
- ASRock, manual da A320M-HDV R4.0 (v1.0, out/2020; mesma família, UEFI mais nova): https://download.asrock.com/Manual/A320M-HDV%20R4.0.pdf (OC Tweaker p. 50-51; AMD CBS p. 60-61)
- Microsoft Learn, Event ID 41: https://learn.microsoft.com/en-us/troubleshoot/windows-client/performance/event-id-41-restart
- AMD, página de suporte do Ryzen 5 1600 (cooler Wraith Stealth e Tjmax de 95 °C, vistos só no resumo da busca): https://www.amd.com/en/support/downloads/drivers.html/processors/ryzen/ryzen-1000-series/amd-ryzen-5-1600.html

## Observações de método
- O WebFetch guardou sozinho cópias dos dois manuais em PDF em `C:\Users\Admin\.claude\projects\C--OtimizacaoPC\...\tool-results\`, fora da pasta do projeto. O texto e as telas foram extraídos para a pasta temporária do Claude só para leitura. Nada foi executado.
- Não consegui ler: a lista oficial de CPUs (página carregada por JavaScript), a página da AMD (tempo esgotado) nem a lista de `LiveKernelReports` (precisa de administrador).
- Hora do evento 6008: é a última marca de "vivo" que o Windows gravou, então é aproximada.
