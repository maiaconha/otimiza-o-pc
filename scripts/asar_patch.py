"""Aplica trocas de texto literais em arquivos .js dentro de um app.asar (Electron) e reconstroi o asar.
Uso: python asar_patch.py <entrada.asar> <saida.asar> <trocas.json>
trocas.json: [{"nome": "...", "de": "texto antigo", "para": "texto novo", "minimo": 1}, ...]
Para se alguma troca achar menos que "minimo" ocorrencias. So le a entrada; grava so a saida."""
import hashlib, json, struct, sys

BLOCK = 4 * 1024 * 1024

def read_asar(path):
    data = open(path, "rb").read()
    header_size = struct.unpack("<I", data[4:8])[0]
    json_len = struct.unpack("<I", data[12:16])[0]
    return data, json.loads(data[16:16 + json_len].decode("utf-8")), 8 + header_size

def walk(node, prefix=""):
    for name, entry in node.get("files", {}).items():
        path = f"{prefix}/{name}" if prefix else name
        if "files" in entry:
            yield from walk(entry, path)
        else:
            yield path, entry

def integrity(c):
    return {"algorithm": "SHA256", "hash": hashlib.sha256(c).hexdigest(), "blockSize": BLOCK,
            "blocks": [hashlib.sha256(c[i:i + BLOCK]).hexdigest() for i in range(0, max(len(c), 1), BLOCK)]}

def main():
    src, dst, rules_path = sys.argv[1:4]
    rules = json.load(open(rules_path, encoding="utf-8"))
    data, header, base = read_asar(src)
    entries = sorted([(p, e) for p, e in walk(header) if not e.get("unpacked") and "offset" in e], key=lambda pe: int(pe[1]["offset"]))
    hits = {r["nome"]: 0 for r in rules}
    out, offset = bytearray(), 0
    for path, e in entries:
        start = base + int(e["offset"])
        content = data[start:start + e["size"]]
        if path.endswith((".js", ".cjs", ".mjs")):
            new = content
            for r in rules:
                de, para = r["de"].encode("utf-8"), r["para"].encode("utf-8")
                n = new.count(de)
                if n:
                    new = new.replace(de, para); hits[r["nome"]] += n
            if new != content:
                print(f"  alterado: {path}")
                content = new
                if "integrity" in e:
                    e["integrity"] = integrity(content)
        e["offset"], e["size"] = str(offset), len(content)
        out += content; offset += len(content)
    for r in rules:
        print(f"  {r['nome']}: {hits[r['nome']]}")
        if hits[r["nome"]] < r.get("minimo", 1):
            sys.exit(f"ERRO: '{r['nome']}' achou {hits[r['nome']]} (minimo {r.get('minimo', 1)}); nada gravado")
    js = json.dumps(header, separators=(",", ":")).encode("utf-8")
    payload = struct.pack("<I", len(js)) + js + b"\0" * ((4 - len(js) % 4) % 4)
    hb = struct.pack("<I", len(payload)) + payload
    with open(dst, "wb") as f:
        f.write(struct.pack("<II", 4, len(hb))); f.write(hb); f.write(out)
    d2, h2, b2 = read_asar(dst)
    n = 0
    for p, e in walk(h2):
        if e.get("unpacked") or "offset" not in e:
            continue
        c = d2[b2 + int(e["offset"]): b2 + int(e["offset"]) + e["size"]]
        if len(c) != e["size"] or ("integrity" in e and hashlib.sha256(c).hexdigest() != e["integrity"]["hash"]):
            sys.exit(f"ERRO de conferencia em {p}")
        n += 1
    print(f"OK: {dst} ({len(d2) / 1e6:.1f} MB), {n} arquivos conferidos")

if __name__ == "__main__":
    main()
