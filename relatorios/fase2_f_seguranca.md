# FASE 2, frente (f): Segurança, VPNs e software de rede

Data: 2026-11-09. Tudo foi lido **sem administrador e sem mudar nada** no PC. Nenhum script foi executado.
Foco pedido pela pessoa: **desempenho** (Fortnite primeiro, PC em geral). Segurança vai como resumo curto no fim.

## Resumo em 5 linhas
1. **O Spotify (modificado com Spicetify) abre cerca de 60 conexões TCP por segundo para o DNS do provedor.** São 7.300 a 7.400 conexões presas em TIME_WAIT o tempo todo. Isso explica os avisos de portas TCP esgotadas (Tcpip 4227 95x e 4231 31x). Só o processo de rede do Spotify gasta 7% de um núcleo, dois terços em kernel.
2. **Urban VPN:** o serviço gasta 0,7% de um núcleo mesmo desconectado. A extensão "Urban VPN Proxy" está no Opera GX com acesso a todos os sites. Ela não causa o esgotamento de portas.
3. **Nenhum minerador ou processo estranho.** Tailscale (sem uso desde 25/10), Radmin (em uso), Teredo, IIS e MSMQ pesam pouco: menos de 1% de CPU no total e cerca de 0,2 GB de RAM reservada.
4. Na placa de rede Ethernet só há filtros da Microsoft. Nenhuma VPN coloca driver de filtro (NDIS) no caminho do Fortnite. Os filtros WFP precisam do script admin.
5. Segurança: firewall desligado nos 3 perfis, SmartScreen desligado por política e Windows sem atualizações. O Defender está em dia, mas tem 2 ameaças marcadas como "permitir" e um histórico de cracks.

---

## 1. Achados de desempenho, em ordem de impacto

### 1.1 Spotify: rajada de DNS por TCP e esgotamento de portas (impacto ALTO para estabilidade de rede)
**Evidência**
- `netstat -ano` em 4 momentos ao longo de cerca de 1 hora: TIME_WAIT total 7.569; **7.308 a 7.387 vão para `138.97.36.35:53`** (DNS do provedor, configurado por DHCP). O pool de portas dinâmicas tem 16.384 portas, menos cerca de 560 reservadas (Hyper-V e outros).
- Conexões ainda abertas para a porta 53, em 6 amostras: todas de **PID 2304, `Spotify.exe --utility-sub-type=network.mojom.NetworkService`** (SYN_SENT e FIN_WAIT_1).
- Ritmo: com 120 s de TIME_WAIT (valor padrão, `TcpTimedWaitDelay` não alterado), cerca de 7.350 conexões presas equivalem a **~61 conexões DNS por TCP por segundo**, sem parar.
- CPU acumulada em 6 h de uso: processo de rede do Spotify (2304) com **1.005 s de kernel + 544 s de usuário = 7,1% de um núcleo**; processo principal (12944) com mais 5,4%. O trabalho do TCP/IP em interrupções e DPC não entra nessa conta.
- Eventos: 4227 (95x) diz literalmente que a porta local "foi usada recentemente para conectar ao mesmo ponto de extremidade remoto". É esse o padrão (sempre o mesmo IP:53). Os eventos 4231 (TCP) e 4266 (UDP) aparecem **1 vez por boot, de 3 a 120 minutos depois de ligar** (o Windows limita a repetição), desde 10/10. O Spotify abre com o Windows (`HKCU\...\Run\Spotify --autostart`).
- O Spotify está modificado: pastas `%APPDATA%\spicetify` e `%LOCALAPPDATA%\spicetify`, `Apps\xpui` desempacotada (18/10) com `spicetify-config.json`, ivLyrics e lyrics-plus. Os .exe/.dll do Spotify estão com assinatura válida. O Defender tem a ameaça 2147916156 (Trojan:Win64/Lazy.AZL!MTB, arquivo temporário do Spotify, 28/07) marcada como **Permitir**.
- O UDP 4266 ainda **não está provado** como sendo do Spotify. Hoje há só 167 portas UDP abertas (Spotify 31). Hipótese: o resolvedor do Chromium dentro do Spotify troca para TCP quando o UDP falha. O script admin captura 15 s de DNS para ver quais nomes são consultados.

