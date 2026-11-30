"""Avalia uma expressao JavaScript numa pagina Electron/Chromium aberta com --remote-debugging-port (so leitura/medicao).
Uso: python cdp_eval.py <porta> "<expressao>" [filtro_url]
Cliente WebSocket minimo, so biblioteca padrao."""
import base64, json, os, socket, struct, sys, urllib.request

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
        sys.exit("handshake falhou: " + resp.decode(errors="replace"))
    return s

def ws_send(s, text):
    data = text.encode()
    mask = os.urandom(4)
    hdr = bytearray([0x81])
    n = len(data)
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

port, expr = sys.argv[1], sys.argv[2]
if expr.startswith("@"):  # @arquivo.js[:acao] -> le o arquivo e define window.__acao antes
    path, _, acao = expr[1:].partition("|")
    expr = f"window.__acao={json.dumps(acao or 'ler')};" + open(path, encoding="utf-8").read()
filt = sys.argv[3] if len(sys.argv) > 3 else ""
targets = json.load(urllib.request.urlopen(f"http://127.0.0.1:{port}/json"))
pages = [t for t in targets if t.get("type") == "page" and filt in t.get("url", "")]
if not pages:
    sys.exit("nenhuma pagina: " + json.dumps([(t.get("type"), t.get("url")) for t in targets]))
s = ws_connect(pages[0]["webSocketDebuggerUrl"])
ws_send(s, json.dumps({"id": 1, "method": "Runtime.evaluate", "params": {"expression": expr, "awaitPromise": True, "returnByValue": True}}))
while True:
    msg = json.loads(ws_recv(s))
    if msg.get("id") == 1:
        r = msg.get("result", {})
        print(json.dumps(r.get("result", {}).get("value", r), ensure_ascii=False))
        break
