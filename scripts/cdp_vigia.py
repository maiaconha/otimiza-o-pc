"""Vigia passivo do Greenlight pela porta de depuracao (atalho "Greenlight (medir mouse)", porta 9333).
So leitura: grava com horario as excecoes, erros/avisos do console, mudancas de pagina (stream -> inicio)
e a hora em que a pagina some. Nao executa nada dentro do app.
Uso: python -I cdp_vigia.py <porta> <arquivo_saida>"""
import base64, json, os, socket, struct, sys, time, urllib.request

def ws_connect(url):
    rest = url.split("://", 1)[1]
    hostport, path = rest.split("/", 1)
    host, port = hostport.split(":")
    s = socket.create_connection((host, int(port)), timeout=30)
    key = base64.b64encode(os.urandom(16)).decode()
    s.sendall((f"GET /{path} HTTP/1.1\r\nHost: {hostport}\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n"
               f"Sec-WebSocket-Key: {key}\r\nSec-WebSocket-Version: 13\r\n\r\n").encode())
    resp = b""
    while b"\r\n\r\n" not in resp:
        chunk = s.recv(4096)
        if not chunk: raise EOFError
        resp += chunk
    if b" 101 " not in resp.split(b"\r\n")[0]: raise EOFError("handshake falhou")
    return s

def ws_send(s, text):
    data = text.encode(); mask = os.urandom(4); hdr = bytearray([0x81]); n = len(data)
    if n < 126: hdr.append(0x80 | n)
    elif n < 65536: hdr += bytes([0x80 | 126]) + struct.pack(">H", n)
    else: hdr += bytes([0x80 | 127]) + struct.pack(">Q", n)
    s.sendall(bytes(hdr) + mask + bytes(b ^ mask[i % 4] for i, b in enumerate(data)))

def recv_exact(s, n):
    buf = b""
    while len(buf) < n:
        chunk = s.recv(n - len(buf))
        if not chunk: raise EOFError
        buf += chunk
    return buf

def ws_recv(s):
    while True:
        b1, b2 = recv_exact(s, 2)
        n = b2 & 0x7F
        if n == 126: n = struct.unpack(">H", recv_exact(s, 2))[0]
        elif n == 127: n = struct.unpack(">Q", recv_exact(s, 8))[0]
        data = recv_exact(s, n)
        op = b1 & 0x0F
        if op == 8: raise EOFError("pagina fechou a conexao")
        if op in (1, 2): return data.decode(errors="replace")

def pilha(st, n=5):
    if not st: return ""
    fr = st.get("callFrames", [])[:n]
    return " | ".join(f"{f.get('functionName') or '?'}@{f.get('url','').rsplit('/',1)[-1]}:{f.get('lineNumber',0)+1}" for f in fr)

port, saida = sys.argv[1], sys.argv[2]
out = open(saida, "a", encoding="utf-8", buffering=1)
def log(msg): out.write(time.strftime("%d/%m %H:%M:%S ") + msg + "\n")

# espera a porta abrir (ate 90 s)
pagina = None
for _ in range(45):
    try:
        alvos = json.load(urllib.request.urlopen(f"http://127.0.0.1:{port}/json", timeout=3))
        pags = [t for t in alvos if t.get("type") == "page" and not t.get("url", "").startswith("devtools")]
        if pags: pagina = pags[0]; break
    except Exception: pass
    time.sleep(2)
if not pagina:
    log("CDP: porta nao abriu (o Greenlight foi aberto sem a porta 9333?)"); sys.exit(0)

log("CDP: ligado na pagina " + pagina.get("url", ""))
try:
    s = ws_connect(pagina["webSocketDebuggerUrl"])
except Exception as e:
    log(f"CDP: nao conectou: {e}"); sys.exit(0)
for i, m in enumerate(("Runtime.enable", "Log.enable", "Page.enable"), 1):
    ws_send(s, json.dumps({"id": i, "method": m}))
s.settimeout(None)
ultimo, repet = None, 0
def escreve(txt):
    global ultimo, repet
    if txt == ultimo:
        repet += 1
        if repet in (10, 100, 1000): log(f"   (a mesma mensagem ja repetiu {repet}x)")
        return
    if repet: log(f"   (repetiu {repet}x no total)")
    ultimo, repet = txt, 0
    log(txt)
try:
    while True:
        m = json.loads(ws_recv(s))
        met = m.get("method")
        if met == "Runtime.exceptionThrown":
            d = m["params"]["exceptionDetails"]; ex = d.get("exception", {})
            escreve("EXCECAO: " + str(d.get("text")) + " | " + (ex.get("description") or "")[:700].replace("\n", " / ") + " | " + pilha(d.get("stackTrace")))
        elif met == "Runtime.consoleAPICalled":
            p = m["params"]; tipo = p.get("type")
            if tipo in ("error", "assert", "warning"):
                txt = " ".join(str(a.get("value", a.get("description", ""))) for a in p.get("args", []))[:500].replace("\n", " / ")
                escreve(f"CONSOLE {tipo}: {txt}")
        elif met == "Log.entryAdded":
            e = m["params"]["entry"]
            if e.get("level") in ("error", "warning"):
                escreve(f"LOG {e.get('level')} {e.get('source')}: {e.get('text','')[:400]} {e.get('url','')[-80:]}")
        elif met == "Page.frameNavigated":
            fr = m["params"]["frame"]
            if not fr.get("parentId"): escreve("PAGINA: " + fr.get("url", ""))
        elif met == "Inspector.detached":
            log("CDP: desligado (" + m["params"].get("reason", "") + ")"); break
        elif met == "Inspector.targetCrashed":
            log("CDP: A PAGINA TRAVOU (processo da tela morreu)")
except Exception as e:
    log(f"CDP: conexao terminou ({type(e).__name__}: {e})")
if repet: log(f"   (repetiu {repet}x no total)")
