# Prompt para uma nova sessão do Claude Code: o HD D: (lento e falhando)

Copie tudo abaixo da linha para uma sessão nova aberta em `C:\OtimizacaoPC`.

---

Você vai cuidar do HD secundário deste PC (unidade `D:`), que está muito lento para ler e está falhando. Trabalhe em
`C:\OtimizacaoPC` e siga o `CLAUDE.md` de lá (português simples, diagnóstico só leitura, nada aplicado sem aprovação,
backup + `-DryRun` + reversão, nada apagado de vez, scripts elevados que a pessoa roda com UAC). Leia antes o
`PROJECT_STATUS.md` e a seção do HD no `PROGRESSO.md`. Não mexa no Longshot nem na paginação (outra sessão cuida disso).

## O objetivo, na ordem
1. **Não perder dados.** O disco está em falha física: o primeiro trabalho é tirar dele o que importa e não existe em outro lugar.
2. **Tirar carga do disco**: menos leituras e gravações significam menos travadas no PC e mais tempo de vida para o disco.
3. **Só então, desempenho**: o que ainda for preciso deixar no D: deve ser lido do jeito menos sofrido possível.
"Otimizar" aqui NÃO é desfragmentar nem consertar setores: é salvar, aliviar e planejar a troca.

## Fatos medidos em 25/11/2026 (confira de novo antes de agir)
- Disco: HP **MB1000GCEEK** 1 TB (série WCAW36638045, firmware HPG1, SATA). O Windows informa **Status = "Pred Fail"**
  (o SMART prevê falha). Em 09/11 o HWiNFO mostrou **13 setores pendentes e 13 incorrigíveis**, 52-59 °C.
- Volume `D:` "BKP", NTFS, **29,6 GB livres de 931 GB** (~3%: NTFS pequeno e cheio fragmenta e fica ainda mais lento).
- Log do Sistema, só nos últimos 7 dias: **disk 153 x145** (E/S refeita), **storahci 129 x85** (reset do dispositivo),
  **disk 52 x15** (SMART prevê falha), **disk 7 x4** (bloco defeituoso), **Ntfs 98 x25** (volume precisa de verificação),
  Ntfs 55 x1. O último foi em 25/11 às 17:50.
- Em 14/11 a leitura chegou a **0,8-3 MB/s** com o disco 100% ocupado e 160-230 ms por leitura. Na época, o Dropbox
  sincronizando no D: era o maior culpado.
- O SSD C: (Kingston A400 240 GB) tem só 33,6 GB livres e ~16% de vida: ele **não** é destino para tudo.
- O que está no D: hoje (pastas da raiz): `BACKUP antes de formatar 2026-11-12` (**provavelmente a única cópia do backup
  feito antes de formatar**), `Dropbox` (pasta ativa do Dropbox: `D:\Dropbox`), `Manwemissthecurls Dropbox`, `Documents`,
  `downloads 2026` (IPAs do Zelda de 3-5 GB), `zelda ipa`, `Spotify iPhone backup`, `SSD-Archive`, `Restaurar`, `Avid`,
  `ChatGPT`, `Games`, `GameSources`, `SteamLibrary`, `WindowsApps`/`WpSystem`/`xbox` (apps da Loja e do Xbox instalados
  no D:), `Kart Recomp`, `LongshotBuild`, `mkw-recomp-*`, `NS Port Builder`, `NX2Apple-windows-x64`, `nxnative`,
  `Triforce`, `VampireSurvivorsModding`, `Tools`, `tranqueira`, `emuladores sw2`, `WUDownloadCache`, `Program Files`, `Recovery`.
- Indexador do Windows (`SearchIndexer`) rodando. Antivírus: Defender (não mexer, regra 3).
- WMI do SMART (`MSStorageDriver_*`) dá "Access denied" sem admin. Neste PC faltam classes WMI de disco
  (`Get-PhysicalDisk` falha): use `Win32_DiskDrive`, eventos, e o HWiNFO 8.34 que já está baixado (ver `PROGRESSO.md`),
  ou o `smartctl` do smartmontools **oficial**, só com aprovação de download (regra 6).

## Proibido neste disco (explique à pessoa se ela pedir)
- `chkdsk /r`, `/b`, varreduras de superfície, desfragmentar, "otimizar unidade", benchmarks pesados (CrystalDiskMark
  com arquivos grandes), copiar tudo de uma vez em paralelo, programas "milagrosos" de reparo de HD. Num disco com setores
  pendentes, cada passada a mais pode transformar setores fracos em perdidos.