**Por que importa para o Fortnite:** o jogo usa UDP para a partida e TCP/HTTPS para login, matchmaking e voz (EOS). Quando o pool de portas esgota, novas conexões falham. Isso aparece como erro de conexão, demora para entrar em partida ou queda de voz. O custo de CPU é pequeno (cerca de 1% da CPU total), mas é contínuo e quase todo em kernel.

**Teste que a pessoa pode fazer (sem admin, sem risco):** fechar o Spotify pela bandeja, esperar 2 minutos e rodar:
`(netstat -ano -p tcp | Select-String ':53\s+TIME_WAIT').Count`
Se cair de cerca de 7.300 para perto de zero, está confirmado.

**Ação proposta (decisão da pessoa; nada disso está em script)**
- Desfazer a modificação com a ferramenta oficial do próprio Spicetify (`spicetify restore`) ou reinstalar o Spotify oficial. Depois, medir de novo com o comando acima.
- Enquanto isso, **fechar o Spotify antes de jogar**. Tirar o Spotify da inicialização é assunto da frente (a).
- Ganho: fim de cerca de 7.300 conexões presas e dos avisos 4227/4231 (provavelmente também do 4266), e cerca de 7% de um núcleo de volta (o processo de rede do Spotify).
- Contrapartida: perde os temas e extensões do Spicetify (letras).
- Risco: nenhum para o sistema.

