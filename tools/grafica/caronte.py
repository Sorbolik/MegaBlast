# Caronte in battaglia (Limbo, il custode; WB-106 di Codex: fogli caronte_pose_2 e barca_e_remo_2).
# Caronte è un personaggio a pezzi (WB-113, tools/stampino); da WB-106 restano la barca, il remo e la
# testa per l'ordine dei turni. Taglia dal verde e scrive
#   client/assets/fx/caronte_barca.png
#   client/assets/fx/caronte_testa.png   la testa (dalla posa in piedi), per la sua faccia nell'ordine dei turni
#   art/armi/remo.png, remo_icona.png    il remo come arma (WB-113: Caronte a pezzi lo impugna), per
#                                        tools/grafica/armi.py: alla risoluzione del foglio, la pala a destra
# rimpiccioliti a PX pixel per unità del mondo, e stampa le misure (nel mondo) che usa
# client/battle/ferry.lua.
#   python3 tools/grafica/caronte.py     (dalla cartella del repository)
import os, sys
from PIL import Image

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.abspath(os.path.join(QUI, "..", ".."))
sys.path.insert(0, QUI)
from fornace import ritaglia  # noqa: E402
from leva import pezzi, rimpicciolisci, PX  # noqa: E402

ART = os.path.join(RADICE, "art", "WB-106")
FX = os.path.join(RADICE, "client", "assets", "fx")
TESTA = 96        # la testa, larga in pixel (la faccia dell'ordine dei turni è 48: al doppio)
BARCA = 240       # la barca, lunga (Caronte a pezzi è grande il doppio del diavoletto, WB-113)


def main():
    pose = pezzi(ritaglia(os.path.join(ART, "caronte_pose_2.png")))[:3]
    # la testa: dalla punta delle corna a metà barba (il 40% in alto della posa in piedi)
    testa = pose[0].crop((0, 0, pose[0].width, round(pose[0].height * 0.4)))
    testa = testa.crop(testa.getchannel("A").getbbox())
    testa.resize((TESTA, round(testa.height * TESTA / testa.width)), Image.LANCZOS).save(os.path.join(FX, "caronte_testa.png"), optimize=True)
    print("caronte_testa: %d x %d pixel" % (TESTA, round(testa.height * TESTA / testa.width)))
    barca, remo = sorted(pezzi(ritaglia(os.path.join(ART, "barca_e_remo_2.png")))[:2], key=lambda im: im.height, reverse=True)
    for im, nome, lungo in ((barca, "caronte_barca", BARCA),):
        kk = lungo / im.width
        rimpicciolisci(im, PX * kk).save(os.path.join(FX, nome + ".png"), optimize=True)
        print("%s: %.1f x %.1f mondo (foglio %d x %d)" % (nome, im.width * kk, im.height * kk, im.width, im.height))
    armi = os.path.join(RADICE, "art", "armi")
    dritto = remo.transpose(Image.FLIP_LEFT_RIGHT)
    dritto.save(os.path.join(armi, "remo.png"), optimize=True)
    # l'icona: in diagonale, la pala in alto
    tela = Image.new("RGBA", (dritto.width, dritto.width), (0, 0, 0, 0))
    tela.alpha_composite(dritto, (0, (dritto.width - dritto.height) // 2))
    tela = tela.rotate(40, resample=Image.BICUBIC)
    tela.crop(tela.getchannel("A").getbbox()).save(os.path.join(armi, "remo_icona.png"), optimize=True)


if __name__ == "__main__":
    main()
