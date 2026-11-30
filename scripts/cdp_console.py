"""Le o console (erros, avisos e excecoes guardados) de uma pagina Electron/Chromium aberta com --remote-debugging-port.
So leitura. Uso: python -I cdp_console.py <porta> [filtro_url] [todos]
Cliente WebSocket minimo (mesmo do cdp_eval.py), so biblioteca padrao."""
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
        resp += s.recv(4096)
    if b" 101 " not in resp.split(b"\r\n")[0]:
        sys.exit("handshake falhou")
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
    b1, b2 = recv_exact(s, 2)
    n = b2 & 0x7F
    if n == 126: n = struct.unpack(">H", recv_exact(s, 2))[0]
    elif n == 127: n = struct.unpack(">Q", recv_exact(s, 8))[0]
    return recv_exact(s, n).decode(errors="replace")

def pilha(st, n=6):
    if not st: return ""
    fr = st.get("callFrames", [])[:n]
    return " | ".join(f"{f.get('functionName') or '?'}@{f.get('url','').rsplit('/',1)[-1]}:{f.get('lineNumber',0)+1}:{f.get('columnNumber',0)+1}" for f in fr)

port = sys.argv[1]; filt = sys.argv[2] if len(sys.argv) > 2 else ""; todos = len(sys.argv) > 3
targets = json.load(urllib.request.urlopen(f"http://127.0.0.1:{port}/json"))
pages = [t for t in targets if t.get("type") == "page" and filt in t.get("url", "")]
if not pages: sys.exit("nenhuma pagina: " + json.dumps([(t.get("type"), t.get("url")) for t in targets]))
print("pagina:", pages[0].get("url"))
s = ws_connect(pages[0]["webSocketDebuggerUrl"])
ws_send(s, json.dumps({"id": 1, "method": "Runtime.enable"}))
ws_send(s, json.dumps({"id": 2, "method": "Log.enable"}))
s.settimeout(3)
fim = time.time() + 8
while time.time() < fim:
    try: m = json.loads(ws_recv(s))
    except (socket.timeout, EOFError): break
    met = m.get("method")
    if met == "Runtime.exceptionThrown":
        d = m["params"]["exceptionDetails"]; ex = d.get("exception", {})
        print("EXCECAO:", d.get("text"), "|", (ex.get("description") or "")[:600].replace("\n", " / "), "|", pilha(d.get("stackTrace")))
    elif met == "Runtime.consoleAPICalled":
        p = m["params"]; tipo = p.get("type")
        if todos or tipo in ("error", "warning", "assert"):
            txt = " ".join(str(a.get("value", a.get("description", ""))) for a in p.get("args", []))[:600].replace("\n", " / ")
            print(f"CONSOLE {tipo}: {txt} | {pilha(p.get('stackTrace'), 3)}")
    elif met == "Log.entryAdded":
        e = m["params"]["entry"]
        if todos or e.get("level") in ("error", "warning"):
            print(f"LOG {e.get('level')} {e.get('source')}: {e.get('text','')[:400]} {e.get('url','')[-80:]}")
