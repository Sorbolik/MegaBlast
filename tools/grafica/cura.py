# Il cuore verde della cura, disegnato a vettori come le armi e il diavoletto
# (vettori.py). Dal 1 dic i cerchi di cura non ci sono più: il cuore resta sul
# cubo della cassa della vita finché Codex non la disegna (WB-112).
# Scrive client/assets/fx/cura_cuore.png (va in client/battle/battle.atlas).
#
# python3 tools/grafica/cura.py   (serve cairosvg: pip install cairosvg)
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
RADICE = os.path.join(QUI, "..", "..")
OUT = os.path.join(RADICE, "client", "assets", "fx")

from vettori import COL, RIGA, Disegno, rendi  # noqa: E402

PX = 6   # pixel per unità del mondo, come le armi

COL = dict(COL)
COL.update({
    "cuore": ("#1f8a4c", "#5ae08c", "#c8ffdc"),
})


def cuore(d):
    d.path("M0,-6 C-7,0 -8,5 -5,8 C-3,10 -1,9 0,7 C1,9 3,10 5,8 C8,5 7,0 0,-6 Z", "cuore")
    d.riga("M-4,5 Q-5,3 -4,1", COL["cuore"][2], RIGA * 1.6)
    return (-10, -9, 10, 12)


def main():
    os.makedirs(OUT, exist_ok=True)
    for nome, fn in (("cura_cuore", cuore),):
        d = Disegno(col=COL)
        box = fn(d)
        w, h = round((box[2] - box[0]) * PX), round((box[3] - box[1]) * PX)
        rendi(d.svg(box, PX), w, h).save(os.path.join(OUT, nome + ".png"), optimize=True)
        print(nome, w, h, "misura nel mondo", box[2] - box[0], box[3] - box[1])


if __name__ == "__main__":
    main()
