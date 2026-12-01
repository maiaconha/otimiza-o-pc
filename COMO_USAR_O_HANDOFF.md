# Como passar o projeto para outra IA (Codex do ChatGPT ou Claude em outra conta)

Os arquivos que fazem a "passagem de bastão" ficam todos em `C:\OtimizacaoPC`:
- `AGENTS.md`: o Codex lê esse arquivo sozinho ao abrir a pasta. Ele manda seguir as regras e ler o resto.
- `CLAUDE.md`: as regras do projeto. O Claude lê sozinho; o Codex lê porque o AGENTS.md manda.
- `HANDOFF_CODEX.md`: o estado completo, com projetos, pendências, lições aprendidas e mapa de arquivos.
- `CHANGELOG.md`: tudo o que foi mudado, com data.

Antes de passar, peça para a IA atual atualizar o handoff (prompt 4, lá embaixo).

---

## Opção A — Codex (app do ChatGPT para PC)
1. Abra o app do **ChatGPT/Codex** no PC.
2. Comece uma tarefa nova **local** e escolha a pasta **`C:\OtimizacaoPC`** como projeto ou pasta de trabalho. Se ele perguntar o nível de acesso, escolha o que **pede aprovação** antes de rodar comandos.
3. Cole o **prompt 1** abaixo.
4. Quando ele preparar um script que muda o sistema, você clica "Sim" no UAC, igual fazia comigo.

## Opção B — Claude em outra conta
1. Troque de conta seguindo o `MIGRAR_CONTA_CLAUDE.md`.
2. No app, comece uma sessão nova do **Code** na pasta **`C:\OtimizacaoPC`**. Ou, no PowerShell: `cd C:\OtimizacaoPC` e depois `claude`.
3. Cole o **prompt 2**. Isso gasta muito menos do que retomar a sessão antiga, porque não carrega o histórico de 36 MB.
4. Se quiser a conversa antiga inteira, use `claude --resume 3f2a9501-7cdc-43f4-bbb8-c787dc8ba01f` dentro da pasta (gasta mais limite).

---

## Prompt 1: começar no Codex
```
Você está assumindo um projeto em andamento nesta pasta (C:\OtimizacaoPC). Antes de qualquer coisa:
1. Leia AGENTS.md, CLAUDE.md, HANDOFF_CODEX.md e as últimas 60 linhas do CHANGELOG.md.
2. As regras do CLAUDE.md valem para você: diagnóstico só leitura; nenhuma mudança no sistema sem backup, simulação (-DryRun) e script de reversão; eu rodo os scripts com UAC; nunca apagar de vez; nada de otimizadores "milagrosos"; não mexer em anti-cheat nem em arquivos de jogos; downloads só de fonte oficial, com assinatura conferida.
3. Este Windows não tem Restauração do Sistema nem Defender: use cópia de sombra VSS como ponto de restauração.
4. Fale comigo em português simples, com números medidos.
Depois de ler, me diga em 5 linhas o que entendeu do estado atual e qual pendência você atacaria primeiro, e espere minha resposta.
```

## Prompt 2: começar no Claude (conta nova, sessão nova)
```
Continue o projeto desta pasta de onde a sessão anterior parou. Leia HANDOFF_CODEX.md (vale para você também)
e as últimas 60 linhas do CHANGELOG.md. Siga o CLAUDE.md. Estou com pouco limite: seja enxuto.
Me diga em 5 linhas o estado atual e a próxima pendência, e espere minha resposta.
```

## Prompt 3: pedidos do dia a dia (para qualquer uma das duas)
- Zelda: `Joguei a nightly do Zelda. Leia o last-launch.log como explica o HANDOFF e compare com e sem framegen.`
- RAM: `Fiz a receita da RAM na BIOS (relatorios\bios_ram_receita.md). Confira a velocidade e meça o Mario Kart como o HANDOFF explica.`
- Problema: `O PC travou/desligou. Veja os eventos do Windows e o C:\Windows\Minidump e me diga a causa provável.`
- Checagem: `Rode o scripts\checar_pc.ps1 e me diga o que está pesando.`

## Prompt 4: atualizar o handoff antes de trocar de IA
```
Antes de eu trocar de IA: atualize o HANDOFF_CODEX.md com tudo o que mudou nesta conversa (estado, pendências, lições
aprendidas) e registre as mudanças no CHANGELOG.md. Não apague nada que já está lá; só corrija o que ficou desatualizado.
```

## Se a nova IA fizer algo estranho
- Pediu para desligar antivírus, firewall, UAC ou "otimizar" com programas de terceiros: **recuse**. Isso vai contra o CLAUDE.md.
- Quer apagar algo: peça que mande para a **Lixeira** e confira antes.
- Mudou algo e ficou pior: cada mudança grande tem script de reversão em `scripts\` e backup em `backups\`.
  - Mudanças de 01/12: `scripts\geral_reverter.ps1 -Pasta C:\OtimizacaoPC\backups\geral_20261201_143923` (rodar como administrador).
