# Estado geral dos projetos

Atualizado: 2026-11-24. Retomar sempre por aqui + `PROGRESSO.md` (PC/Fortnite) + `HOOKSHOT_PROGRESS.md` (Zelda).

## Prioridades
1. **Longshot/Hookshot (Zelda OOT no PC)**: tirar as faíscas e o bloom exagerado no RX 570; segurar 30 FPS. Ver `HOOKSHOT_PROGRESS.md`.
2. NX2Apple / iOS (iPhone 16e): depois do Zelda no PC.
3. Triforce, Kart/MKW recomp, gerenciador unificado de recompilações.
4. Windows/PC: ver `PROGRESSO.md` (fases 0-5).

## Sistema (conferido em 24/11)
- **Windows 10 Pro 22H2, build 19045.3324** (o PC foi formatado depois de 12-14/11; a imagem "X-Lite 11 Canary" do
  `PROGRESSO.md` não existe mais. Várias conclusões antigas sobre WMI, serviços e Windows Update precisam ser medidas de novo).
- Radeon RX 570 4 GB, driver 26.5.2 (31.0.21925.1001). Ryzen 5 1600 AF. 11,9 GB de RAM (1,5 GB livres com o Zelda aberto).
- C: 56 GB livres (SSD Kingston A400 240 GB, vida restante 16% em 09/11). D: 29,6 GB livres (**HD com SMART "Pred Fail"**).

## Projetos encontrados (data da última mudança)
| Projeto | Onde | Última mudança | Estado |
|---|---|---|---|
| Longshot v3.2.0 + Launcher 1.2.0 | `%USERPROFILE%\Games\Longshot`, `C:\Recomps\LongshotBuilder*` | 24/11 | **Ativo, rodando** |
| HookshotBuilder v2.3.2 | `%LOCALAPPDATA%\HookshotBuilder`, `C:\Recomps\HookshotBuilder.exe` | 17/11 | Substituído pelo Longshot; sem jogo montado |
| NX2Apple | `C:\Recomps\NX2Apple`, `D:\NX2Apple-windows-x64` | 22-23/11 | Não auditado ainda |
| IPAs do Zelda | `D:\zelda ipa`, `D:\downloads 2026`, `D:\zelda_slim_ipa.py` | 24/11 | Não auditado |
| Triforce | `D:\Triforce`, `%LOCALAPPDATA%\Triforce` | 24/11 | Não auditado |
| Kart Recomp / mkw-recomp 0.1.18 | `D:\Kart Recomp`, `D:\mkw-recomp-0.1.18-windows-x64` | 23-24/11 | Não auditado |
| NS Port Builder, nxnative | `%LOCALAPPDATA%\NS Port Builder`, `D:\NS Port Builder`, `D:\nxnative` | 22-23/11 | Não auditado |
| Pasta Codex (sessões diárias) | `C:\Users\Admin\Documents\Codex\2026-xx-xx` | 22/11 | Histórico de trabalho com ChatGPT/Codex |

## Riscos
- O HD D: está falhando e guarda backups e IPAs: não confiar nele como único lugar de nada.
- Pouca vida no SSD: evitar builds e cópias grandes repetidas no C:.

