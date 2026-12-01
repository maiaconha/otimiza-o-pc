# Receita da BIOS: memória RAM (ASRock A320M-HD, BIOS P10.08)

Lido com o CPU-Z 3.02 em 01/12/2026 (`medicoes\cpuz_relatorio.txt`):

| Pente | Tamanho | Fabricante | Velocidade de fábrica | XMP |
|---|---|---|---|---|
| Canal A | 4 GB, 1 rank | sem marca (ID 0000) | DDR4-2400 CL17, 1,20 V | não tem |
| Canal B | 8 GB, 1 rank | genérico (ID 09D5) | DDR4-2400 CL17, 1,20 V | não tem |

Os pentes não têm perfil pronto (XMP). Subir a velocidade é ajuste manual, e o resultado depende da sorte dos chips.
No Ryzen 1600 AF, a velocidade da RAM também acelera a ligação interna entre os núcleos (Infinity Fabric). Ganho esperado de
2400 para 2666: uns 3 a 6% em jogos que dependem do processador (Mario Kart, ports, emuladores). Placa de vídeo não muda.

## Passo a passo (só 1 mudança por vez)
1. Ligue o PC apertando **Del** para entrar na BIOS. Tire foto da tela de **OC Tweaker** antes de mexer.
2. **OC Tweaker → DRAM Frequency:** escolha **DDR4-2666**.
3. **OC Tweaker → DRAM Voltage:** **1.30 V** (o normal de fábrica é 1,20; 1,35 V é o padrão de memórias "gamer", então 1,30 é seguro).
4. Deixe os tempos (timings) em **Auto**.
5. **F10** para salvar e reiniciar.

## Como saber se ficou estável
1. No Windows, abra **Diagnóstico de Memória do Windows** (Iniciar → digite `mdsched` → "Reiniciar agora e verificar"). Ferramenta oficial; leva uns 15-30 minutos. Ao voltar, o resultado aparece numa notificação.
2. Depois, jogue uma corrida do Mario Kart e use o PC normalmente por um dia.
3. Se der **qualquer** erro, travamento ou tela azul: volte para **Auto** na DRAM Frequency e 1.20 V.

## Se o PC não ligar depois da mudança
- Espere: a placa costuma tentar 3 vezes e voltar sozinha para o padrão.
- Se não voltar: desligue da tomada, tire a bateria redonda da placa-mãe por 1 minuto e recoloque (isso zera a BIOS).

## Se 2666 passar em tudo (opcional)
Pode tentar **DDR4-2933 com 1.35 V**. Com pentes genéricos e de tamanhos diferentes, é provável que não segure; se falhar, volte para 2666.

## Travamentos do PC parado (só se continuarem acontecendo)
Nos Ryzen 1000/2000, a AMD tem a opção **Power Supply Idle Control → Typical Current Idle** (em Advanced → AMD CBS →
Zen Common Options; em algumas BIOS ASRock é preciso pôr **OC Tweaker → OC Mode** em AMD CBS para ela aparecer).
Ela corrige travamentos com o PC **parado**, mas desliga um modo de economia (Package C6), então a CPU fica um pouco mais quente
parada. Só usar se os travamentos voltarem com o PC ocioso. Os registros de travamento agora ficam em `C:\Windows\Minidump`.
