"""Gera um app.asar do Greenlight 2.4.2 com mouse mais suave, a partir do ORIGINAL (backup).

Mudancas (so no codigo de entrada do Greenlight):
  1. Multiplicador do mouse: 10 -> --fator (o 10 deixava o mouse rapido demais).
  2. Mouse lido no ritmo cru do mouse (evento pointerrawupdate) em vez de 60 vezes/s
     (pointermove e agrupado pelo Chromium na taxa da tela). Cai para pointermove se nao existir.
  3. O pacote de entrada sai tambem quando so ha mouse na fila (antes o mouse esperava video/controle).
  4. Loop de envio a cada --intervalo ms (era 16).
Reconstroi o arquivo asar (tamanhos, offsets e hashes de integridade) para permitir textos de tamanho diferente.
Uso: python greenlight_asar_patch.py <original.asar> <saida.asar> --fator 3 --intervalo 4
"""
import argparse
import hashlib
import json
import re
import struct
import sys

BLOCK = 4 * 1024 * 1024


def read_asar(path):
    with open(path, "rb") as f:
        data = f.read()
    header_size = struct.unpack("<I", data[4:8])[0]
    json_len = struct.unpack("<I", data[12:16])[0]
    header = json.loads(data[16:16 + json_len].decode("utf-8"))
    return data, header, 8 + header_size


def walk(node, prefix=""):
    for name, entry in node.get("files", {}).items():
        path = f"{prefix}/{name}" if prefix else name
        if "files" in entry:
            yield from walk(entry, path)
        else:
            yield path, entry


def integrity(content):
    blocks = [hashlib.sha256(content[i:i + BLOCK]).hexdigest() for i in range(0, max(len(content), 1), BLOCK)]
    return {"algorithm": "SHA256", "hash": hashlib.sha256(content).hexdigest(), "blockSize": BLOCK, "blocks": blocks}