## Estado em 26/11/2026 (noite) - pausado pela pessoa
- **Longshot (Zelda):** faíscas corrigidas (DLL com o patch #2520); configuração ativa `longshot_env.txt` = FIXMEM
  (STRICT_CUBE, PLAY_SAVE_START_MB=1, GCN_FALLBACK_NOOPT=1, COMPUTE_AT_ONCE=3); opções 67% / 30 FPS / aniso 4x / preset Custom.
  Floresta Kokiri ~22 FPS no ponto mais pesado (limite do RX 570, custo fixo por quadro), 28-30 no resto. Sem travamento por memória.
- **Próximo passo combinado:** encurtar a abertura (~12 min de compilação de fundo): corrigir o falso "0 of 48"
  (`vk_draw.cpp notes_lost_by_driver`, AMD) recompilando só o DLL (receita em HOOKSHOT_PROGRESS.md) + 1 reaquecimento.
  Depois: comentário para a issue #2520 com os resultados (a pessoa publica).
- **SSD:** ~42 GB livres com o Fortnite instalado (37 GB). Pendentes da pessoa: esvaziar a Lixeira, desinstalar Metal Developer Tools,
  rodar `ssd_lixeira.ps1 -Lote 4` com UAC (1,2 GB). Paginação 24-32 GB.
- **HD D:** em falha (Pred Fail); prompt de resgate pronto em PROMPT_HDD.md (outra sessão).

## MKW recomp (Mario Kart World, adriadam10/mkw-recomp) - análise 28/11/2026 (só leitura)
- Instalado em `D:\mkw-recomp-0.1.18-windows-x64\mkw-recomp` (no HD em falha; romfs 22,4 GB / 206 mil arquivos). 0.1.18 é a última
  (lançamentos a cada 1-2 dias, repo ativo hoje, 1.871 estrelas). Correção AMD do "cube flag" (mesma causa da #2520 do Longshot) entrou na 0.1.13.
- Logs 23-24/11: com `fps = auto` o jogo chega a 1,00x de velocidade por longos trechos; com `fps = 60` fica em ~0,6x (câmera lenta).
  `mkw.ini` atual está com `fps = 60`, 720p, tex quarter. Picos de 3,6 s = compilação de pipeline (primeira vez).
- Pelo próprio autor (#460, RX 570 + 2600X): o limite é a CPU rodando a lógica do jogo, não a GPU; ~12,9 GB comprometidos.
  Aqui: Ryzen 1600 AF (mais fraco) e 12 GB. Ganhos prováveis: `fps = auto`/30, temperatura da CPU, rodar do SSD em vez do HD.
- **28/11 tarde (feito sozinho, a pedido):** copiado para o SSD (C:\Games\mkw-recomp-0.1.18\mkw-recomp), ps = auto, 720p.
  Corridas automaticas: 0,97-0,98x de velocidade, ~30 FPS, 1% low ~20-22. A pessoa recusa 540p. Abrir pelo atalho da Area de Trabalho
  'Jogar Mario Kart World.cmd'. Fechar o resto antes de jogar (jogo usa ~12,4 GB). Copia antiga no HD pode ir embora depois (decisao da pessoa).

## Kart Recomp (MIXIDtheSilly/kart-recomp) - pesquisa 28/11/2026 (só leitura)
- GitHub: 124 estrelas, 6 versões de 12/11 a 17/11 (v0.2.1 = a que está em D:\Kart Recomp\NS2\kart-recomp-0.2.1); **nenhum código novo desde 17/11**.
  Branch 120hz-mode arquivada ("shelved"). Autor diz não ter placa AMD; crashes em AMD (#11, #29, #34, #38) abertos.
- Build local: host\out\kart-1.8.0.exe (23/11), no HD. Única execução (24/11) ficou 107 s no carregamento (0,2-3,5 FPS, VRAM cheia),
  **não chegou à corrida**: não dá para concluir FPS. Pede ~14 GB RAM (9,5 GB na corrida desde a 0.2.1); HOST_TEX_SCALE=25 corta ~2 GB de VRAM.
- Refazer no SSD não cabe hoje (C: 11,6 GB livres; romfs 19,5 GB + build). Recomendação: ficar no mkw-recomp; rever o Kart se voltar a ter updates.
- MKW: pré-compilação testada (R4) e desligada de novo: termina, mas leva o jogo a 31 GB e falta memória (ver CHANGELOG).

## Plano combinado em 28/11/2026 (noite)
1. Kart Recomp: compilacao do zero rodando (C:\Games\KartRecomp\kart-recomp-0.2.1-novo, release oficial 0.2.1, BUILD_MP=4,
   dump = C:\Games\KartRecomp\1.8.0 com exefs identica a do MKW e romfs = juncao para o romfs completo do MKW). Build antigo caiu por VRAM cheia;
   testar o novo com e sem HOST_TEX_SCALE=25.
2. Depois: a pessoa volta a paginacao para 24/64 (comando com paginacao_aplicar.ps1 -InicialMB 24576 -MaximoMB 65536 -SemPonto + reiniciar).
3. Longshot: testar a nightly 908 (tem #2158 fallback GCN em memoria de workgroup, #2705 depth/fast Z-clear, #2704 Anti-Lag/mutex) com a
   Launcher 2 portatil (nightly-234) em pasta separada, backup da config do launcher antes; medir no ponto fixo da floresta (metodo estatico).
   v3.2.0 com o patch #2520 fica intacta. A #2520 continua aberta (faiscas voltam na nightly).
4. Depois, com esforco EXTRA, trabalhar no renderizador EM CIMA DA 908: portar #2520, corrigir o falso '0 of 48', atacar o gargalo; mandar upstream.
- Nota: LongshotLauncher\work (perfil PGO e build sa) foi para a Lixeira e ela foi esvaziada: a 1a recompilacao do renderizador sera mais lenta.
- MKW: atalhos 0.1.18 (melhor nos testes) e 0.1.19 na Area de Trabalho; pre-compilacao completa inviavel (12 GB RAM). Fortnite desinstalado pela pessoa.

## MKW recomp - estado em 30/11/2026
- 0.1.20 instalada em C:\Games\mkw-recomp-0.1.18\mkw-recomp (SSD). Melhor configuracao: atalho 'Jogar Mario Kart World (30 + framegen 2x)' = MKW_FPS=30 + MKW_FRAMEGEN=2 (aprovado pela pessoa). Descartados por medicao: REPLAY_PAR=0, QUEUE_HOLD_MS, TEX_POOL_MIN=0 (ruido/sem efeito). Limite: CPU (Ryzen 1600); 60 real depende das proximas versoes (roteiro do autor: 60 fps em corridas, PGO no Windows).
