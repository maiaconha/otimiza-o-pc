# HD D: (HP MB1000GCEEK 1 TB, "Pred Fail") - resgate, alívio e troca

Objetivo, na ordem: 1) não perder dados; 2) tirar carga do disco; 3) só então desempenho.
Proibido neste disco: chkdsk /r ou /b, varredura de superfície, desfragmentar/otimizar, benchmark pesado, cópias em paralelo.

## 2026-11-25 - Fase 1, diagnóstico (só leitura)

### Disco e eventos (18:00)
- Win32_DiskDrive: disco 1 = MB1000GCEEK, série WCAW36638045, firmware HPG1, **Status "Pred Fail"**. D: "BKP" 29,6 GB livres de 931,5.
- O log do Sistema só vai até 18/11 (o PC foi formatado). De 18/11 a 25/11, no **disco 1 (HD)**: disk 153 (E/S refeita) x145,
  storahci 129 (reset da porta) x85, disk 52 (SMART prevê falha) x17, disk 7 (bloco defeituoso) x4.
  Pico em 20/11 (117 x 153 e 50 x 129, entre 19:25 e 20:27). Desde 23/11: só disk 52 e disk 7.
- Os disk 153 caem em ~145 endereços diferentes espalhados pelo disco inteiro, em rajadas junto com resets da porta SATA.
  Isso parece mais com o disco travando sob carga ou com problema de cabo/porta do que com uma região só estragada.
  O atributo SMART 199 (CRC) vai dizer se o cabo entra na história.
- **Correção do que se achava:** os avisos Ntfs 98 "precisa de verificação" e o Ntfs 55 (corrupção, 20/11 02:42) são do
  **C: (SSD)** e das cópias de sombra dele, **não do D:**. O D: aparece como "saudável" em todos os Ntfs 98.

### Desligamentos inesperados (achado lateral, mas pesa no resgate)
- 6008 "desligamento inesperado": 18/11 06:03, 19/11 10:17 e 19:40, 20/11 02:42 e 15:18, 23/11 16:40 e 17:08, 25/11 18:25
  (8 em 8 dias). Sem Kernel-Power 41 registrado, sem WHEA, sem minidump: parece queda de energia ou corte da fonte, não tela azul.
- O de 20/11 02:42 bate com o Ntfs 55 (corrupção no C:). Desligar de repente durante gravação estraga o sistema de arquivos.
- O de 25/11 18:25 aconteceu durante uma leitura leve de metadados no D: (sem nenhum erro de disco antes).
- A pessoa confirmou: **a causa é a tomada** (não é a fonte nem a temperatura). Vale incluir um nobreak simples na compra,
  porque cada queda no meio de uma gravação arrisca o C: e o HD (e o disco novo).
- Consequência para o resgate: cópias retomáveis (robocopy pula o que já foi copiado), uma de cada vez, e conferência no fim.

### Quem usa o D: (18:08, 60 s parado)
- D: 100% ocioso: 0 leituras e 0 gravações. Dropbox **fechado** (não roda desde 23/11 22:53; a pessoa confirmou que está fechado).
- Indexador do Windows: o D: **não está** no escopo (só C:\Users e Menu Iniciar). Não precisa mexer.
- Apps da Loja/Xbox instalados no D:: nenhum registrado. `D:\WindowsApps` está vazio e `D:\WpSystem` é resto.
  `D:\xbox\Minecraft Dungeons II` (8,9 GB) é resto da instalação antiga.
- Steam: biblioteca ativa em **`D:\Dropbox\SteamLibrary`** (~22 GB de jogos dentro da pasta do Dropbox). `D:\SteamLibrary` está vazia.
- Leitura de metadados durante o levantamento: ~180 leituras/s de 4 KB, **5 ms por leitura**, disco ~89% ocupado
  (normal para essa tarefa; bem melhor que os 160-230 ms de 14/11 com o Dropbox ligado).

### Tamanho das pastas (scripts\hdd_levantamento.ps1, só metadados, 822 s, medicoes\hdd\pastas_D_20261125_181025.csv)
- Total gravado no D:: **896 GB**. Dentro de `D:\Dropbox`: **714 GB no disco + 137,5 GB "somente on-line"** (1,06 milhão de arquivos).
- A raiz foi movida para dentro do Dropbox em 12/11. Pastas da raiz como `BACKUP antes de formatar 2026-11-12`, `Documents`,
  `Avid`, `zelda ipa`, `emuladores sw2` são **cascas vazias**. O backup de verdade está em
  `D:\Dropbox\BACKUP antes de formatar 2026-11-12` (16,5 GB no disco + 1,1 GB só na nuvem) e
  `D:\Dropbox\BACKUP formatacao 2026-11-14` (14,0 GB + 0,5 GB).
