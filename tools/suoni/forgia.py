"""I suoni della Forgia a fumetto (docs/suoni.md) fatti dai pacchetti CC0 di Kenney:
Impact Sounds, RPG Audio e Interface Sounds (kenney.nl, licenza CC0: si usano senza
obblighi). Ogni suono è una ricetta di strati: file, ritardo, volume, tono (in
semitoni, che cambia anche la durata come una puntina più veloce). Poi si taglia il
silenzio in coda, si porta il picco a -1 dB e si scrive OGG mono in
client/assets/sounds/.

    python3 tools/suoni/forgia.py CARTELLA

CARTELLA contiene gli zip scaricati da kenney.nl (kenney_impact-sounds.zip,
kenney_rpg-audio.zip, kenney_interface-sounds.zip), o le loro cartelle già aperte.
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
PACCHI = {"impact": "kenney_impact-sounds", "rpg": "kenney_rpg-audio", "ui": "kenney_interface-sounds"}

# nome -> strati (pacco/file, ritardo s, volume dB, semitoni), coda massima in s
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
    "atterra": ([("impact/impactSoft_heavy_000", 0, 0, 0), ("impact/footstep_concrete_000", 0, -4, -3)], 0.35),
    # colpo sul corpo: botta su latta e pugno
    "botta1": ([("impact/impactTin_medium_000", 0, 0, 0), ("impact/impactPunch_medium_000", 0, -3, 0)], 0.4),
    "botta2": ([("impact/impactTin_medium_002", 0, 0, 0), ("impact/impactPunch_medium_002", 0, -3, 0)], 0.4),
    "botta3": ([("impact/impactTin_medium_004", 0, 0, 0), ("impact/impactPunch_heavy_001", 0, -3, 0)], 0.4),
    # terreno che crolla: sassi
    "crollo": ([("impact/impactMining_001", 0, 0, -2)], 0.9),
    # cassa presa: tavola che salta e fibbia
    "cassa": ([("impact/impactPlank_medium_000", 0, 0, 0), ("rpg/metalClick", 0.06, -3, 0)], 0.25),
    # partita trovata: due rintocchi decisi
    "trovata": ([("impact/impactBell_heavy_004", 0, -2, 0), ("impact/impactBell_heavy_004", 0.16, 0, 5)], 0.8),
}
# passi su pietra, cinque versioni
for i in range(5):
    RICETTE["passo%d" % (i + 1)] = ([("impact/footstep_concrete_%03d" % i, 0, -2, 2)], 0.25)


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


def fai(nome, strati, coda, dove):
    pezzi = []
    for f, rit, db, st in strati:
        pacco, file = f.split("/")
        x = tono(leggi(dove[pacco] / (file + ".ogg")), st) * 10 ** (db / 20)
        pezzi.append((int(rit * SR), x))
    n = max(r + len(x) for r, x in pezzi)
    mix = np.zeros(n, dtype=np.float32)
    for r, x in pezzi:
        mix[r:r + len(x)] += x
    # via il silenzio prima e dopo, coda al massimo `coda` secondi con 20 ms di sfumatura
    soglia = 0.003 * np.abs(mix).max()
    sopra = np.nonzero(np.abs(mix) > soglia)[0]
    mix = mix[sopra[0]:min(sopra[-1] + 1, sopra[0] + int(coda * SR))]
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
    for nome, (strati, coda) in RICETTE.items():
        out, dur = fai(nome, strati, coda, dove)
        print("%-12s %.2f s  %s" % (nome, dur, out.name))


if __name__ == "__main__":
    main()