- `chkdsk /f` só depois de os dados importantes estarem copiados, e com a pessoa decidindo.
- Nada vai para a Lixeira do D: achando que libera espaço: a Lixeira do D: fica no próprio D:.
- Não desligar o Dropbox nem o Defender por conta própria: pausar a sincronização é decisão da pessoa.

## Plano sugerido (ajuste com evidência)
**Fase 1 - diagnóstico (só leitura, rápido, sem estressar o disco)**
- SMART completo: atributos 5 (realocados), 197 (pendentes), 198 (incorrigíveis), 199 (CRC do cabo), 9 (horas),
  194 (temperatura). Compare com os 13/13 de 09/11: se subiu, o disco está piorando rápido. Atributo 199 subindo aponta
  **cabo SATA ou porta** (barato de trocar), não só o disco.
- Quem lê e grava no D: agora (Monitor de Recursos ou `\Process(*)\IO Read Bytes/sec` e `\PhysicalDisk(1 D:)\*`, uma
  amostra a cada 2 s, no máximo 2 min): Dropbox, indexador, Defender, Xbox/Loja, Steam.
- Tamanho de cada pasta do D: (por metadados: não leia o conteúdo dos arquivos). Marque o que **só existe no D:**
  (compare com C:, Dropbox na nuvem, pendrive SanDisk citado no `PROGRESSO.md`).
- Leia as linhas do `PROGRESSO.md` sobre o D: de 13-14/11 (backup para formatar, Dropbox, iloader) antes de propor.

**Fase 2 - resgate (com aprovação, um item por vez)**
- Lista priorizada do que é insubstituível (provável: `BACKUP antes de formatar`, `Documents`, saves, `Spotify iPhone
  backup`, projetos próprios) e do que dá para baixar ou gerar de novo (jogos, builds, IPAs geradas, caches, `WUDownloadCache`).
- Destino: diga quanto cabe no C: sem descer de ~20 GB livres. Para o resto, a pessoa precisa de outro disco, pendrive
  ou nuvem; calcule quanto, e o que vale um HD/SSD novo.
- Cópia com `robocopy` de baixo estresse, **um fluxo só**, com log: `/R:1 /W:1 /XJ /COPY:DAT /DCOPY:T /NP /LOG+:`,
  maiores e mais importantes primeiro, sem `/MT`. Registre os arquivos que falharam (setores ruins) em vez de insistir.
  Confira tamanhos e quantidades, e o hash de uma amostra.

**Fase 3 - aliviar o disco (com aprovação)**
- Dropbox: pausar a sincronização enquanto resgata; depois, propor mover a pasta do Dropbox para fora do D: ou usar
  "somente on-line".
- Tirar o D: do indexador do Windows (configuração reversível, pelo Painel de Controle ou por script com backup).
- Apps da Loja e do Xbox no D: (`WindowsApps`, `WpSystem`, `xbox`) e `SteamLibrary`: listar o que está instalado ali.
  Mover pelos meios oficiais (Configurações > Apps > Mover; Steam > Armazenamento) só o que a pessoa ainda usa.
- Nenhum programa novo gravando no D: (downloads, builds, caches). Ver se os builders de recompilação apontam pastas de
  trabalho para o D:.

**Fase 4 - relatório e decisão**
- Antes x depois: leituras/gravações por segundo no D: parado, % de tempo ocupado, eventos disk/storahci por dia,
  SMART. Recomendação clara: até quando dá para confiar no disco e o que comprar (capacidade, SSD x HD, preço aproximado),
  sem marcas como certeza.

## Como trabalhar
- Antes de cada comando que muda algo, diga o que faz e por quê, e peça aprovação. Scripts em `scripts\hdd_*.ps1`, UTF-8 com BOM,
  `Start-Transcript` em `logs\`, terminando com `FIM OK` ou `FIM ERRO`.
- Medições em `medicoes\hdd\`. Registre tudo num `HDD_PROGRESS.md` e uma linha por mudança no `CHANGELOG.md`.
- A pessoa usa o PC enquanto você trabalha: nada de clicar na tela dela sem conferir a janela em primeiro plano.
- Se uma leitura do D: começar a dar erro ou ficar lentíssima (menos de 5 MB/s por minutos), pare e avise: pode ser
  hora de parar de usar o disco até ter onde pôr os dados.
