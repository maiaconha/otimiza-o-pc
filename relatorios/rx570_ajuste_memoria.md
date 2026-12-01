# RX 570: o ajuste que falta é a memória de vídeo (01/12/2026)

## Sua placa (CPU-Z, 01/12)
- **MSI Radeon RX 570 4 GB** (Polaris 20 XL, 2048 núcleos, 32 ROPs), BIOS da placa `113-V341...`, PCIe x16.
- **Memória GDDR5 da Samsung.** Na linha RX 400/500, a Samsung é a memória que mais aceita aumento de velocidade e tempos mais curtos.
- A RX 570 é limitada principalmente pela **velocidade da memória de vídeo** em jogos pesados (Zelda, Fortnite). Aumentar a memória rende mais que aumentar o núcleo, e esquenta bem menos.

## O que já está aplicado (perfil Global)
Núcleo 1310 MHz a 1075 mV (undervolt), VRAM **1850** MHz, potência +20%, curva de ventoinha. Passou no Stress Test de 10 minutos.

## O que falta tentar (no Adrenalin → Desempenho → Ajuste → Ajuste de VRAM)
Faça uma mudança por vez. Depois de cada uma, rode o **Stress Test** por 5 minutos e **feche o Adrenalin**.

| Etapa | Frequência máx. da VRAM | Memory Timing | Se falhar (tela preta, driver reinicia, pontinhos coloridos) |
|---|---|---|---|
| A | **1950** | Automatic | volte para 1850 e pare aqui |
| B | **2000** | Automatic | volte para 1950 |
| C | a melhor que passou | **Memory Timing Level 1** | volte para Automatic |
| D | a melhor que passou | **Memory Timing Level 2** | volte para Level 1 |

- **Não passe de 2000 MHz.** Nas RX 570, a memória muda de "tabela de tempos" logo acima disso, e o próprio teste do TechPowerUp travou em 2040 ([review Sapphire RX 570 Pulse](https://techpowerup.com/review/sapphire-rx-570-pulse/33.html)).
- **Pegadinha da GDDR5:** quando a memória passa do limite, a placa às vezes **corrige os erros em silêncio e fica MAIS LENTA**, sem travar nem mostrar defeito. Por isso, "passou no teste" não basta: **é preciso medir o FPS**.

## Como medir (5 minutos, num jogo que pesa na placa)
1. Abra o Zelda (nightly), vá para **o mesmo ponto da Floresta Kokiri** e fique parado olhando para o mesmo lado por 30 segundos. Anote o FPS do contador.
2. Feche o jogo, mude **uma** coisa no Adrenalin e repita no mesmo ponto.
3. Fique com a combinação de **maior FPS**, não com a de maior número no Adrenalin.
4. (Ou peça para a IA ler o `last-launch.log` do Longshot, que registra o FPS a cada 120 quadros, e comparar os horários.)

Ganho esperado: de 1850 para 2000 MHz são +8% de banda de memória. Com Memory Timing Level 1/2, muitas placas Samsung ganham mais alguns por cento. Algo entre **3 e 8% de FPS** nos jogos limitados pela placa (estimativa; só a medição confirma).

## O que NÃO vale a pena
- **Editar a BIOS da placa** (PolarisBiosEditor, "straps" de mineração): é ferramenta não oficial, pode inutilizar a placa e os drivers novos rejeitam BIOS modificada sem truques de segurança. Fica de fora.
- **Subir o núcleo além de 1310 MHz:** essa placa MSI já chegou a 84-88 °C em jogo (novembro). Mais núcleo é mais calor com pouco ganho.
- **Potência acima de +20%:** pelo mesmo motivo do calor.
- **Drivers modificados (NimeZ e similares):** exigem desligar a checagem de assinatura do Windows e o anti-cheat do Fortnite bloqueia.
- **Agendamento de GPU por hardware (HAGS), Smart Access Memory, AFMF e RSR:** a RX 570 não tem.
