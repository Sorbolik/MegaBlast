# WB-117 · L'incudine del regalo e la faccia del Limbo senza il guado

- **Stato:** primo, secondo e terzo giro IMPLEMENTATI; quarto giro APPROVATO (Claude, 2 dic: difetto segnalato da Sergio)
- **Data:** 2026-12-02
- **Ramo della scheda:** `claude/project-thread-700w3t` (eseguila da questo ramo: `git fetch origin claude/project-thread-700w3t`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-117`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-117` senza chiedere conferma (il repository è privato).

## Obiettivo

Sul tabellone del Limbo c'è un solo passaggio segreto (dal livello 2 al 4) e sulla sua strada il
regalo del Fabbro (Sergio, 2 dic). Servono due cose:

1. **L'incudine** del regalo: la moneta d'oro del regalo è come quella del custode (R3, moneta
   d'oro con la corona), ma al posto della corona ha un'incudine. Si disegna solo l'emblema, nella
   stessa mano della corona; la moneta la compone il gioco (`tools/grafica/tabellone.py`).
2. **La faccia del Limbo ritoccata**: il guado non c'è più, quindi va tolto il pezzo della strada
   grigia scura che va dal ponticello sul ruscello fino al bordo destro vicino al mare (in rosso in
   R2). Il resto della strada grigia (in blu in R2) resta uguale: è la strada segreta.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-102/limbo_faccia_v4b.png` | la faccia del Limbo di oggi, da ritoccare |
| R2 | `art/WB-117/riferimenti/R2_strada_da_togliere.png` | la stessa faccia, ritagliata: in rosso il pezzo di strada grigia da togliere, in blu quello che resta |
| R3 | `art/WB-117/riferimenti/R3_moneta_custode_corona.png` | la moneta del custode e la sua corona: la mano da seguire per l'incudine |

## Immagini da generare

Ogni prompt è completo e va usato così com'è.

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `incudine` | R3 | 1024×1024 | 2 (`incudine_1`, `incudine_2`) |
| `limbo_faccia_v5` | R1, R2 | 1536×1024 (come R1) | 2 (`limbo_faccia_v5_1`, `limbo_faccia_v5_2`) |

### `incudine`

Allegare R3 («image 1»).

```
We make a 2D comic game set in a cartoon hell. On the map of the first circle each level is a brass coin; the keeper's coin (image 1, left) is gold with a CROWN emblem in the middle (image 1, right, shown big). Draw a new emblem in exactly the same hand to go on a gold coin: a blacksmith's ANVIL, the Smith's gift.

The anvil: classic blacksmith anvil seen from the front, slightly from above: a horn pointing to the left, a flat top face, a narrow waist and a wide foot. One single bold shape, as wide as the crown and a little less tall, filling the same area the crown fills.

Drawing style, very strict (same as the crown in image 1):
- Thick black ink outline, smooth and even, rounded corners, like the crown.
- Body in the same dark plum-grey as the crown (#3B3240) with ONE soft lighter highlight on the upper left of the top face (#7A6E80), like the crown's shine.
- One gold band like the crown's (#F5B800 with a thin darker edge #B87A00): a gold strip along the flat top face of the anvil.
- No gradients except the single highlight, no texture, no sparkles, no hammer, no fire, no text.
- Centred, about 600 px wide, on a flat pure magenta #FF00FF background everywhere, no halo, no shadow on the ground.
```

### `limbo_faccia_v5`

Allegare R1 e R2 («image 1», «image 2»).

```
Image 1 is the painted map of the first circle of hell, seen from above as a tilted oval slice of land. Retouch it and give it back at the same size, with everything identical except one thing.

Remove the DARK GREY road segment marked in RED in image 2: it starts at the small stone bridge over the stream in the middle and runs to the right, under the round green meadow with the seated souls, until the right edge near the sea. Where it was, continue the ground that is around it: the same cracked pale stone pavement with small green grass patches, in the same style, so that nobody can tell a road was there. Keep the small stone bridge on the stream.

Keep exactly as they are: the dark grey road marked in BLUE in image 2 (from the left, under the anvil, to the bridge), the wide sandy main road, the anvil, every tree, ruin, column, soul, the stream, the sea, the oval rim and its black outline, the colours and the line work. Same size as image 1, same framing, same transparent or background pixels outside the oval. No text, no labels, no new objects.
```

## Criteri di accettazione

- [ ] incudine: una sola forma leggibile a 30 px, contorno e colori come la corona, banda d'oro, magenta pulito, nessuna scritta
- [ ] faccia: sparita la strada grigia dal ponticello al mare (in rosso in R2), il resto identico pixel per pixel a occhio; stessa misura di R1
- [ ] nessun difetto visibile nel punto ritoccato (macchie, ripetizioni, bordo dell'ovale rovinato)


## Secondo giro: la faccia senza strade segrete (2 dic)

Sergio (2 dic): la strada segreta non si deve vedere finché non la trovi; poi il gioco la disegna
puntino per puntino dal 2, accende il regalo e arriva al 4. Quindi nel disegno non ci devono essere
né la strada grigia scura né il pezzo di strada di sabbia che scende dal 3 verso l'incudine (la
vecchia biforcazione del negozio). Si ritocca la faccia già scelta del primo giro.

| Codice | File | Cos'è |
|---|---|---|
| R5 | `art/WB-117/scelti/limbo_faccia_v5.png` | la faccia scelta del primo giro, da ritoccare |
| R4 | `art/WB-117/riferimenti/R4_da_togliere_giro2.png` | la stessa, ritagliata: in rosso le due cose da togliere |

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `limbo_faccia_v6` | R5, R4 | 1536×1024 (come R5) | 2 (`limbo_faccia_v6_1`, `limbo_faccia_v6_2`) |

### `limbo_faccia_v6`

Allegare R5 e R4 («image 1», «image 2»).

```
Image 1 is the painted map of the first circle of hell, seen from above as a tilted oval slice of land. Retouch it and give it back at the same size, with everything identical except two things, both marked in RED in image 2:

1. Remove the whole DARK GREY road: it starts on the left near the stone arches, runs right under the round anvil platform and ends at the small stone bridge over the stream. Keep the small stone bridge itself.
2. Remove the short dead-end piece of the wide SANDY road that goes down from the upper road towards the anvil platform (the rounded tongue that stops just above the anvil). The upper sandy road it comes from must stay continuous and unchanged.

Where they were, continue the ground that is around them: the same cracked pale stone pavement with small green grass patches, in the same style, so that nobody can tell a road was there. Keep exactly as they are: the rest of the wide sandy main road, the anvil and its round platform, every tree, ruin, column, soul, the stream, the bridge, the sea, the oval rim and its black outline, the colours and the line work. Same size as image 1, same framing, same background outside the oval. No text, no labels, no new objects, no new road.
```

Criteri: le due strade sparite senza macchie né ripetizioni; la strada di sabbia principale intera; il resto
identico a occhio (Claude rimette dal primo giro tutto quello che è fuori dal ritocco).


## Terzo giro: l'ultimo resto della biforcazione (2 dic)

Sergio (2 dic, dal telefono): «c'è ancora un difettino... la strada inizia la biforcazione». Sotto la
strada di sabbia, a destra del 3, è rimasto l'attacco della vecchia lingua: un angolo tondo nel bordo di
sotto della strada e una chiazza liscia color sabbia che scende verso l'incudine.

| Codice | File | Cos'è |
|---|---|---|
| R6 | `art/WB-117/riferimenti/R6_resto_biforcazione.png` | la faccia di oggi (`scelti/limbo_faccia_v6.png`) col resto cerchiato in rosso: da ritoccare questa, senza il cerchio |

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `limbo_faccia_v7` | R6 | 1536×1024 | 2 (`limbo_faccia_v7_1`, `limbo_faccia_v7_2`) |

### `limbo_faccia_v7`

Allegare R6 («image 1»).

```
Image 1 is the painted map of the first circle of hell, seen from above as a tilted oval slice of land. Inside the RED circle there is a leftover of an old side road: the lower edge of the wide sandy road makes a small rounded corner going down, and below it a smooth sand-coloured patch goes down towards the anvil. Retouch only that spot and give the image back at the same size, without the red circle: the lower edge of the sandy road must run as one smooth continuous black ink line, parallel to the upper edge, with no corner and no opening; below it, the same cracked pale stone pavement with small grass patches that is all around, so nobody can tell a road was there. Everything else identical: the sandy road, the anvil and its round platform, the arena of rings, trees, ruins, souls, colours, line work, framing, background. No text, no labels, no new objects.
```

## Quarto giro: il bordo basso del tratto dal 3 al 4 (2 dic)

Sergio (2 dic, con lo schermo segnato): «questa linea è staccata dal resto, sembra appiccicata con lo
sputo». Il tratto di strada fra il 3 e il 4 è stato ritoccato due volte e non sembra più un pezzo
unico col resto: il bordo nero di sotto non nasce dalla curva del 3, ha spessore e tratto diversi dal
bordo di sopra, e la striscia di sabbia sembra un nastro incollato sopra il pavimento.

| Codice | File | Cos'è |
|---|---|---|
| R7 | `art/WB-117/riferimenti/R7_bordo_basso_3_4.png` | la faccia di oggi (`scelti/limbo_faccia_v7.png`) col tratto contornato in rosso: da ridisegnare questo, senza il contorno |

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `limbo_faccia_v8` | R7 | 1536×1024 | 2 (`limbo_faccia_v8_1`, `limbo_faccia_v8_2`) |

Ramo delle immagini: `design/WB-117-giro-4`.

### `limbo_faccia_v8`

Allegare R7 («image 1»).

```
Image 1 is the painted map of the first circle of hell, seen from above as a tilted oval slice of land. Inside the RED outline there is a stretch of the wide sandy road, going diagonally from the curve near the arena of rings down to the small stone bridge over the stream. This stretch looks pasted on: its lower black edge does not flow out of the road's curve, it has a different thickness and stroke from the upper edge, and the sand strip looks like a sticker laid over the pavement. Redraw only this stretch and give the image back at the same size, without the red outline: one continuous road painted together with the ground, both edges drawn with the same bold black ink line, same thickness and same hand as the rest of the road, flowing smoothly out of the curve near the arena and into the bridge without any joint; same width all along, same sandy tiles with the same thin tile lines and soft shading as the other stretches; the ground right next to both edges (cracked pale stone pavement, small grass patches) meets the road naturally, with the slight shadow the rest of the road has. Keep the road in exactly the same place and with the same width. Everything else identical: the anvil and its round platform, the arena of rings, the stream and bridge, trees, ruins, souls, colours, line work, framing, background. No text, no labels, no new objects.
```

---

## Decisione

Sergio, 2 dic: icona del regalo B (moneta d'oro come quella del custode, con l'incudine) e via il
guado; Claude scrive la scheda e la approva (reversibile).

## Consegna di Codex

### Terzo giro

- `art/WB-117/limbo_faccia_v7_1.png` e relativo `.txt`. Un tentativo.
- `art/WB-117/limbo_faccia_v7_2.png` e relativo `.txt`. Un tentativo.

Due PNG da 1536 x 1024, prompt originale e R6. In entrambe il cerchio rosso e il resto della biforcazione sono spariti. Il bordo inferiore della strada principale continua senza apertura e sotto si vedono pietre e qualche chiazza di erba. Ho verificato a vista il ponticello, l’incudine, l’arena e il contorno dell’ovale. Restano leggere differenze anche fuori dal ritocco (scarto medio RGB fuori da un riquadro attorno al cerchio: 5.00 e 4.46 su 255). Resa sul tabellone da verificare. Consegna sul ramo dedicato al terzo giro dalla scheda aggiornata.

### Quarto giro

- `art/WB-117/limbo_faccia_v8_1.png` e relativo `.txt`.
- `art/WB-117/limbo_faccia_v8_2.png` e relativo `.txt`.

Due PNG da 1536 × 1024, un tentativo per variante, prompt originale e R7. In entrambe il contorno rosso è sparito e il bordo inferiore della strada scorre senza interruzioni visibili dalla curva verso il ponte. La prima conserva meglio il pendio del riferimento. La seconda addolcisce la curva, ma sposta leggermente il tracciato e aggiunge ciuffi d’erba vicino al bordo. Restano leggere differenze cromatiche fuori dal ritocco. Larghezza esatta e resa sul tabellone da verificare.

## Resoconto di Claude

Primo giro (2 dic). Incudine: scelta `incudine_1` (due riflessi, legge meglio a 30 px), scontornata
dal magenta in `art/WB-117/scelti/incudine.png`; `tools/grafica/tabellone.py` la mette sulla moneta d'oro
come la corona del custode (`pallino_bottega`) e su quella grigia (`pallino_bottega_chiuso`). Faccia:
Codex ha ridisegnato tutta l'immagine (tratti e colori un po' diversi ovunque), quindi da `limbo_faccia_v5_2`
si prende solo la zona della strada tolta (maschera dalla differenza con l'originale, bordo sfumato)
e il resto resta quello di WB-102 pixel per pixel: `art/WB-117/scelti/limbo_faccia_v5.png`. Strada
principale identica (scarto massimo 0,6 px). Simulazione: `limbo_bottega.txt` OK.


Secondo giro (2 dic, ramo `design/WB-117-giro-2`). Scelta `limbo_faccia_v6_2`: strada grigia e lingua di
sabbia dal 3 sparite pulite, strada principale continua; `v6_1` scartata (la lingua resta in parte e c'è un
albero velato accanto al ritocco). Come nel primo giro si prende solo la zona ritoccata, il resto resta
quello di prima: `art/WB-117/scelti/limbo_faccia_v6.png`. Le strade del gioco si leggono ancora dalla v5
(`STRADE` in `tools/grafica/tabellone.py`), così la strada segreta ha i suoi punti anche se non è disegnata.
Simulazione: `limbo_bottega.txt` OK, la strada si svela sopra la pietra.

Terzo giro (2 dic, ramo `design/WB-117-giro-3`). Scelta `limbo_faccia_v7_2`: l'attacco della biforcazione
sotto la strada a destra del 3 è sparito, il bordo continua pulito e restano pietre e un ciuffo d'erba;
`v7_1` era buona uguale ma aggiunge più cespugli. Presa solo l'ellisse attorno al ritocco (sfumata 8 px)
sopra la v6: `art/WB-117/scelti/limbo_faccia_v7.png`. La linea dei puntini della strada principale ora
segue meglio il centro in quel tratto. Simulazione: `limbo_bottega.txt` OK.
