# Le nuvole e l'ancora del Limbo (WB-114, variante 1; Sergio, 1 dic 2026: «Le nuvole e
# l'ancora anche nella mappa normale, se prendiamo una decisione deve essere per tutto»).
# I tre blocchi appesi in alto sono nuvole con il cielo fra loro, la T è un'ancora che trafigge la
# nuvola di mezzo. Il mare davanti ai blocchi in fondo lo disegna il gioco (client/battle/sea.lua). I disegni sono di Codex, ritagliati dal magenta in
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
# dove sta ogni disegno: le nuvole intere di WB-115, l'ancora di WB-114
CARTELLA = {"nuvola_1": "WB-115", "nuvola_2": "WB-115", "nuvola_3": "WB-115"}


# L'ancora lunga (Sergio, 2 dic 2026: «allunghiamo un bel po' l'ancora, la rendiamo indistruttibile»): il fusto
# di WB-114 si allunga ripetendo ANCORA_PEZZI volte un tratto liscio con un chiodo (righe del foglio da
# ANCORA_TRATTO[0] a [1], solo le colonne del fusto: alla stessa altezza ai lati ci sono le punte delle
# braccia), copiato pixel per pixel, mai stirato. L'ancora è d'acciaio: la maschera la fa rossa.
ANCORA_TRATTO = (445, 610, 530, 840)   # y0, y1, x0, x1 nel foglio
ANCORA_PEZZI = 4


def _img(nome):
    im = Image.open(os.path.join(ARTE, CARTELLA.get(nome, "WB-114"), "scelti", nome + ".png")).convert("RGBA")
    if nome != "ancora":
        return im
    y0, y1, x0, x1 = ANCORA_TRATTO
    h = (y1 - y0) * ANCORA_PEZZI
    out = Image.new("RGBA", (im.width, im.height + h), (0, 0, 0, 0))
    out.paste(im.crop((0, 0, im.width, y0)), (0, 0))
    tratto = im.crop((x0, y0, x1, y1))
    for i in range(ANCORA_PEZZI):
        out.paste(tratto, (x0, y0 + i * (y1 - y0)))
    out.paste(im.crop((0, y0, im.width, im.height)), (0, y0 + h))
    return out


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
    # l'acqua di WB-114 non c'è più: il mare lo disegna il gioco (client/battle/sea.lua, Sergio 1 dic:
    # «il mare non sente la gravità»), che lo fa cadere quando la mappa si gira
    return "".join(s)


def maschera(im, o):
    """Nuvole (terra, bianco) e ancora (acciaio, rosso) nella maschera 760 x 360 (cella = scena x 0,5, o il
    margine). L'ancora per ultima: è d'acciaio anche dove trafigge la nuvola."""
    for nome, x, y, w in PEZZI[1:] + PEZZI[:1]:
        a = _img(nome).getchannel("A")
        cw = max(1, round(w * .5))
        ch = max(1, round(w * a.height / a.width * .5))
        a = a.resize((cw, ch), Image.LANCZOS).point(lambda v: 255 if v > 128 else 0)
        colore = Image.new("RGB", (cw, ch), "red" if nome == "ancora" else "white")
        im.paste(colore, (round(x * .5 + o), round(y * .5)), a)
