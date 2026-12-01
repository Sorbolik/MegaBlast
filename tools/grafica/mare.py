# Il mare del Limbo per le miniature e le cartoline: nel gioco lo disegna lo shader
# (client/battle/sea.glsl, Sergio 1 dic: «il mare non sente la gravità»), che qui si copia fermo:
# lo stesso pelo con le onde, la schiuma sotto, il bordo di china e i riflessi, sugli stessi colori.
# Disegnato 4 volte più grande e rimpicciolito, così i bordi sono lisci.
import math

from PIL import Image, ImageDraw

SS = 4
MARE, FONDO, SCHIUMA, CHINA, LUCE = (56, 94, 96), (40, 71, 75), (177, 208, 206), (31, 43, 44), (211, 232, 228)


def pelo(x, amp=3.0):
    return amp * (0.6 * math.sin(x * 0.052) + 0.3 * math.sin(x * 0.11) + 0.5 * math.sin(x * 0.021))


def mare(w, h, fiume, piatto=False):
    """Il mare in un'immagine w x h della scena 1280 x 720 (fiume: il livello nel mondo 1920 x 1080)."""
    k = w / 1280 * SS
    W, H = round(w * SS), round(h * SS)
    y0 = 720 - fiume / 1.5
    pts = [(x * k, (y0 + pelo(x)) * k) for x in [i * 2 for i in range(-2, 643)]]
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon(pts + [(W + 8, H + 8), (-8, H + 8)], fill=MARE + (255,))
    if not piatto:
        # più scuro in fondo
        for i in range(24):
            y = (y0 + 20 + i * 6) * k
            if y >= H:
                break
            col = tuple(round(a + (b - a) * min(1, (i + 1) / 24)) for a, b in zip(MARE, FONDO))
            d.rectangle((0, y, W, H), fill=col + (255,))
        d.polygon(pts + [(W + 8, (y0 + 20) * k), (-8, (y0 + 20) * k)], fill=MARE + (255,))
        # i riflessi
        for i in range(40):
            x = (i * 97.3) % 1280
            y = y0 + 14 + (i * 37.1) % 50
            d.line([(x * k, y * k), ((x + 10 + (i * 13) % 26) * k, y * k)], fill=LUCE + (140,), width=round(2.2 * k))
    d.line([(x, y + 5 * k) for x, y in pts], fill=SCHIUMA + (255,), width=round(6 * k), joint="curve")
    d.line(pts, fill=CHINA + (255,), width=round(3.2 * k), joint="curve")
    return im.resize((round(w), round(h)), Image.LANCZOS)