FS_JS = (
    # (ch = o canal de input do stream, o "this" do metodo onde este trecho entra)
    # Rodinha do mouse: o Greenlight mandava WheelX/WheelY sempre 0. Agora cada clique da roda vai como 120 (padrao do Windows), para cima positivo,
    # com o estado atual dos botoes, so com o mouse capturado pelo jogo
    b'(function(ch){var W=window;'
    b'if(ch&&!ch.__glRoda){ch.__glRoda=1;document.addEventListener("wheel",function(e){if(!ch._mouseLocked||!ch._mouseFrames)return;e.preventDefault();'
    b'var div=e.deltaMode===1?3:(e.deltaMode===2?1:100),ny=e.deltaY?Math.sign(e.deltaY)*Math.max(1,Math.round(Math.abs(e.deltaY)/div)):0,'
    b'nx=e.deltaX?Math.sign(e.deltaX)*Math.max(1,Math.round(Math.abs(e.deltaX)/div)):0;if(!nx&&!ny)return;'
    b'ch._mouseFrames.push({X:0,Y:0,WheelX:nx*120,WheelY:-ny*120,Buttons:ch._mouseStateButtons||0,Relative:0});if(ch.__glTick){ch.__glLast=performance.now();ch.__glTick()}},{passive:false,capture:true});'
    # Teclas presas: com o mouse fora do jogo (Alt+Tab, Esc, perda de foco) o Greenlight ignorava o soltar das teclas e o "A" ficava andando sozinho.
    # Agora solta todas as teclas e botoes do mouse quando o ponteiro sai do jogo, a janela perde o foco ou fica oculta
    b'var soltar=function(){var st=ch._keyboardButtonsState,n=0;if(st&&ch._keyboardFrames){for(var k in st){if(st[k]===true){st[k]=false;ch._keyboardFrames.push({pressed:false,key:"",keyCode:+k});n++}}}'
    b'if(ch._mouseFrames&&ch._mouseStateButtons){ch._mouseStateButtons=0;ch._mouseFrames.push({X:0,Y:0,WheelX:0,WheelY:0,Buttons:0,Relative:0});n++}'
    b'if(n&&ch.__glTick){ch.__glLast=performance.now();ch.__glTick()}};'
    b'document.addEventListener("pointerlockchange",function(){if(!document.pointerLockElement)soltar()});W.addEventListener("blur",soltar);'
    b'document.addEventListener("visibilitychange",function(){if(document.hidden)soltar()})}'
    b'if(!W.__glK){var K=[],i;for(i=65;i<91;i++)K.push("Key"+String.fromCharCode(i));'
    b'for(i=0;i<10;i++){K.push("Digit"+i);K.push("Numpad"+i)}for(i=1;i<13;i++)if(i!==11)K.push("F"+i);'
    b'K.push("Escape","Backquote","Minus","Equal","Backspace","BracketLeft","BracketRight","Backslash","CapsLock","Semicolon","Quote","Enter",'
    b'"ShiftLeft","ShiftRight","ControlLeft","ControlRight","Space","ContextMenu","ArrowUp","ArrowDown","ArrowLeft","ArrowRight","Insert","Delete",'
    b'"Home","End","PageUp","PageDown","Comma","Period","Slash","IntlBackslash","IntlRo","NumpadAdd","NumpadSubtract","NumpadMultiply","NumpadDivide",'
    b'"NumpadDecimal","NumpadEnter");W.__glK=K;W.__glWin=false;'
    b'W.addEventListener("keydown",function(e){if(e.code==="F11"||(e.altKey&&e.code==="Enter")){e.preventDefault();e.stopImmediatePropagation();'
    b'W.__glWin=!W.__glWin;if(W.__glWin){try{navigator.keyboard.unlock()}catch(x){}if(document.fullscreenElement)document.exitFullscreen().catch(function(){})}'
    b'else{document.body.requestFullscreen().then(function(){navigator.keyboard.lock(W.__glK)}).catch(function(){})}}},true)}'
    b'if(!W.__glWin&&"keyboard"in navigator&&"lock"in navigator.keyboard)document.body.requestFullscreen().then(function(){navigator.keyboard.lock(W.__glK)}).catch(function(){})})(this)'
)


