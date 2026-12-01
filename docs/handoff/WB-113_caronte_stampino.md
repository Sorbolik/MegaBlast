# WB-113 · Caronte sullo stampino: tre quarti, espressioni e pezzi

- **Stato:** APPROVATA (Claude, 1 dic: reversibile, il gioco non cambia finché non si tagliano)
- **Data:** 2026-12-01
- **Ramo della scheda:** `claude/project-thread-gla240` (eseguila da questo ramo: `git fetch origin claude/project-thread-gla240`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-113`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-113` senza chiedere conferma (il repository è privato).

## Obiettivo

Caronte, il custode del Limbo (livello 6), oggi è un ritaglio in tre pose fisse (WB-106) sopra una
barca che non si muove. Sergio (1 dic): «dobbiamo renderlo un bot vero, quindi è possibile metterlo
nelle condizioni di ritagliare i pezzi e dargli vita?». Deve remare, allungare il remo e agitarlo,
cadere dalla barca, camminare a terra, colpire e scappare: serve il suo corpo a pezzi sullo
**stampino**, come l'apprendista (WB-009), Favilla (WB-013) e il Fabbro (WB-014), così si muove con
le stesse animazioni e l'editor. Segue [PERSONAGGI.md](PERSONAGGI.md) e copia la scheda di WB-014.
Il modello è Caronte approvato in WB-086 (`caronte_2`) e disegnato in battaglia in WB-106.

## Due fasi, due comandi

- **Fase 1**, `esegui WB-113 fase 1`: immagini 1 e 2. Sergio sceglie il tre quarti; Claude lo
  salva in `art/WB-113/scelti/tre_quarti.png` (e le espressioni in
  `art/WB-113/scelti/espressioni.png`) su questo ramo.
- **Fase 2**, `esegui WB-113 fase 2`: immagini 3, 4 e 5, coi file scelti come riferimento.
- Codex esegue solo le righe della fase chiesta; se un riferimento della fase non c'è, si ferma.

## Cosa teniamo e cosa scartiamo

| Teniamo | Perché |
|---|---|
| Il suo aspetto di R1 e R2: due lunghe corna di montone piegate all'indietro, naso lungo adunco, orecchie a punta, barba bianca lunga e sottile, pelle grigio-verde, occhi ambra, tunica verde col cappuccio abbassato sulle spalle e due toppe cucite color sabbia, cintura di corda, grande moneta di bronzo appesa al collo con una corda | è lui: si riconosce da lontano dalle corna, dalla barba e dalla moneta |
| **Lo stesso scheletro e la stessa altezza dell'apprendista**, ma magro, curvo e vecchio: spalle strette e cadenti, braccia lunghe e ossute, gambe magre | in gioco la sagoma per i colpi è uguale per tutti (`client/sim/body.lua`): se fosse più alto si vedrebbe colpito dove non lo è. L'età la dicono la curva della schiena e la magrezza |
| La tunica **corta fino a metà stinco**, con l'orlo a punte sfilacciate; sotto, stinchi magri e **piedi nudi** grigio-verdi, tutti e due verso destra | in WB-106 la tunica copriva i piedi e non poteva camminare: le gambe devono essere pezzi separati che si muovono |
| Tre quarti verso **destra** | la vista dello stampino (lezione di WB-009); in WB-106 guarda a sinistra, qui si gira |
| Teste senza collo e col contorno chiuso (R8) | lezione di WB-013: il collo è del busto |

| Scartiamo | Perché |
|---|---|
| Il remo e la barca in mano | il remo è la sua arma (si tiene col pugno chiuso, come le altre armi); la barca è già disegnata (WB-106) |
| Il tratteggio e la pergamena di R1 | a misura di gioco sono rumore e il ricalco in SVG viene sporco |
| La coda e le ali | non le ha: i loro posti restano vuoti (`--senza ala,coda`) |
| Il colore della squadra su di lui | è un personaggio della storia, sempre uguale |
| Le forme del manichino grigio | lo stampino dice solo dove va ogni pezzo e quanto è grande |

## La tavolozza (uguale in ogni prompt, presa da WB-106)

| Parte | Colore | Ombra |
|---|---|---|
| contorno, pupille | nero `#000000` | |
| pelle | `#8E9A86` | `#6B7566` |
| tunica | `#2F7A5E` | `#1F5644` |
| toppe, corda della cintura e della moneta | `#B89A62` | `#8E7444` |
| corna | `#9C6B3A` | `#6E4724` |
| barba e sopracciglia | `#E9E4D8` | `#C4BDAE` |
| moneta | `#D98A2B` | `#A8641A` |
| occhi | `#FFB703`, lucina `#FFFFFF` | |
| bocca dentro | `#3A2A22`, denti `#F3EEDD` | |
| sfondo | bianco `#FFFFFF` (fase 1), magenta `#FF00FF` (fase 2) | |

Nota per il ricalco: la tunica scura (`#1F5644`) non deve diventare contorno; la tavolozza di Claude
avrà un `righe_max` basso come quella del Fabbro.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-106/riferimenti/R1_caronte_approvato.png` | Caronte approvato (WB-086): l'aspetto da copiare, non lo stile |
| R2 | `art/WB-106/caronte_pose_2.png` | Caronte nello stile del gioco, in tre pose (verso sinistra): tratto e colori |
| R3 | `art/WB-009/scelti/tre_quarti_gamba.png` | l'apprendista: il tratto pulito, l'altezza e lo scheletro da copiare |
| R4 | `art/WB-009/riferimenti/R2_stampino_ai.png` | lo stampino: dove va ogni pezzo (3072×2048) |
| R5 | `art/WB-009/riferimenti/R3_manichino.png` | come si attaccano i pezzi |
| R6 | `art/WB-113/scelti/tre_quarti.png` | il tre quarti scelto in fase 1 (c'è solo dopo) |
| R7 | `art/WB-113/scelti/espressioni.png` | le espressioni scelte in fase 1 (c'è solo dopo) |
| R8 | `art/WB-009/7_teste.png` | le nove teste dell'apprendista: **solo il formato** (niente collo, contorno chiuso sotto il mento) |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allega i riferimenti nell'ordine scritto: il primo è
"image 1", il secondo "image 2" e così via. Sfondo **non** trasparente (eccezione ad `AGENTS.md`):
bianco pieno in fase 1, magenta pieno `#FF00FF` in fase 2, perché lo usa lo strumento di taglio.

| Fase | Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|---|
| 1 | `1_tre_quarti` | R1, R2, R3 | 1024×1536 verticale | 2 |
| 1 | `2_espressioni` | R1, R2, R3 | 1536×1536 (o 1024×1024) | 1 |
| 2 | `3_teste` | R6, R7, R8 | 1536×1536 (o 1024×1024) | 1 |
| 2 | `4_corpo` | R6, R4, R5 | 3:2 orizzontale, la più grande possibile (minimo 1536×1024) | 1 |
| 2 | `5_braccia_chiuse` | R6, `art/WB-113/4_corpo.png` | 1536×1024 | 1 |

### `1_tre_quarti`

```
Image 1 is Charon, the ferryman, a character of our game: copy THE CHARACTER exactly (two long curved ram horns swept back, long hooked nose, pointed ears, long thin white beard, grey-green skin, amber eyes, ragged green robe with the hood down on his shoulders and two stitched tan patches, rope belt, a big bronze coin hanging from a rope around his neck). Do NOT copy its drawing style: no hatching, no engraving lines, no parchment. Image 2 shows the same Charon drawn in our game's style: copy that rendering (thick black ink outline, flat colors). Image 3 is another character of the same game, a little imp apprentice, drawn in the game's clean style: copy ONLY its HEIGHT, its body skeleton and its three-quarter angle. Do not copy its face, horns, neckerchief or tail.

In our game every character has the SAME height and skeleton as image 3, so draw Charon exactly as tall as image 3, with a big head (about one third of his height), but OLD, THIN and a little HUNCHED: narrow drooping shoulders, long bony arms, thin legs. His robe is SHORT: it ends at mid-shin with a ragged hem of a few points, so that his thin bony shins and his BARE grey-green FEET are fully visible under it.

Draw him ONCE, full body, in a clean THREE-QUARTER VIEW FACING RIGHT (images 1 and 2 face left: here he faces right), standing still in a neutral pose: weight on both feet, legs slightly apart, BOTH BARE FEET POINTING TO THE RIGHT, both arms hanging loosely a little away from the body with open relaxed four-fingered hands, the near arm and near leg (on the right of the picture) fully visible, the far arm and far leg (on the left) partly behind the body. The face is turned to the right in three-quarter view, stern. No oar, no stick, no boat, nothing in his hands, no tail, no wings.

Rendering rules, very strict, because this drawing will be traced into vector shapes:
- FLAT COLORS ONLY: every area is one solid color, plus at most one hard-edged shadow shape in the darker tone listed below. No gradients, no textures, no hatching, no brush strokes, no noise, no soft shading, no glow.
- Thick, clean, closed pure-black #000000 outline of even weight around the whole figure, with thinner black lines only for inner details (eyes, eyebrows, beard strands, mouth, fingers, toes, horn ridges, patch stitches, robe folds).
- Use ONLY these colors: outline and pupils black #000000; skin #8E9A86, skin shadow #6B7566; robe #2F7A5E, its shadow #1F5644; patches and ropes #B89A62, their shadow #8E7444; horns #9C6B3A, their shadow #6E4724; beard and eyebrows #E9E4D8, their shadow #C4BDAE; coin #D98A2B, its shadow #A8641A; eyes #FFB703 with a small white #FFFFFF highlight; inside of mouth #3A2A22, teeth #F3EEDD.
- Flat pure white #FFFFFF background, no ground, no shadow on the ground, nothing else in the picture.
- No text, numbers, labels, arrows or signatures. Portrait format 2:3.
```

### `1b_tre_quarti` (non serve: Sergio ha scelto la variante 2, grande il doppio)

Comando: `esegui WB-113 1b`. Riferimenti: `art/WB-113/1_tre_quarti_2.png` (image 1, dal ramo
`design/WB-113`), `art/WB-009/scelti/tre_quarti_gamba.png` (image 2). 2 varianti, 1024×1536.
La prima prova era alta e con la testa piccola; nel gioco tutti hanno lo scheletro dell'apprendista.

```
Image 1 is Charon, a character of our game: keep EVERYTHING of him exactly as drawn there (face, long ram horns, white bushy eyebrows, long hooked nose, long white beard, grey-green skin, amber eyes, ragged green robe with the tan stitched patches, rope belt with tassels, bronze coin with a little boat on it, bare grey-green feet, flat colors, thick black outline), EXCEPT his PROPORTIONS and his hood. Image 2 is another character of the same game, a little imp apprentice: copy EXACTLY its PROPORTIONS and skeleton, nothing else (not its face, horns, colors, neckerchief or tail).

Redraw the Charon of image 1 with the proportions of image 2, as a chibi cartoon character: the HEAD (without the horns) is about ONE THIRD of the whole height, big and readable, the body short, the arms and legs short like in image 2. He is still old, thin and a little hunched, with drooping shoulders and bony hands, but short and big-headed like image 2. The hood is DOWN, lying on his shoulders behind the neck, so the horns and the top of the head are free. The robe ends at mid-shin with ragged points, the thin bare shins and BARE FEET are fully visible, BOTH FEET POINTING TO THE RIGHT.

Draw him ONCE, full body, in the same THREE-QUARTER VIEW FACING RIGHT as image 1 and image 2, standing still in a neutral pose, both arms hanging loosely a little away from the body with open relaxed four-fingered hands, the near arm and near leg (on the right of the picture) fully visible, the far arm and far leg partly behind the body. Nothing in his hands, no oar, no tail, no wings.

Rendering rules, very strict, because this drawing will be traced into vector shapes:
- FLAT COLORS ONLY: every area is one solid color, plus at most one hard-edged shadow shape in the darker tone listed below. No gradients, no textures, no hatching, no soft shading, no glow.
- Thick, clean, closed pure-black #000000 outline of even weight around the whole figure, thinner black lines only for inner details.
- Use ONLY these colors: outline and pupils black #000000; skin #8E9A86, skin shadow #6B7566; robe #2F7A5E, its shadow #1F5644; patches and ropes #B89A62, their shadow #8E7444; horns #9C6B3A, their shadow #6E4724; beard and eyebrows #E9E4D8, their shadow #C4BDAE; coin #D98A2B, its shadow #A8641A; eyes #FFB703 with a small white #FFFFFF highlight; inside of mouth #3A2A22, teeth #F3EEDD.
- Flat pure white #FFFFFF background, no ground, no shadow on the ground, nothing else in the picture.
- No text, numbers, labels, arrows or signatures. Portrait format 2:3.
```

### `2_espressioni`

```
Image 1 is Charon, the ferryman, a character of our game: copy his head EXACTLY (head shape, long curved ram horns swept back, long hooked nose, pointed ears, long thin white beard, amber eyes). Do NOT copy its hatching or parchment. Image 2 is the same Charon in our game's style. Image 3 is another character of the same game drawn in the game's clean style: copy ONLY its rendering (flat colors, thick black outline).

Draw an EXPRESSION SHEET: NINE copies of his head only (with the beard and a short neck stub, no body, no coin), all in three-quarter view facing RIGHT, all the same size, in a 3 by 3 grid, well apart from each other. The head outline, horns, ears, nose and the shape of the beard are IDENTICAL in all nine: only the eyes, eyebrows and mouth change.
Row 1: 1) STERN: his default face, cold and severe, thin closed lips; 2) HIT: just hit and in pain, eyes squeezed shut like > <, mouth open in a jagged shape; 3) VICTORY: eyes half closed, a wide mean grin showing a few teeth.
Row 2: 4) KNOCKED OUT: dizzy spiral pupils, wobbly wavy mouth; 5) AIMING: focused, near eye wide open and far eye squinting, eyebrows low, lips pressed; 6) ANGRY: eyebrows down in a V, shouting with teeth showing.
Row 3: 7) DEFEATED: tired and sad, eyebrows up in the middle, eyes looking down; 8) SCARED: eyes wide with tiny pupils, mouth a small open oval, eyebrows high; 9) TAUNT: one eye closed in a wink, a crooked sly smile.

Rendering rules, very strict, because these drawings will be traced into vector shapes:
- FLAT COLORS ONLY: every area is one solid color, plus at most one hard-edged shadow shape in the darker tone listed below. No gradients, no textures, no hatching, no soft shading, no glow.
- Thick, clean, closed pure-black #000000 outline around each head, thinner black lines only for inner details. The bottom end of the neck stub has NO black outline: the outline gets thinner as it reaches the stub's lower end and stops, and the skin color runs right to the edge.
- Use ONLY these colors: outline and pupils black #000000; skin #8E9A86, skin shadow #6B7566; horns #9C6B3A, their shadow #6E4724; beard and eyebrows #E9E4D8, their shadow #C4BDAE; eyes #FFB703 with a small white #FFFFFF highlight; inside of mouth #3A2A22, teeth #F3EEDD.
- Flat pure white #FFFFFF background.
- No text, numbers, labels, arrows or signatures. Square format.
```

### `3_teste`

```
Image 1 is Charon, a character of our game, in a three-quarter view facing right: copy his head exactly (shape, horns, ears, nose, beard, colors, flat style). Image 2 is his approved expression sheet: nine heads in a 3 by 3 grid. Image 3 is another character of the same game, a little imp apprentice: it shows ONLY the FORMAT to copy, nine heads cut out with no neck and a closed black outline under the chin. Do not copy its faces, horns or colors.

Draw NINE heads of him in a 3 by 3 grid, all the same size, all facing right in three-quarter view, well apart from each other, the head outline, horns, ears, nose and beard shape IDENTICAL in all nine. They are the nine expressions of image 2, in the same order, copied exactly. Row 1: 1) STERN (cold, severe, thin closed lips), 2) HIT (eyes squeezed shut > <, jagged open mouth), 3) VICTORY (half closed eyes, wide mean grin). Row 2: 4) KNOCKED OUT (spiral pupils, wavy mouth), 5) AIMING (near eye wide open looking right, far eye squinting, lips pressed), 6) ANGRY (eyebrows in a V, shouting with teeth). Row 3: 7) DEFEATED (sad, eyes down), 8) SCARED (wide eyes, tiny pupils, small open mouth), 9) TAUNT (wink and crooked sly smile).

NO NECK AT ALL, very important: each head is drawn exactly as if it had been cut out of image 1 along the outline of the head. It ends at the tip of the beard and at the back of the jaw: nothing below them, no neck, no neck stub, no collar, no hood, no coin. The thick black #000000 outline is CLOSED all around each head, also around the beard and under the back of the jaw, smooth and even, exactly like the heads of image 3. The neck stubs of image 2 must NOT appear. The horns stay whole, inside the picture.

Rendering rules, very strict, because these heads will be traced into vector shapes:
- FLAT COLORS ONLY: every area is one solid color, plus at most one hard-edged shadow shape in the darker tone listed below. No gradients, no textures, no hatching, no soft shading, no glow.
- Use ONLY these colors: outline and pupils black #000000; skin #8E9A86, skin shadow #6B7566; horns #9C6B3A, their shadow #6E4724; beard and eyebrows #E9E4D8, their shadow #C4BDAE; eyes #FFB703 with a small white #FFFFFF highlight; inside of mouth #3A2A22, teeth #F3EEDD.
- Background: flat pure magenta #FF00FF everywhere, with no halo around the heads.
- No text, numbers, labels, arrows or signatures. Square format.
```

### `4_corpo`

```
Image 1 is Charon, a character of our game, in a three-quarter view facing right. It is the EXACT model: every body part you draw must be COPIED from image 1, shape by shape, with the same proportions, the same thickness, the same clothes and the same contours. Do not invent, round off, fatten or simplify any part.

Image 2 is a layout sheet: grey placeholder parts on a flat magenta #FF00FF background, in three rows. Use image 2 ONLY to know where each part goes on the sheet and roughly how big it is. Do NOT copy the grey parts' shapes. Image 3 shows how the grey parts attach to each other.

Make the BODY PARTS SHEET of the Charon of image 1, cut apart like a paper puppet, on the same canvas as image 2 with the same flat magenta #FF00FF background. Leave the WHOLE FIRST ROW EMPTY (pure magenta, no heads: the heads are already done). Draw only these parts, each over its grey placeholder, well separated from each other, each COMPLETE even where other parts would hide it in image 1:
Row 2: the TORSO of image 1 without head, arms and legs: the same shape as in image 1, the green robe with its hood raised behind the neck exactly as in image 1 (the hood stays behind where the head will go, it never covers the head), the two stitched tan patches, the rope belt, the bronze coin hanging from its rope, the robe ending at mid-shin in a ragged hem of a few points, and a short neck stub of skin on top. NO stubby arms: at each shoulder the robe simply ends with a smooth, round, full edge of robe. NO legs coming out under the hem. Then NOTHING where the grey wing is and NOTHING where the grey tail is (leave both spots empty magenta: he has no wings and no tail).
Row 3: the near arm and the far arm, copied from image 1 (long bony grey-green arm in a loose green sleeve that ends at the elbow, open relaxed four-fingered hand), each straight and hanging down from a round shoulder end; the near leg and the far leg, copied from image 1 (thin bare grey-green shin and bare foot, no robe on them), each straight, round at the top end, and BOTH BARE FEET POINTING TO THE RIGHT in side view; one closed four-fingered fist, the size of the hands in image 1 (a small round piece, outlined all around).

OUTLINE AND JOINTS, very important: every part has a thick, clean pure-black #000000 outline, EXCEPT at its joint ends. At a joint end the black outline gets gradually thinner and disappears completely; the last stretch of the part is filled with its flat color right to the edge, rounded and full, with NO black line across it. Joint ends are: the neck stub and the two shoulder edges of the torso; the top of each arm (shoulder end); the top of each leg. The color near every joint end must be PERFECTLY UNIFORM: plain skin #8E9A86 at the neck stub and at the top of the legs, plain robe #2F7A5E at the shoulders of the torso and at the top of the arms (the sleeve). No shadow, no highlight, no fold, no line, no color change in the last stretch before the joint, so that two overlapping parts blend into one surface with no visible seam. Keep shadow shapes well away from the joint ends.

Rendering rules, very strict, because these parts will be traced into vector shapes:
- FLAT COLORS ONLY: every area is one solid color, plus at most one hard-edged shadow shape in the darker tone listed below. No gradients, no textures, no hatching, no soft shading, no glow.
- Use ONLY these colors: outline black #000000; skin #8E9A86, skin shadow #6B7566; robe #2F7A5E, its shadow #1F5644; patches and ropes #B89A62, their shadow #8E7444; coin #D98A2B, its shadow #A8641A.
- Background: flat pure magenta #FF00FF everywhere, with no halo around the parts.
- No text, numbers, labels or signatures. Landscape 3:2, as large as possible.
```

### `5_braccia_chiuse`

```
Image 1 is Charon, a character of our game, in a three-quarter view facing right. Image 2 is his parts sheet: copy the arms of image 2 exactly (same length, thickness, sleeve, hand, contour, colors and flat style).

Draw TWO ARMS of him side by side, left to right, the same size as the arms in image 2, well apart from each other, on a flat pure magenta #FF00FF background: 1) the NEAR arm, 2) the FAR arm. Each arm is straight and hangs down from a round shoulder end, exactly like in image 2, but the hand is CLOSED IN A FIST as if gripping the shaft of an oar: four bony fingers curled, the thumb wrapped over them, the knuckles towards the right. The fist is the same size as the open hands of image 2.

OUTLINE AND JOINTS, very important: each arm has a thick, clean pure-black #000000 outline, EXCEPT at the shoulder end at the top: there the outline gets gradually thinner and disappears completely, and the sleeve color runs right to the edge, rounded and full, with no black line across it. The sleeve near the shoulder end is PERFECTLY UNIFORM plain #2F7A5E: no shadow, no line there, so the arm blends into the torso with no visible seam.

Rendering rules, very strict, because these arms will be traced into vector shapes:
- FLAT COLORS ONLY: every area is one solid color, plus at most one hard-edged shadow shape in the darker tone. No gradients, no textures, no hatching, no soft shading, no glow.
- Use ONLY these colors: outline black #000000; skin #8E9A86, skin shadow #6B7566; robe #2F7A5E, its shadow #1F5644.
- Background: flat pure magenta #FF00FF everywhere, with no halo around the arms.
- No text, numbers, labels or signatures. Landscape 3:2.
```

### `4b_busto` (fase 2b: `esegui WB-113 fase 2b`)

Il busto di `4_corpo` ha ancora le maniche corte con il contorno nero alle spalle: quando il braccio
alza il remo la manica del busto resterebbe giù. Si rifà solo il busto, uguale ma con le spalle tonde.

```
Image 1 is a parts sheet of Charon, a character of our game: copy its TORSO (the green hooded robe without head, arms and legs, top left) EXACTLY: same size, shape, hood raised behind the neck, two stitched tan patches, rope belt, bronze coin on its rope, ragged hem, neck stub, colors and flat style. Image 2 is another character of the same game cut into parts: look ONLY at how its torso ends at the shoulders.

Draw ONLY that torso, alone, in the middle of a flat pure magenta #FF00FF canvas, with ONE change: NO SLEEVES on the torso. At each shoulder the robe ends with a smooth, round, full shoulder edge, like the torso of image 2: no short sleeve, no flap of cloth hanging from the shoulder, nothing sticking out sideways. The arms are separate pieces with their own sleeves and will be attached at the shoulders.

OUTLINE AND JOINTS, very important: the torso has a thick, clean pure-black #000000 outline, EXCEPT at the neck stub and at the two round shoulder edges: there the black outline gets gradually thinner and disappears completely, and the color runs right to the edge with NO black line across it. Near the shoulders the robe is PERFECTLY UNIFORM plain #2F7A5E (no shadow, no fold, no line), near the neck stub plain skin #8E9A86.

Rendering rules, very strict, because this torso will be traced into vector shapes:
- FLAT COLORS ONLY: every area is one solid color, plus at most one hard-edged shadow shape in the darker tone listed below. No gradients, no textures, no hatching, no soft shading, no glow.
- Use ONLY these colors: outline black #000000; skin #8E9A86; robe #2F7A5E, its shadow #1F5644; patches and ropes #B89A62, their shadow #8E7444; coin #D98A2B, its shadow #A8641A.
- Background: flat pure magenta #FF00FF everywhere, with no halo.
- No text, numbers, labels or signatures. Landscape 3:2, the torso as large as possible.
```

Riferimenti in ordine
1. art/WB-113/4_corpo.png
2. art/WB-009/riferimenti/R2_stampino_ai.png

Nome del file: `art/WB-113/4b_busto.png`. Due tentativi, si tiene quello con le spalle più pulite.

## Criteri di accettazione

- [ ] è il Caronte di R1 e R2: corna di montone all'indietro, naso adunco, barba bianca lunga, tunica verde con le due toppe, cintura di corda, moneta di bronzo al collo
- [ ] alto come l'apprendista di R3 (stesso scheletro), magro e un po' curvo
- [ ] tunica fino a metà stinco, stinchi magri e piedi nudi visibili, tutti e due verso destra
- [ ] tre quarti verso destra; niente remo, barca, coda, ali
- [ ] solo colori piatti della tavolozza, al massimo un'ombra netta per colore; niente tratteggi, texture, bagliori
- [ ] contorno nero spesso e chiuso, tranne alle estremità delle giunture, dove si assottiglia e sparisce
- [ ] vicino alle giunture il colore è uniforme (pelle o tunica piena)
- [ ] nelle teste la sagoma, le corna, il naso e la barba sono identici, cambia solo l'espressione; fase 2: senza collo, contorno chiuso
- [ ] fase 2: 10 pezzi sopra i 12 posti di R4 (posti dell'ala e della coda vuoti), prima riga vuota, sfondo magenta pieno senza aloni
- [ ] nessun verde `#00FF00`, nessuna scritta, numero o firma

## Dopo le immagini (lo fa Claude)

Come per il Fabbro (WB-014):

1. Tavolozza `tools/stampino/tavolozze/caronte.json` coi colori qui sopra (`righe_max` basso per la
   tunica scura).
2. Ricalco a strati con `vettoriale.py`; colori esatti in ogni SVG; PNG solo dagli SVG.
3. Taglio: `taglia.py 4_corpo_col.png --nome caronte --categoria personaggio --allinea --senza
   ala,coda --teste 3_teste_col.png --tavolozza ...`, poi `--aggiungi --pugni 5_braccia_chiuse_col.png`.
   Per Caronte i pezzi tengono le loro misure relative (una sola scala per tutto il foglio, non
   ognuno all'area del suo posto nel manichino): le sue proporzioni restano, e i perni sono i suoi.
4. Personaggio nuovo `client/battle/characters/caronte/` (animazioni, perni, impugnature) e una riga
   in `client/battle/characters.lua`; il remo come arma nei `grips.lua` di tutti.
5. Editor ripubblicato con le clip nuove (remare, allungare il remo e agitarlo, cadere dalla barca,
   camminare): Sergio le vede prima del codice.
6. Nel livello di Caronte il ritaglio di WB-106 lascia il posto al personaggio; la barca e il remo di
   WB-106 restano.

---

## Decisione

Approvata da Claude, 2026-12-01: Sergio vuole Caronte «bot vero» che si anima; stessa procedura di
WB-014, reversibile. Scelte di Claude: alto come gli altri (la sagoma dei colpi è uguale per tutti),
vecchio e curvo invece che più alto; tunica a metà stinco e piedi nudi perché possa camminare; il
cappuccio abbassato per non coprire le corna; tavolozza di WB-106 con le ombre che mancavano.

## Consegna di Codex

1 dic, fase 1: `1_tre_quarti_1/2` e `2_espressioni` sul ramo `design/WB-113`. Il personaggio e le espressioni sono buoni, ma è alto con la testa piccola e il cappuccio su: Sergio (1 dic): «Facciamolo il doppio più grande dell'apprendista, è un boss». Si tiene la variante 2 (`scelti/tre_quarti.png`) e le espressioni (`scelti/espressioni.png`): in gioco Caronte è grande il doppio dei diavoletti (la sua sagoma dei colpi anche), e il taglio con `--allinea` porta ogni pezzo alla misura del suo posto nello stampino. Il cappuccio resta alzato dietro la testa, come nella variante scelta (la testa è un pezzo a sé e ci sta davanti). Caronte tiene le sue proporzioni, alte e con la testa piccola: avrà i suoi perni (`pivots.lua` del personaggio), non quelli dei diavoletti; i pezzi si ricalcano in SVG, quindi a misura doppia non si ingrandisce nessun PNG. La seconda prova `1b_tre_quarti` non serve. Prossimo passo: `esegui WB-113 fase 2`.

### Fase 2

- `art/WB-113/3_teste.png` e relativo `.txt`. Tre tentativi, scelto il terzo. Nove teste separate verso destra, senza collo e con contorni chiusi a vista. Sagome leggermente diverse e mira vicina alla faccia severa. Ridimensionato in proporzione da 1254×1254 a 1024×1024.
- `art/WB-113/4_corpo.png` e relativo `.txt`. Tre tentativi, scelto il primo. 1536×1024. Sei pezzi separati come elencati nel prompt: busto con cappuccio alzato, due braccia aperte, due gambe con i piedi verso destra e un pugno. Prima riga e posti di ala e coda vuoti. Il busto conserva porzioni di manica e contorno nero alle spalle. Le estremità di braccia e gambe sono aperte nel contorno. Colori e posizioni sullo stampino richiedono allineamento.
- `art/WB-113/5_braccia_chiuse.png` e relativo `.txt`. Tre tentativi, scelto il secondo. 1536×1024. Due braccia con pugni chiusi e spalle senza linea nera in cima. Le braccia sono molto simili tra loro e nel foglio sono circa 2,6 volte più lunghe in pixel delle braccia aperte.

Ho usato i prompt aggiornati della scheda e i riferimenti nell’ordine previsto, compreso il corpo consegnato per le braccia chiuse. Magenta e colori interni variano rispetto ai valori esatti. Nessuna scritta o firma visibile. Allineamento, giunture in movimento e resa in gioco da verificare. La consegna parte dal commit 5fe3fcd8 con le scelte approvate, sul ramo design/WB-113-fase-2.

### Fase 2b

- `art/WB-113/4b_busto.png` e relativo `.txt`. Due tentativi, scelto il secondo per le spalle più pulite. PNG da 1536×1024.

Il busto isolato conserva cappuccio alzato, due toppe, cintura di corda, moneta e orlo sfrangiato. Le maniche pendenti sono assenti e il contorno nero si interrompe alle spalle e al collo. Restano leggere variazioni di verde vicino alle giunture e la sagoma differisce in parte dal riferimento. Magenta campionato in alto a sinistra: #F411F3. Scontorno, allineamento e giunture in movimento da verificare.

## Resoconto di Claude

1 dic, fase 2 (Claude): teste buone (stessa sagoma, nove espressioni, contorno chiuso, niente collo),
braccia, gambe, pugno e braccia chiuse buone. Il busto no: ha le maniche corte col contorno nero alle
spalle (lo dice anche Codex), e con il remo alzato resterebbero giù. Si rifà solo il busto: fase 2b,
`4b_busto` qui sopra. Il resto si ricalca intanto.
