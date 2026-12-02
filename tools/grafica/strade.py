# Le strade disegnate da Codex sulla faccia del Limbo (WB-102), per mettere i puntini del gioco
# proprio al centro (Sergio, 29 nov): la strada chiara (dalla porta a Caronte) e quella grigia
# della strada segreta (dalla leva al ponte; dal 2 dic non è più disegnata nella faccia del gioco,
# si legge da quella di prima: tools/grafica/tabellone.py, STRADE).
# Le trova dal colore e ne prende la linea di mezzo; la usa tools/grafica/tabellone.py.
import heapq
import numpy as np
from scipy import ndimage as nd


def _rgb(im):
    a = np.asarray(im.convert("RGBA")).astype(int)
    return a[..., 0], a[..., 1], a[..., 2]


def _vicino(maschera, punto):
    ys, xs = np.nonzero(maschera)
    k = np.argmin((xs - punto[0]) ** 2 + (ys - punto[1]) ** 2)
    return int(xs[k]), int(ys[k])


def _distanze(maschera, da):
    """Distanza lungo la strada da un punto (Dijkstra sui pixel, 8 vicini)."""
    h, w = maschera.shape
    d = np.full((h, w), np.inf)
    x0, y0 = da
    d[y0, x0] = 0
    coda = [(0.0, x0, y0)]
    passi = [(dx, dy, (dx * dx + dy * dy) ** 0.5) for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy]
    while coda:
        v, x, y = heapq.heappop(coda)
        if v > d[y, x]:
            continue
        for dx, dy, c in passi:
            nx, ny = x + dx, y + dy
            if 0 <= nx < w and 0 <= ny < h and maschera[ny, nx] and v + c < d[ny, nx]:
                d[ny, nx] = v + c
                heapq.heappush(coda, (v + c, nx, ny))
    return d


def _mezzo(maschera, d, passo):
    """La linea di mezzo: il baricentro di ogni fetta di strada alla stessa distanza."""
    fin = np.isfinite(d) & maschera
    ys, xs = np.nonzero(fin)
    v = d[ys, xs]
    out = []
    for s in np.arange(0, v.max() + passo, passo):
        k = (v >= s) & (v < s + passo)
        if k.sum() > 3:
            out.append((xs[k].mean(), ys[k].mean()))
    return _liscia(out)


def _liscia(pts, n=3):
    pts = np.array(pts, float)
    out = pts.copy()
    for i in range(len(pts)):
        a, b = max(0, i - n), min(len(pts), i + n + 1)
        out[i] = pts[a:b].mean(0)
    out[0], out[-1] = pts[0], pts[-1]
    return out


def strada(faccia, inizio, fine):
    """La linea di mezzo in pixel della strada chiara, da inizio a fine (fuori resta ogni ramo)."""
    r, g, b = _rgb(faccia)
    m = (r - b > 65) & (r > 185) & (g > 145) & (g < 200)
    m = nd.binary_closing(nd.binary_opening(m, iterations=2), iterations=4)
    lab, n = nd.label(m)
    m = nd.binary_fill_holes(lab == 1 + np.argmax(nd.sum(m, lab, range(1, n + 1))))
    a, z = _vicino(m, inizio), _vicino(m, fine)
    da, dz = _distanze(m, a), _distanze(m, z)
    lungo = da[z[1], z[0]]
    principale = m & (da + dz - lungo < 30)
    return _mezzo(principale, np.where(principale, da, np.inf), 5)


def grigia(faccia):
    """La linea di mezzo in pixel della strada grigia, quasi orizzontale: la media di ogni colonna,
    i buchi (l'albero, il ponte) riempiti in linea retta."""
    r, g, b = _rgb(faccia)
    m = (abs(r - g) < 22) & (abs(g - b) < 25) & (g > 80) & (g < 145) & (b > g - 12)
    m = nd.binary_closing(nd.binary_opening(m, iterations=1), iterations=4)
    lab, n = nd.label(m)
    s = nd.sum(m, lab, range(1, n + 1))
    m = np.isin(lab, [i + 1 for i in range(n) if s[i] > 2000])
    ys, xs = np.nonzero(m)
    cols = {}
    for x in range(xs.min(), xs.max() + 1, 5):
        k = (xs >= x) & (xs < x + 5)
        if k.sum() > 10:
            cols[x + 2.5] = ys[k].mean()
    kx = np.array(sorted(cols))
    tutti = np.arange(kx[0], kx[-1] + 0.1, 5)
    return _liscia(np.stack([tutti, np.interp(tutti, kx, [cols[x] for x in kx])], 1), 4)