def patches(fator, intervalo, hq=False):
    f = str(fator).encode()
    iv = str(intervalo).encode()
    extra = [
        # Alt+Tab e modo janela: o teclado era travado inteiro (keyboard.lock() sem lista). Agora trava tudo menos Tab, Alt, Windows e F11;
        # F11 (ou Alt+Enter) alterna tela cheia <-> janela
        ("alt+tab e janela (F11)", re.compile(rb'"keyboard"in navigator&&"lock"in navigator\.keyboard&&document\.body\.requestFullscreen\(\)\.then\(\(?\(\)=>\{navigator\.keyboard\.lock\(\)\}\)?\)'),
         lambda m: FS_JS),
    ]
    if hq:   # pede o nivel 1080p HQ (mais bitrate) identificando-se como TV (tizen), como o "1080p (HQ)" do Better xCloud
        extra += [
            ("1080p HQ: device-info tizen", re.compile(re.escape(b'os:{name:"Windows 11",ver:"22631.2715",platform:"desktop"}')), lambda m: b'os:{name:"tizen",ver:"22631.2715",platform:"desktop"}'),
            ("1080p HQ: osName tizen", re.compile(re.escape(b'osName:"windows"')), lambda m: b'osName:"tizen"'),
        ]
    return extra + [
        ("fator X/Y minificado", re.compile(rb"10\*this\._mouseState([XY])"), lambda m: f + b"*this._mouseState" + m.group(1)),
        ("fator X/Y legivel", re.compile(rb"this\._mouseState([XY]) ?\* ?10\b"), lambda m: b"this._mouseState" + m.group(1) + b" * " + f),
        ("envio com so mouse (min)", re.compile(re.escape(b"if(0!==e.length||0!==t.length||0!==n.length){this._inputSequenceNum++")),
         lambda m: b"if(0!==e.length||0!==t.length||0!==n.length||0!==i.length||0!==s.length){this._inputSequenceNum++"),
        ("envio com so mouse (legivel)", re.compile(re.escape(b"if (metadataQueue.length !== 0 || gamepadQueue.length !== 0 || pointerQueue.length !== 0) {")),
         lambda m: b"if (metadataQueue.length !== 0 || gamepadQueue.length !== 0 || pointerQueue.length !== 0 || mouseQueue.length !== 0 || keyboardQueue.length !== 0) {"),
        ("intervalo (min)", re.compile(rb"(this\.send\([ol]\.toBuffer\(\)\)\}\}\)?),16\)\}mergeState"), lambda m: m.group(1) + b"," + iv + b")}mergeState"),
        ("intervalo (legivel)", re.compile(rb"\}, 16\); // 16 ms = 1 frame"), lambda m: b"}, " + iv + b"); // 16 ms = 1 frame"),
        ("barra some com mouse capturado", re.compile(re.escape(b'null!==e&&(Date.now()-a>=2e3?e.className.includes("hidden")')),
         lambda m: b'null!==e&&(document.pointerLockElement||Date.now()-a>=2e3?e.className.includes("hidden")'),
        ("mouse cru (pointerrawupdate)", re.compile(rb'addEventListener\("pointermove",(\(?e=>this\._client\.getChannelProcessor\("input"\)\.onPointerMove)'),
         lambda m: b'addEventListener("onpointerrawupdate"in window?"pointerrawupdate":"pointermove",' + m.group(1)),
        # Medido: o setInterval do Windows so roda a cada 15,6 ms (nao 4). O laco de envio ganha um nome (__glTick) e cada movimento do mouse o chama
        # na hora, no maximo a cada 4 ms; o timer continua para o resto (controle, metadados)
        ("laco de envio nomeado", re.compile(rb'_inputInterval=setInterval\((\(?\(\)=>\{)'), lambda m: b'_inputInterval=setInterval(this.__glTick=' + m.group(1)),
        ("mouse envia na hora", re.compile(rb'(_mouseFrames\.push\(\{X:\d+\*this\._mouseStateX[^}]*Relative:0\}\))'),
         lambda m: m.group(1) + b',this.__glTick&&performance.now()-(this.__glLast||0)>=4&&(this.__glLast=performance.now(),this.__glTick())'),
        # Teclado: cada tecla sai na hora (antes esperava outro envio)
        ("teclado envia na hora", re.compile(rb'(this\._keyboardFrames\.push\(\{pressed:![01],key:e\.key,keyCode:e\.keyCode\}\)),setTimeout'),
         lambda m: m.group(1) + b',this.__glTick&&(this.__glLast=performance.now(),this.__glTick()),setTimeout'),
        # O Greenlight repete cada apertar/soltar 16 ms depois; num toque rapido a copia do "apertar" chegava depois do soltar e a tecla ficava apertada.
        # A copia agora so sai se a tecla ainda estiver no mesmo estado
        ("copia do apertar protegida", re.compile(rb'setTimeout\((\(?)\(\)=>\{this\._keyboardFrames\.push\(\{pressed:!0,'),
         lambda m: b'setTimeout(' + m.group(1) + b'()=>{!0===this._keyboardButtonsState[e.keyCode]&&this._keyboardFrames.push({pressed:!0,'),
        ("copia do soltar protegida", re.compile(rb'setTimeout\((\(?)\(\)=>\{this\._keyboardFrames\.push\(\{pressed:!1,'),
         lambda m: b'setTimeout(' + m.group(1) + b'()=>{!0!==this._keyboardButtonsState[e.keyCode]&&this._keyboardFrames.push({pressed:!1,'),
        # "Teclado como controle" ligado por padrao: A/B/X/Y/Enter/setas etc. viravam botoes de controle e o Fortnite alternava teclado/controle.
        # Padrao agora desligado (o proprio Greenlight avisa que conflita com mouse e teclado)
        ("teclado-controle desligado por padrao", re.compile(re.escape(b'input_mousekeyboard:!1,input_legacykeyboard:!0},t)')),
         lambda m: b'input_mousekeyboard:!1,input_legacykeyboard:!1},t)'),
    ]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--fator", type=int, default=3)
    ap.add_argument("--intervalo", type=int, default=4)
    ap.add_argument("--hq", action="store_true")
    ap.add_argument("--nitidez", help="arquivo .js da nitidez CAS, posto no inicio do chunk do stream")
    a = ap.parse_args()
    prepend = {}
    if a.nitidez:
        prepend["app/_next/static/chunks/0.lllp.i9qmvi.js"] = open(a.nitidez, "rb").read() + b"\n"
    if not 1 <= a.fator <= 20 or not 1 <= a.intervalo <= 16:
        sys.exit("fator 1-20, intervalo 1-16")

    data, header, base = read_asar(a.src)
    entries = [(p, e) for p, e in walk(header) if not e.get("unpacked") and "offset" in e]
    entries.sort(key=lambda pe: int(pe[1]["offset"]))
    rules = patches(a.fator, a.intervalo, a.hq)
    hits = {name: 0 for name, _, _ in rules}

    out = bytearray()
    offset = 0
    for path, e in entries:
        start = base + int(e["offset"])
        content = data[start:start + e["size"]]
        if path.endswith(".js"):
            new = content
            for name, rx, fn in rules:
                new, n = rx.subn(fn, new)
                hits[name] += n
            if path in prepend:
                new = prepend.pop(path) + new
                print(f"  nitidez CAS adicionada em {path}")
            if new != content:
                print(f"  alterado: {path}")
                content = new
                if "integrity" in e:
                    e["integrity"] = integrity(content)
        e["offset"] = str(offset)
        e["size"] = len(content)
        out += content
        offset += len(content)

    for name, n in hits.items():
        print(f"  {name}: {n}")
    if prepend:
        sys.exit(f"ERRO: arquivo para a nitidez nao encontrado no asar: {', '.join(prepend)}; nada gravado")
    if (hits["fator X/Y minificado"] < 4 or hits["envio com so mouse (min)"] < 2 or hits["intervalo (min)"] < 2 or hits["mouse cru (pointerrawupdate)"] < 2
            or hits["alt+tab e janela (F11)"] < 2 or hits["laco de envio nomeado"] < 2 or hits["mouse envia na hora"] < 4
            or hits["teclado envia na hora"] < 4 or hits["copia do apertar protegida"] < 2 or hits["copia do soltar protegida"] < 2
            or hits["teclado-controle desligado por padrao"] < 2 or (a.hq and (hits["1080p HQ: device-info tizen"] < 2 or hits["1080p HQ: osName tizen"] < 2))):
        sys.exit("ERRO: padroes esperados nao encontrados; nada gravado")

    js = json.dumps(header, separators=(",", ":")).encode("utf-8")
    payload = struct.pack("<I", len(js)) + js + b"\0" * ((4 - len(js) % 4) % 4)
    header_buf = struct.pack("<I", len(payload)) + payload
    with open(a.dst, "wb") as f:
        f.write(struct.pack("<II", 4, len(header_buf)))
        f.write(header_buf)
        f.write(out)

    # conferencia: reabre e le todos os arquivos
    d2, h2, b2 = read_asar(a.dst)
    n = 0
    for p, e in walk(h2):
        if e.get("unpacked") or "offset" not in e:
            continue
        c = d2[b2 + int(e["offset"]): b2 + int(e["offset"]) + e["size"]]
        if len(c) != e["size"] or ("integrity" in e and hashlib.sha256(c).hexdigest() != e["integrity"]["hash"]):
            sys.exit(f"ERRO de conferencia em {p}")
        n += 1
    print(f"OK: {a.dst} ({len(d2) / 1e6:.1f} MB), {n} arquivos conferidos, fator {a.fator}, intervalo {a.intervalo} ms")


if __name__ == "__main__":
    main()
