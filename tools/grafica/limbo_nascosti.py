# L'acciaio nascosto nelle nuvole del Limbo (Sergio, 2 dic 2026: «le strutture rigide dentro le nuvole
# possono essere sotto le nuvole, si vedono solo se vengono scoperte spaccando le nuvole»).
# Nel dipinto la nuvola copre la trave in alto a destra e la cima del fusto dell'ancora; il gioco li
# mostra quando la nuvola attorno si rompe (client/battle/hazards.lua, hidden di client/sim/maps.lua).
# Scrive i due disegni da mettere sopra, alla densità degli oggetti della battaglia:
#   client/assets/fx/nascosta_trave.png    la trave, presa dal dipinto HD dove stava sopra la nuvola
#                                          (da rifare solo se cambia la trave: --trave DIPINTO)
#   client/assets/fx/nascosta_ancora.png   la cima del fusto dell'ancora, dal disegno di WB-114
#   python3 tools/grafica/limbo_nascosti.py [--trave client/paintings_hd/maps/limbo_3.png]
import os, sys
from PIL import Image

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.abspath(os.path.join(QUI, "..", ".."))
sys.path.insert(0, QUI)
import limbo_nuvole   # noqa: E402

FX = os.path.join(RADICE, "client", "assets", "fx")
PX = 3.2                     # pixel per unità del mondo, come la campanella (tools/grafica/campanella.py)
MONDO = 1.5                  # unità del mondo per pixel della scena 1280 x 720
# la trave nascosta (scena: x, y, larghezza, altezza; mappe_dipinte.py LIMBO_NASCOSTE) col suo contorno,
# che esce di ORLO dal rettangolo
TRAVE, ORLO = (1234, 76, 46, 16), 1.6
# la cima del fusto dentro la nuvola di mezzo: fin dove la nuvola lo copre (scena)
ANCORA_FINO = 129.5


def trave(dipinto):
    im = Image.open(dipinto).convert("RGBA")
    k = im.width / 1520                          # il dipinto va da -120 a 1400 nella scena
    x, y, w, h = TRAVE
    c = im.crop((round((x + 120 - ORLO) * k), round((y - ORLO) * k),
                 round((x + 120 + w + ORLO) * k), round((y + h + ORLO) * k)))
    s = PX * MONDO / k
    return c if s >= 1 else c.resize((round(c.width * s), round(c.height * s)), Image.LANCZOS)


def ancora():
    nome, x, y, w = limbo_nuvole.PEZZI[0]
    im = limbo_nuvole._img(nome)
    k = im.width / w                              # pixel del foglio per pixel della scena
    _, _, x0, x1 = limbo_nuvole.ANCORA_TRATTO
    c = im.crop((x0, 0, x1, round((ANCORA_FINO - y) * k)))
    s = PX * MONDO / k
    print("ancora: scena x %.2f-%.2f, y %.2f-%.2f" % (x + x0 / k, x + x1 / k, y, ANCORA_FINO))
    return c.resize((round(c.width * s), round(c.height * s)), Image.LANCZOS)


def main():
    if "--trave" in sys.argv:
        trave(sys.argv[sys.argv.index("--trave") + 1]).save(os.path.join(FX, "nascosta_trave.png"), optimize=True)
    ancora().save(os.path.join(FX, "nascosta_ancora.png"), optimize=True)


if __name__ == "__main__":
    main()
