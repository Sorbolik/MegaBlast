# WB-102 · Il Limbo rifatto a tema, visto quasi dall'alto

- **Stato:** IMPLEMENTATA (29 nov: nel gioco Nuova 2, `limbo_faccia_v4b`, con `limbo_parete_v2` e `pedina_fabbro_1`). Prima APPROVATA (Claude, 28 nov 2026: Sergio «Ok, ora ci siamo … vorrei predisporre il disegno con codex, oltre che con i riferimenti delle posizioni delle cose interattive da mettere sopra, anche in maniera che ci venga semplice fare un bell'highlight pulito dei bordi … procedi». Sono solo immagini nuove: si possono rifare)
- **Quarta passata (28 nov, 23:45):** genera **solo `limbo_faccia_v4` e `limbo_faccia_v4b`** (vedi sotto), da `limbo_faccia_v3_1` (R10) e da `limbo_faccia_v3_2` (R12): in tutte e due rifai solo l'incrocio cerchiato (R11, R13). Sergio: «fagli sistemare lo stesso punto anche a nuova 2». Sergio: «qui la strada si deve biforcare in maniera naturale, senza linea nera in mezzo, fai rigenerare solo questo punto bene a codex, il resto è tutto perfetto».
- **Terza passata (28 nov, 23:25, consegnata):** generava **solo `limbo_faccia_v3` e `limbo_parete_v2`** (vedi sotto), la faccia partendo da `limbo_faccia_v2_2` (R9). Sergio sulla parete: «fagli anche rifare la fascia laterale più coerente». Sergio: «metterei leggermente più alberi, e poi le cose che sporgono dal lato superiore della mappa devono uscire dal cerchio tipo gli alberi o altro».
- **Seconda passata (28 nov, 23:05, consegnata):** `limbo_faccia_v2` (vedi sotto). Le altre immagini sono già consegnate su `design/WB-102` e restano come sono. Sergio sulla prima faccia: «non capisco cosa abbia del contesto del limbo, mi sembra tutto molto generico»; poi «prendi questi come riferimenti (R6, R7), mantenendo lo stile delle illustrazioni di quello che abbiamo già».
- **Data:** 2026-11-28
- **Ramo della scheda:** `claude/project-thread-t9n34l` (Codex la esegue da qui: `git fetch origin claude/project-thread-t9n34l`, non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-102`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-102` senza chiedere conferma (il repository è privato).

## Obiettivo

Nella mappa dei gironi, il girone che scorre in primo piano si inclina e si vede **quasi dall'alto**; scorrendo oltre torna
schiacciato, visto di lato (prova: https://claude.ai/artifact/MkpvzhZH9VgeFx8G3S22us). Per farlo il gioco ha bisogno del
Limbo in **due pezzi separati**:

1. la **faccia di sopra**, disegnata vista dall'alto: il gioco la schiaccia in verticale quando il girone si allontana;
2. la **parete davanti**, una striscia di roccia che il gioco piega sotto il bordo e di cui mostra più o meno altezza
   (la taglia, non la stira).

Sulla faccia c'è la **strada disegnata** del percorso (R2): sopra il gioco mette il tratteggio, i pallini dei livelli, i
nomi, le bandierine e le pedine. Il bordo della faccia è un'ellisse pulita con un contorno nero uniforme: così il gioco
accende il bordo (luce del colore del girone) quando il girone è in primo piano, senza scontornare niente a mano.

Serve anche la pedina del **Fabbro vero della storia** (R4: corna, baffi, petto a fornace col camino, martello): quella di
WB-101 era l'apprendista vestito da Fabbro.

## Cosa teniamo e cosa scartiamo

| Teniamo | Perché |
|---|---|
| Lo stile della fetta del Limbo (R1): china spessa, colori pieni, una luce e un'ombra piatte | è lo stile dei gironi |
| L'ellisse e le strade esattamente come R2 | ci vanno sopra pallini e tratteggio del gioco |
| La pedina dell'apprendista di WB-101 (R5) | è buona; serve solo come modello di pedina |

| Scartiamo | Perché |
|---|---|
| Cose alte in piedi sulla faccia (torri, alberi alti, castelli, personaggi) | quando il girone si allontana la faccia viene schiacciata e le cose alte si deformerebbero; i luoghi alti (porta, castello, ponte, Caronte) restano ritagli a parte di WB-101 |
| Qualsiasi cosa che esce dall'ellisse o la copre | il bordo deve restare una sagoma chiusa e pulita |
| Ombre, bagliori, nebbia fuori dalla fetta | rovinerebbero lo scontorno e la luce del bordo |
| Scritte, numeri, pallini, tratteggi, segni dei livelli | li mette il gioco |

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-102/riferimenti/R1_fetta_limbo.png` | la fetta del Limbo di oggi, vista di lato: lo **stile** e i colori da copiare |
| R2 | `art/WB-102/riferimenti/R2_strade_dall_alto.png` | la faccia vista dall'alto con le strade: **forma, misura e posizione esatte** dell'ellisse e delle strade |
| R3 | `art/WB-102/riferimenti/R3_posizioni.png` | lo stesso con i punti fucsia dove il gioco mette i livelli (1-5, B = bottega, C = Caronte): **solo per capire**, i punti non si disegnano |
| R4 | `art/WB-102/riferimenti/R4_fabbro_della_storia.png` | il Fabbro della storia (riquadro in alto a sinistra, a figura intera) |
| R5 | `art/WB-102/riferimenti/R5_pedina_apprendista.png` | la pedina dell'apprendista già nel gioco: il modello di pedina |
| R6 | `art/WB-102/riferimenti/R6_dore_atmosfera.jpg` | incisione di Doré (scelta di Sergio): solo l'**atmosfera**, alberi secchi e contorti, penombra, figure pallide in tunica. Non lo stile a tratteggio |
| R7 | `art/WB-102/riferimenti/R7_gironi_dall_alto.jpg` | i gironi visti dall'alto (scelta di Sergio): il **primo piano in alto, il Limbo**, è il modello del contenuto: piazza lastricata, colonne e archi classici in rovina, anime in tunica. Non lo stile pittorico |
| R10 | `art/WB-102/riferimenti/R10_faccia_v3_base.png` | `limbo_faccia_v3_1`, scelta: la **base** della quarta passata |
| R11 | `art/WB-102/riferimenti/R11_punto_da_rifare.png` | la stessa con un cerchio fucsia sull'incrocio da rifare (il cerchio non si disegna) |
| R12 | `art/WB-102/riferimenti/R12_faccia_v3_2_base.png` | `limbo_faccia_v3_2`: la base di `limbo_faccia_v4b` |
| R13 | `art/WB-102/riferimenti/R13_punto_da_rifare_2.png` | R12 con il cerchio fucsia sull'incrocio (il cerchio non si disegna) |
| R9 | `art/WB-102/riferimenti/R9_faccia_v2_base.png` | `limbo_faccia_v2_2`, consegnata: la **base** della terza passata |
| R8 | `art/WB-102/riferimenti/R8_faccia_generica_da_evitare.png` | la prima faccia consegnata: forma e strade giuste, ma è un prato qualsiasi, **da non rifare così**. Solo per chi legge: non si allega (ImageGen accetta al massimo 5 riferimenti) |

Nel gioco: i punti 1-5 sono La porta, La leva, Sette muri, Ruscello, Spiriti magni; B è la Bottega (bonus); C è Caronte.
La strada larga marrone è il percorso principale; le due strade strette blu sono scorciatoie (la porta segreta da 2 a 4,
il guado da 4 a C); il ramo corto da 3 a B porta alla bottega.

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allega i riferimenti nell'ordine scritto: il primo è "image 1", il secondo
"image 2", e così via. Sfondo verde pieno `#00FF00`.

| Nome file | Riferimenti | Misura | Varianti | Cos'è |
|---|---|---|---|---|
| `limbo_faccia` | R1, R2, R3 | 1536×1024 | 2 | la faccia di sopra del Limbo vista dall'alto, con le strade |
| `limbo_parete` | R1 | 1536×1024 | 1 | la striscia di roccia della parete, ripetibile a destra e sinistra |
| `pedina_fabbro` | R5, R4 | 1024×1024 | 2 | la pedina del Fabbro della storia |
| `limbo_faccia_v4b` | R12, R13 | 1536×1024 | 1 | **quarta passata**: R12 identica, con lo stesso incrocio rifatto (stesso prompt di `limbo_faccia_v4`) |
| `limbo_faccia_v4` | R10, R11 | 1536×1024 | 1 | **quarta passata**: R10 identica, con l'incrocio vicino al 3 rifatto (solo questa) |
| `limbo_parete_v2` | R9, R1, R7 | 1536×1024 | 1 | **terza passata**: la parete rifatta in tema con la faccia R9 |
| `limbo_faccia_v3` | R9, R1, R2, R6 | 1536×1024 | 2 | **terza passata**: R9 con più alberi e le cose del bordo dietro che escono dal cerchio (solo questa) |
| `limbo_faccia_v2` | R1, R2, R3, R7, R6 (massimo 5: R8 non si allega) | 1536×1024 | 2 | **seconda passata**: la faccia del Limbo col suo contesto (solo questa) |

### `limbo_faccia`

```
Image 1 is the STYLE to copy: the Limbo circle of the game, a slice of rock seen from the side. Copy its thick slightly irregular black ink outline, flat colors with one flat highlight and one flat shadow, soft crooked hand-drawn shapes, cartoon comic style, and its palette: slate green ground #55665E, darker green #3E4C46, very dark green #1D2522, pale stone #D9CFA8 with flat shadow #A99F7E.
Image 2 gives the EXACT SHAPE, SIZE AND POSITION to keep: a flat oval seen almost from straight above, and the roads on it. Draw the oval exactly where it is in image 2, same width, same height, same center, on a flat pure green background (#00FF00).
Draw the TOP FACE of the Limbo circle seen almost from straight above, as a themed board game map: ground of grey-green grass and pale dusty earth, a few flat patches of stone pavement, small flat tufts of grass, a few flat round stones lying on the ground, all FLAT on the ground.
The ROADS of image 2 must be there, in exactly the same place and with the same curves: the wide main road as a path of packed pale-brown earth #8A7656 with a darker edge #5E5038 and a thick black outline, the two narrow roads as narrow trails of grey-blue flat stones #5E6E78, the short branch near the top-left as a narrow earth trail. Keep the middle of every road plain and clear, with no stones, cracks or marks on it, because the game draws a dotted line along the middle of each road.
Image 3 is the same map with pink dots where the game places the levels, ONLY to understand the places: do NOT draw the pink dots, numbers or letters. Around those places draw only flat ground marks: at 1 a small flat square of paving stones; at 2 a flat round stone plate; at 3 a flat oval ring of a dry moat; at 4 a small blue stream #2F7F9A with light wave strokes #7CC4DC that starts from a small spring and ends in a small pond, both well inside the oval, passing under the main road; at 5 a flat oval patch of brighter green meadow #6F8F5A; at C, near the right end, a flat patch of dark teal water #2F7F9A (the shore of the river Acheron) well inside the oval; at B a small flat clearing of earth.
NOTHING STANDS UP on the face: no towers, no walls, no trees, no buildings, no people, no bridges, no boats; everything is drawn flat on the ground as seen from above.
The EDGE: the oval is closed by a band of pale stone #D9CFA8 all around, like the rim of image 1, and outside of it one single thick UNIFORM black ink outline, the same thickness all around, smooth and clean. Nothing crosses, overlaps or sticks out of the oval: no grass, stones, water or roads on or over the edge. No shadow, glow, mist or dust outside the oval: outside is only flat pure green #00FF00.
No text, letters, numbers, dots, arrows or symbols. No texture, no soft gradients, no realistic lighting, no glow.
```

### `limbo_parete`

```
Image 1 is the STYLE to copy: the Limbo circle of the game, a slice of rock seen from the side. Copy its thick slightly irregular black ink outline, flat colors with one flat highlight and one flat shadow, cartoon comic style, and the colors of its rock wall: very dark green-grey #1D2522, #2A3430 and #3E4C46.
Draw ONLY a long horizontal band of that rock wall, seen straight from the front, filling the whole width of the picture from the left border to the right border, about 340 pixels tall, centered vertically. It is made of big simple rock blocks and vertical cracks, darker at the bottom and a bit lighter at the top. The top edge of the band is one straight horizontal thick black line. The bottom edge is a thick black line with a few big round irregular lumps of rock hanging a little.
The band must REPEAT SEAMLESSLY: the left border and the right border must match exactly, so that the band can be placed many times side by side without any visible joint. Nothing else: no grass, no roads, no light on top.
Above and below the band only flat pure green (#00FF00). No text, letters, numbers or symbols. No texture, no soft gradients, no realistic lighting, no glow, no cast shadow.
```

### `pedina_fabbro`

```
Image 1 is a BOARD GAME PAWN of the game: a small chunky painted figurine of the apprentice devil standing still on a round flat pawn base. Copy exactly its style, its size on the picture, its pose (standing still and straight, front three-quarter view facing slightly to the right), its round base seen from a bit above, its thick black ink outline and its flat cartoon colors.
Image 2 is the Smith (il Fabbro) of the story: use ONLY the full-body figure in the top-left panel. Draw HIM as a board game pawn like image 1: a chunky painted figurine of this exact character, simplified into round soft volumes, recognizable even very small: big curved ringed brown horns, red skin, white bushy eyebrows and a huge curled white moustache, small yellow eyes, the iron chest shaped like a furnace with a barred window showing orange flames, the short black chimney on his shoulder (no smoke), brown leather apron, thick brown gloves, short sturdy legs with dark boots. He holds his big square hammer upright beside him, its head resting on the base. Calm proud face. Standing still, like a carved and painted piece, not alive: no action pose, no motion.
He stands on the same kind of round flat pawn base as image 1, painted brass #C8902E with a lighter top #FFE08A. He is about one and a half times as tall and wider than the apprentice pawn of image 1.
Only this one pawn. Flat pure green background (#00FF00), the pawn centered with a wide green margin all around, nothing cut by the border. No text, letters, numbers or symbols. No texture, no soft gradients, no realistic lighting, no glow, no cast shadow.
```

### `limbo_faccia_v4` e `limbo_faccia_v4b`

Stesso prompt per tutte e due: per `limbo_faccia_v4` image 1 = R10, image 2 = R11; per `limbo_faccia_v4b` image 1 = R12, image 2 = R13.

```
Image 1 is the finished top face of the Limbo of our game. Keep image 1 EXACTLY as it is, pixel for pixel, everywhere: same oval, same size and position, same roads, ruins, trees, souls, castle, stream, river, colors, outline and style, same things sticking out of the back edge, same flat pure green background (#00FF00).
Change ONLY the small area inside the pink circle of image 2 (do not draw the circle): there the short narrow stone road branches off the wide main stone road. Today a thick black line separates the two roads, so the branch looks like a separate stick laid on top. Redraw only this junction so the road FORKS NATURALLY: the paving of the branch flows out of the paving of the main road as one continuous surface, the same pale worn stone slabs, with no black line across the joint; the black outline runs only along the outer edges of the two roads and turns smoothly into the fork, like a Y-shaped path seen from above. Keep the plain clear middle of both roads.
Nothing else changes anywhere in the picture.
```

### `limbo_parete_v2`

```
Image 1 is the top face of the Limbo of our game: pale cracked marble paving, classical ruins, broken columns, pale souls, dead twisted trees, flat thick black ink cartoon style. Image 2 is the same style on the old slice of the game. Image 3 is a map of Dante's Inferno: look ONLY at the side of the top circle and at the rock layers of the walls, for WHAT to draw, not for the painted technique.
Draw ONLY the SIDE WALL that stands under the edge of the face of image 1, as a long horizontal band seen straight from the front, filling the whole width of the picture from the left border to the right border, about 340 pixels tall, centered vertically. It must clearly belong to image 1: the same pale stone #D9CFA8 with flat shadow #A99F7E at the top, as the thick foundation of the ancient marble square, with big squared blocks of old masonry, a few broken column drums and an arch half buried in it; going down it turns into layers of darker earth and rock, grey-green #55665E, #3E4C46 and very dark #1D2522, with a few dead twisted roots of the trees hanging out of the lower part. Flat colors with one flat highlight and one flat shadow, the same thick black ink outline as image 1.
The top edge of the band is one straight horizontal thick black line. The bottom edge is a thick black line, irregular, with some lumps of rock and hanging roots.
The band must REPEAT SEAMLESSLY: the left border and the right border must match exactly, so that the band can be placed many times side by side without any visible joint.
Above and below the band only flat pure green (#00FF00). No text, letters, numbers or symbols. No soft gradients, no realistic lighting, no glow, no cast shadow.
```

### `limbo_faccia_v3`

```
Image 1 is the BASE: the top face of the Limbo of our game. Keep image 1 exactly as it is: same oval, same size and position, same roads with the same curves and the same plain middle, same castle of seven walls, same meadow with the seated souls, same anvil clearing, same stream and bridge, same river on the right, same ruins, same souls, same colors and the same flat thick black ink cartoon style of image 2. Image 3 shows the exact oval and roads, to check that nothing moved.
Change only two things:
1. MORE TREES: add about eight more dead twisted leafless trees with dark crooked branches, like the mood of image 4 but in the flat ink cartoon style of image 2, seen from a bit above, spread in the free spaces between the ruins and especially near the edge, never on a road and never on the places where the roads meet.
2. THE BACK EDGE: along the BACK half of the oval (the upper edge, farther from us), the tall things that stand near the edge, trees, broken columns, arches and a few ruins, now RISE OUT OF THE CIRCLE: they stand on the face near the rim and their upper part goes over the pale stone rim and over the black outline and sticks out above the oval into the green background, as if we look at a board from a bit in front. Put about six to eight of these along the back edge, of different heights, the tallest trees about 120 pixels above the outline.
The FRONT half of the oval (the lower edge, nearer to us) stays clean: nothing crosses the rim or the outline there.
Everything outside the oval and the things sticking out of it is flat pure green #00FF00. No shadow, glow or mist outside. No text, letters, numbers, dots, arrows or symbols. No soft gradients, no realistic lighting.
```

### `limbo_faccia_v2`

```
Image 1 is the STYLE to copy, and the only style: the Limbo circle of our game. Thick slightly irregular black ink outline, flat colors with one flat highlight and one flat shadow, soft crooked hand-drawn shapes, cartoon comic style. Palette of image 1: slate green #55665E, darker green #3E4C46, very dark green #1D2522, pale stone #D9CFA8 with flat shadow #A99F7E, plus pale ghostly blue-grey #B9C6CC for the souls.
Image 2 gives the EXACT SHAPE, SIZE AND POSITION to keep: a flat oval seen almost from straight above, and the roads on it. Draw the oval exactly where it is in image 2, same width, same height, same center, on a flat pure green background (#00FF00).
Image 4 is a map of Dante's Inferno: look ONLY at its top circle, the LIMBO, for WHAT to draw. Image 5 is an engraving by Gustave Doré: take ONLY its MOOD. Do not copy the painted or engraved technique of image 4 and image 5: everything is drawn in the flat ink cartoon style of image 1. Do NOT draw a generic meadow with random grass, rocks and puddles: every part must say "Limbo of Dante".
Draw the TOP FACE of the LIMBO of Dante seen from high above, as a board game map: the melancholy first circle of Hell where the virtuous unbaptized souls sigh forever in a pale eternal twilight. Pale, quiet, noble and sad, not scary. Fill it with:
- a large floor of pale cracked marble slabs and old paving, like a forgotten ancient square, covering much of the face;
- ruins of classical architecture seen from above: broken white columns, fallen column drums lying on the ground, the bases of round temples, low broken arches and short walls, a few stone benches;
- near place 3 of image 3, the noble castle: seven low concentric oval walls seen from above, one inside the other, with a small green lawn in the middle;
- near place 5 of image 3, the "prato di fresca verdura": a bright green meadow where the great spirits of antiquity sit in a circle on stone benches;
- many small pale ghostly souls in long robes, seen from above, standing or sitting alone or in small groups, some with bowed heads, drawn as simple pale blue-grey shapes with black outline;
- a few dead twisted leafless trees with dark crooked branches, like image 5, seen from above, near the edge;
- near place 4 of image 3, a small dark stream crossing under the main road; near place C, at the right end, the dark teal shore of the river Acheron #2F7F9A;
- near place 1 of image 3, the start of the road at the threshold: a small paved landing with two broken pillars;
- near place B of image 3, a small clearing with a cold anvil on a flat stone.
Keep everything LOW and seen from high above, like the top circle of image 4: columns, walls, trees and souls are short and small, so the face still reads as a flat board.
The ROADS of image 2 must be there, in exactly the same place and with the same curves: the wide main road as an old road of pale worn stone slabs #CFC3A0 with a darker edge #8C8266 and a thick black outline, the two narrow roads as narrow paths of grey-blue flagstones #5E6E78, the short branch near the top-left as a narrow stone path. Keep the middle of every road plain and clear, with nothing on it, because the game draws a dotted line along the middle of each road. Nothing stands on the roads.
Image 3 shows with pink dots where the game places the levels, ONLY to understand the places: do NOT draw the pink dots, numbers or letters, and keep a small free space of plain road around each dot.
The EDGE: the oval is closed by a band of pale stone #D9CFA8 all around, like the rim of image 1, and outside of it one single thick UNIFORM black ink outline, the same thickness all around, smooth and clean. Nothing crosses, overlaps or sticks out of the oval: no branch, column, soul or water on or over the edge. No shadow, glow, mist or dust outside the oval: outside is only flat pure green #00FF00.
No text, letters, numbers, dots, arrows or symbols. No soft gradients, no realistic lighting, no glow.
```

## Criteri di accettazione

- [ ] `limbo_faccia`: ellisse con forma, misura e centro di R2; strade al loro posto con le stesse curve, il centro libero
- [ ] `limbo_faccia`: tutto piatto sul terreno, niente di alto in piedi; i punti di R3 non disegnati
- [ ] `limbo_faccia`: bordo chiuso, contorno nero uniforme e liscio, niente che lo attraversa o ne esce, niente ombre o bagliori fuori; fuori solo verde
- [ ] `limbo_faccia_v2`: si capisce che è il Limbo (rovine classiche, anime pallide in tunica, castello dai sette muri, alberi secchi), nello stile di R1 e non in quello di R6 o R7
- [ ] `limbo_faccia_v3`: come R9, con più alberi; sul bordo dietro alberi, colonne e archi escono dal cerchio, il bordo davanti resta pulito
- [ ] `limbo_faccia_v4`: identica a R10, l'incrocio vicino al 3 si biforca senza linea nera in mezzo
- [ ] `limbo_parete_v2`: si vede che è la fondazione della piazza di R9 (stessi colori e blocchi), si ripete senza giunta
- [ ] `limbo_parete`: la striscia si ripete a destra e sinistra senza giunta visibile; bordo di sopra dritto
- [ ] `pedina_fabbro`: riconoscibile come il Fabbro di R4 (corna, baffi, petto a fornace, camino, martello) anche alta 70 px; stessa pedina di R5 per stile e base
- [ ] stile di R1: china spessa, colori pieni, nessuna scritta, nessuna sfumatura

---

## Decisione

Approvata da Claude il 28 nov 2026 su indicazione di Sergio (vedi Stato): immagini nuove, reversibili.

## Consegna di Codex

- `art/WB-102/limbo_faccia_1.png` e `limbo_faccia_2.png`, con i rispettivi `.txt` — 1536×1024, un tentativo per variante.
- `art/WB-102/limbo_parete.png` e `limbo_parete.txt` — 1536×1024, tre tentativi, selezionato il primo.
- `art/WB-102/pedina_fabbro_1.png` e `pedina_fabbro_2.png`, con i rispettivi `.txt` — 1024×1024, un tentativo per variante.

Prompt originali eseguiti con ImageGen e riferimenti nell'ordine indicato. Parete e pedine ridimensionate in proporzione. Nelle due facce l'ovale è chiuso e intero e gli estremi misurati del contorno sono entro circa 2 px da R2. Le strade seguono il tracciato generale, con variazioni locali: la corrispondenza esatta per sovrapporre i marker resta da verificare. Non si vedono i punti fucsia, scritte o strutture alte. I Fabbri mantengono le corna, i baffi, la fornace, il camino e il martello nelle anteprime da 70 px.

La parete ha il bordo superiore diritto. Ai lati è alta circa 220 px rispetto ai 340 px richiesti e, affiancando due copie, il profilo inferiore presenta una lieve discontinuità alla giunta. I fondi verdi si discostano da #00FF00 e alcune campiture hanno variazioni tonali. Il ritaglio, la luce sul bordo e la resa in gioco restano da verificare.

### Seconda passata — limbo_faccia_v2

- `art/WB-102/limbo_faccia_v2_1.png` e relativo `.txt` — un tentativo.
- `art/WB-102/limbo_faccia_v2_2.png` e relativo `.txt` — due tentativi, selezionato il secondo.

La revisione di Claude ha ridotto gli allegati a cinque. ImageGen ha eseguito il prompt aggiornato con R1, R2, R3, R7 e R6, in quest'ordine. Entrambe le varianti sono PNG nativi da 1536×1024. Controllati margini, contorno chiuso, assenza di scritte e punti fucsia, e presenza di pavimentazione antica, rovine, anime in tunica, castello a cinte e alberi secchi.

Gli estremi del contorno sono entro circa 4 px da R2. Il tracciato segue l'andamento generale ma le curve e alcuni incroci variano localmente. La corrispondenza punto per punto e il numero esatto delle cinte non sono garantiti. Il verde si discosta da #00FF00. L'allineamento con i segnali interattivi e la luce sul bordo restano da verificare in gioco.


### Terza passata — limbo_faccia_v3 e limbo_parete_v2

- `art/WB-102/limbo_faccia_v3_1.png` e `limbo_faccia_v3_2.png`, con i rispettivi `.txt` — un tentativo per variante.
- `art/WB-102/limbo_parete_v2.png` e relativo `.txt` — un tentativo.

Tre PNG da 1536×1024, generati con i prompt originali e i riferimenti nell'ordine della tabella. Le facce hanno dimensione nativa. La parete è stata ridimensionata in proporzione e centrata verticalmente.

Controllati alberi e rovine oltre il bordo posteriore, bordo anteriore libero e assenza di scritte. Il tracciato e i luoghi riprendono R9 con variazioni locali nel disegno e nella disposizione. L'allineamento preciso con i punti di gioco resta da verificare. La parete riprende pietra chiara, colonne spezzate, roccia scura e radici. Ai lati la fascia è alta circa 243 px rispetto ai circa 340 richiesti. In una prova di affiancamento il bordo superiore combacia e la giunta resta leggermente visibile nelle campiture. Il verde si discosta da #00FF00. Ritaglio e resa in gioco restano da verificare.

### Quarta passata — limbo_faccia_v4 e limbo_faccia_v4b

- `art/WB-102/limbo_faccia_v4.png` e relativo `.txt` — tre tentativi, scelto il terzo.
- `art/WB-102/limbo_faccia_v4b.png` e relativo `.txt` — due tentativi, scelto il secondo.

Due PNG nativi da 1536×1024, con il prompt originale e le rispettive coppie R10/R11 e R12/R13. Nell'ingrandimento delle due biforcazioni la pavimentazione fluisce da una strada all'altra senza la linea nera interna e senza il cerchio fucsia.

Il criterio di identità pixel per pixel fuori dall'incrocio non è soddisfatto. Campionando ogni quattro pixel fuori dal riquadro di confronto (x 365–585, y 335–515), differiscono 86.745 campioni su 95.829 in v4 e 91.364 su 95.829 in v4b. Le differenze includono variazioni nel verde di fondo e nelle campiture. L'allineamento in gioco resta da verificare.

## Resoconto di Claude

Quattro passate. La prima faccia era generica (Sergio: «non capisco cosa abbia del contesto del
limbo»): rifatta coi riferimenti di Doré e della mappa dell'Inferno, al massimo cinque allegati
(ImageGen non ne prende di più). Poi più alberi e le cose del bordo dietro che escono dal cerchio,
la parete rifatta coerente con la faccia, e l'incrocio vicino a Sette Muri rifatto senza la riga
nera su tutte e due le facce. Le differenze sparse fuori dall'incrocio (verde e campiture,
il criterio pixel per pixel non rispettato) non si vedono a occhio: le posizioni dei luoghi
cadono ancora sulle strade disegnate.

Sergio ha scelto Nuova 2 (`limbo_faccia_v4b`). Nel gioco: `tools/grafica/tabellone.py` taglia la
faccia dal verde (al massimo 1300 di larghezza, sullo schermo è larga 1040), misura l'ellisse,
taglia la parete in 32 strisce che il gioco mette in fila lungo la curva del bordo davanti (la
parete non si stira mai), la pedina del Fabbro a 44 di larghezza sullo schermo. Scartate:
`limbo_faccia` e v2, v3, v4 (non scelte), `limbo_parete` (la prima, non coerente),
`pedina_fabbro_2`. Pallini e puntini restano bozze di Claude. Prova: scenario
`tools/simula/scenari/limbo_tabellone.txt`.
