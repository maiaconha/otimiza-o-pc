# Tela preta do Cloud Gaming no app Xbox — causa e saídas (11/11/2026)

## Causa, rastreada até o fim
1. O app Xbox **2612.1001.23.0** é uma versão de **teste** (Xbox Insider, "PC Gaming Preview", lançada em 05/11/2026). A versão pública estável é a **2611.1001.10** (03/11/2026).
2. Ao abrir, o processo auxiliar `XboxPcAppFT.exe` monta os cabeçalhos do pedido de configuração (`beige.xboxservices.com`). Um deles, `x-ms-ostriggeredflightids`, é preenchido com o atributo do Windows `TriggeredFlightIds`, lido pela API `AnalyticsInfo.GetSystemPropertiesAsync`.
3. Caminho dentro do Windows (medido): `twinapi.appcore.dll` → `Windows.Internal.Flighting.ClientAttributes` (`FlightSettings.dll`) → `fcon.dll` (Feature Configuration, função `GetCtacPropertyAlloc`). É tudo no próprio processo que pergunta.
4. O `fcon.dll` só põe na lista os testes ("flights") **acionados**, ou seja, aqueles cujo recurso do Windows foi de fato usado. Os testes do aparelho estão em `C:\ProgramData\Microsoft\Windows\OneSettings\FeatureConfig.json` (atualizado em 30/10) e em `WindowsSelfHost\FIDs`. Neste PC há testes configurados (`expId`, `FX_FlightIds` e `MX_FlightIds` vêm cheios), mas nenhum foi acionado. Por isso `TriggeredFlightIds` volta ausente ou vazio.
5. Com o valor vazio, o app manda o cabeçalho vazio. O XAL do Gaming Services recusa: `header.value must not be null or empty` (0x80070057). A configuração do app não carrega (`EnsureAppConfigLoaded` 0x80070057) e o player da nuvem fica preto.
6. As tarefas de Flighting, OneSettings e Censo existem e rodam (resultado 0). A política `DisableOneSettingsDownloads` não está ativa e o `hosts` está limpo. O que falta não é uma peça apagada: os recursos em teste não são usados nesta imagem X-Lite, e a versão de teste do app não trata a lista vazia.
7. No navegador funciona porque o site usa outro fluxo de login, sem esse cabeçalho.

## Saídas, da mais promissora para a menos

| # | Saída | Chance de resolver | Risco | Disco | Como desfazer |
|---|---|---|---|---|---|
| 1 | **Sair do Xbox Insider (PC Gaming Preview) e reinstalar o app pela Store**, que entrega a estável 2611. Exige o app oficial Xbox Insider Hub | **Média-alta**: a 2612 é a suspeita principal; não há confirmação de que a 2611 não manda o mesmo cabeçalho | Baixo: pacotes oficiais; perde só as configurações locais do app | ~0,5 GB | Entrar de novo no programa pelo Insider Hub |
| 2 | **Esperar a próxima versão de teste** (os builds saem a cada ~4 dias; há relato de uma 2701) e relatar o defeito pelo Insider Hub | Média | Nenhum | 0 | — |
| 3 | **Fazer o Windows marcar algum teste como "acionado"**, usando o recurso correspondente a um dos testes do `FeatureConfig.json` | Baixa e incerta: depende de qual recurso a X-Lite manteve | Baixo | 0 | Nada a desfazer |
| 4 | **Reparo "in-place" com ISO oficial da mesma build (26H1)**, mantendo arquivos e programas: volta todos os componentes oficiais | Média: um Windows oficial costuma ter testes acionados, mas não é garantido | **Médio-alto**: imagem modificada, canal Canary; o SSD tem 16% de vida | **20 GB ou mais livres** (hoje há cerca de 10 GB) | Voltar à versão anterior por 10 dias (`Windows.old`) ou pelo ponto de restauração |
| 5 | DISM/SFC com arquivos de ISO oficial | Baixa: não cria testes acionados; só troca arquivos | Médio: a imagem tem arquivos 28000.1 e 28000.2113 misturados | ~6 GB (ISO) | Ponto de restauração |
| 6 | ViVeTool (ligar recursos à força) | Muito baixa: muda recursos, não marca testes como acionados | Médio (ferramenta de terceiros) | 0 | `/reset` do próprio ViVeTool |
| 7 | **Greenlight** (cliente de nuvem de terceiros) | Funciona, mas não melhora: sempre 1080p, sem ajuste de bitrate; v2 em "modo manutenção", com falhas abertas | Médio | ~200 MB | Desinstalar |
| 8 | **Edge no site antigo `xbox.com/play` + Better xCloud**, opcionalmente instalado como app | Já funciona hoje; é onde se consegue a melhor imagem | Baixo | 0 | — |

Já testado sem resultado (10/11): DiagTrack (desfeito), reinício, hora certa, serviços do Xbox Live em Automático, guia do X-Lite (UAC e Windows Update) e update packs (mais antigos que os arquivos atuais).

Atenção: desde novembro de 2026 o Ultimate tem limite de 15 horas por mês de Cloud Gaming. Os testes devem ser curtos.

## Fontes principais
- Notas do PC Gaming Preview (2612.1001.23.0, 05/11/2026): https://support.xbox.com/en-CA/help/hardware-network/xbox-insider-release-notes/pc/delta-ring-browse
- Xbox Wire, novo app só para Insiders (05/11/2026): https://news.xbox.com/en-us/2026/11/05/a-faster-simpler-xbox-experience-is-coming-to-pc-web-and-cloud/
- AnalyticsInfo.GetSystemPropertiesAsync (n:TriggeredFlightIds): https://learn.microsoft.com/en-us/uwp/api/windows.system.profile.analyticsinfo.getsystempropertiesasync
- PatchMyPC, como funciona o rollout controlado (fcon, OneSettings), 06/07/2026: https://patchmypc.com/blog/how-controlled-feature-rollout-actually-works/
- Better xCloud não funciona em play.xbox.com (issue #1028, 08/11/2026): https://github.com/redphx/better-xcloud/issues/1028
- Greenlight, resolução fixa (issue #1751, 04/11/2026): https://github.com/unknownskl/greenlight/issues/1751
- Limite de 15 h/mês (03/09/2026): https://gameinformer.com/2026/09/03/xbox-announces-monthly-hour-limits-to-cloud-gaming-are-coming-in-november
