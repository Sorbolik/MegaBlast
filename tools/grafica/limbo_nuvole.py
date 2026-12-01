# Le nuvole, l'ancora e l'acqua del Limbo (WB-114, variante 1; Sergio, 1 dic 2026: «Le nuvole e
# l'ancora anche nella mappa normale, se prendiamo una decisione deve essere per tutto»).
# I tre blocchi appesi in alto sono nuvole con il cielo fra loro, la T è un'ancora che trafigge la
# nuvola di mezzo, e l'acqua sta davanti a tutti i blocchi in fondo: capovolta la mappa, si vede che
# sopra c'è il cielo e sotto il mare. I disegni sono di Codex, ritagliati dal magenta in
# art/WB-114/scelti/ e art/WB-115/scelti/ (alla risoluzione del foglio, mai ingranditi per il gioco normale).
# Le nuvole e l'ancora sono terra: la maschera segue il loro contorno bombato (alfa > metà).
import base64
import io
import os

from PIL import Image

RADICE = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
ARTE = os.path.join(RADICE, "art")
# nome: (x, y nella scena 1280 x 720 dell'angolo in alto a sinistra, larghezza nella scena);
# l'altezza segue l'immagine. Prima l'ancora, poi le nuvole davanti.
# Le nuvole sono intere, con le bombe anche sopra (WB-115, Sergio, 1 dic: «sono calpestabili anche dal
# loro lato in alto»): stanno 3 sotto il bordo, così le bombe di sopra sono dentro la griglia del terreno.
PEZZI = [("ancora", 515.69, 71.69, 210.94),
         ("nuvola_1", -13.72, 3, 386.61),
         ("nuvola_2", 428.54, 3, 342.67),
         ("nuvola_3", 813.05, 3, 486.29)]
# dove sta ogni disegno: le nuvole intere di WB-115, l'ancora e l'acqua di WB-114
CARTELLA = {"nuvola_1": "WB-115", "nuvola_2": "WB-115", "nuvola_3": "WB-115"}
# la striscia d'acqua: dove comincia (y nella scena), larga 430 nella scena, ripetuta da bordo a bordo
ACQUA_Y, ACQUA_W = 661.3, 430.08


def _img(nome):
    return Image.open(os.path.join(ARTE, CARTELLA.get(nome, "WB-114"), "scelti", nome + ".png")).convert("RGBA")


def _href(nome):
    b = io.BytesIO()
    _img(nome).save(b, "PNG")
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()


def _immagine(href, x, y, w, h, capovolto):
    if capovolto:
        # mezzo giro attorno al centro della scena, come la mappa
        x, y = 1280 - x - w, 720 - y - h
        return ('<image href="%s" x="%g" y="%g" width="%g" height="%g" preserveAspectRatio="none" '
                'transform="rotate(180 %g %g)"/>' % (href, x, y, w, h, x + w / 2, y + h / 2))
    return '<image href="%s" x="%g" y="%g" width="%g" height="%g" preserveAspectRatio="none"/>' % (href, x, y, w, h)


def disegno(capovolto, margine=120):
    """L'SVG (scena, y verso il basso) da mettere sopra il terreno del Limbo."""
    s = []
    for nome, x, y, w in PEZZI:
        im = _img(nome)
        s.append(_immagine(_href(nome), x, y, w, w * im.height / im.width, capovolto))
    im, href = _img("acqua"), _href("acqua")
    h = ACQUA_W * im.height / im.width
    x = -margine
    while x < 1280 + margine:
        s.append(_immagine(href, x, ACQUA_Y, ACQUA_W + .5, h, capovolto))
        x += ACQUA_W
    return "".join(s)


def maschera(im, o):
    """Nuvole e ancora come terra (bianco) nella maschera 760 x 360 (cella = scena x 0,5, o il margine)."""
    for nome, x, y, w in PEZZI:
        a = _img(nome).getchannel("A")
        cw = max(1, round(w * .5))
        ch = max(1, round(w * a.height / a.width * .5))
        a = a.resize((cw, ch), Image.LANCZOS).point(lambda v: 255 if v > 128 else 0)
        bianco = Image.new("RGB", (cw, ch), "white")
        im.paste(bianco, (round(x * .5 + o), round(y * .5)), a)
