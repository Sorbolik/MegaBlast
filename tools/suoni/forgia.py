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

# nome -> strati (pacco/file, ritardo s, volume dB, semitoni[, da s, per s]), coda massima in s
# (per un anello: (inizio s, durata s) del pezzo che si ripete)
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
RICETTE.update({
    # esplosione: scoppio che scricchiola con il colpo basso sotto e sassi, tre versioni
    "esplo1": ([("scifi/explosionCrunch_000", 0, 0, -2), ("scifi/lowFrequency_explosion_000", 0, -4, 0),
                ("impact/impactMining_000", 0.02, -10, -3)], 1.3),
    "esplo2": ([("scifi/explosionCrunch_001", 0, 0, -2), ("scifi/lowFrequency_explosion_001", 0, -4, 0),
                ("impact/impactMining_002", 0.02, -10, -3)], 1.3),
    "esplo3": ([("scifi/explosionCrunch_004", 0, 0, -3), ("scifi/lowFrequency_explosion_000", 0, -4, -2),
                ("impact/impactMining_003", 0.02, -10, -3)], 1.3),
    # KO: campana pesante calata, tonfo morbido e il botto basso
    "ko": ([("impact/impactBell_heavy_002", 0, -2, -7), ("impact/impactSoft_heavy_002", 0, 0, 0),
            ("scifi/lowFrequency_explosion_001", 0, -3, 0)], 1.2),
    # Lanciarune (e Trivella): colpo sordo di brace che parte, con il ferro della canna
    "sparo": ([("scifi/lowFrequency_explosion_001", 0, -2, 3, 0, 0.3), ("scifi/laserLarge_000", 0, -6, -8),
               ("impact/impactMetal_heavy_001", 0, -8, 0)], 0.5),
    # lanci (Uovo, Giano, globo, Falcetto, Vortice, Maglio, Pugno): fwip corto
    "lancio": ([("rpg/cloth4", 0, 0, 2, 0.04, 0.15)], 0.16),
    # Schegge: tre sibili in fila e un filo di vetro
    "schegge": ([("scifi/laserSmall_000", 0, 0, -3), ("scifi/laserSmall_002", 0.04, -3, -1),
                 ("scifi/laserSmall_004", 0.08, -5, 1), ("impact/impactGlass_light_000", 0, -8, 0)], 0.4),
    # Cecchino e Tonante: schiocco secco con il ferro sotto
    "cecchino": ([("scifi/explosionCrunch_002", 0, 0, 5, 0, 0.25), ("impact/impactMetal_heavy_003", 0, -4, 0),
                  ("scifi/laserSmall_001", 0, -6, -5)], 0.6),
    # Mantice: soffio di fuoco e il legno che scricchiola
    "mantice": ([("scifi/thrusterFire_001", 0, 0, -4, 0.3, 0.6), ("rpg/creak1", 0, -8, 2, 0.15, 0.4)], 0.65),
    # Lama che fende (e il Falcetto che torna indietro)
    "fendente": ([("rpg/knifeSlice", 0, 0, 0, 0.2, 0.35)], 0.35),
    # Lama che prende: taglio e piastra
    "lama": ([("rpg/knifeSlice2", 0, 0, -2, 0.2, 0.3), ("impact/impactPlate_light_000", 0, -4, 0)], 0.4),
    # Pugno: cazzotto pesante con la campana sotto
    "pugno": ([("impact/impactPunch_heavy_002", 0, 0, -2), ("impact/impactBell_heavy_003", 0, -9, -5)], 0.6),
    # Maglio: legno pesante e ferro
    "maglio": ([("impact/impactWood_heavy_001", 0, 0, -3), ("impact/impactMetal_heavy_002", 0, -3, -4)], 0.6),
    # Affondo: strappo d'aria
    "affondo": ([("rpg/cloth3", 0, 0, 5, 0.1, 0.2)], 0.2),
    # Catena del Patto: maglie che sbattono e la fibbia
    "catena": ([("rpg/handleCoins", 0, 0, -5, 0.12, 0.3), ("rpg/metalLatch", 0, -4, -2)], 0.4),
    # Rampino: scatto della molla e il filo che parte
    "rampino": ([("rpg/metalLatch", 0, 0, 3), ("scifi/laserRetro_000", 0, -8, -6)], 0.3),
    # Pece: splat
    "pece": ([("scifi/slime_000", 0, 0, -3), ("impact/impactGlass_heavy_001", 0, -8, 0)], 0.5),
    # Petardo: scoppio piccolo e acuto
    "petardo": ([("scifi/explosionCrunch_002", 0, 0, 4), ("impact/impactPlate_heavy_000", 0, -6, 0)], 0.6),
    # il colpo del Cecchino che rimbalza: boing di ferro
    "rimbalzo": ([("scifi/impactMetal_001", 0, 0, 3)], 0.25),
    # carica della forza: un tic a ogni tacca (il gioco lo alza di tono)
    "carica": ([("ui/tick_002", 0, 0, 0), ("impact/impactMetal_light_004", 0, -12, 7)], 0.08),
    # ultimi 5 secondi del turno: tic dell'orologio con un filo di campana
    "ultimi": ([("ui/tick_004", 0, 0, 0), ("impact/impactMetal_light_001", 0, -10, 5)], 0.12),
    # fine partita: stacchetto di tamburo d'acciaio che sale, o che scende (ironico)
    "vittoria": ([(ACCIAIO + "02", 0, 0, -2), ("impact/impactBell_heavy_004", 0, -6, -2)], 1.8),
    "sconfitta": ([(ACCIAIO + "07", 0, 0, -3)], 1.8),
    # cura: tre colpetti d'incudine che salgono (do-mi-sol) con un luccichio sotto
    "cura": ([("impact/impactMetal_light_000", 0, 0, 12), ("impact/impactMetal_light_000", 0.09, 0, 16),
              ("impact/impactMetal_light_000", 0.18, 0, 19), ("impact/impactBell_heavy_004", 0.18, -10, 7),
              ("scifi/forceField_001", 0, -12, 5)], 0.8),
    # anelli dei colpi in volo
    "volo_runa": ([("scifi/thrusterFire_000", 0, 0, -2)], (0.5, 1.2)),       # brace che soffia
    "volo_miccia": ([("scifi/thrusterFire_003", 0, 0, 10)], (0.5, 0.8)),     # miccia di Uovo, Pece, Petardo
    "volo_falcetto": ([("scifi/engineCircular_000", 0, 0, 3)], (0.6, 1.2)),  # il Falcetto che gira
    "volo_vortice": ([("scifi/spaceEngineLow_001", 0, 0, -3)], (0.5, 1.5)),  # il Vortice che rimbomba
    "volo_trapano": ([("scifi/spaceEngineSmall_002", 0, 0, 2)], (0.5, 1.0)), # la Trivella che gira
})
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
    for f, rit, db, st, *pezzo in strati:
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
    if isinstance(coda, tuple):
        # anello: il pezzo da inizio per durata, con i 150 ms dopo che sfumano nel suo inizio
        a, n, sf = int(coda[0] * SR), int(coda[1] * SR), int(0.15 * SR)
        f = np.linspace(0, 1, sf, dtype=np.float32)
        anello = mix[a:a + n].copy()
        anello[:sf] = anello[:sf] * f + mix[a + n:a + n + sf] * (1 - f)
        mix = anello
    else:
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
