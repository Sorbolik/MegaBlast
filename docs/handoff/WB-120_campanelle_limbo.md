# WB-120 · Le campanelle del traghetto (al posto della leva del Limbo)

- **Stato:** APPROVATA (Claude, 2 dic 2026: Sergio ha scelto «Campanella del traghetto» sulla scheda delle proposte)
- **Data:** 2026-12-02
- **Ramo della scheda:** `claude/project-thread-790g8o` (eseguila da questo ramo: `git fetch origin claude/project-thread-790g8o`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-120`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-120` senza chiedere conferma (il repository è privato).

## Obiettivo

Nel Limbo e nell'Acheronte la leva che capovolge la mappa diventa una **campanella di bronzo**, quella
con cui si chiama il traghetto di Caronte (Sergio, 2 dic: «trasformarle in campanelle che possono essere
appese sia in aria che pendenti da una superficie»). Si colpisce o si tocca, suona e la mappa gira.
Pende sempre verso il basso:

- **sotto una superficie** è appesa a un gancio d'acciaio con una catenella corta;
- **in aria** la regge un'**anima del Limbo** (un'anima sospesa, né buona né cattiva) che galleggia e
  tiene in mano la catenella.

Servono i pezzi separati, perché il gioco fa dondolare la campana, il batacchio e la catenella.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-120/riferimenti/R1_leva_stile.png` | la leva e la chiave di oggi (WB-099): lo stile degli oggetti della mappa |
| R2 | `art/WB-120/riferimenti/R2_caronte.png` | Caronte (WB-113): la storia e lo stile dei personaggi |
| R3 | `art/WB-120/riferimenti/R3_mappa_acheronte.jpg` | la mappa del Limbo di oggi, dove andranno le campanelle |

## La tavolozza

| Parte | Colore | Ombra / luce |
|---|---|---|
| contorno | `#1E2623` | |
| bronzo della campana | `#B07A2E` | ombra `#7E5420`, luce `#D9A54A` |
| ferro (gancio, catenella, batacchio) | `#4E5654` | `#343A39` |
| anima | `#DCE6E8` | ombra `#A9BCC2` |
| occhi dell'anima | `#1E2623` | |
| sfondo | magenta `#FF00FF` | |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allega i riferimenti nell'ordine scritto: il primo è
"image 1", il secondo "image 2" e così via. Sfondo magenta pieno `#FF00FF` (eccezione ad `AGENTS.md`),
perché lo usa lo strumento di taglio. Tutte le immagini 1536×1024.

| Nome file | Riferimenti | Varianti |
|---|---|---|
| `1_campanella_pezzi` | R1, R3 | 2 |
| `2_anima` | R2, R1, R3 | 2 |

### `1_campanella_pezzi`

```
Image 1 shows two objects of our game (a lever and a key): copy their rendering exactly (flat colors, thick dark outline, one hard-edged shadow and one hard-edged highlight, no texture). Image 2 is the painted map where these objects will hang.

Draw, as SEPARATE PIECES spread out on one sheet with plenty of magenta space between them (no piece touches another), the parts of a small cartoon FERRY BELL, the old bronze hand bell that calls the ferryman of the dead:

1. The BELL BODY, front view, hanging straight down: a classic bell shape (rounded top, flared rim), old bronze, slightly worn, with one raised ring band near the rim and a small iron loop on top to hang it. The inside of the mouth is a dark hard-edged shape. About 300 pixels tall.
2. The CLAPPER alone: a short iron rod with a round iron ball at the bottom and a small ring at the top, about 180 pixels tall.
3. A short iron CHAIN alone, hanging straight down: six oval links, alternating front view and side view, about 260 pixels tall.
4. An iron WALL HOOK alone, seen from the front, to hang the bell under a beam: a small square iron plate with two round rivets, with a curved hook coming down from its middle, about 160 pixels wide.

Rendering rules, very strict, because each piece will be cut out and animated separately:
- FLAT COLORS ONLY: bronze #B07A2E with shadow #7E5420 and highlight #D9A54A; iron #4E5654 with shadow #343A39. One hard-edged shadow shape and at most one hard-edged highlight per piece. No gradients, no soft shading, no glow, no motion lines, no texture, no hatching.
- Thick, clean, closed dark #1E2623 outline around every piece.
- Background: flat pure magenta #FF00FF everywhere outside the pieces, with no halo and no cast shadow. Nothing else in the picture.
- No text, numbers, labels, arrows or signatures. Landscape 3:2, 1536x1024.
```

