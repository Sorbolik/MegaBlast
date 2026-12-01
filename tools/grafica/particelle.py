# Le forme delle particelle delle esplosioni (stile «China e ombra», Sergio 30 nov,
# pagina https://claude.ai/artifact/WJ8UXBdfUH7eMWpFNqQQmd): bianche, il gioco le tinge.
# Ogni particella è due nodi: sotto la sagoma piena tinta di nero (il contorno a china,
# un po' più grande) e sopra la forma col colore e l'ombra a due toni già dentro
# (la parte in ombra è grigia: tinta, diventa il tono scuro dello stesso colore).
# Disegnate 4 volte più grandi e rimpicciolite, così i bordi sono lisci.
# Scrive client/assets/fx/part_*.png (vanno in client/battle/battle.atlas).
#
# python3 tools/grafica/particelle.py
import math
import os

from PIL import Image, ImageChops, ImageDraw

QUI = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(QUI, "..", "..", "client", "assets", "fx")
SS = 4          # sovracampionamento
OMBRA = 168     # il grigio dell'ombra: 0.66 del colore


def finisci(im, w, h, nome):
    im.resize((w, h), Image.LANCZOS).save(os.path.join(OUT, nome + ".png"), optimize=True)
    print(nome, w, h)


def tondo(d):
    # cerchio pieno di diametro d (con 2 px di margine per i bordi lisci)
    n = (d + 4) * SS
    im = Image.new("L", (n, n), 0)
    ImageDraw.Draw(im).ellipse((2 * SS, 2 * SS, n - 2 * SS - 1, n - 2 * SS - 1), fill=255)
    return im


def bianco(maschera, luce=None):
    # forma bianca (o grigia dove c'è l'ombra) con l'alfa della maschera
    rgb = luce if luce is not None else Image.new("L", maschera.size, 255)
    return Image.merge("RGBA", (rgb, rgb, rgb, maschera))


def disco(d=96):
    m = tondo(d)
    n = m.size[0]
    # la luce: lo stesso cerchio un po' più piccolo, spostato in alto a sinistra;
    # quello che resta fuori è la mezzaluna d'ombra in basso a destra
    luce = Image.new("L", (n, n), OMBRA)
    r = (d * 0.41) * SS
    cx, cy = n / 2 - d * 0.08 * SS, n / 2 - d * 0.09 * SS
    ImageDraw.Draw(luce).ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
    finisci(bianco(m, luce), d + 4, d + 4, "part_disco")
    finisci(bianco(m), d + 4, d + 4, "part_tondo")


def scintilla(w=128, h=16):
    # goccia allungata: testa tonda a destra, coda a punta a sinistra; il gioco la allunga
    # solo in lunghezza secondo la velocità (è una riga, non si vede deformata)
    W, H = (w + 4) * SS, (h + 4) * SS
    m = Image.new("L", (W, H), 0)
    dr = ImageDraw.Draw(m)
    r = h / 2 * SS
    cx, cy = W - 2 * SS - r, H / 2
    dr.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
    # la coda: tangente al cerchio fino alla punta
    tx = 2 * SS
    a = math.asin(r / (cx - tx))
    px, py = cx - r * math.sin(a), r * math.cos(a)
    dr.polygon([(tx, cy), (px, cy - py), (cx, cy - r), (cx, cy + r), (px, cy + py)], fill=255)
    finisci(bianco(m), w + 4, h + 4, "part_scintilla")


def goccia(w=72, h=40):
    # la goccia del mare del Limbo che cade (Sergio, 1 dic): testa tonda a destra, coda a punta a
    # sinistra, come la scintilla ma più tozza; l'ombra in basso e il riflesso chiaro sulla testa
    W, H = (w + 4) * SS, (h + 4) * SS
    m = Image.new("L", (W, H), 0)
    dr = ImageDraw.Draw(m)
    r = h / 2 * SS
    cx, cy = W - 2 * SS - r, H / 2
    dr.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
    tx = 2 * SS
    a = math.asin(r / (cx - tx))
    px, py = cx - r * math.sin(a), r * math.cos(a)
    dr.polygon([(tx, cy), (px, cy - py), (cx, cy - r), (cx, cy + r), (px, cy + py)], fill=255)
    luce = Image.new("L", (W, H), OMBRA)
    ImageDraw.Draw(luce).ellipse((cx - r * 3.2, cy - r * 1.25, cx + r * 0.75, cy + r * 0.45), fill=255)
    # il riflesso: un puntino bianco sulla testa (resta bianco anche tinto di chiaro)
    luce = ImageChops.multiply(luce, Image.new("L", (W, H), 255))
    finisci(bianco(m, luce), w + 4, h + 4, "part_goccia")
    finisci(bianco(m), w + 4, h + 4, "part_goccia_piena")


