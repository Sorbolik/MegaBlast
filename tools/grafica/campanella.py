# Le campanelle del traghetto del Limbo (WB-120, Sergio 2 dic 2026: al posto della leva). Ritaglia dal
# magenta i pezzi del foglio di Codex scelto (la campana, il batacchio, la catenella, il gancio; le anime
# che la reggevano in aria non servono: Sergio, 2 dic, «mettile appese anche in aria») come cassa_vita.py: l'alfa dalla distanza dal fondo, il magenta tolto dai bordi,
# il contorno di fuori a china. Li riduce a PX pixel per unità del mondo e li scrive in client/assets/fx/.
#   python3 tools/grafica/campanella.py
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage as ndi

QUI = Path(__file__).resolve().parents[2]
ART = QUI / "art/WB-120/scelti"
FX = QUI / "client/assets/fx"
PX = 3.2                      # pixel per unità del mondo, come la leva
CHINA = (30, 38, 35)          # il contorno #1E2623
PIENO, RAMPA = 40.0, 70.0
# foglio, pezzi da sinistra a destra, e quanto è alto ognuno nel mondo (il diavoletto è alto 46)
FOGLI = [
    ("campanella.png", [("campana", 38), ("campana_batacchio", 21), ("campana_catena", 30), ("campana_gancio", 18)]),
]


def pezzi(percorso):
    """[(rgb premoltiplicato, alfa)] dei pezzi del foglio, da sinistra a destra."""
    im = np.asarray(Image.open(percorso).convert("RGB")).astype(float)
    bordo = np.concatenate([im[0], im[-1], im[:, 0], im[:, -1]])
    fondo = np.median(bordo, axis=0)
    d = np.sqrt(((im - fondo) ** 2).sum(axis=2))
    al = np.clip((d - PIENO) / RAMPA, 0, 1)
    lab, _ = ndi.label(ndi.binary_dilation(al > 0.5, iterations=8))
    out = []
    for s in sorted(ndi.find_objects(lab), key=lambda s: s[1].start):
        if (s[0].stop - s[0].start) * (s[1].stop - s[1].start) < 4000:
            continue
        p, a = im[s], al[s] * (lab[s] > 0)
        a3 = a[..., None]
        rgb = np.clip(np.where(a3 > 0.01, (p - (1 - a3) * fondo) / np.maximum(a3, 0.01), 0), 0, 255)
        fuori = np.asarray(Image.fromarray(((a < 0.5) * 255).astype("uint8")).filter(ImageFilter.MaxFilter(9))) > 0
        r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
        viola = (r > g + 12) & (b > g + 12) & (r + g + b < 360)
        rgb[fuori & (viola | (a < 1))] = CHINA
        out.append((rgb, a))
    return out


def salva(rgb, a, alto, nome):
    ys, xs = np.where(a > 0.02)
    rgb, a = rgb[ys.min():ys.max() + 1, xs.min():xs.max() + 1], a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    img = Image.fromarray(np.dstack([rgb * a[..., None], a * 255]).astype("uint8"), "RGBa")
    h = round(alto * PX)
    img = img.resize((round(img.width * h / img.height), h), Image.LANCZOS).convert("RGBA")
    p = np.asarray(img).copy()
    p[p[..., 3] == 0, :3] = CHINA
    Image.fromarray(p).save(FX / (nome + ".png"), optimize=True)
    print("%s: %d x %d (mondo %.1f x %.1f)" % (nome, img.width, img.height, img.width / PX, img.height / PX))


def main():
    for foglio, nomi in FOGLI:
        ps = pezzi(ART / foglio)
        assert len(ps) == len(nomi), (foglio, len(ps))
        for (rgb, a), (nome, alto) in zip(ps, nomi):
            salva(rgb, a, alto, nome)


if __name__ == "__main__":
    main()