### `2_anima`

```
Image 1 is Charon, the ferryman of our game: copy the character rendering (flat colors, thick dark outline, hard-edged shadows, simple cartoon shapes). Image 2 shows objects of our game: the same rendering. Image 3 is the painted map of Limbo where this character will float.

Draw a small cartoon SOUL OF LIMBO: a floating ghost-like spirit, neither good nor evil, calm and a bit melancholic. Its body is a pale rounded drop shape with a soft round head on top and NO legs: the bottom ends in a wavy tail that curls a little to one side. Two small thin arms are raised above its head, both hands closed around nothing, as if holding a chain that hangs down below it. Big simple oval eyes, a tiny neutral mouth, no nose, no hair, no clothes, no halo, no horns.

Draw it TWICE on the same sheet, side by side with plenty of magenta space between them, the same size (about 380 pixels tall each, arms included), the same pose:
1. calm: half-closed sleepy eyes, tiny flat mouth;
2. startled: eyes wide open, tiny round open mouth, arms a little higher.

Rendering rules, very strict, because each figure will be cut out and placed in the map:
- FLAT COLORS ONLY: body #DCE6E8 with one hard-edged shadow shape #A9BCC2 on its lower side, eyes and mouth #1E2623. No gradients, no transparency, no glow, no soft shading, no texture, no hatching.
- Thick, clean, closed dark #1E2623 outline around each figure.
- Background: flat pure magenta #FF00FF everywhere outside the figures, with no halo and no cast shadow. Nothing else in the picture: no bell, no chain, no sky.
- No text, numbers, labels, arrows or signatures. Landscape 3:2, 1536x1024.
```

## Criteri di accettazione

- [ ] campana, batacchio, catenella e gancio separati, nessun pezzo tocca un altro
- [ ] la campana è di bronzo, pende dritta, ha l'anello in alto per appenderla
- [ ] l'anima non ha gambe, galleggia, ha le braccia alzate come se tenesse una catena; le due versioni sono uguali tranne la faccia e le braccia
- [ ] solo i colori piatti della tavolozza, contorno `#1E2623`, sfondo magenta pieno senza aloni
- [ ] nessuna scritta, numero o firma

## Dopo le immagini (lo fa Claude)

1. Ritaglio dal magenta, ai pixel del foglio (mai ingranditi), con le varianti di risoluzione del gioco.
2. La leva nella simulazione diventa la campana (`client/sim/hazards.lua`, posti in `client/sim/maps.lua`):
   pende verso il basso; i posti in aria valgono sempre, quelli sotto una superficie solo quando la
   superficie le sta sopra.
3. Il disegno in battaglia (`client/battle/hazards.lua`): campana che dondola e suona quando la colpisci.
4. Simulazione e foto per Sergio, dritta e capovolta.

---

## Decisione

Approvata da Claude il 2 dic 2026 sulla scelta di Sergio («Campanella del traghetto», tenuta in aria da un'anima del Limbo).

## Consegna di Codex

- `1_campanella_pezzi_1.png` e `1_campanella_pezzi_2.png`, con i relativi prompt. Tre tentativi per variante. Ogni foglio mostra campana di bronzo con anello, batacchio, catenella e gancio a due rivetti, tutti separati. Le catene consegnate hanno sette maglie invece di sei. I pezzi sono più grandi delle misure indicative del prompt.
- `2_anima_1.png` e `2_anima_2.png`, con i relativi prompt. Un tentativo per variante. Entrambi i fogli mostrano le pose calma e sorpresa, con mani chiuse sopra la testa, coda e nessuna gamba. Le braccia della posa sorpresa arrivano più in alto e le figure superano i 380 px indicativi.

Quattro PNG da 1536 × 1024 in `art/WB-120/`, prompt originali e riferimenti nell’ordine della scheda. Nessuna scritta o firma visibile. Il magenta e i colori interni si discostano dai valori esatti. Scontorno, montaggio dei pezzi e resa in mappa da verificare.

## Resoconto di Claude
