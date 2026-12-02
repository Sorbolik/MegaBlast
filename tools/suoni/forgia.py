"""I suoni della Forgia a fumetto (docs/suoni.md) fatti dai pacchetti CC0 di Kenney:
Impact Sounds, RPG Audio, Interface Sounds, Sci-fi Sounds e Music Jingles (kenney.nl,
licenza CC0: si usano senza obblighi). Ogni suono è una ricetta di strati: file, ritardo,
volume, tono (in semitoni, che cambia anche la durata come una puntina più veloce) e, se
serve, solo un pezzo del file (da, per quanto). Poi si taglia il silenzio in coda, si
porta il picco a -1 dB e si scrive OGG mono in client/assets/sounds/. I suoni dei colpi
in volo sono anelli: un pezzo che si ripete senza scatti (la fine sfuma nell'inizio).

    python3 tools/suoni/forgia.py CARTELLA

CARTELLA contiene gli zip scaricati da kenney.nl (kenney_impact-sounds.zip,
kenney_rpg-audio.zip, kenney_interface-sounds.zip, kenney_sci-fi-sounds.zip,
kenney_music-jingles.zip), o le loro cartelle già aperte.
Copia nella cartella del progetto: /mnt/project-files/suoni/kenney/.
Serve ffmpeg.
"""
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

import numpy as np

SR = 44100
USCITA = Path(__file__).resolve().parents[2] / "client/assets/sounds"
PACCHI = {"impact": "kenney_impact-sounds", "rpg": "kenney_rpg-audio", "ui": "kenney_interface-sounds",
          "scifi": "kenney_sci-fi-sounds", "jingle": "kenney_music-jingles"}
ACCIAIO = "jingle/Steel jingles/jingles_STEEL"

# nome -> strati (pacco/file o un suono sintetizzato, ritardo s, volume dB, semitoni[, da s,
# per s]), coda massima in s (per un anello: (inizio s, durata s) del pezzo che si ripete)[,
# passa basso in Hz]
RICETTE = {
    # il tuo turno: rintocco d'incudine caldo (campana pesante, un po' più bassa)
    "turno": ([("impact/impactBell_heavy_001", 0, 0, -2), ("impact/impactMetal_heavy_000", 0, -8, 0)], 1.4),
    # 3-2-1: colpetto di martello (il gioco lo alza di tono a ogni numero)
    "conto": ([("impact/impactMetal_light_000", 0, 0, 0), ("ui/click_002", 0, -6, 0)], 0.35),
    # un pulsante toccato: click morbido con un filo di metallo sotto (Sergio, 1 dic: il
    # tink di prima era «troppo invasivo»)
    "tocco": ([("ui/click_003", 0, 0, -2), ("impact/impactMetal_light_002", 0, -20, 5)], 0.06),
    # indietro, chiudi: tintinnio freddo di vetro, più basso
    "indietro": ([("ui/glass_002", 0, 0, -3)], 0.2),
    # non si può: tonk sordo di legno
    "rifiuto": ([("impact/impactWood_light_001", 0, 0, -5)], 0.25),
    # un'arma presa in mano: fibbia che scatta e la lama che esce
    "equipaggia": ([("rpg/metalLatch", 0, 4, 0), ("rpg/drawKnife1", 0.05, -6, 2)], 0.45),
    # salto: fwip di stoffa, più acuto (solo il primo fruscio)
    "salto": ([("rpg/cloth2", 0, 0, 5)], 0.13),
    # atterraggio: tonfo morbido con un passo pesante sotto
    "atterra": ([("impact/impactSoft_heavy_000", 0, 0, 0), ("impact/footstep_grass_000", 0, -8, -3)], 0.3, 2000),
    # colpo sul corpo: botta su latta e pugno
    # (1 dic: più morbida, la latta solo come filo)
    "botta1": ([("impact/impactPunch_medium_000", 0, 0, 0), ("impact/impactTin_medium_000", 0, -12, 0)], 0.35),
    "botta2": ([("impact/impactPunch_medium_002", 0, 0, 0), ("impact/impactTin_medium_002", 0, -12, 0)], 0.35),
    "botta3": ([("impact/impactPunch_medium_003", 0, 0, 0), ("impact/impactTin_medium_004", 0, -12, 0)], 0.35),
    # terreno che crolla: sassi
    "crollo": ([("impact/impactMining_001", 0, 0, -2)], 0.9),
    # cassa presa: tavola che salta e fibbia
    "cassa": ([("impact/impactPlank_medium_000", 0, 0, 0), ("rpg/metalClick", 0.06, -3, 0)], 0.25),
    # partita trovata: due rintocchi decisi
    "trovata": ([("impact/impactBell_heavy_004", 0, -2, 0), ("impact/impactBell_heavy_004", 0.16, 0, 5)], 0.8),
}
# un soffio d'aria sintetizzato: rumore filtrato fra due bande (da `da` a `a`, in Hz: un
# fwip che sale o scende), attacco e durata in s; `onda` Hz lo fa pulsare (il Falcetto che
# gira), `crepita` aggiunge scintille rade (la brace, la miccia). Il seme lo rende uguale
# a ogni giro
def soffio(dur, da=(400, 1200), a=None, att=0.03, onda=0, crepita=0, seme=1, piatto=False):
    a = a or da
    g = np.random.default_rng(seme)
    n = int(dur * SR)
    f = np.fft.rfftfreq(n, 1 / SR)

    def banda(lo, hi):
        X = np.fft.rfft(g.standard_normal(n))
        m = 1 / np.sqrt(1 + (f / hi) ** 8) / np.sqrt(1 + (lo / np.maximum(f, 1)) ** 8)
        y = np.fft.irfft(X * m, n)
        return y / np.abs(y).max()

    t = np.linspace(0, 1, n)
    x = banda(*da) * (1 - t) + banda(*a) * t
    if piatto:
        inv = np.ones(n)
    else:
        k = att / dur
        inv = np.where(t < k, np.sin(t / k * np.pi / 2), np.cos((t - k) / (1 - k) * np.pi / 2) ** 2)
    if onda:
        inv = inv * (0.55 + 0.45 * np.sin(2 * np.pi * onda * t * dur) ** 2)
    x = x * inv
    if crepita:
        pos = g.integers(0, n - 200, int(crepita * dur))
        for p_ in pos:
            x[p_:p_ + 120] += g.uniform(0.2, 0.6) * np.exp(-np.arange(120) / 20) * g.choice([-1, 1])
    return x.astype(np.float32)


