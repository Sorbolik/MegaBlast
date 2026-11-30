# I sigilli dei Sette muri (Limbo, livello 3; WB-103, foglio sigillo_2 di Codex): taglia dal verde il
# sigillo intatto e le sue due metà, e scrive
#   client/assets/fx/sigillo.png      il sigillo, largo SIGILLO nel mondo (il cerchio che lo rompe)
#   client/assets/fx/sigillo_sx.png   la metà sinistra, nella stessa scala
#   client/assets/fx/sigillo_dx.png   la metà destra
# e stampa le misure che usa client/battle/targets.lua (ART).
#   python3 tools/grafica/sigilli.py     (dalla cartella del repository)
import os, sys
from PIL import Image

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.abspath(os.path.join(QUI, "..", ".."))
sys.path.insert(0, QUI)
from fornace import ritaglia  # noqa: E402
from leva import pezzi, rimpicciolisci, PX  # noqa: E402

FOGLIO = os.path.join(RADICE, "art", "WB-103", "sigillo_2.png")
FX = os.path.join(RADICE, "client", "assets", "fx")
SIGILLO = 44      # un po' più del cerchio che lo rompe (40), il contorno nero fuori


def main():
    intero, sx, dx = pezzi(ritaglia(FOGLIO))[:3]
    k = SIGILLO / intero.width                  # unità del mondo per pixel del foglio
    for im, nome in ((intero, "sigillo"), (sx, "sigillo_sx"), (dx, "sigillo_dx")):
        rimpicciolisci(im, PX * k).save(os.path.join(FX, nome + ".png"), optimize=True)
    print("sigillo: %.1f x %.1f mondo" % (SIGILLO, intero.height * k))
    print("metà sinistra: %.1f x %.1f, destra: %.1f x %.1f" % (sx.width * k, sx.height * k, dx.width * k, dx.height * k))


if __name__ == "__main__":
    main()
