# La chiave del livello 2 del Limbo (Sottosopra; WB-099, foglio leva_e_chiave_1 di Codex): taglia dal
# verde il terzo oggetto del foglio (la piastra e il manico della leva non si usano più: dal 2 dic 2026
# la leva è la campanella di WB-120, tools/grafica/campanella.py) e scrive
#   client/assets/fx/chiave.png         la chiave, lunga CHIAVE nel mondo
#   python3 tools/grafica/chiave.py     (dalla cartella del repository)
import os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.abspath(os.path.join(QUI, "..", ".."))
sys.path.insert(0, QUI)
from fornace import ritaglia, stretto   # noqa: E402

FOGLIO = os.path.join(RADICE, "art", "WB-099", "leva_e_chiave_1.png")
FX = os.path.join(RADICE, "client", "assets", "fx")
PX = 3.2          # pixel per unità del mondo: lo zoom più vicino per due (come la Fornace)
CHIAVE = 40       # la chiave nella nicchia: si prende a 14 dal suo centro (sim/missions.lua, KEY_R)


def pezzi(im):
    """I tre oggetti da sinistra a destra, ognuno ritagliato stretto."""
    a = np.asarray(im.getchannel("A")) > 40
    lab, k = ndi.label(ndi.binary_dilation(a, iterations=6))
    box = sorted(ndi.find_objects(lab), key=lambda s: s[1].start)
    out = []
    for s in box:
        p = im.crop((s[1].start, s[0].start, s[1].stop, s[0].stop))
        out.append(stretto(p))
    return out


def rimpicciolisci(im, k):
    w = round(im.width * k)
    return im if w >= im.width else im.resize((w, round(im.height * k)), Image.LANCZOS)


def main():
    chiave = pezzi(ritaglia(FOGLIO))[2]
    rimpicciolisci(chiave, PX * CHIAVE / chiave.width).save(os.path.join(FX, "chiave.png"), optimize=True)
    print("chiave: %.1f x %.1f mondo" % (CHIAVE, chiave.height * CHIAVE / chiave.width))


if __name__ == "__main__":
    main()