# un tonfo d'aria sordo (il "pouf" del fumetto): rumore scuro che si spegne
def pouf(dur=0.6, scuro=500, seme=2):
    return soffio(dur, (40, scuro), (30, scuro * 0.6), att=0.01, seme=seme)


def passa_basso(x, hz):
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) / np.sqrt(1 + (f / hz) ** 4), len(x)).astype(np.float32)


# 1 dic, Sergio: «troppo futuristici [...] mi servono suoni semplici, come soffi di un colpo
# che si muove in aria, non così impattanti [...] tutto più soft e meno esagerato». Niente
# laser né motori: soffi d'aria, tonfi sordi, legno e stoffa; il metallo solo come filo.
RICETTE.update({
    # esplosione: pouf sordo, sassi e un tonfo morbido, tre versioni
    "esplo1": ([(pouf(0.7, 500, 2), 0, 0, 0), ("impact/impactMining_000", 0.02, -6, -3),
                ("impact/impactSoft_heavy_000", 0, -4, -2)], 0.9, 2500),
    "esplo2": ([(pouf(0.7, 450, 3), 0, 0, 0), ("impact/impactMining_002", 0.02, -6, -3),
                ("impact/impactSoft_heavy_001", 0, -4, -2)], 0.9, 2500),
    "esplo3": ([(pouf(0.7, 550, 4), 0, 0, 0), ("impact/impactMining_003", 0.02, -6, -3),
                ("impact/impactSoft_heavy_003", 0, -4, -2)], 0.9, 2500),
    # KO: tonfo morbido con un rintocco lontano
    "ko": ([("impact/impactSoft_heavy_002", 0, 0, -2), ("impact/impactBell_heavy_002", 0.02, -16, -7),
            (pouf(0.5, 300, 5), 0, -6, 0)], 0.9, 3000),
    # Lanciarune (e Trivella): sbuffo d'aria che parte
    "sparo": ([(soffio(0.3, (300, 900), (600, 1800), att=0.015, seme=6), 0, 0, 0),
               ("impact/impactSoft_medium_000", 0, -10, 2)], 0.3),
    # lanci: fwip leggero
    "lancio": ([(soffio(0.22, (500, 1500), (900, 2600), att=0.05, seme=7), 0, 0, 0)], 0.22),
    # Schegge: tre fwip piccoli in fila
    "schegge": ([(soffio(0.12, (1200, 3500), att=0.01, seme=8), 0, 0, 0),
                 (soffio(0.12, (1400, 4000), att=0.01, seme=9), 0.05, -3, 0),
                 (soffio(0.12, (1600, 4500), att=0.01, seme=10), 0.1, -5, 0)], 0.3),
    # Cecchino e Tonante: toc di legno e uno sbuffo stretto
    "cecchino": ([("impact/impactWood_light_002", 0, 0, 0),
                  (soffio(0.18, (800, 2500), (1500, 4000), att=0.005, seme=11), 0, -4, 0)], 0.3),
    # il colpo del Cecchino che rimbalza: toc leggero
    "rimbalzo": ([("impact/impactWood_light_003", 0, 0, 4)], 0.15),
    # Mantice: lo sbuffo lungo e il legno che cigola appena
    "mantice": ([(soffio(0.55, (200, 900), (300, 1400), att=0.12, seme=12), 0, 0, 0),
                 ("rpg/creak1", 0, -14, 2, 0.15, 0.4)], 0.55),
    # Lama che fende (e il Falcetto che torna indietro): fwip sottile
    "fendente": ([(soffio(0.2, (1500, 4000), (2500, 6000), att=0.06, seme=13), 0, 0, 0)], 0.2),
    # Lama che prende: taglio smorzato
    "lama": ([("rpg/knifeSlice2", 0, 0, -2, 0.2, 0.3)], 0.3, 3500),
    # Pugno: cazzotto morbido
    "pugno": ([("impact/impactPunch_medium_001", 0, 0, -2), ("impact/impactSoft_medium_002", 0, -4, 0)], 0.35),
    # Maglio: legno sordo
    "maglio": ([("impact/impactWood_heavy_001", 0, 0, -3), ("impact/impactSoft_heavy_004", 0, -4, 0)], 0.4, 3000),
    # Affondo: soffio rapido
    "affondo": ([(soffio(0.2, (400, 1200), (900, 2600), att=0.03, seme=14), 0, 0, 0)], 0.2),
    # Rampino: lo scatto della fibbia e il filo che parte
    "rampino": ([("rpg/metalLatch", 0, -2, 0), (soffio(0.2, (900, 3000), att=0.02, seme=15), 0, -6, 0)], 0.25),
    # Pece: splat smorzato
    "pece": ([("scifi/slime_000", 0, 0, -5)], 0.4, 2000),
    # Petardo: pouf piccolo e un toc
    "petardo": ([(pouf(0.4, 900, 16), 0, 0, 0), ("impact/impactWood_light_000", 0, -6, 0)], 0.45),
    # cura: tre colpetti d'incudine che salgono (do-mi-sol) con un luccichio sotto
    "cura": ([("impact/impactMetal_light_000", 0, 0, 12), ("impact/impactMetal_light_000", 0.09, 0, 16),
              ("impact/impactMetal_light_000", 0.18, 0, 19), ("impact/impactBell_heavy_004", 0.18, -10, 7),
              (soffio(0.5, (2000, 6000), att=0.15, seme=17), 0, -16, 0)], 0.8),
    # carica della forza: un tic a ogni tacca (il gioco lo alza di tono)
    "carica": ([("ui/tick_002", 0, 0, 0), ("impact/impactMetal_light_004", 0, -12, 7)], 0.08),
    # ultimi 5 secondi del turno: tic dell'orologio con un filo di campana
    "ultimi": ([("ui/tick_004", 0, 0, 0), ("impact/impactMetal_light_001", 0, -10, 5)], 0.12),
    # fine partita: stacchetto di tamburo d'acciaio che sale, o che scende (ironico)
    "vittoria": ([(ACCIAIO + "02", 0, 0, -2), ("impact/impactBell_heavy_004", 0, -6, -2)], 1.8),
    "sconfitta": ([(ACCIAIO + "07", 0, 0, -3)], 1.8),
    # colpi in volo: soffi d'aria che si ripetono finché il colpo vola
    "volo_runa": ([(soffio(2.4, (300, 1100), piatto=True, onda=1.5, crepita=6, seme=20), 0, 0, 0)], (0.4, 1.6)),
    "volo_miccia": ([(soffio(2.0, (2500, 7000), piatto=True, crepita=25, seme=21), 0, 0, 0)], (0.3, 1.4)),
    "volo_falcetto": ([(soffio(2.4, (600, 2200), piatto=True, onda=3, seme=22), 0, 0, 0)], (0.4, 1.6)),
    "volo_vortice": ([(soffio(2.4, (120, 500), piatto=True, onda=0.75, seme=23), 0, 0, 0)], (0.4, 1.6)),
    "volo_trapano": ([(soffio(2.0, (500, 1600), piatto=True, onda=6, seme=24), 0, 0, 0)], (0.3, 1.4)),
    # i suoni che prima erano sintetizzati (1 dic, Sergio: «quelli futuristici vanno cambiati
    # tutti, anche quelli precedenti»): punti, monete, globi, esperienza, Fornace, scatto
    "punto": ([("ui/click_001", 0, -6, 0), ("impact/impactMetal_light_004", 0, -10, 12)], 0.06),
    "scaglia": ([("impact/impactMetal_light_003", 0, 0, 7)], 0.2, 7000),
    "xp": ([("impact/impactMetal_light_002", 0, 0, 10)], 0.25, 5000),
    "livello": ([("impact/impactBell_heavy_004", 0, 0, 5), ("impact/impactBell_heavy_004", 0.09, 0, 9),
                 ("impact/impactBell_heavy_004", 0.18, 0, 12)], 1.0),
    "martello": ([("impact/impactMetal_medium_000", 0, 0, 0), ("impact/impactWood_heavy_000", 0, -6, 0)], 0.5),
    "globo": ([("impact/impactMetal_light_001", 0, 0, 7), ("impact/impactMetal_light_001", 0.07, -2, 12)], 0.35),
    "toc": ([("impact/impactPlate_light_001", 0, 0, 2)], 0.15, 4000),
    "colpo": ([("impact/impactSoft_medium_000", 0, 0, 0), ("impact/impactWood_light_001", 0, -8, 0)], 0.25),
    "strappo": ([("rpg/chop", 0, 0, 2), (soffio(0.3, (600, 2000), (300, 900), att=0.01, seme=18), 0.02, -6, 0)], 0.35),
    # lo scatto di un pezzo (client/ui/step_scene.lua): il tocco, poi il mantice che soffia
    # mentre si carica (parte a 0,70 s e dura 2,75 s, come la scena)
    "scatto_carica": ([("rpg/metalLatch", 0, -8, 0),
                       (soffio(2.75, (150, 600), (500, 1800), att=2.4, seme=19), 0.7, 6, 0)], 3.5),
    "scatto_boom": ([(pouf(0.8, 500, 25), 0, 0, 0), ("impact/impactMining_001", 0.02, -6, -3)], 0.9, 2500),
    "scatto_titolo": ([("impact/impactWood_heavy_002", 0, 0, -2), ("impact/impactPlate_heavy_001", 0, -6, 0)], 0.4),
    "scatto_riga": ([("impact/impactMetal_light_000", 0, -2, 5)], 0.15),
})
# terzo giro (1 dic, Sergio: «ne mancano tantissimi»): i momenti ancora muti o con un suono
# provvisorio, sempre morbidi
def grandine():
    return [("impact/impactGeneric_light_%03d" % (k % 5), t, -4 - 2 * (k % 3), 6 + k % 4)
            for k, t in enumerate((0, 0.07, 0.15, 0.2, 0.31, 0.38, 0.47, 0.55, 0.66, 0.78))]


