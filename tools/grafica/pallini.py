# I pallini dei livelli sul girone (Sergio, 29 nov: proposta B, «moneta d'ottone», più grandi):
# una moneta con lo spessore sotto, l'anello inciso e il numero chiaro col contorno, centrato sul
# disegno vero delle cifre. Il centro della faccia è il centro dell'immagine (il gioco la mette lì
# sul luogo); la corona del custode è centrata sulla faccia. Li usa tools/grafica/tabellone.py.
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

INK = (10, 8, 11, 255)
S = 8  # disegnati 8 volte più grandi, poi rimpiccioliti

# colore della faccia (in alto, in basso), del lato, dell'anello, del numero
STATI = {
    "aperto": ((232, 198, 120), (180, 128, 60), (110, 70, 30), (120, 80, 35, 255), (255, 246, 222, 255)),
    "qui": ((255, 220, 120), (220, 150, 40), (130, 75, 20), (140, 80, 20, 255), (255, 250, 235, 255)),
    "chiuso": ((150, 148, 150), (105, 102, 108), (70, 66, 72), (80, 78, 84, 255), (200, 198, 204, 255)),
    "custode": ((255, 220, 110), (230, 150, 20), (150, 80, 10), (170, 95, 10, 255), (255, 250, 235, 255)),
}
GLOW = (255, 183, 3, 255)


def _mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3)) + (255,)


def moneta(d, stato, testo, font, corona=None, alone=False):
    """La moneta larga d pixel (la faccia), con un margine intorno per l'alone."""
    top, bot, lato, anello, cifra = STATI[stato]
    W = d * S
    t = max(2, int(W * 0.07))        # contorno
    dep = int(W * 0.16)              # spessore
    m = int(W * 0.22)                # margine (alone), uguale sopra e sotto il centro
    H = W + 2 * (dep + t + m)
    L = W + 2 * (t + m)
    im = Image.new("RGBA", (L, H), (0, 0, 0, 0))
    x0, y0 = t + m, dep + t + m      # la faccia: (x0, y0) .. (x0 + W, y0 + W), centrata
    dr = ImageDraw.Draw(im)
    dr.ellipse((x0 - t, y0 + dep - t, x0 + W + t, y0 + dep + W + t), fill=INK)
    dr.rectangle((x0 - t, y0 + W / 2, x0 + W + t, y0 + dep + W / 2), fill=INK)
    dr.ellipse((x0 - t, y0 - t, x0 + W + t, y0 + W + t), fill=INK)
    dr.ellipse((x0, y0 + dep, x0 + W, y0 + dep + W), fill=lato)
    dr.rectangle((x0, y0 + W / 2, x0 + W, y0 + dep + W / 2), fill=lato)
    dr.ellipse((x0, y0, x0 + W, y0 + W + t * 0.8), fill=INK)
    # la faccia, con la luce dall'alto
    g = np.zeros((H, L, 4), np.uint8)
    for y in range(H):
        g[y, :] = _mix(top, bot, min(1, max(0, (y - y0) / W)))
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).ellipse((x0, y0, x0 + W, y0 + W), fill=255)
    im.paste(Image.fromarray(g), (0, 0), mask)
    hl = Image.new("RGBA", im.size, (0, 0, 0, 0))
    ImageDraw.Draw(hl).ellipse((x0 + W * 0.16, y0 + W * 0.1, x0 + W * 0.5, y0 + W * 0.32), fill=(255, 255, 255, 70))
    im.alpha_composite(hl.filter(ImageFilter.GaussianBlur(W * 0.03)))
    dr = ImageDraw.Draw(im)
    dr.ellipse((x0 + W * 0.12, y0 + W * 0.12, x0 + W * 0.88, y0 + W * 0.88), outline=anello, width=max(2, int(W * 0.035)))
    cx, cy = x0 + W / 2, y0 + W / 2
    if testo:
        f = ImageFont.truetype(font, int(W * 0.56))
        k = int(W * 0.045)
        a, b, c, e = dr.textbbox((0, 0), testo, font=f, stroke_width=k)
        dr.text((cx - (a + c) / 2, cy - (b + e) / 2), testo, font=f, fill=cifra, stroke_width=k, stroke_fill=INK)
    if corona is not None:
        cw = int(W * 0.6)
        c = corona.resize((cw, round(corona.height * cw / corona.width)), Image.LANCZOS)
        a, b, cc, e = c.getchannel("A").getbbox()
        im.alpha_composite(c, (int(cx - (a + cc) / 2), int(cy - (b + e) / 2)))
    if alone:
        mk = Image.new("L", im.size, 0)
        r = W / 2 + m * 0.75
        ImageDraw.Draw(mk).ellipse((cx - r, cy - r + dep / 2, cx + r, cy + r + dep / 2), fill=210)
        glow = Image.new("RGBA", im.size, (0, 0, 0, 0))
        glow.paste(Image.new("RGBA", im.size, GLOW), (0, 0), mk.filter(ImageFilter.GaussianBlur(m * 0.45)))
        glow.alpha_composite(im)
        im = glow
    return im.resize((max(1, L // S), max(1, H // S)), Image.LANCZOS)
