# La cassa della vita: la valigetta del guaritore (1C) del foglio di Codex WB-112
# (Sergio, 1 dic: «1c, mettila»). La ritaglia dal magenta: l'alfa viene dalla
# distanza dal colore dello sfondo e nei pixel di bordo il magenta si toglie dal
# colore (niente frange rosa); la riduce ad ALTO pixel come il baule delle armi.
#   client/assets/crates/cassa_vita.png
# Uso: python3 tools/grafica/cassa_vita.py
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

QUI = Path(__file__).resolve().parents[2]
SORGENTE = QUI / "art/WB-112/cassa_vita_1.png"
OUT = QUI / "client/assets/crates/cassa_vita.png"
# la terza figura del foglio (la valigetta), fra queste colonne
X0, X1 = 960, 1430
# in gioco è alta 29,1 unità come la cassa delle armi: ~104 pixel veri alla camera vicina
ALTO = 128
# distanza dal magenta: sotto PIENO è sfondo, sopra PIENO + RAMPA è disegno pieno
PIENO, RAMPA = 40.0, 70.0

im = np.asarray(Image.open(SORGENTE).convert("RGB")).astype(float)[:, X0:X1]
# il magenta vero del foglio (non è #FF00FF): la mediana del bordo
bordo = np.concatenate([im[0], im[-1], im[:, 0], im[:, -1]])
fondo = np.median(bordo, axis=0)
d = np.sqrt(((im - fondo) ** 2).sum(axis=2))
al = np.clip((d - PIENO) / RAMPA, 0, 1)
# solo il pezzo grande (niente puntini sparsi): le righe e colonne col disegno
ys, xs = np.where(al > 0.5)
y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
im, al = im[y0:y1, x0:x1], al[y0:y1, x0:x1]
# toglie il magenta dai pixel di bordo: c = (p - (1 - a) * fondo) / a
a3 = al[..., None]
rgb = np.where(a3 > 0.01, (im - (1 - a3) * fondo) / np.maximum(a3, 0.01), 0)
rgb = np.clip(rgb, 0, 255)
# il contorno di fuori è a china: nella fascia vicino allo sfondo i pixel scuri tinti di
# viola (il magenta sbavato da Codex) e quelli mezzi trasparenti diventano china
fuori = Image.fromarray(((al < 0.5) * 255).astype("uint8")).filter(ImageFilter.MaxFilter(9))
fascia = np.asarray(fuori) > 0
r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
viola = (r > g + 12) & (b > g + 12) & (r + g + b < 360)
china = fascia & (viola | (al < 1))
rgb[china] = (20, 12, 10)
# premoltiplicato per ridurre senza aloni
pre = np.dstack([rgb * a3, al * 255]).astype("uint8")
img = Image.fromarray(pre, "RGBa")
w = round(img.width * ALTO / img.height)
img = img.resize((w, ALTO), Image.LANCZOS).convert("RGBA")
p = np.asarray(img).copy()
# sotto i pixel trasparenti il colore del contorno: la GPU filtrando non tira dentro altro
p[p[..., 3] == 0, :3] = (20, 12, 10)
Image.fromarray(p).save(OUT, optimize=True)
print("scritta", OUT, img.size)