RICETTE.update({
    # il cartello IL TUO TURNO che atterra: tonfo morbido e un fwip
    "annuncio": ([("impact/impactSoft_medium_001", 0.05, 0, 0),
                  (soffio(0.18, (400, 1200), (800, 2000), att=0.12, seme=30), 0, -6, 0)], 0.35),
    # teletrasporto: l'aria risucchiata e il pop dove arriva
    "teletrasporto": ([(soffio(0.32, (300, 900), (1500, 4500), att=0.3, seme=31), 0, 0, 0),
                       ("impact/impactSoft_medium_003", 0.3, -4, 5)], 0.55),
    # Giano: due fwip che si incrociano e un tin
    "scambio": ([(soffio(0.25, (400, 1200), (1500, 3500), att=0.15, seme=32), 0, 0, 0),
                 (soffio(0.25, (1500, 3500), (400, 1200), att=0.05, seme=33), 0.12, -2, 0),
                 ("impact/impactMetal_light_001", 0.12, -10, 7)], 0.45),
    # una stella del sigillo (il gioco la alza a ogni stella)
    "stella": ([("impact/impactBell_heavy_000", 0, 0, 12)], 0.45),
    # colpo in testa: bonk di legno e un ding piccolo
    "testa": ([("impact/impactWood_medium_000", 0, 0, 3), ("impact/impactBell_heavy_002", 0.03, -10, 12)], 0.45),
    # paracadute che si apre, e che si chiude
    "paracadute": ([("rpg/cloth1", 0, 0, -2, 0.05, 0.45)], 0.45, 4000),
    "paracadute_chiude": ([("rpg/cloth3", 0, 0, -3, 0.1, 0.2)], 0.2, 4000),
    # scudo: piastra che si alza, che prende un colpo, che si spezza (vetro)
    "scudo": ([("impact/impactPlate_medium_000", 0, 0, 0), ("impact/impactMetal_light_002", 0, -10, 3)], 0.35),
    "scudo_colpo": ([("impact/impactPlate_heavy_002", 0, 0, 0)], 0.35, 4000),
    "scudo_rotto": ([("impact/impactGlass_medium_001", 0, -2, -2)], 0.45, 5000),
    # trappola: posata (cuoio), che scatta, che si libera
    "posa": ([("rpg/dropLeather", 0, 0, 0)], 0.25),
    "tagliola": ([("rpg/metalLatch", 0, 0, -4), ("impact/impactMetal_medium_002", 0, -8, 0)], 0.35),
    "libera": ([("rpg/metalClick", 0, 0, -3), ("rpg/cloth2", 0.03, -8, 3, 0, 0.12)], 0.25),
    # rinascita dopo il KO: soffio che sale e un filo di campana
    "rinascita": ([(soffio(0.45, (200, 700), (900, 2600), att=0.35, seme=34), 0, 0, 0),
                   ("impact/impactBell_heavy_004", 0.35, -14, 12)], 0.8),
    # Fenice dei Sigilli: vampata che crepita e campana
    "fenice": ([(soffio(0.6, (300, 1200), (600, 2000), att=0.08, crepita=20, seme=35), 0, 0, 0),
                ("impact/impactBell_heavy_003", 0.05, -8, 7)], 0.9),
    # Cannonata: dentro il cannone, la miccia che sfrigola; la palla che atterra
    "miccia": ([("rpg/metalClick", 0, -4, 0),
                (soffio(0.9, (2500, 7000), att=0.05, crepita=30, seme=36), 0.05, -2, 0)], 1.0),
    "palla": ([("impact/impactPlank_medium_001", 0, 0, -3), ("impact/impactSoft_heavy_002", 0, -2, 0)], 0.45),
    # Rampino che aggancia
    "aggancio": ([("rpg/metalClick", 0, 0, 0), ("impact/impactMetal_light_000", 0, -8, -2)], 0.25),
    # Catena del Patto che risucchia
    "risucchio": ([(soffio(0.3, (1500, 3500), (300, 900), att=0.1, seme=37), 0, 0, 0)], 0.3),
    # la leva: lo scatto, il cigolio e la mappa che gira con un soffio lungo, poi il tonfo
    "leva": ([("rpg/metalLatch", 0, 0, -6), ("rpg/creak1", 0.05, -4, -4),
              (soffio(0.75, (150, 500), (300, 1200), att=0.5, seme=38), 0.05, 2, 0),
              (pouf(0.6, 400, 39), 0.75, 0, 0), ("impact/impactMining_001", 0.76, -8, -3)], 1.5),
    # pericoli delle mappe
    "raffica": ([(soffio(1.3, (200, 800), (400, 1500), att=0.45, onda=0.7, seme=40), 0, 0, 0)], 1.3),
    "grandine": (grandine(), 1.0, 6000),
    "massi": ([(pouf(1.0, 250, 41), 0, 0, 0), ("impact/impactMining_000", 0.1, -4, -5),
               ("impact/impactMining_003", 0.35, -6, -6), ("impact/impactMining_002", 0.6, -8, -7)], 1.2, 2500),
    "acqua": ([("scifi/slime_001", 0, 0, -9), (soffio(0.8, (150, 600), att=0.3, onda=2, seme=42), 0, -6, 0)], 0.9, 1800),
    "tombe": ([("impact/impactPlate_heavy_001", 0, 0, -5), ("rpg/creak2", 0.05, -4, -6)], 0.8, 3000),
    "ponte": ([("rpg/creak3", 0, 0, -3), ("rpg/creak1", 0.25, -4, -5)], 0.9, 3500),
    "ali": ([("rpg/cloth2", 0, 0, -4, 0, 0.15), ("rpg/cloth2", 0.22, -2, -5, 0, 0.15)], 0.45, 3000),
    # ultimo giro (punti doppi): due rintocchi
    "ultimo_giro": ([("impact/impactBell_heavy_000", 0, 0, -2), ("impact/impactBell_heavy_000", 0.35, -2, -2)], 1.3),
    # l'arma che torna (Lama): clic
    "ricarica": ([("rpg/metalClick", 0, 0, 4), ("impact/impactMetal_light_003", 0.02, -12, 7)], 0.2),
    # trampolino: tavola che spinge
    "molla": ([("impact/impactPlank_medium_002", 0, 0, 5),
               (soffio(0.2, (400, 1000), (900, 2500), att=0.05, seme=43), 0.02, -6, 0)], 0.3),
    # Trivella che entra ed esce dal terreno
    "scavo": ([("impact/impactMining_004", 0, 0, 2)], 0.35, 2500),
    # una cassa che arriva in campo
    "cassa_cade": ([("impact/impactPlank_medium_003", 0, 0, -2), ("rpg/dropLeather", 0, -6, 0)], 0.35),
    # Caronte: il remo nell'acqua
    "remo": ([(soffio(0.3, (200, 700), att=0.06, seme=44), 0, 0, 0), ("scifi/slime_000", 0.04, -4, -8)], 0.45, 1800),
    # menu: le porte della home (la pagina che scorre), qualcuno che arriva nella coda o nella sala
    # 2 dic, Sergio: suona quando la pagina scorre davvero (ui/door_pass.lua), «leggermente
    # più dolce»: più scuro, attacco più lento, il picco a metà dello scorrimento
    "porta": ([(soffio(0.42, (200, 650), (350, 1100), att=0.18, seme=45), 0, 0, 0)], 0.42, 3000),
    "arriva": ([("impact/impactBell_heavy_004", 0, 0, 14)], 0.35),
    # comprare, barattare, prendere fondi: manciata di monete
    "compra": ([("rpg/handleCoins2", 0, 0, 0)], 0.6, 6000),
    # potenziare: incudine e un filo di campana che sale
    "potenzia": ([("impact/impactMetal_medium_003", 0, 0, 0), ("impact/impactBell_heavy_004", 0.05, -10, 7)], 0.7),
    # Fornace: la goccia che salta, la gemma
    "salto_goccia": ([("impact/impactSoft_medium_002", 0, 0, 5)], 0.2),
    "gemma": ([("impact/impactBell_heavy_004", 0, 0, 19)], 0.35, 7000),
    # quarto giro (1 dic): campagna, menu e gli ultimi della battaglia
    # tabellone: la pedina di legno che atterra (la chiave presa è nel quinto giro)
    "pedina": ([("impact/impactWood_light_004", 0, 0, 3)], 0.15, 4000),
    # vignette: la carta che si apre, la pagina che gira, il VAI che chiude; la striscia che scende
    "vignetta": ([("rpg/bookOpen", 0, 0, 0)], 0.4, 5000),
    "pagina": ([("rpg/bookFlip2", 0, 0, 0)], 0.3, 5000),
    "vai": ([("rpg/bookClose", 0, 0, 2), ("impact/impactMetal_light_000", 0.03, -12, 7)], 0.35),
    "battuta": ([("rpg/bookPlace1", 0, -2, 4)], 0.2, 4000),
    # menu: una scheda che cambia (un foglio), un pezzo provato, indossato, la finestra POTENZIA
    "scheda": ([("rpg/bookFlip1", 0, 0, 2)], 0.25, 5000),
    "prova": ([("rpg/clothBelt", 0, 0, 2, 0, 0.25)], 0.25, 5000),
    "indossa": ([("rpg/beltHandle1", 0, 0, 0), ("rpg/metalLatch", 0.05, -6, 2)], 0.4),
    "finestra": ([(soffio(0.2, (300, 900), (700, 2000), att=0.1, seme=50), 0, 0, 0),
                  ("impact/impactWood_light_002", 0.15, -6, 2)], 0.3),
    # battaglia: gli stati, la catena che si spezza, l'ultima resistenza, il tempo dei globi
    "brucia": ([(soffio(0.35, (500, 1800), att=0.03, crepita=40, seme=51), 0, 0, 0)], 0.35),
    "lento": ([(soffio(0.45, (900, 2200), (150, 500), att=0.05, seme=52), 0, 0, 0)], 0.45),
    "incrinato": ([("impact/impactPlate_light_003", 0, 0, 0), ("impact/impactGlass_light_003", 0.02, -6, -3)], 0.35),
    "catena_rotta": ([("rpg/metalPot1", 0, -4, 3, 0.05, 0.25), ("rpg/handleCoins", 0.03, -8, -3, 0.12, 0.2)], 0.35, 5000),
    "resiste": ([("impact/impactBell_heavy_001", 0, 0, -5), ("impact/impactSoft_heavy_001", 0, -6, 0)], 1.0),
})
# quinto giro (2 dic): quello che è arrivato dopo (Voragine col cerchio, Catena che vola, chiave che
# va nell'HUD, la strada segreta, la colata della Fornace), sempre morbidi
RICETTE.update({
    # Voragine: l'aria che gira e viene risucchiata verso il centro (scende di tono), poi il tonfo
    # sordo quando si chiude (il cerchio tiene 0,22 s e tira dentro in 0,4 s)
    "voragine": ([(soffio(0.7, (1200, 3500), (90, 350), att=0.45, onda=2.5, seme=60), 0, 0, 0),
                  (pouf(0.6, 300, 61), 0.6, -2, 0), ("impact/impactMining_002", 0.62, -10, -6)], 1.3, 2500),
    # Catena del Patto lanciata: lo sbuffo con le maglie che tintinnano mentre vola (0,12-0,3 s)
    "catena": ([(soffio(0.28, (500, 1500), (1000, 2800), att=0.04, seme=62), 0, -2, 0),
                ("rpg/handleCoins", 0, -4, -5, 0.12, 0.3), ("rpg/metalLatch", 0, -14, 3)], 0.35, 4500),
    # la Catena che morde chi prende: scatto di ferro e un colpo sordo
    "morso": ([("rpg/metalLatch", 0, 0, -5), ("impact/impactPunch_medium_002", 0, -6, -2),
               ("impact/impactMetal_light_002", 0.01, -14, -3)], 0.35, 4000),
    # la chiave presa: lo scatto, il fwip mentre vola in arco fino all'HUD (dopo 0,15 s, per
    # 0,55 s) e il tin quando si posa (battle/key.lua)
    "chiave": ([("rpg/metalLatch", 0, 0, 5), ("impact/impactBell_heavy_004", 0.04, -10, 19),
                (soffio(0.55, (400, 1200), (900, 2400), att=0.3, seme=63), 0.15, -10, 0),
                ("impact/impactMetal_light_003", 0.7, -6, 9)], 1.0),
    # la strada segreta che si disegna sul tabellone: incudine bassa e tre campanelle lontane
    # che salgono, con un luccichio
    "segreto": ([("impact/impactMetal_medium_002", 0, -4, -3),
                 (soffio(1.2, (1500, 4000), (3000, 8000), att=0.8, crepita=10, seme=64), 0, -16, 0),
                 ("impact/impactBell_heavy_003", 0.1, -8, 12), ("impact/impactBell_heavy_003", 0.45, -10, 17),
                 ("impact/impactBell_heavy_003", 0.8, -12, 24)], 1.6),
    # Fornace: il metallo fuso che cola nello stampo, bolle e sfrigolio
    "fusione": ([("scifi/slime_001", 0, -4, -6), (soffio(0.8, (400, 1600), att=0.1, crepita=50, seme=65), 0, -6, 0),
                 ("scifi/slime_000", 0.25, -8, -9)], 0.9, 3500),
    # un colpo che si spegne senza fare niente (Giano che non scambia): soffio che crepita e scende
    "sfuma": ([(soffio(0.4, (1500, 4000), (300, 800), att=0.02, crepita=40, seme=66), 0, 0, 0)], 0.4, 5000),
})
for k in range(3):
    # i tre colpi d'incudine, ognuno più acuto
    RICETTE["scatto_colpo%d" % (k + 1)] = ([("impact/impactMetal_medium_001", 0, 0, 3 * k),
                                            ("impact/impactBell_heavy_000", 0, -12, 3 * k)], 0.5)
