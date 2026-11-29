# Il Limbo sulla mappa dei gironi (WB-102 di Codex, Sergio 28-29 nov): taglia dal verde la faccia
# del girone vista dall'alto, la parete, la pedina del Fabbro (e quella dell'apprendista di WB-101),
# disegna i segnaposto del gioco (pallini dei livelli, puntini delle strade, luce del bordo) e scrive
#   client/assets/tabellone/<nome>.png   i pezzi (mai ingranditi)
#   client/menu/tabellone.atlas          l'atlante (fuori da /ui: con le mipmap, si vede netto anche piccolo)
#   client/menu/board_pieces.lua         nome -> larghezza e altezza in pixel dell'atlante, la
#                                        geometria della faccia (centro e raggi dell'ellisse nel disegno)
#                                        e le linee di mezzo delle strade disegnate (tools/grafica/strade.py)
#   python3 tools/grafica/tabellone.py     (dalla cartella del repository)
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.abspath(os.path.join(QUI, "..", ".."))
sys.path.insert(0, QUI)
from fornace import ritaglia, stretto   # noqa: E402
from strade import strade   # noqa: E402
from pallini import moneta   # noqa: E402

ART = os.path.join(RADICE, "art")
OUT = os.path.join(RADICE, "client", "assets", "tabellone")

# la faccia scelta da Sergio (29 nov: «vai di nuova 2») e la parete
FACCIA = os.path.join(ART, "WB-102", "limbo_faccia_v4b.png")
PARETE = os.path.join(ART, "WB-102", "limbo_parete_v2.png")
# la parete già curva lungo il bordo davanti (Sergio, 29 nov: niente gradini): ogni colonna del
# disegno di Codex scende di quanto scende il bordo dell'ellisse (spostata, mai stirata), alta WALL
# come nel gioco; poi tagliata in tessere larghe TESSERA. Due volte: per il girone davanti (sq 1) e
# per quello visto di lato (sq 0.3, Sergio 29 nov: «è ancora seghettato quando si vede di lato»);
# il gioco usa la più vicina: intera quando il girone è fermo lì, in tessere spostate per la
# differenza mentre il girone si# schiaccia (davanti, a girone dritto, è un'immagine sola, tonda)
# (ogni tessera ha MARGINE pixel in più per lato, presi dalle vicine: rimpicciolita con le mipmap
# il suo orlo sfuma e senza quel margine fra due tessere si vedeva una riga)
WALL, TESSERA, MARGINE = 110, 20, 4
SCHIACCIATE = (("", 1.0), ("lato_", 0.3))
FACCIA_W = 1300
# pedine: nome nel gioco -> (foglio, larghezza sullo schermo quando il girone è davanti)
PEDINE = {
    "pedina_apprendista": (os.path.join(ART, "WB-101", "pedina_apprendista_1.png"), 31),
    "pedina_fabbro": (os.path.join(ART, "WB-102", "pedina_fabbro_1.png"), 44),
}
INK = (10, 8, 11, 255)
FONT = os.path.join(RADICE, "client", "assets", "font", "LilitaOne-Regular.ttf")
CORONA = os.path.join(RADICE, "client", "assets", "fucina", "corona.png")
# i pallini dei livelli (moneta d'ottone, Sergio 29 nov): larghi sullo schermo così, e più grandi
# dove sei (disegnati al doppio)
LIVELLI = 5
PALLINO, PALLINO_QUI = 42, 56
CUSTODE, CUSTODE_QUI = 52, 66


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


