# WB-119 · Mantelli dei set rifatti da capo: piatti, dritti, fatti per muoversi

- **Stato:** APPROVATA fase 2 (Sergio, 2 dic: «Andiamo avanti con gli altri mantelli»): Vuoto, Corvo, Fornace, Leviatano. Fabbro FATTO (#505)
- **Data:** 2026-12-02
- **Ramo della scheda:** `claude/project-thread-30pg3i` · **Ramo delle immagini:** `design/WB-119`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-119` senza chiedere conferma (il repository è privato).
- **Anteprima e prova del movimento:** https://claude.ai/artifact/WLC81HPeby3Z6rdtetqnKD

## Obiettivo

I mantelli di oggi (WB-032, WB-055…058) sono disegnati **di lato, già piegati e con le pieghe
dentro il disegno**, nella casella dello stampino: per non farli rompere li abbiamo accorciati e
rimpiccioliti (0,79) e stanno quasi tutti dietro il corpo. Si rifanno da capo, uno per famiglia
(Vuoto, Fabbro, Corvo, Fornace, Leviatano), base e forgiato: **una stoffa stesa piatta su un
tavolo, vista dritta, simmetrica, senza pieghe né ombre**. La forma, le pieghe e il vento li fa il
gioco, piegando il disegno su una rete di punti simulata (tre catene, vedi «Come si muove»).

**Prima il pilota:** Codex fa solo il Fabbro (base e forgiato). Se nel gioco funziona, le altre
quattro famiglie con lo stesso prompt.

**Fase 2 (ora):** il Fabbro è nel gioco. Codex fa le altre quattro famiglie, **non rifà il
Fabbro**: per ogni famiglia `<f>_base_1.png` e `<f>_base_2.png`, poi `<f>_forgiato.png` dalla
`<f>_base_1.png` (Image 3 del prompt della forgiata). Stesso prompt della base, con FAMIGLIA,
MATERIALE, ORLO e FORGIATO della famiglia (sotto).

## Riferimenti da allegare

Per ogni famiglia `<f>` (vuoto, fabbro, corvo, fornace, leviatano):

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-019/scelti/<f>.png` | la tavola scelta del set: a sinistra base, a destra forgiata. Stile, colori e materiali |
| R2 | `client/assets/capes/mantello_<f>_mantello.png` | il mantello di oggi: tenere materiale e dettagli, **non la forma** |
| R3 | `client/assets/capes/mantello_<f>_forgiato_mantello.png` | il mantello forgiato di oggi (solo per la forgiata) |

Niente stampino: il mantello non va più in una casella.

## Immagini da generare

Un foglio per immagine, un mantello solo. La forgiata si fa **dopo** la base e la allega.

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `art/WB-119/fabbro_base.png` | R1, R2 | 1024×1536 | 2 |
| `art/WB-119/fabbro_forgiato.png` | R1, R3, `fabbro_base.png` scelta | 1024×1536 | 1 |
| `art/WB-119/<f>_base_1.png`, `<f>_base_2.png` (vuoto, corvo, fornace, leviatano) | R1, R2 | 1024×1536 | 2 (fase 2) |
| `art/WB-119/<f>_forgiato.png` | R1, R3, `<f>_base_1.png` | 1024×1536 | 1 (fase 2) |

### Prompt della base (cambiano FAMIGLIA, MATERIALE, ORLO)

```
Image 1 is the chosen armour set of the [FAMIGLIA] family in our 2D game (left: BASIC form, right: FORGED form). It sets the style, the palette and the materials. Image 2 is the cape this family has in the game today: keep its material, colours and details, but NOT its shape (it was drawn from the side, already bent, with deep folds, and it could not move).

Create a game asset: ONLY the cape of the BASIC form of image 1, alone, laid perfectly flat as if spread on a table, seen straight from the front: orthographic, no perspective, no foreshortening, no wind, no motion. No character, no body, no shoulders, no hood, no collar roll, no clasp, no chain, no rope, no armour, nothing else on the sheet.

Shape: vertical and perfectly symmetrical left to right, an elongated trapezoid. The top edge is straight and horizontal and is one third as wide as the hem. The two sides are straight lines that widen evenly toward the bottom. The cape is 2.2 times as tall as it is wide at the hem. The top 12% of the height is a plain band of the same material with no details at all: it will be hidden under the shoulders. The hem: [ORLO].

Surface: [MATERIALE]. Same rendering as image 1: flat cel colours, a thick closed black ink outline around the whole cape and around every point of the hem, thin black inner lines only where the material needs them. Flat, even light: no deep folds, no creases, no wrinkles, no cast shadows, no highlight from one side, no gradients. At most a few long, thin, slightly darker tone stripes running straight from the top band to the hem, parallel to the sides, the same on the left and on the right. Every detail is drawn flat and straight on, never bent and never in perspective.

Output: portrait 2:3, 1024x1536. The cape is centered and fills the height, with a margin of about 5% on every side. Background: flat pure magenta #FF00FF everywhere outside the cape, no shadow under the cape, no gradient, no texture. The cape itself contains no magenta and no pink. No text, no labels, no frame.
```

### Prompt della forgiata

Si allega in più la base scelta come **Image 3** e si aggiunge all'inizio:

```
Image 3 is the BASIC cape already drawn for this family. Draw exactly the same cape, FORGED: identical outline, identical size and identical position on the sheet, pixel for pixel; same material and colours. Only add the forged details: [FORGIATO]. Everything else in the instructions below stays the same.
```

seguito dal prompt della base con `BASIC` sostituito da `FORGED`.

### FAMIGLIA, MATERIALE, ORLO, FORGIATO

- **Fabbro (pilota).** MATERIALE: `thick brown work leather, the same browns as image 2, with a slightly lighter tan border stitched along the two sides and the hem`. ORLO: `clean, one gentle wide curve, slightly lower in the middle`. FORGIATO: `a row of small round cyan #00FFFF studs along the tan border of the hem, evenly spaced, as in image 3 of the forged set`.
- **Vuoto.** MATERIALE: `dark indigo cloth #2B2147 with thin darker #1A1430 stripes`. ORLO: `torn into seven pointed tatters of slightly different lengths, the longest in the middle, mirrored left and right`. FORGIATO: `the cyan #00FFFF eye emblem in the middle just below the plain top band, and a thin cyan trim along the edges of the tatters`.
- **Corvo.** MATERIALE: `dark slate feathers in straight horizontal rows that overlap like roof tiles, every row the same, colours of image 1`. ORLO: `the last row of feather tips, a regular row of rounded points`. FORGIATO: `violet feather tips on the last two rows and a thin cyan #00FFFF line along the top of the last row`.
- **Fornace.** MATERIALE: `heavy grey fireproof cloth with three flat straight horizontal iron bands held by small rivets, and one small orange vent grille in the middle of each band`. Le bande sono strisce piatte, **non gradini**: la Fornace di oggi a lamiere non si poteva piegare. ORLO: `clean, straight, with a thin iron band`. FORGIATO: `a glowing orange trim along the hem and cyan #00FFFF rivets`.
- **Leviatano.** MATERIALE: `teal-green fin membrane, colours of image 2, with five thin cyan #00FFFF ribs running straight from the top band to the hem, spread evenly like the ribs of a fan`. ORLO: `scalloped between the ribs, each rib ending in a small point`. FORGIATO: `each rib ends in a small cyan arrow tip and a thin cyan trim runs along the scalloped hem`.

## Criteri di accettazione

- [ ] un mantello solo, steso piatto, visto dritto, **simmetrico** (specchiato coincide)
- [ ] trapezio lungo: in alto dritto, largo un terzo dell'orlo; banda in alto liscia senza dettagli
- [ ] niente pieghe profonde, ombre, luci di lato o sfumature; righe di tono solo verticali
- [ ] contorno nero spesso e chiuso; nessuna scritta, nessun magenta o rosa dentro il mantello
- [ ] sfondo magenta piatto, senza ombra; la forgiata ha la stessa sagoma della base

## Come si usa nel gioco (lavoro di Claude, dopo le immagini)

- **Ritaglio**: magenta tolto con il colore del bordo ripulito (niente aloni rosa o verdi), guardato
  ingrandito su sfondo chiaro e scuro; salvato a 4,5 pixel per unità, mai ingrandito, con le
  varianti di risoluzione e le mipmap come gli altri pezzi del diavoletto.
- **Misura**: appeso va dalle spalle a poco sopra le caviglie, largo in fondo circa una volta e
  mezzo il busto, col centro un po' dietro la schiena: da fermo spunta dai due lati delle gambe, in
  corsa vola dietro come una bandiera e si vede tutto. Taratura per famiglia (cuoio pesante, piume
  leggere, membrana elastica, stoffa ignifuga rigida), non più una per tutti.
- **Come si muove**: una catena di 10 punti al centro (oggi 6), a passo fisso, lo stesso
  `battle/cloth.lua`; attorno, la larghezza del taglio a ogni altezza, che si apre un po' quando
  vola e si chiude quando pende. Scartate le tre catene affiancate del prompt: provate nella pagina
  di anteprima, in un gioco visto di lato quando il mantello vola dietro finiscono una sopra
  l'altra e il mantello si vede di taglio. Il disegno si piega sulla curva liscia, l'orlo scivola a
  terra invece di spezzarsi, onda leggera all'orlo e respiro da fermo nello shader (niente vento:
  nel gioco non c'è). Il dentro, quando si gira, è più scuro. Solo grafica: la simulazione del
  gioco non lo vede e resta identica.

---

## Decisione

Approvata da Sergio il 2 dic, col Fabbro come pilota: Codex fa solo `fabbro_base` (2 varianti) e `fabbro_forgiato`. Le altre quattro famiglie dopo la prova nel gioco.

Taratura di partenza scelta da Sergio nell'anteprima (2 dic, sul mantello di prova del Fabbro):
segue il corpo 0%, velocità massima 150 unità/s, gravità ×3, aria 12, rigidità 100%, larghezza in
fondo da 52 (ferma) a 75 (in volo), lunghezza 90, larghezza alle spalle 49, attacco 0, respiro 0,
onda 0. Nel gioco questi numeri vanno nel pannello Mantello dell'editor, per famiglia.

## Decisione, fase 2

Approvata da Sergio il 2 dic sera dopo il Fabbro nel gioco («Andiamo avanti con gli altri mantelli»): Vuoto, Corvo, Fornace e Leviatano, 2 basi e una forgiata ciascuno.

## Consegna di Codex

- `art/WB-119/fabbro_base_1.png` e relativo `.txt`. Base scelta come riferimento per la forgiata.
- `art/WB-119/fabbro_base_2.png` e relativo `.txt`.
- `art/WB-119/fabbro_forgiato.png` e relativo `.txt`.

Tre PNG da 1024 × 1536 (ramo `design/WB-119`, 55318f5). La forgiata aggiunge dieci borchie ciano e ha la stessa sagoma della base 1 (differenza 0,06% dei pixel). Rapporto altezza/larghezza circa 1,5 invece di 2,2, sommità larga il 40% dell'orlo invece di un terzo.

### Fase 2

Per Vuoto, Corvo, Fornace e Leviatano, consegnati in `art/WB-119/` i file `<famiglia>_base_1.png`, `<famiglia>_base_2.png` e `<famiglia>_forgiato.png`, ciascuno con il relativo `.txt`. Dodici PNG da 1024 × 1536. Prompt compilati come da scheda, riferimenti R1 e R2 per le basi, R1, R3 e `base_1` per ogni forgiato.

| Famiglia | Tentativo scelto base 1 / base 2 (su tre) | Forgiato | Scarto sagoma rispetto a base 1 |
|---|---|---|---|
| Vuoto | 3 / 1 | 1 tentativo. Occhio e bordo ciano. | 0,62% |
| Corvo | 1 / 2 | Primo di 3 tentativi. Punte viola e filetto ciano. | 4,97% |
| Fornace | 1 / 2 | 1 tentativo. Orlo arancione. Borchie ciano già presenti anche nella base. | 0,05% |
| Leviatano | 3 / 1 | Secondo di 3 tentativi. Orlo ciano, punte a freccia poco distinte. | 0,23% |

Ho verificato a vista mantelli singoli, piatti, quasi simmetrici, con contorni chiusi e senza scritte. Gli scarti di sagoma sono stime dai pixel separati dal magenta. Le basi sono più larghe del previsto: altezza/larghezza circa 1,53–1,61 contro 2,2. Il magenta campionato differisce da #FF00FF. Scontorno e comportamento in movimento da verificare. Consegna sul ramo dedicato `design/WB-119-fase-2` dalla scheda aggiornata, poiché il ramo del pilota ha una cronologia distinta.

## Resoconto di Claude

- **Scelta la base 1** (Claude): orlo e bordo cuciti più puliti della 2; la 2 resta in `art/` ma non entra nel gioco. Forgiata tenuta.
- Le proporzioni diverse dal prompt (più corto e più largo in alto) non contano: la lunghezza e le larghezze vere le decide il gioco (`cape_tuning.lua`), il disegno si stira lungo la catena.
- **Ritaglio**: `taglia.py --categoria mantello --mantello-px 14.6` per base e forgiata, magenta tolto senza aloni (guardato ingrandito su chiaro e scuro), salvati a 4,5 pixel per unità: `client/assets/capes/mantello_fabbro(_forgiato)_mantello.png` al posto dei mantelli disegnati di lato. `taglia.py` misura ora anche la larghezza naturale in alto e in fondo (`top`, `hem` in `skins.lua`).
- **Nel gioco**: catena di 10 punti, larghezza in fondo che si apre in volo, taratura per famiglia con i valori di Sergio dell'anteprima; tutti i cursori nel pannello Mantello dell'editor. Le altre quattro famiglie tengono il mantello di prima, con la grandezza tradotta nei numeri nuovi.
- **Simulazione**: scenario `mantello.txt` col Fabbro, OK. In corsa, frenata e rinculo il mantello vola dietro e si vede tutto; da fermo con lunghezza 90 è ancora un po' corto e nascosto dietro le gambe: da tarare nell'editor.
