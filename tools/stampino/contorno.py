#!/usr/bin/env python3
"""Il contorno nero esterno dei pezzi dell'equipaggiamento allo stesso spessore del corpo.

I pezzi vengono da fogli di Codex disegnati a scale diverse e poi rimpiccioliti
(addosso.py): una spallina piccola rimpicciolita a un quarto ha il tratto sottile
un quarto, uno stivale lo ha più grosso del corpo. Qui il tratto che sta sul bordo
del pezzo si rifà largo SPESSORE unità del disegno, come quello del corpo:

  - la sagoma del pezzo non cambia (né l'alfa del bordo): il tratto cresce verso
    dentro, sopra i colori, o si assottiglia lasciando posto al colore vicino;
  - si rifà solo dove il bordo aveva già il tratto: un taglio aperto (la cima di
    uno stivale, dove la gamba entra nell'anca) resta aperto;
  - le righe dentro il pezzo non si toccano.

  python3 tools/stampino/contorno.py              # rifà i pezzi in client/assets/skins
  python3 tools/stampino/contorno.py --prova DIR  # solo prima e dopo, da guardare
"""
import argparse
import os
import re
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.dirname(os.path.dirname(QUI))
PELLI = os.path.join(RADICE, "client", "assets", "skins")
LUA = os.path.join(RADICE, "client", "battle", "skins.lua")
CATEGORIE = ("elmo", "corazza", "stivali", "guanti")
SPESSORE = 2.5      # unità del disegno: il tratto del corpo dell'apprendista (gamba, busto)
SCURO = 45          # un pixel è del tratto se nessun canale arriva qui (il viola del Corvo arriva a 64)


def pezzi():
    """img -> larghezza in unità (la più grande con cui il gioco la usa)."""
    out, categoria = {}, None
    for riga in open(LUA, encoding="utf-8"):
        m = re.search(r'=\s*\{\s*category = "(\w+)"', riga)
        if m:
            categoria = m.group(1)
        m = re.search(r'img = "(\w+)".*w = ([\d.]+)', riga)
        if m and categoria in CATEGORIE and not m.group(1).endswith("_busto_nudo"):
            out[m.group(1)] = max(out.get(m.group(1), 0), float(m.group(2)))
    return out


def rifai(im, larghezza):
    a = np.asarray(im.convert("RGBA")).astype(np.float32)
    rgb, alfa = a[..., :3], a[..., 3]
    T = SPESSORE * a.shape[1] / larghezza
    # i buchi dentro (fra due piume, l'apertura del cappuccio) non sono il bordo
    pieno = ndimage.binary_fill_holes(alfa > 128)
    scuro = pieno & (alfa > 128) & (rgb.max(-1) < SCURO)
    chiaro = pieno & (alfa > 128) & ~scuro
    bordo = pieno & ~ndimage.binary_erosion(pieno)
    d_fuori = ndimage.distance_transform_edt(pieno)
    # quanto è largo il tratto vecchio in ogni punto del bordo: fin dove comincia il colore
    d_chiaro, (cy, cx) = ndimage.distance_transform_edt(~chiaro, return_indices=True)
    largo = np.where(bordo, d_chiaro, 0)
    # dove il bordo ha il tratto (non un taglio aperto, dove il colore arriva al bordo)
    col_tratto = bordo & (largo >= 1.5)
    # un tratto con qualche buco (il colore che tocca il bordo per pochi pixel) resta un tratto
    col_tratto = bordo & ndimage.binary_closing(col_tratto, iterations=max(1, round(T)))
    _, (by, bx) = ndimage.distance_transform_edt(~bordo, return_indices=True)
    vicino_al_tratto = col_tratto[by, bx]
    largo_qui = np.minimum(largo[by, bx], 2 * T)    # una riga dentro che parte dal bordo non è tratto
    # dove il tratto vecchio era più largo del nuovo, torna il colore più vicino
    nuovo = rgb.copy()
    libera = scuro & vicino_al_tratto & (d_fuori > T + 0.5) & (d_fuori <= largo_qui + 1)
    nuovo[libera] = rgb[cy[libera], cx[libera]]
    # il tratto nuovo, sfumato sul suo orlo interno
    f = np.clip(T + 0.5 - d_fuori, 0, 1) * vicino_al_tratto * pieno
    nuovo = nuovo * (1 - f[..., None])
    out = np.dstack([nuovo, alfa])
    return Image.fromarray(np.clip(out + 0.5, 0, 255).astype(np.uint8), "RGBA")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--prova", help="cartella dove mettere prima e dopo, senza toccare i pezzi")
    ar = ap.parse_args()
    if ar.prova:
        os.makedirs(ar.prova, exist_ok=True)
    for nome, w in sorted(pezzi().items()):
        f = os.path.join(PELLI, nome + ".png")
        prima = Image.open(f)
        dopo = rifai(prima, w)
        if ar.prova:
            tela = Image.new("RGBA", (prima.width * 2 + 12, prima.height), (90, 140, 90, 255))
            tela.alpha_composite(prima.convert("RGBA"), (0, 0))
            tela.alpha_composite(dopo, (prima.width + 12, 0))
            tela.convert("RGB").save(os.path.join(ar.prova, nome + ".png"))
        else:
            dopo.save(f, optimize=True)
    print("OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
