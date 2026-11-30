# Ritaglia le armi della Bottega del Fabbro disegnate da Codex (WB-107) e le salva in
# art/armi/<nome>.png al posto di quelle di prima; poi python3 tools/grafica/armi.py le
# mette alla misura del gioco. Niente ricalco a vettori né colori ridotti: si toglie
# solo il magenta. Sul bordo il magenta mescolato alla china si separa (il pixel
# diventa china semitrasparente), così non resta nessun alone rosa.
#
# python3 tools/grafica/bottega.py
import os

import numpy as np
from PIL import Image
from scipy import ndimage

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.join(QUI, "..", "..")
ART = os.path.join(RADICE, "art", "WB-107")
OUT = os.path.join(RADICE, "art", "armi")
MARGINE = 14
MAGENTA = np.array([252.0, 4.0, 249.0])

# foglio -> i pezzi in ordine di lettura (righe dall'alto, in ogni riga da sinistra)
FOGLI = {
    "bottega_in_mano_1": ["missile", "mallet", "grenade", "vortex"],
    "bottega_icone_1": ["missile_icona", "mallet_icona", "grenade_icona", "vortex_icona"],
}


def sfondo(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    return (r > 200) & (b > 200) & (g < 80)


def righe_nere(a):
    # i riquadri delle celle che Codex a volte disegna attorno alle icone: le righe scure
    # per quasi tutta la larghezza, e le colonne scure per quasi tutta l'altezza fra quelle
    scuro = a.max(axis=2) < 90
    via = np.zeros(scuro.shape, bool)
    ys = np.where(scuro.mean(axis=1) > 0.85)[0]
    if len(ys) < 2:
        return via
    y0, y1 = ys.min(), ys.max()
    xs = np.where(scuro[y0:y1 + 1].mean(axis=0) > 0.85)[0]
    for y in ys:
        via[max(0, y - 4):y + 5] = True
    for x in xs:
        via[max(0, y0 - 4):y1 + 5, max(0, x - 4):x + 5] = True
    return via


def scontorna(a, dentro):
    # alfa e colore: dentro pieno, sul bordo (3 px) il magenta si toglie dal pixel
    bordo = dentro & ndimage.binary_dilation(~dentro, iterations=3)
    alfa = np.where(dentro, 1.0, 0.0)
    k = np.clip((np.minimum(a[..., 0], a[..., 2]) - a[..., 1]) / (MAGENTA[0] - MAGENTA[1]), 0, 1)
    alfa = np.where(bordo, 1 - k, alfa)
    col = a.copy()
    t = np.maximum(alfa, 1e-3)[..., None]
    netto = np.clip((a - (1 - t) * MAGENTA) / t, 0, 255)
    col = np.where(bordo[..., None], netto, col)
    return np.dstack([col, alfa * 255]).round().astype(np.uint8)


def taglia(foglio, nomi):
    a = np.array(Image.open(os.path.join(ART, foglio + ".png")).convert("RGB")).astype(float)
    righe = righe_nere(a) if foglio.startswith("bottega_icone") else np.zeros(a.shape[:2], bool)
    fuori = sfondo(a) | righe
    lab, _ = ndimage.label(ndimage.binary_dilation(~fuori, iterations=10) & ~righe)
    zone = [(sl, i) for i, sl in enumerate(ndimage.find_objects(lab), 1)
            if (lab[sl] == i).sum() > a.shape[0] * a.shape[1] * 0.004]
    if len(zone) != len(nomi):
        raise SystemExit(f"{foglio}: {len(zone)} pezzi, attesi {len(nomi)}")
    zone.sort(key=lambda z: (z[0][0].start + z[0][0].stop) / 2)
    righe = []
    for z in zone:
        cy = (z[0][0].start + z[0][0].stop) / 2
        if righe and righe[-1][0][0][0].start <= cy <= righe[-1][0][0][0].stop:
            righe[-1].append(z)
        else:
            righe.append([z])
    ordine = [z for riga in righe for z in sorted(riga, key=lambda z: z[0][1].start)]
    for (sl, i), nome in zip(ordine, nomi):
        y0, y1 = max(sl[0].start - MARGINE, 0), min(sl[0].stop + MARGINE, a.shape[0])
        x0, x1 = max(sl[1].start - MARGINE, 0), min(sl[1].stop + MARGINE, a.shape[1])
        dentro = (lab[y0:y1, x0:x1] == i) & ~fuori[y0:y1, x0:x1]
        # i buchi chiusi (fra la gabbia e la sfera) restano trasparenti: sono magenta
        rgba = scontorna(a[y0:y1, x0:x1], dentro)
        Image.fromarray(rgba, "RGBA").save(os.path.join(OUT, nome + ".png"), optimize=True)
        print(nome, x1 - x0, "x", y1 - y0)


if __name__ == "__main__":
    for f, n in FOGLI.items():
        taglia(f, n)
