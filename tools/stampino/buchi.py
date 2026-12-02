#!/usr/bin/env python3
"""I buchini dentro i pezzi: chiusi di nero, sempre (Sergio, 2 dic).

Il ricalco di un foglio di Codex lascia a volte fra due piume, due placche o
due squame un forellino trasparente, o un taglio sottile che entra dal bordo:
nel gioco da lì si vede il corpo sotto. Ogni buco più piccolo di SOGLIA (parte
dell'area del pezzo) si riempie del nero del tratto, sfumato col colore che ha
intorno, così non si vede. Un buco grande (l'apertura del viso di un cappuccio)
resta aperto.

addosso.py lo fa su ogni pezzo che scrive; l'esame delle giunture (giunture.py,
in tutti.sh) controlla che nei pezzi delle pelli non ne resti nessuno.

  python3 tools/stampino/buchi.py        # chiude i buchini dei pezzi in client/assets/skins
"""
import glob
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

QUI = os.path.dirname(os.path.abspath(__file__))
PELLI = os.path.join(os.path.dirname(os.path.dirname(QUI)), "client", "assets", "skins")
SOGLIA = 0.01       # un buco più piccolo dell'1% del pezzo è un difetto
PIENO = 200         # alfa sopra cui un pixel copre del tutto quello che ha sotto
STRETTO = 2         # pixel: un taglio dal bordo largo fino al doppio si chiude


def buchini(alfa):
    """La maschera dei buchini (bool) di un'alfa (0-255)."""
    pieno = alfa > PIENO
    chiuso = ndimage.binary_fill_holes(ndimage.binary_closing(pieno, iterations=STRETTO))
    buchi = chiuso & ~pieno
    lab, n = ndimage.label(buchi)
    if not n:
        return buchi
    aree = ndimage.sum(buchi, lab, range(1, n + 1))
    piccoli = np.nonzero(aree < SOGLIA * chiuso.sum())[0] + 1
    return np.isin(lab, piccoli)


def tappa(im):
    """Il pezzo coi buchini chiusi di nero: quel che c'era (bordi sfumati) sopra il nero."""
    a = np.asarray(im.convert("RGBA")).astype(np.float32)
    b = buchini(a[..., 3])
    if not b.any():
        return im
    al = a[..., 3:] / 255.0
    a[..., :3] = np.where(b[..., None], a[..., :3] * al, a[..., :3])
    a[..., 3] = np.where(b, 255, a[..., 3])
    return Image.fromarray(np.clip(a + 0.5, 0, 255).astype(np.uint8), "RGBA")


def pezzi():
    """Le immagini dei pezzi dell'equipaggiamento (elmi, corazze, guanti, stivali)."""
    gear = ("corazza_", "grembiule_", "guanti_", "stivali_", "elmo_", "cuffia_", "cappuccio_", "maschera_")
    return [f for f in sorted(glob.glob(os.path.join(PELLI, "*.png")))
            if os.path.basename(f).startswith(gear)]


def main():
    fatti = 0
    for f in pezzi():
        im = Image.open(f)
        nuovo = tappa(im)
        if nuovo is not im:
            nuovo.save(f, optimize=True)
            fatti += 1
    print(f"OK: buchini chiusi in {fatti} pezzi")
    return 0


if __name__ == "__main__":
    sys.exit(main())
