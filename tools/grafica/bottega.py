# Ritaglia le armi della Bottega del Fabbro disegnate da Codex (WB-107, e tutte le altre
# con i colpi e le icone in WB-110) e le salva in art/armi/<nome>.png al posto di quelle
# di prima; poi python3 tools/grafica/armi.py le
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
ART = os.path.join(RADICE, "art")
OUT = os.path.join(RADICE, "art", "armi")
MARGINE = 14
MAGENTA = np.array([252.0, 4.0, 249.0])

# foglio (cartella/nome) -> i pezzi in ordine di lettura (righe dall'alto, in ogni riga
# da sinistra). Di WB-110 la variante scelta da Claude (30 nov): delle armi lunghe c'è
# solo la prima (la seconda Codex non l'ha potuta fare), lame 2 (il pugno col bracciale
# d'ottone), corte 1, attrezzi 2 (la catena più piatta), colpi 2 (tutti con la fascia
# della squadra), icone tutte della prima (il cecchino col cannocchiale, la tagliola più
# netta). Il razzo del Lanciarune è la gemma di brace di WB-111 (Sergio, 30 nov), dal
# secondo foglio (quella con l'artiglio di ferro). Dell'icona del Lanciarune di WB-107 c'era il pomello d'osso: si prende la nuova.
FOGLI = {
    "WB-107/bottega_in_mano_1": ["missile", "mallet", "grenade", "vortex"],
    "WB-107/bottega_icone_1": [None, "mallet_icona", "grenade_icona", "vortex_icona"],
    "WB-110/bottega_lunghe_1": ["sniper", "shards", "drill", "eagle"],
    "WB-110/bottega_lame_2": ["sword", "lunge", "boomerang", "punch"],
    "WB-110/bottega_corte_1": ["tar", "petard", "bellows", "cannon"],
    "WB-110/bottega_attrezzi_2": ["hook", "uncino", "teleport", "janus", "chain"],
    "WB-110/bottega_colpi_2": [None, "palla", "scheggia", "palla_cannonata", "guscio_su", "guscio_giu"],
    "WB-110/bottega_icone_1_1": ["sniper_icona", "shards_icona", "punch_icona", "boomerang_icona",
                                 "tar_icona", "drill_icona", "sword_icona", "eagle_icona"],
    "WB-110/bottega_icone_2_1": ["lunge_icona", "bellows_icona", "cannon_icona", "petard_icona",
                                 "hook_icona", "teleport_icona", "janus_icona", "chain_icona"],
    "WB-110/bottega_icone_3_1": ["missile_icona", "trap_icona", "shield_icona",
                                 "trampoline_icona", "parachute_icona", "scambio_icona"],
    "WB-111/colpo_lanciarune_2": ["razzo", None, None, None],
}

# dove due pezzi quasi si toccano (fra loro c'è solo una colonna di magenta): (y da dove
# vale, x) è un taglio che la dilatazione non scavalca
TAGLI = {
    "WB-110/bottega_attrezzi_2": [(500, 390), (500, 707)],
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
    righe = righe_nere(a) if "bottega_icone" in foglio else np.zeros(a.shape[:2], bool)
    for y, x in TAGLI.get(foglio, []):
        righe[y:, x] = True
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
        if nome is None:
            continue
        y0, y1 = max(sl[0].start - MARGINE, 0), min(sl[0].stop + MARGINE, a.shape[0])
        x0, x1 = max(sl[1].start - MARGINE, 0), min(sl[1].stop + MARGINE, a.shape[1])
        dentro = (lab[y0:y1, x0:x1] == i) & ~fuori[y0:y1, x0:x1]
        # i buchi chiusi (fra la gabbia e la sfera) restano trasparenti: sono magenta
        rgba = scontorna(a[y0:y1, x0:x1], dentro)
        Image.fromarray(rgba, "RGBA").save(os.path.join(OUT, nome + ".png"), optimize=True)
        print(nome, x1 - x0, "x", y1 - y0)


def gusci():
    # i due gusci della Cannonata stanno nel riquadro della palla intera (la Cannonata li
    # fa partire da dove sta lei): quello di sopra in alto, quello di sotto in basso
    palla = Image.open(os.path.join(OUT, "palla_cannonata.png"))
    for nome, in_basso in (("guscio_su", False), ("guscio_giu", True)):
        g = Image.open(os.path.join(OUT, nome + ".png"))
        tela = Image.new("RGBA", palla.size, (0, 0, 0, 0))
        tela.alpha_composite(g, ((palla.width - g.width) // 2, palla.height - g.height if in_basso else 0))
        tela.save(os.path.join(OUT, nome + ".png"), optimize=True)


if __name__ == "__main__":
    for f, n in FOGLI.items():
        taglia(f, n)
    gusci()