### 1.2 Urban VPN (impacto MÉDIO: CPU parada, privacidade)
**Evidência**
- Versão 5.2.3.9170, instalada em 28/09/2026 (pasta `C:\Program Files\UrbanVPN`). Serviço `UrbanVPN-Service` (automático, LocalSystem, assinado por "Urban Cyber Security Inc.", PID 4164), `UrbanVPN-Updater` (manual) e `HKLM\...\Run\UrbanVPN` (abre o atualizador, que reabre o app minimizado).
- Agora: VPN desconectada. A interface não está aberta, há 1 conexão TCP (67.43.235.186:443), escuta só local (127.0.0.1:19206) e nenhuma porta UDP.
- **CPU parada: 77 s de kernel + 78 s de usuário em 6 h = 0,71% de um núcleo**, sem estar conectada. RAM reservada de 12 MB.
- Drivers: `wireguard.sys` (WireGuard, instalado e parado) e os arquivos do ovpn-dco na pasta, sem serviço instalado. Nenhum filtro NDIS na placa Ethernet.
- DNS: só **5 dos 129** eventos 1014 são `geo.urban-vpn.com`. A FASE 0 tinha atribuído todos à Urban; corrigido na seção 1.6.
- **Extensão "Urban VPN Proxy" 5.15.0 no Opera GX**, instalada em 29/07/2026 e atualizada hoje. Ela tem permissão em `<all_urls>`, `proxy`, `scripting`, `tabs`, `webRequest` e `management`, e roda scripts em todas as páginas http/https.
- Modelo de negócio (fontes externas):
  - A versão grátis funciona como rede P2P no estilo Hola: você usa a banda de outros usuários e eles usam a sua ([TechRadar](https://www.techradar.com/reviews/urban-vpn), [Tom's Guide](https://www.tomsguide.com/computing/vpns/urban-vpn-review)).
  - A política de privacidade prevê coleta de páginas visitadas e "clickstream", compartilhados com a BiScience (empresa de dados ligada à Urban).
  - Em dez/2025 a Koi Security mostrou que a extensão, a partir da 5.5.0, capturava conversas com ChatGPT, Claude, Gemini e outros e as enviava à empresa ([Infosecurity Magazine](https://infosecurity-magazine.com/news/urban-vpn-proxy-harvesting-ai-chats), [The Register](https://www.theregister.com/2025/12/16/chrome_edge_privacy_extensions_quietly/)).
  - Na 5.15.0 instalada não achei os nomes desses sites em texto aberto, mas o código pode estar ofuscado. A pessoa usa ChatGPT e Claude no PC.
  - Nas medições de hoje não vi tráfego de "nó de saída" (a banda compartilhada geraria muitas conexões). Isso não exclui uso em outros momentos.

**Ação proposta:** `fase2_f_aplicar.ps1 -UrbanVPN`, que usa o desinstalador oficial MSI `{BBE3128A-945A-47BF-B2ED-B669EC12AFE8}` com backup do registro e dos serviços. A extensão sai à mão em `opera://extensions`.
- Ganho: 0,7% de um núcleo parado, um serviço LocalSystem e um driver a menos, e menos falhas de DNS. Ganho grande de privacidade.
- Contrapartida: perde a VPN grátis, se for usada para algo (por exemplo, mudar de país).
- Risco: baixo. O desinstalador é oficial e o programa pode ser reinstalado do site oficial.

### 1.3 IIS, MSMQ e ativadores WCF ligados sem uso aparente (impacto BAIXO em desempenho)
- Serviços W3SVC (porta 80, só a página padrão `iisstart.htm`; `C:\inetpub` criada em 04/08/2026), WAS, MSMQ (portas 1801, 2103, 2105, 2107), NetMsmqActivator, NetPipeActivator e NetTcpActivator, todos rodando.
- Custo medido: cerca de **42 MB de RAM reservada** e CPU quase zero (menos de 3 s em 6 h). São 6 serviços a menos no boot.
- Ação: `fase2_f_aplicar.ps1 -IISeMSMQ` desliga os recursos opcionais sem apagar os arquivos, e `fase2_f_reverter.ps1` religa. O script admin lista antes os nomes exatos dos recursos.
- Contrapartida: se algum programa da pessoa usar servidor web local ou MSMQ (raro em PC doméstico), ele para de funcionar até religar.

### 1.4 Tailscale (impacto BAIXO; parece sem uso)
- Serviço `Tailscale` automático (PIDs 4272 e 5428) com **129 MB de RAM reservada** (a maior parte já em paginação) e CPU quase zero. Driver `wintun` rodando. Atalho na pasta Inicializar de todos os usuários.
- O adaptador está com 169.254.83.107 (desconectado). Último log da interface: 25/10. Rede antiga: `tailc77c9b.ts.net`.
- Eventos: 19 falhas de DNS (`log.tailscale.com` e `_ldap...ts.net`). O DNS 1023 ("tabela de política corrompida", 9x) envolveu as regras NRPT {5abe529b-...} e {30051585-...}, muito provavelmente do Tailscale. **O último foi em 18/10 e a tabela NRPT hoje está vazia: o problema não está ativo.**
- Ação, se a pessoa não usa: `fase2_f_aplicar.ps1 -Tailscale` (desinstalador oficial MSI). Ganho: cerca de 130 MB de memória reservada, 1 driver e 1 serviço.

### 1.5 Radmin VPN (impacto MUITO BAIXO; parece em uso)
- `RvControlSvc` automático, 0,09% de um núcleo, 11 MB. Adaptador conectado (26.198.151.156) e `service.log` gravado hoje às 03:05, então está em uso.
- A rota padrão do Radmin tem métrica 9257, contra 25 da Ethernet: **o tráfego do Fortnite não passa por ele**.
- Ação: manter, se a pessoa joga em LAN pelo Radmin. Se não usa mais, `-Radmin`.
- Atenção (segurança): com o firewall desligado, os outros membros da rede Radmin alcançam as portas do PC (SMB 445, NetBIOS 139 etc.).

### 1.6 Teredo, DNS 1014 e domínios estranhos (impacto desprezível)
- Teredo: tipo `enterpriseclient` (alguém mudou; o padrão é `default`), estado *qualified*, renova com `win1910.ipv6.microsoft.com` a cada 30 s. O PC já tem IPv6 nativo do provedor e o Fortnite não usa Teredo. **Sem ação**: o ganho seria zero e o Xbox/Game Bar pode precisar dele.
- DNS 1014 (129x em 30 dias), por nome:
  - win1910.ipv6.microsoft.com 31 (Teredo)
  - user-sync.alkimi-onboarding.com 16
  - extensions.socalifornian.live 15
  - Tailscale 19
  - geo.urban-vpn.com 5
  - dns.alidns.com 4
  - dns.google 4
- Os dois domínios estranhos não estão na extensão da Urban e não aparecem em fontes públicas; origem não identificada. Não pesam no desempenho.

### 1.7 Malware e mineradores: nada encontrado
- CPU parada (3 amostras de 2 s, 12 núcleos lógicos): Opera 21% e 12% da GPU 3D (navegador em uso); o resto ficou abaixo de 10% (powershell e WMI eram as próprias consultas). Nenhum processo desconhecido usando CPU ou GPU.
- 238 processos: nenhum .exe sem assinatura rodando de AppData, Temp, ProgramData ou Public. Sem assinatura, fora disso: HidCerberus.Srv (BetterJoy, de `D:`), Sunshine (código aberto, parado) e Music Presence (no Run, de `D:\downloads 2025`, fechado).
- Winlogon (Shell=explorer.exe, Userinit padrão), AppInit_DLLs vazio, AppCertDlls ausente, IFEO sem "Debugger" (só MitigationOptions, incluindo as de proteção que o Tailscale coloca nos próprios .exe), SilentProcessExit vazio, `hosts` sem linhas ativas.
- 193 tarefas agendadas visíveis, nenhuma com script solto, AppData/Temp ou repetição curta. A `StartCNHealth` (AMD) aponta para `ATICMD.exe`, que não existe mais (inofensivo). A pasta `System32\Tasks` completa só com admin.
- Defender: 20 detecções desde 28/07, todas resolvidas (nenhuma ativa; "DidThreatExecute = False"). Detalhes na seção 3.

### 1.8 Drivers de filtro de rede e tempo de kernel
- Na placa Ethernet (Realtek) e no adaptador Radmin só há filtros NDIS da Microsoft: WFP inferior e superior, `pacer` (QoS), `ndiscap` (captura, ativo só durante captura) e os do Hyper-V (`l2bridge`, `l1vhlwf`). Nenhuma VPN coloca driver no caminho da Ethernet.
- Drivers de túnel: `wintun` (Tailscale, rodando), `RvNetMP60` (Radmin, rodando), `wireguard` (Urban, parado), `parsecvusba` (Parsec, rodando). Só agem no tráfego do próprio adaptador.
- Os filtros e callouts WFP de terceiros (VPN, Vanguard, Hyper-V) só podem ser lidos com admin: ver o script na seção 4.
- **Conclusão para o kernel de 22 a 27% no jogo:** o software de rede desta frente explica pouco, por volta de 1 a 2% (Spotify, se estiver aberto, mais a Urban). As causas maiores devem estar em outras frentes: paginação com SSD quase cheio, hipervisor/VBS ativo e drivers.

---

## 2. Decisões exclusivas da pessoa
1. Spotify: desfazer o Spicetify (`spicetify restore`) ou reinstalar o oficial; fechar antes de jogar. (Ninguém além da pessoa mexe nisso.)
2. Desinstalar a Urban VPN e remover a extensão "Urban VPN Proxy" do Opera GX.
3. Desinstalar o Tailscale (se não usa) e a Radmin VPN (só se não joga mais em LAN por ela).
4. Desligar IIS, MSMQ e WCF.
5. Tudo da seção 3 (firewall, SmartScreen, Defender, Windows Update, reinstalação).

## 3. Segurança do Windows X-Lite (resumo curto)
- **Firewall desligado nos 3 perfis** (configuração local, não é política; já estava assim antes de 31/10). Portas abertas para a rede e para a Radmin: 80, 135, 139, 445 (C$, D$, ADMIN$), 1801 (MSMQ), 2179, 5357 e 26762 (HidCerberus, sem assinatura, roda como SYSTEM). Comando para a PESSOA, se quiser: `netsh advfirewall set allprofiles state on` (como admin). Contrapartida: algum jogo de LAN pode pedir permissão na primeira vez.
- **SmartScreen desligado por política** (`HKLM\SOFTWARE\Policies\Microsoft\Windows\System\EnableSmartScreen=0`) e `webthreatdefsvc` desativado. UAC no padrão (EnableLUA=1, ConsentPromptBehaviorAdmin=5).
- **Windows Update pausado até 3000**, `NoAutoUpdate=1`, versão travada em 26H1 Canary build 28000.1, sem nenhuma cumulativa: falhas de segurança descobertas depois da imagem ficam abertas.
- **Defender ligado e em dia** (tempo real, proteção contra adulteração, assinaturas de 08/11; é o único antivírus, sem dois ao mesmo tempo). Porém:
  - 2 ameaças estão liberadas (Lazy.AZL no Spotify e Kepavll no OnlineFix64.dll). Comando para a PESSOA: `Remove-MpPreference -ThreatIDDefaultAction_Ids 2147916156,2147939874` (admin).
  - PUA está só em auditoria. Verificação completa nunca foi feita.
  - Histórico de 20 detecções vindas de cracks e ferramentas de pirataria (GenP, FL Studio, OnlineFix, CreamInstaller, LuaTools, hoje `Lichii-Shader-Sync.exe`). Esse é o caminho mais comum de malware.
- **Serviço órfão `LDPlayerENSvr`**: automático, como SYSTEM, aponta para um .exe inexistente numa pasta de `D:` que qualquer programa pode modificar, então qualquer programa pode ganhar SYSTEM no boot. Correção: `-LDPlayerOrfao`.
- Opção de fundo: **reinstalação limpa com a mídia oficial da Microsoft** (Windows 11 estável, não Canary). Custo: 2 a 4 horas mais reinstalar os programas, e salvar antes os dados (o HD `D:` está falhando). Benefício: atualizações e suporte oficiais, segurança e nenhuma modificação desconhecida da imagem. Sem isso, as frentes de desempenho continuam valendo.

## 4. O que precisa de administrador
`C:\OtimizacaoPC\scripts\fase2_f_leitura_admin.ps1` (**só leitura**, não executado). Ele lê:
- exclusões do Defender;
- todas as tarefas em `System32\Tasks`;
- filtros, callouts e provedores WFP (`netsh wfp show filters` e `show state`);
- recursos opcionais ligados;
- donos das conexões DNS com `netstat -b`;
- sessões SMB abertas por outras máquinas;
- uma captura de 15 s só da porta 53 com o `pktmon` do Windows, para ver quais nomes o Spotify consulta (pular com `-SemCapturaDNS`).

Resultados vão para `medicoes\f_admin_<data>` e o log para `logs\`.

## 5. Scripts preparados (NÃO executados; sintaxe conferida com o Parser, UTF-8 com BOM)
- `scripts\fase2_f_aplicar.ps1`: opções `-UrbanVPN`, `-Tailscale`, `-Radmin`, `-IISeMSMQ`, `-LDPlayerOrfao` e `-DryRun`.
  - Faz backup em `backups\f\<data>` (registro, serviços, lista de recursos) e grava o log em `logs\`, terminando com FIM OK ou FIM ERRO.
  - Usa só os desinstaladores MSI oficiais (a janela do programa abre e a pessoa confirma). Mede as portas antes e depois.
- `scripts\fase2_f_reverter.ps1`: religa os recursos desligados e reimporta o serviço LDPlayer. Programas desinstalados só voltam pelo site oficial (a pessoa baixa).

Fontes: [TechRadar, análise da Urban VPN](https://www.techradar.com/reviews/urban-vpn), [Tom's Guide, análise da Urban VPN](https://www.tomsguide.com/computing/vpns/urban-vpn-review), [Infosecurity Magazine, coleta de conversas de IA](https://infosecurity-magazine.com/news/urban-vpn-proxy-harvesting-ai-chats), [The Register, extensões de "privacidade"](https://www.theregister.com/2025/12/16/chrome_edge_privacy_extensions_quietly/).
