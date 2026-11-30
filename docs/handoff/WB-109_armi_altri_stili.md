# WB-109 · Armi: tre stili completamente diversi sulle stesse 4 armi

- **Stato:** APPROVATA (Claude, 30 nov: Sergio, viste le armi della Bottega di WB-107, ha chiesto «proponimi un altro stile completamente diverso, voglio aprirmi più strade»; solo immagini nuove, reversibile)
- **Data:** 2026-11-30
- **Ramo della scheda:** `claude/project-thread-p0feey` (eseguila da questo ramo: `git fetch origin claude/project-thread-p0feey`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-109`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-109` senza chiedere conferma (il repository è privato).

## Obiettivo

Le stesse quattro armi di WB-107 (Lanciarune, Maglio, Uovo, Voragine) in tre temi lontanissimi dalla Bottega del Fabbro e fra loro, per dare a Sergio più strade da confrontare affiancate. La mano resta quella del diavoletto (china che si assottiglia, ombra piatta a due toni): cambia tutto il resto, materiali, forme e colori.

| Tema | Idea |
|---|---|
| `inferno` | Roba d'Inferno (creature vive: osso, corno, pelle, niente metallo) |
| `giocattoli` | I giocattoli del diavoletto (legno dipinto, latta, tappi, molle, colori allegri) |
| `ossidiana` | Lava e ossidiana (cristalli neri a spigoli, crosta grigia, lava nelle crepe) |

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-107/riferimenti/R1_diavoletto_stile.png` | il diavoletto: la mano da seguire |
| R2 | `art/WB-107/riferimenti/R3_misure_di_oggi.png` | le quattro armi di oggi alla misura del gioco: lunghezza e dove sta la mano (il cerchio grigio, da NON disegnare). Lo stile no |

## Regole comuni

- Ogni foglio è 1536×1024, una variante sola per tema (`stile_<tema>_1.png`), col suo `.txt` del prompt in `art/WB-109/`.
- Allegare sempre R1 e R2 in quest'ordine. Non allegare le immagini di WB-107 (il Fabbro, le armi della Bottega): tirerebbero i disegni verso quello stile.
- In WB-107 il cerchio grigio della mano è diventato un pomello color osso: se succede ancora, rigenera il foglio.

## Immagini da generare

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `stile_inferno` | R1, R2 | 1536×1024 | 1 |
| `stile_giocattoli` | R1, R2 | 1536×1024 | 1 |
| `stile_ossidiana` | R1, R2 | 1536×1024 | 1 |

### `stile_inferno`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights other little devils. Image 2 shows four of today's weapons at the right size relative to each other; the grey circle is where the devil's hand holds each one. Redraw these same four weapons in a completely new theme, painted in exactly the same drawing style as the devil of image 1.

Layout on one sheet: row 1 the Rune Launcher, row 2 the Maul, row 3 the Fire Egg on the left and the Void Orb on the right. Long weapons lie horizontal, seen from the side, pointing RIGHT; keep the lengths of image 2 relative to each other (Rune Launcher about 700 px long, Maul about 1150 px long, Egg about 260 px tall, Orb about 260 px wide) and keep the grip where the grey circle is in image 2.

Theme: LIVING THINGS OF HELL. Nothing is forged: every weapon is a creature or a piece of one, grown not built. Bone, horn, leathery hide, teeth, a wet eye, lava rock. No metal, no rivets, no bands.

1. Rune Launcher: a fat lizard-like hell beast held like a bazooka: warty dark red hide, a bony spine ridge on top, its mouth wide open toward the right with big uneven bone teeth and a glowing orange ember in the throat, two curled horns, a short tail curling at the back end, a stubby leg under the belly used as the grip, with the green ribbon knotted on it.
2. Maul: a giant thigh bone as the handle, at the end a huge horned beast skull as the hammer head, forehead toward the right, cracked, one eye socket glowing ember orange; sinew cord wrapped where bone and skull join; the green ribbon knotted near the bottom end.
3. Fire Egg: a real monster egg, leathery dark purple shell with pale spots, cracking open: through the zig-zag crack an orange eye looks out and a tiny flame licks from the top; the green ribbon tied around its middle.
4. Void Orb: a round sleeping bat-like imp curled into a ball, dark violet fur, wings wrapped around itself, one big eye half open showing a starry void with two or three white star specks; the green ribbon tied to one ear.

Drawing style, very strict (same hand as image 1):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- The team colour is one small cloth ribbon knotted on each object, pure green #00FF00 with shadow #00B400. No other green anywhere.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- The grey circle of image 2 only marks where the hand goes: do NOT draw it, and do not draw any knob, ball or disc in its place. No hands, no arms.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
- Colours: dark hide #6B1E1E, hide #A8322B, hide light #D8563F; dark bone #C9B48E, bone #EFE3C8; dark purple #2E1F3D, purple #4B2F66, lilac #8E6BC0; void violet #5B3591, void light #A77CF0; sinew #8A5A44; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000. Team ribbon pure green #00FF00 with shadow #00B400.
```

### `stile_giocattoli`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights other little devils. Image 2 shows four of today's weapons at the right size relative to each other; the grey circle is where the devil's hand holds each one. Redraw these same four weapons in a completely new theme, painted in exactly the same drawing style as the devil of image 1.

Layout on one sheet: row 1 the Rune Launcher, row 2 the Maul, row 3 the Fire Egg on the left and the Void Orb on the right. Long weapons lie horizontal, seen from the side, pointing RIGHT; keep the lengths of image 2 relative to each other (Rune Launcher about 700 px long, Maul about 1150 px long, Egg about 260 px tall, Orb about 260 px wide) and keep the grip where the grey circle is in image 2.

Theme: THE LITTLE DEVIL'S TOYS. Everything looks like a home-made toy built by a naughty kid: painted wood, tin cans, corks, springs, string, bottle caps, wind-up keys, patches. Cheerful but mischievous. Bright flat colours, rounder and chunkier than anything else.

1. Rune Launcher: a toy pop-gun bazooka: a fat tube of red painted wood with two yellow tin bands, a funnel-shaped tin muzzle toward the right painted like a grinning devil face with two little cork horns, a cork ball on a string peeking out of the muzzle, a wooden peg grip under the tube with the green ribbon knotted on it, a wind-up key at the back end.
2. Maul: a carnival strength-test mallet: a striped red and cream wooden handle, a big barrel-shaped head of painted wood with yellow tin caps on both faces and a star dented into the striking face toward the right; the green ribbon knotted near the bottom end.
3. Fire Egg: a wind-up tin toy egg, painted orange with a yellow zig-zag stripe and a row of dots, a big wind-up key in its back, a firecracker fuse on top with a small flame; the green ribbon tied around its middle.
4. Void Orb: a child's marble as big as a ball: dark blue glass with a violet swirl and two or three white star specks inside, a hard white highlight on the upper left, held in a little net of knotted string; the green ribbon tied to the net.

Drawing style, very strict (same hand as image 1):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- The team colour is one small cloth ribbon knotted on each object, pure green #00FF00 with shadow #00B400. No other green anywhere.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- The grey circle of image 2 only marks where the hand goes: do NOT draw it, and do not draw any knob, ball or disc in its place. No hands, no arms.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
- Colours: dark red #9C1F1F, red #D8362F, light red #F0685A; dark yellow #C98A12, yellow #F5C518, light yellow #FFE680; dark cream #D6C39A, cream #F4E9CF; dark wood #6B4223, wood #93613A; cork #C99A66; dark tin #6E7A86, tin #A9B6C2; dark blue #1B2550, blue #2F3F8F; void violet #5B3591, void light #A77CF0; orange #FF7A1A; white #FFFFFF; black #000000. Team ribbon pure green #00FF00 with shadow #00B400.
```

### `stile_ossidiana`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights other little devils. Image 2 shows four of today's weapons at the right size relative to each other; the grey circle is where the devil's hand holds each one. Redraw these same four weapons in a completely new theme, painted in exactly the same drawing style as the devil of image 1.

Layout on one sheet: row 1 the Rune Launcher, row 2 the Maul, row 3 the Fire Egg on the left and the Void Orb on the right. Long weapons lie horizontal, seen from the side, pointing RIGHT; keep the lengths of image 2 relative to each other (Rune Launcher about 700 px long, Maul about 1150 px long, Egg about 260 px tall, Orb about 260 px wide) and keep the grip where the grey circle is in image 2.

Theme: LAVA AND OBSIDIAN. Nothing is built or grown: every weapon is a raw chunk of the volcano, shaped by breaking it. Black volcanic glass with sharp flat facets like a cut gem, cooled grey crust, and molten lava showing in the seams. No metal, no wood, no leather. Sharp, angular, crystalline silhouettes: the opposite of round.

1. Rune Launcher: a long hexagonal crystal of black obsidian held like a bazooka, hollow, the open end toward the right broken into jagged shards like a crown, molten orange lava glowing inside the mouth and running in three thin seams along the barrel; a rough grey rock spur under it used as the grip, with the green ribbon knotted on it.
2. Maul: a long thin shaft of grey basalt columns, at the end a huge rough boulder of black obsidian as the hammer head, flat broken face toward the right, split by one wide lava seam; small crystals growing on top; the green ribbon knotted near the bottom end.
3. Fire Egg: a geode shaped like an egg: grey rock crust outside, cracked open on one side showing orange and yellow crystals inside, a wisp of flame from the top; the green ribbon tied around its middle.
4. Void Orb: a faceted sphere of black obsidian cut like a gem, a hard white highlight on one upper left facet, one facet missing: through the hole a violet starry void with two or three white star specks; three small shards float close around it; the green ribbon tied to one shard.

Drawing style, very strict (same hand as image 1):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- The team colour is one small cloth ribbon knotted on each object, pure green #00FF00 with shadow #00B400. No other green anywhere.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- The grey circle of image 2 only marks where the hand goes: do NOT draw it, and do not draw any knob, ball or disc in its place. No hands, no arms.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
- Colours: obsidian #15121A, obsidian facet #2A2533, obsidian sheen #4A4459; dark basalt #3D4047, basalt #5E636E, basalt light #8B919C; dark ember #C2410C, lava orange #FF7A1A, hot yellow #FFD15A; void violet #5B3591, void light #A77CF0; white #FFFFFF; black #000000. Team ribbon pure green #00FF00 with shadow #00B400.
```

## Criteri di accettazione

- [ ] in ogni foglio ci sono tutte e quattro le armi, nell'ordine chiesto, riconoscibili dalla sagoma
- [ ] stessa mano del diavoletto R1; i tre temi si distinguono a colpo d'occhio fra loro e dalla Bottega
- [ ] lunghezze e impugnatura come R2, nessun cerchio grigio né pomello al posto della mano
- [ ] un solo nastro verde #00FF00 per arma, nessun altro verde
- [ ] magenta pulito, oggetti separati, nessuna scritta, riquadro, alone o bagliore

---

## Decisione

(Claude) Approvata il 30 nov: è una prova di stile chiesta da Sergio, solo immagini. Tre temi invece di uno perché ha detto «più strade»; due erano già nella pagina delle proposte (Roba d'Inferno, Giocattoli), il terzo è nuovo.

## Consegna di Codex

- `art/WB-109/stile_inferno_1.png` e relativo `.txt`.
- `art/WB-109/stile_giocattoli_1.png` e relativo `.txt`.
- `art/WB-109/stile_ossidiana_1.png` e relativo `.txt`.

Tre PNG nativi da 1536×1024, un tentativo per tema con ImageGen. Prompt originali e riferimenti R1, R2 in ordine. Controllati i quattro oggetti separati per foglio, l'ordine, i nastri verdi e l'assenza di scritte, riquadri e pomelli al posto del cerchio grigio della mano. Le forme e i materiali distinguono i tre temi.

Il magenta si discosta da #FF00FF e la corrispondenza esatta della palette non è verificata. Le lunghezze relative, i punti di impugnatura e la resa in gioco restano da verificare.

## Resoconto di Claude
