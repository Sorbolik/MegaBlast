# Lo sfondo della Fornace: la valle delle fornaci (Sergio, 30 nov 2026: «voglio un paesaggio»,
# «minimalissimo, ma che racchiuda meglio l'essenza di questo minigioco», «con la tecnica degli
# strati multipli come per le mappe»). Come gli sfondi dei gironi (tools/grafica/gironi): piani
# di sagome senza contorno, sfumate dalla luce alla foschia col tratteggio in basso, nella tinta
# del girone VII (temi.py, «violenza»: la Fornace sta nel Sabbione); solo le bocche delle fornaci
# restano accese. Colline scure, le fornaci ai due lati, il centro vuoto e buio: lì volano la
# goccia e i premi.
#
#   python3 tools/grafica/fornace_sfondo.py      (serve node con playwright, come mappe_dipinte.py)
#
# Scrive client/paintings/fornace/cielo.jpg, lontano.png e medio.png (1536 x 1024): il cielo sta
# fermo, i due gruppi di piani si muovono con la camera a velocità diverse (client/menu/forge_ui.lua,
# FAR e MID). Di ogni immagine si vede soprattutto la parte bassa: il pavimento è a y = 990 circa,
# con tutto il muro in vista il bordo alto dello schermo è a y = 350.
import math, os, random, subprocess, sys, tempfile, json
from PIL import Image

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.dirname(os.path.dirname(QUI))
sys.path.insert(0, os.path.join(QUI, "gironi"))
from scena import mix, pts                      # noqa: E402
from dipinto import colora, sfuma_sagome, DEFS  # noqa: E402
from temi import TEMI                           # noqa: E402

W, H = 1536, 1024
SUOLO = 990
P = TEMI["violenza"]
PAINT = os.path.join(RADICE, "client", "paintings", "fornace")
BRACE, BRACE_CHIARA = "#f0852a", "#ffc061"


def tinta(t):
    """Un colore dei piani: 0 il più vicino (scuro), 1 il più lontano (chiaro, nella foschia)."""
    return mix("#1a0a10", "#8a4a52", t)


def colline(seme, y0, amp):
    """Una linea di colline morbide, da bordo a bordo: y in funzione di x."""
    r = random.Random(seme)
    onde = [(f, a, r.uniform(0, 6.28)) for f, a in ((1, 1.0), (2.3, .45), (4.1, .2))]
    return lambda x: y0 - amp * sum(a * math.sin(x / W * 6.28 * f + p) for f, a, p in onde)


def sagoma(f, col):
    p = [(x, f(x)) for x in range(-8, W + 16, 8)] + [(W + 8, H + 40), (-8, H + 40)]
    return '<polygon points="%s" fill="%s" opacity="1"/>' % (pts(p), col)


def fornace(x, f, s, col):
    """Una fornace a cupola col camino, piantata sulla collina f a x; s: grandezza. La bocca
    e il suo alone restano accesi (non passano dalla tinta)."""
    y = f(x) + 8 * s
    # un solo contorno: la cupola e il camino in mezzo
    corpo_p = [(x - 15 * s, y)]
    for i in range(0, 13):
        a = math.pi * (1 - i / 12)
        px, py = x + 15 * s * math.cos(a), y - 20 * s - 22 * s * math.sin(a)
        if i == 6:
            corpo_p += [(x - 5 * s, y - 40 * s), (x - 4 * s, y - 60 * s), (x + 4 * s, y - 60 * s), (x + 5 * s, y - 40 * s)]
        else:
            corpo_p.append((px, py))
    corpo_p.append((x + 15 * s, y))
    corpo = '<polygon points="%s" fill="%s" opacity="1"/>' % (pts(corpo_p), col)
    bocca = [(x - 7 * s, y - 2 * s), (x - 7 * s, y - 13 * s)]
    for i in range(0, 9):
        a = math.pi * (1 - i / 8)
        bocca.append((x + 7 * s * math.cos(a), y - 13 * s - 8 * s * math.sin(a)))
    bocca.append((x + 7 * s, y - 2 * s))
    dentro = [(px * .55 + x * .45, y - 2 * s + (py - (y - 2 * s)) * .62) for px, py in bocca]
    fuoco = ('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="url(#alone)"/><polygon points="%s" fill="%s"/><polygon points="%s" fill="%s"/>'
             % (x, y - 12 * s, 46 * s, pts(bocca), BRACE, pts(dentro), BRACE_CHIARA))
    # il filo di fumo: una striscia che si allarga e pende a destra, quasi trasparente
    fumo = [(x - 3 * s, y - 60 * s), (x + 3 * s, y - 60 * s), (x + 40 * s, y - 210 * s), (x + 20 * s, y - 210 * s)]
    return corpo, fuoco, '<polygon points="%s" fill="url(#fumo)"/>' % pts(fumo)


def piano(f, col, fornaci):
    """Un piano: le fornaci dietro la cresta della loro collina, poi la collina."""
    corpi, fuochi, fumi = "", "", ""
    for x, s in fornaci:
        c, fu, fm = fornace(x, f, s, col)
        corpi += c; fuochi += fu; fumi += fm
    sagome = sfuma_sagome(colora(corpi, "sfondo", P), P)
    return fumi + sagome + fuochi + sfuma_sagome(colora(sagoma(f, col), "sfondo", P), P)


