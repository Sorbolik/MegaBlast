# Il Limbo sulla mappa dei gironi (WB-102 di Codex, Sergio 28-29 nov): taglia dal verde la faccia
# del girone vista dall'alto, la parete, la pedina del Fabbro (e quella dell'apprendista di WB-101),
# disegna i segnaposto del gioco (pallini dei livelli, puntini delle strade, luce del bordo) e scrive
#   client/assets/tabellone/<nome>.png   i pezzi (mai ingranditi)
#   client/menu/tabellone.atlas          l'atlante (fuori da /ui: con le mipmap, si vede netto anche piccolo)
#   client/menu/board_pieces.lua         nome -> larghezza e altezza in pixel dell'atlante, e la
#                                        geometria della faccia (centro e raggi dell'ellisse nel disegno)
#   python3 tools/grafica/tabellone.py     (dalla cartella del repository)
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.abspath(os.path.join(QUI, "..", ".."))
sys.path.insert(0, QUI)
from fornace import ritaglia, stretto   # noqa: E402

ART = os.path.join(RADICE, "art")
OUT = os.path.join(RADICE, "client", "assets", "tabellone")

# la faccia scelta da Sergio (29 nov: «vai di nuova 2») e la parete
FACCIA = os.path.join(ART, "WB-102", "limbo_faccia_v4b.png")
PARETE = os.path.join(ART, "WB-102", "limbo_parete_v2.png")
# la parete in tante strisce verticali: il gioco le mette in fila lungo la curva del bordo davanti
STRISCE = 32
FACCIA_W = 1300
# pedine: nome nel gioco -> (foglio, larghezza sullo schermo quando il girone è davanti)
PEDINE = {
    "pedina_apprendista": (os.path.join(ART, "WB-101", "pedina_apprendista_1.png"), 31),
    "pedina_fabbro": (os.path.join(ART, "WB-102", "pedina_fabbro_1.png"), 44),
}
INK = (10, 8, 11, 255)


def salva(nome, im, misure, largo=None):
    if largo:
        w = min(im.width, round(largo * 2))
        if w < im.width:
            im = im.resize((w, max(1, round(im.height * w / im.width))), Image.LANCZOS)
    im.save(os.path.join(OUT, nome + ".png"), optimize=True)
    misure[nome] = im.size


def ellisse(im):
    """Centro e raggi dell'ellisse della faccia: i lati dalla riga più larga, sopra e sotto dal
    bordo davanti (le cose che sporgono dietro non contano)."""
    a = np.asarray(im.getchannel("A")) > 128
    xs = np.where(a.any(0))[0]
    x0, x1 = xs.min(), xs.max()
    cx, rx = (x0 + x1) / 2, (x1 - x0) / 2
    col = np.where(a[:, int(cx)])[0]
    bottom = col.max()
    # il centro in altezza: la riga dove la faccia è più larga
    rows = a[:, x0:x1 + 1].sum(1)
    cy = float(np.mean(np.where(rows >= rows.max() - 2)[0]))
    return cx, cy, rx, bottom - cy