# passi su terra, cinque versioni
for i in range(5):
    # 1 dic, Sergio: sembravano tacchi, «la scarpa sul terreno che si sente a malapena»
    RICETTE["passo%d" % (i + 1)] = ([("impact/footstep_grass_%03d" % i, 0, 0, -2)], 0.2, 1500)


def apri(cartella):
    """La cartella Audio di ogni pacco, aprendo gli zip in una cartella temporanea."""
    tmp = Path(tempfile.mkdtemp())
    dove = {}
    for chiave, nome in PACCHI.items():
        d = cartella / nome
        z = cartella / (nome + ".zip")
        if not d.is_dir():
            if not z.is_file():
                sys.exit("manca %s (zip o cartella) in %s" % (nome, cartella))
            d = tmp / nome
            with zipfile.ZipFile(z) as f:
                f.extractall(d)
        dove[chiave] = d / "Audio"
    return dove


def leggi(percorso):
    pcm = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(percorso), "-f", "f32le", "-ac", "1",
                          "-ar", str(SR), "-"], check=True, capture_output=True).stdout
    return np.frombuffer(pcm, dtype=np.float32).copy()


def tono(x, semitoni):
    if semitoni == 0:
        return x
    r = 2 ** (semitoni / 12)
    pos = np.arange(0, len(x) - 1, r)
    return np.interp(pos, np.arange(len(x)), x).astype(np.float32)