- Fora do Dropbox (só existe no D:, sem nuvem): Kart Recomp 45,7, Triforce 33,4 (romfs 24,4), mkw-recomp 25,1,
  GameSources\Zelda NUP 23,9 (1 arquivo), nxnative 11,2, xbox 8,9, VampireSurvivorsModding 5,4, ChatGPT\Codex 5,3,
  Restaurar 5,3, downloads 2026 5,0, SSD-Archive 2,9, Games 2,7, NS Port Builder 2,6, tranqueira 1,7, LongshotBuild 1,5,
  NX2Apple 1,1, Tools 0,4, Spotify iPhone backup 0,28 (GB).

### Dropbox: o que já está na nuvem (scripts\hdd_dropbox_sincronia.ps1, só leitura de atributos)
- Lê a marca "sincronizado" do Windows (Cloud Files API) de cada arquivo, sem abrir o conteúdo.
- Resultado parcial (antes do desligamento): `backup 2026` = 69,6% sincronizado, **7.130 arquivos nunca enviados + 229 não
  sincronizados = 3,9 GB só no HD**. `backup` 63% e `backup 2025` 70% na amostra. Ou seja: **o Dropbox não terminou de
  enviar; "está no Dropbox" não garante que está na nuvem.**

### Dropbox: resultado completo (19:3x, 228 mil arquivos conferidos; medicoes\hdd\dropbox_sincronia_*.csv)
- "Pendente" = arquivo que só existe no HD (nunca enviado ou não sincronizado). Conferência completa nas pastas pessoais:
  | Pasta | % na nuvem | Pendente (GB) |
  |---|---|---|
  | BACKUP antes de formatar 2026-11-12 | 99,4% | 0,07 |
  | BACKUP formatacao 2026-11-14 | 45% | **12,6** |
  | backup 2026 | 70% | 3,9 |
  | backup pc dnv pqp | 86% | 3,6 |
  | medal2 | 73% | 8,6 |
  | videos | 28% | 6,5 |
  | ZeldaNX | 5% | 5,7 |
  | good shit | 40% | 5,2 |
  | desktop etc | 96% | 4,7 |
  | workspace | 25% | 3,1 |
  | vsworkspace backup | 93% | 1,9 |
  | chatgpt backup | 6% | 1,8 |
  | omori backup | 60% | 1,65 |
  | gpt | 98% | 1,1 |
  | VSLab, claudookies, Documents, Imagens, Clips, ClaudeExports, Músicas HDD, sims 4 backup | 97-100% | < 0,7 cada |
- Por amostra (400 arquivos): downloads 2026 (73%, 11 GB pendentes só na amostra), downloads 2025 e download (80%),
  Roms 8%, Games 12%, SteamLibrary 9% (repostos: jogos/ROMs), topaz 47%, backup 63%, backup pc 2.0 52%.
- **Boa notícia:** o backup de antes de formatar (12/11) já está 99,4% na nuvem. **Má notícia:** ~62 GB das pastas pessoais
  conferidas por inteiro (e mais nas amostradas) só existem no HD.
- Atenção: `BACKUP antes de formatar 2026-11-12\Opera Passwords.csv` = senhas em texto puro, sincronizadas no Dropbox.
  Não foi aberto. Sugestão: a pessoa apaga depois de importar num gerenciador de senhas.
- Fora do Dropbox, sem cópia na nuvem: VampireSurvivorsModding 5,4 GB (não existe no C:), Restaurar 5,3 (saves, Steam
  userdata, histórico do Codex, mods do VS), ChatGPT\Codex 5,3 (sessões de 15/08 em diante), SSD-Archive\Codex 2,9,
  Spotify iPhone backup 0,28 (20/11). Projetos de recompilação (Kart/mkw/Triforce/nxnative/GameSources): a maior parte
  é dado gerado ou dump de jogo (repostos); só as fontes/prompts próprios importam (ex.: Triforce\prompts 0,5 GB).