def parete_curva(parete, rx, ry):
    """La parete alta WALL lungo il bordo davanti dell'ellisse (rx, ry), larga 2 rx: la colonna x
    comincia ry * sqrt(1 - (x / rx)^2) sotto la riga del centro; il disegno si ripete in largo."""
    k = WALL / parete.height
    p = parete.resize((round(parete.width * k), WALL), Image.LANCZOS)
    src = np.asarray(p).astype(float) / 255
    src[..., :3] *= src[..., 3:4]                       # (premoltiplicato: niente orli)
    w = int(np.ceil(2 * rx))
    h = int(np.ceil(ry)) + WALL + 2
    xs = np.arange(w) + 0.5 - w / 2
    top = ry * np.sqrt(np.clip(1 - (xs / rx) ** 2, 0, 1))
    out = np.zeros((h, w, 4))
    yy = np.arange(h)[:, None] - top[None, :]          # riga del disegno per ogni pixel
    y0 = np.floor(yy).astype(int)
    f = (yy - y0)[..., None]
    col = (np.arange(w) % p.width)[None, :].repeat(h, 0)
    def at(y):
        ok = (y >= 0) & (y < WALL)
        v = src[np.clip(y, 0, WALL - 1), col]
        return v * ok[..., None]
    out = at(y0) * (1 - f) + at(y0 + 1) * f
    a = out[..., 3:4]
    out[..., :3] = np.where(a > 0, out[..., :3] / np.maximum(a, 1e-6), 0)
    return Image.fromarray((out.clip(0, 1) * 255).round().astype(np.uint8))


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
    # le strade di Codex: dalla porta a Caronte, il ramo della bottega, la grigia delle scorciatoie
    # (i capi: dove stanno la porta, Caronte e la bottega nel disegno)
    vie = strade(faccia, (280, 417), (1129, 317), (459, 287))
    salva("limbo_faccia", faccia, misure)
    # la luce del bordo, con un margine per l'alone
    # (a metà: è morbida, il gioco la mostra il doppio)
    m = 24
    lw, lh = int(rx + 2 * m), int(ry + 2 * m)
    salva("limbo_luce", luce(lw, lh, rx / 2, ry / 2, lw / 2, lh / 2), misure)
    # la parete curva, in tessere
    pezzo = stretto(ritaglia(PARETE))
    pareti = []
    for prefisso, sq in SCHIACCIATE:
        curva = parete_curva(pezzo, rx, ry * sq)
        tessere = -(-curva.width // TESSERA)
        larga = Image.new("RGBA", (tessere * TESSERA + 2 * MARGINE, curva.height), (0, 0, 0, 0))
        larga.paste(curva, (MARGINE, 0))
        for k in range(tessere):
            salva("limbo_parete_%s%02d" % (prefisso, k), larga.crop((k * TESSERA, 0, (k + 1) * TESSERA + 2 * MARGINE, curva.height)), misure)
        # e intera: ferma (davanti o di lato) il gioco mostra lei, senza giunte
        salva("limbo_parete_%sintera" % prefisso, curva, misure)
        pareti.append((prefisso, sq, curva, tessere))
    for nome, (foglio, largo) in PEDINE.items():
        salva(nome, stretto(ritaglia(foglio)), misure, largo)
    # i puntini delle strade (Claude: bozze finché non ci sono i disegni di Codex)
    corona = Image.open(CORONA).convert("RGBA")
    for n in range(1, LIVELLI + 1):
        for stato in ("aperto", "chiuso"):
            salva("pallino_%s_%d" % (stato, n), moneta(PALLINO * 2, stato, str(n), FONT), misure)
        salva("pallino_qui_%d" % n, moneta(PALLINO_QUI * 2, "qui", str(n), FONT, alone=True), misure)
    salva("pallino_custode", moneta(CUSTODE * 2, "custode", "", FONT, corona), misure)
    salva("pallino_custode_chiuso", moneta(CUSTODE * 2, "chiuso", "", FONT, corona), misure)
    salva("pallino_custode_qui", moneta(CUSTODE_QUI * 2, "custode", "", FONT, corona, alone=True), misure)
    salva("pallino_bottega", moneta(PALLINO * 2, "chiuso", "B", FONT), misure)
    salva("puntino", disco(14, (242, 227, 194, 255), spessore=10), misure)
    salva("puntino_azzurro", disco(13, (143, 210, 255, 255), spessore=10), misure)
    salva("puntino_oro", disco(13, (255, 183, 3, 255), spessore=10), misure)
    with open(os.path.join(RADICE, "client", "menu", "tabellone.atlas"), "w") as f:
        for nome in sorted(misure):
            f.write('images {\n  image: "/assets/tabellone/%s.png"\n}\n' % nome)
        # (bordi ripetuti larghi: rimpicciolite con le mipmap le tessere della parete non prendono
        # il colore delle vicine nell'atlante)
        f.write("margin: 2\nextrude_borders: 8\ninner_padding: 0\n")
    with open(os.path.join(RADICE, "client", "menu", "board_pieces.lua"), "w") as f:
        f.write("-- Generated by tools/grafica/tabellone.py: the pieces of the Limbo on the map of the\n")
        f.write("-- circles (WB-102, atlas tabellone), their size in pixels of the atlas; face: where the\n")
        f.write("-- ellipse of the top face is in its picture (centre and radii, pixels); strips: how many\n")
        f.write("-- wall: the wall already curved along the front edge (its top at the line of the centre of\n")
        f.write("-- the ellipse), for the face squashed at each sq of sets, cut in tiles prefix00 ...; roads: the middle line of the roads drawn\n")
        f.write("-- on the face (units of the face from the centre of its ellipse, y down): main from the\n")
        f.write("-- door to Caronte, shop the branch to the shop, grey the road of the shortcuts.\nreturn {\n")
        for nome in sorted(misure):
            w, h = misure[nome]
            f.write("\t%s = { w = %d, h = %d },\n" % (nome, w, h))
        f.write("\tface = { cx = %.1f, cy = %.1f, rx = %.1f, ry = %.1f },\n" % (cx, cy, rx, ry))
        f.write("\twall = { tile = %d, margin = %d, height = %d, sets = {\n" % (TESSERA, MARGINE, WALL))
        for prefisso, sq, curva, tessere in pareti:
            f.write("\t\t{ sq = %.2f, prefix = \"limbo_parete_%s\", w = %d, h = %d, tiles = %d },\n" % (sq, prefisso, curva.width, curva.height, tessere))
        f.write("\t} },\n")
        f.write("\troads = {\n")
        for nome, linea in zip(("main", "shop", "grey"), vie):
            pts = ", ".join("{ %.1f, %.1f }" % (x - cx, y - cy) for x, y in linea)
            f.write("\t\t%s = { %s },\n" % (nome, pts))
        f.write("\t},\n")
        f.write("}\n")
    print("faccia", misure["limbo_faccia"], "ellisse", round(cx, 1), round(cy, 1), round(rx, 1), round(ry, 1))
    print("luce", misure["limbo_luce"], "pareti", [(sq, c.size, t) for _, sq, c, t in pareti])


main()