def fai(nome, strati, coda, dove, basso=None):
    pezzi = []
    for f, rit, db, st, *pezzo in strati:
        if isinstance(f, np.ndarray):
            x = f.copy()  # un suono sintetizzato (soffio, pouf)
        else:
            pacco, file = f.split("/", 1)
            x = leggi(dove[pacco] / (file + ".ogg"))
        if pezzo:
            da, per = pezzo
            x = x[int(da * SR):int((da + per) * SR)].copy()
            sf = min(len(x), int(0.01 * SR))
            x[:sf] *= np.linspace(0, 1, sf, dtype=np.float32)
        x = tono(x, st) * 10 ** (db / 20)
        pezzi.append((int(rit * SR), x))
    n = max(r + len(x) for r, x in pezzi)
    mix = np.zeros(n, dtype=np.float32)
    for r, x in pezzi:
        mix[r:r + len(x)] += x
    if basso:
        mix = passa_basso(mix, basso)  # smorzato: via gli acuti sopra `basso` Hz
    if isinstance(coda, tuple):
        # anello: il pezzo da inizio per durata, con i 150 ms dopo che sfumano nel suo inizio
        a, n, sf = int(coda[0] * SR), int(coda[1] * SR), int(0.15 * SR)
        f = np.linspace(0, 1, sf, dtype=np.float32)
        anello = mix[a:a + n].copy()
        anello[:sf] = anello[:sf] * f + mix[a + n:a + n + sf] * (1 - f)
        mix = anello
    else:
        # via il silenzio prima e dopo, coda al massimo `coda` secondi con 20 ms di sfumatura
        # (1 dic, Sergio: «ogni tanto i suoni lagghino»): l'inizio è dove il suono arriva al 2%
        # del picco, meno 2 ms che sfumano, non al primo fruscio quasi muto
        soglia = 0.003 * np.abs(mix).max()
        sopra = np.nonzero(np.abs(mix) > soglia)[0]
        inizio = max(0, int(np.argmax(np.abs(mix) > 0.02 * np.abs(mix).max())) - int(0.002 * SR))
        mix = mix[inizio:min(sopra[-1] + 1, inizio + int(coda * SR))].copy()
        si = int(0.002 * SR)
        mix[:si] *= np.linspace(0, 1, si, dtype=np.float32)
        sf = min(len(mix), int(0.02 * SR))
        mix[-sf:] *= np.linspace(1, 0, sf, dtype=np.float32)
    mix *= 10 ** (-1 / 20) / np.abs(mix).max()
    out = USCITA / (nome + ".ogg")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "5", str(out)], input=mix.tobytes(), check=True)
    return out, len(mix) / SR


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    dove = apri(Path(sys.argv[1]))
    for nome, (strati, coda, *basso) in RICETTE.items():
        out, dur = fai(nome, strati, coda, dove, *basso)
        print("%-12s %.2f s  %s" % (nome, dur, out.name))


if __name__ == "__main__":
    main()