SASSO = [(0.0, -1.0), (0.82, -0.55), (0.95, 0.35), (0.3, 0.95), (-0.6, 0.8), (-0.98, 0.05), (-0.55, -0.75)]


def sasso(d=64):
    n = (d + 4) * SS
    c, r = n / 2, d / 2 * SS
    pts = [(c + x * r, c + y * r) for x, y in SASSO]
    m = Image.new("L", (n, n), 0)
    ImageDraw.Draw(m).polygon(pts, fill=255)
    # la faccia in ombra: la metà in basso a destra del sasso
    luce = Image.new("L", (n, n), 255)
    ImageDraw.Draw(luce).polygon([(c + 0.95 * r, c - 0.2 * r), (c + 0.95 * r, c + r), (c - 0.7 * r, c + r),
                                  (c - 0.1 * r, c + 0.1 * r)], fill=OMBRA)
    finisci(bianco(m, ImageChops.multiply(luce, Image.new("L", (n, n), 255))), d + 4, d + 4, "part_sasso")
    finisci(bianco(m), d + 4, d + 4, "part_sasso_pieno")


def carta(w=48, h=26):
    W, H = (w + 4) * SS, (h + 4) * SS
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).rounded_rectangle((2 * SS, 2 * SS, W - 2 * SS - 1, H - 2 * SS - 1), radius=3 * SS, fill=255)
    luce = Image.new("L", (W, H), 255)
    ImageDraw.Draw(luce).rectangle((0, H * 0.62, W, H), fill=OMBRA)
    finisci(bianco(m, luce), w + 4, h + 4, "part_carta")
    finisci(bianco(m), w + 4, h + 4, "part_carta_piena")


def anello(w=40, h=56, spessore=0.26):
    # l'anello di una catena, visto di piatto: ovale col buco (la Catena del Patto)
    W, H = (w + 4) * SS, (h + 4) * SS
    m = Image.new("L", (W, H), 0)
    dr = ImageDraw.Draw(m)
    dr.ellipse((2 * SS, 2 * SS, W - 2 * SS - 1, H - 2 * SS - 1), fill=255)
    t = w * spessore * SS
    dr.ellipse((2 * SS + t, 2 * SS + t, W - 2 * SS - 1 - t, H - 2 * SS - 1 - t), fill=0)
    luce = Image.new("L", (W, H), OMBRA)
    ImageDraw.Draw(luce).ellipse((0, 0, W * 0.82, H * 0.8), fill=255)
    finisci(bianco(m, luce), w + 4, h + 4, "part_anello")
    finisci(bianco(m), w + 4, h + 4, "part_anello_pieno")


def croce(d=64, braccio=0.38):
    # la croce verde della cura (cassa della vita, 1 dic): un + con gli angoli tondi
    n = (d + 4) * SS
    c, r, a = n / 2, d / 2 * SS, d * braccio / 2 * SS
    m = Image.new("L", (n, n), 0)
    dr = ImageDraw.Draw(m)
    tondo = a * 0.55
    dr.rounded_rectangle((c - a, c - r, c + a, c + r), radius=tondo, fill=255)
    dr.rounded_rectangle((c - r, c - a, c + r, c + a), radius=tondo, fill=255)
    # la faccia in ombra: la metà in basso a destra, tagliata in diagonale
    luce = Image.new("L", (n, n), 255)
    ImageDraw.Draw(luce).polygon([(n, c - 0.35 * r), (n, n), (c - 0.35 * r, n)], fill=OMBRA)
    finisci(bianco(m, luce), d + 4, d + 4, "part_croce")
    finisci(bianco(m), d + 4, d + 4, "part_croce_piena")


if __name__ == "__main__":
    croce()
    anello()
    disco()
    scintilla()
    goccia()
    sasso()
    carta()