LUCI = """<defs>
<radialGradient id="alone"><stop offset="0" stop-color="%s" stop-opacity=".42"/><stop offset="1" stop-color="%s" stop-opacity="0"/></radialGradient>
<linearGradient id="fumo" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="%s" stop-opacity=".5"/><stop offset="1" stop-color="%s" stop-opacity="0"/></linearGradient>
</defs>""" % (BRACE, BRACE, P["foschia"], P["foschia"])


def foschia(y, h, op):
    return ('<defs><linearGradient id="neb%d" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="%s" stop-opacity="0"/>'
            '<stop offset=".6" stop-color="%s" stop-opacity="%.2f"/><stop offset="1" stop-color="%s" stop-opacity="0"/></linearGradient></defs>'
            '<rect x="0" y="%d" width="%d" height="%d" fill="url(#neb%d)"/>' % (y, P["luce"], P["luce"], op, P["luce"], y, W, h, y))


def cielo():
    alto, basso = colora("#0d0508", "sfondo", P), colora("#4a1c24", "sfondo", P)
    return ('<defs><linearGradient id="c" x1="0" y1="0" x2="0" y2="1"><stop offset=".2" stop-color="%s"/><stop offset="1" stop-color="%s"/></linearGradient>'
            '<radialGradient id="caldo" cx="0" cy="1" r=".75"><stop offset="0" stop-color="%s" stop-opacity=".30"/><stop offset="1" stop-color="%s" stop-opacity="0"/></radialGradient>'
            '<radialGradient id="freddo" cx="1" cy="0" r=".45"><stop offset="0" stop-color="#8fb4d8" stop-opacity=".16"/><stop offset="1" stop-color="#8fb4d8" stop-opacity="0"/></radialGradient></defs>'
            '<rect width="%d" height="%d" fill="url(#c)"/><rect width="%d" height="%d" fill="url(#caldo)"/><rect width="%d" height="%d" fill="url(#freddo)"/>'
            % (alto, basso, P["luce"], P["luce"], W, H, W, H, W, H))


def lontano():
    a, b = colline(11, 770, 46), colline(12, 845, 40)
    return (piano(a, tinta(.62), [(120, .9), (285, 1.05), (1235, 1.0), (1415, .85)])
            + foschia(700, 220, .10)
            + piano(b, tinta(.42), [(210, 1.5), (1330, 1.6)]))


def medio():
    a, b = colline(13, 905, 34), colline(14, 968, 20)
    return (piano(a, tinta(.24), [(70, 2.3), (1465, 2.4)])
            + piano(b, tinta(.1), []))


RENDI = r"""
const {chromium} = require('playwright'); const fs = require('fs');
(async () => {
  const lavori = JSON.parse(fs.readFileSync(process.argv[2]));
  const b = await chromium.launch(); const p = await b.newPage();
  for (const l of lavori) {
    await p.setViewportSize({width: l.w, height: l.h});
    await p.setContent('<html><body style="margin:0;background:transparent">' + fs.readFileSync(l.svg, 'utf8') + '</body></html>');
    await p.screenshot({path: l.png, omitBackground: true, clip: {x: 0, y: 0, width: l.w, height: l.h}});
  }
  await b.close();
})();
"""


def main():
    os.makedirs(PAINT, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        lavori = []
        for nome, contenuto in (("cielo", cielo()), ("lontano", lontano()), ("medio", medio())):
            f = os.path.join(tmp, nome + ".svg")
            open(f, "w").write('<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" style="display:block">%s%s%s</svg>'
                               % (W, H, W, H, DEFS, LUCI, contenuto))
            lavori.append(dict(svg=f, png=os.path.join(tmp, nome + ".png"), w=W, h=H))
        js = os.path.join(tmp, "rendi.js")
        open(js, "w").write(RENDI)
        open(os.path.join(tmp, "lavori.json"), "w").write(json.dumps(lavori))
        env = os.environ.copy()
        try:
            globale = subprocess.run(["npm", "root", "-g"], capture_output=True, text=True, shell=os.name == "nt").stdout.strip()
        except OSError:
            globale = ""
        percorsi = [q for q in [env.get("NODE_PATH", ""), globale] if q and os.path.isdir(q)]
        if percorsi:
            env["NODE_PATH"] = os.pathsep.join(percorsi)
        subprocess.run(["node", js, os.path.join(tmp, "lavori.json")], env=env, check=True)
        Image.open(os.path.join(tmp, "cielo.png")).convert("RGB").save(os.path.join(PAINT, "cielo.jpg"), quality=92)
        for nome in ("lontano", "medio"):
            Image.open(os.path.join(tmp, nome + ".png")).save(os.path.join(PAINT, nome + ".png"), optimize=True)
    print("scritti cielo.jpg, lontano.png, medio.png in", PAINT)


if __name__ == "__main__":
    main()