def disco(d, colore, bordo=INK, spessore=None):
    s = 4 * d
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    t = spessore or max(4, s // 10)
    dr.ellipse((0, 0, s - 1, s - 1), fill=bordo)
    dr.ellipse((t, t, s - 1 - t, s - 1 - t), fill=colore)
    return im.resize((d, d), Image.LANCZOS)


def luce(w, h, rx, ry, cx, cy):
    """La luce del bordo, bianca (il gioco la tinge col colore del girone): una riga netta
    sull'ellisse e un alone morbido intorno."""
    s = 2
    im = Image.new("L", (w * s, h * s), 0)
    dr = ImageDraw.Draw(im)
    box = ((cx - rx) * s, (cy - ry) * s, (cx + rx) * s, (cy + ry) * s)
    dr.ellipse(box, outline=255, width=13 * s)
    alone = im.filter(ImageFilter.GaussianBlur(7 * s))
    riga = Image.new("L", (w * s, h * s), 0)
    ImageDraw.Draw(riga).ellipse(box, outline=255, width=4 * s)
    a = np.maximum(np.asarray(alone).astype(float) * 0.85, np.asarray(riga).astype(float))
    out = Image.new("RGBA", (w * s, h * s), (255, 255, 255, 0))
    out.putalpha(Image.fromarray(a.clip(0, 255).astype(np.uint8)))
    return out.resize((w, h), Image.LANCZOS)


def main():
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.endswith(".png"):
            os.remove(os.path.join(OUT, f))
    misure = {}
    # la faccia: ritagliata stretta, ricordando dove sta l'ellisse
    faccia = ritaglia(FACCIA)
    box = faccia.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox()
    faccia = faccia.crop(box)
    # al massimo FACCIA_W di larghezza: sullo schermo, davanti, è larga circa 1000
    if faccia.width > FACCIA_W:
        faccia = faccia.resize((FACCIA_W, round(faccia.height * FACCIA_W / faccia.width)), Image.LANCZOS)
    cx, cy, rx, ry = ellisse(faccia)
    salva("limbo_faccia", faccia, misure)
    # la luce del bordo, con un margine per l'alone
    # (a metà: è morbida, il gioco la mostra il doppio)
    m = 24
    lw, lh = int(rx + 2 * m), int(ry + 2 * m)
    salva("limbo_luce", luce(lw, lh, rx / 2, ry / 2, lw / 2, lh / 2), misure)
    # la parete in strisce
    parete = stretto(ritaglia(PARETE))
    sw = parete.width // STRISCE
    parete = parete.crop((0, 0, sw * STRISCE, parete.height))
    for k in range(STRISCE):
        salva("limbo_parete_%02d" % k, parete.crop((k * sw, 0, (k + 1) * sw, parete.height)), misure)
    for nome, (foglio, largo) in PEDINE.items():
        salva(nome, stretto(ritaglia(foglio)), misure, largo)
    # i segnaposto del gioco (Claude: bozze finché non ci sono i disegni di Codex)
    salva("pallino", disco(64, (242, 227, 194, 255)), misure)
    salva("pallino_oro", disco(80, (255, 183, 3, 255)), misure)
    salva("pallino_bottega", disco(64, (42, 34, 36, 255), (255, 183, 3, 255)), misure)
    salva("puntino", disco(14, (242, 227, 194, 255), spessore=10), misure)
    salva("puntino_azzurro", disco(13, (143, 210, 255, 255), spessore=10), misure)
    salva("puntino_oro", disco(13, (255, 183, 3, 255), spessore=10), misure)
    with open(os.path.join(RADICE, "client", "menu", "tabellone.atlas"), "w") as f:
        for nome in sorted(misure):
            f.write('images {\n  image: "/assets/tabellone/%s.png"\n}\n' % nome)
        f.write("margin: 2\nextrude_borders: 2\ninner_padding: 0\n")
    with open(os.path.join(RADICE, "client", "menu", "board_pieces.lua"), "w") as f:
        f.write("-- Generated by tools/grafica/tabellone.py: the pieces of the Limbo on the map of the\n")
        f.write("-- circles (WB-102, atlas tabellone), their size in pixels of the atlas; face: where the\n")
        f.write("-- ellipse of the top face is in its picture (centre and radii, pixels); strips: how many\n")
        f.write("-- pieces the wall is cut in (limbo_parete_00 ...).\nreturn {\n")
        for nome in sorted(misure):
            w, h = misure[nome]
            f.write("\t%s = { w = %d, h = %d },\n" % (nome, w, h))
        f.write("\tface = { cx = %.1f, cy = %.1f, rx = %.1f, ry = %.1f },\n" % (cx, cy, rx, ry))
        f.write("\tstrips = %d,\n" % STRISCE)
        f.write("}\n")
    print("faccia", misure["limbo_faccia"], "ellisse", round(cx, 1), round(cy, 1), round(rx, 1), round(ry, 1))
    print("luce", misure["limbo_luce"], "parete", parete.size, "strisce", STRISCE, "x", sw)


main()
