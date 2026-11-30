# WB-110 · Tutte le armi, i colpi e le miniature nello stile della Bottega del Fabbro

- **Stato:** IMPLEMENTATA (Claude, 30 nov: in gioco tutte le armi, i colpi e le icone; scelte le varianti qui sotto)
- **Data:** 2026-11-30
- **Ramo della scheda:** `claude/project-thread-p0feey` (eseguila da questo ramo: `git fetch origin claude/project-thread-p0feey`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-110`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-110` senza chiedere conferma (il repository è privato).

## Obiettivo

Dopo la prova di WB-107 (Lanciarune, Maglio, Uovo, Voragine) Sergio ha scelto la Bottega del Fabbro per tutte le armi. Questa scheda fa il resto: le altre dodici armi in mano, gli attrezzi, la nuova Catena del Patto, i colpi in volo e tutte le miniature dei pulsanti (armi e oggetti). Un filo **più semplici** di WB-107: Sergio teme che siano troppo dettagliate, e nel gioco si vedono piccole.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-107/riferimenti/R1_diavoletto_stile.png` | il diavoletto: la mano da seguire |
| R2 | `art/WB-107/bottega_in_mano_1.png` | le quattro armi approvate: lo stile, i materiali e i colori da ripetere uguali |
| R3 | `art/WB-110/riferimenti/R3_lunghe_di_oggi.png` | Cecchino, Sciame, Trapano, Tonante di oggi: forme e misure, lo stile no |
| R4 | `art/WB-110/riferimenti/R4_lame_di_oggi.png` | Lama, Affondo, Falcetto, Pugno di oggi |
| R5 | `art/WB-110/riferimenti/R5_corte_di_oggi.png` | Pece, Petardo, Mantice, Cannone di oggi |
| R6 | `art/WB-110/riferimenti/R6_attrezzi_di_oggi.png` | lanciarampino, uncino, globo del teletrasporto, moneta di Giano di oggi |
| R7 | `art/WB-110/riferimenti/R7_colpi_di_oggi.png` | runa, palla del Cecchino, scheggia, palla della Cannonata intera e i suoi due gusci |
| R8 | `art/WB-110/riferimenti/R8_icone_di_oggi.png` | tutte le icone di oggi |

## Regole comuni a tutti i fogli

- Ogni foglio è 1536×1024, due varianti (`nome_1`, `nome_2`), ognuna col suo `.txt` del prompt in `art/WB-110/`.
- Allegare sempre tre immagini in quest'ordine: R1, R2 e il riferimento della tabella qui sotto (nel prompt sono «image 1», «image 2», «image 3»).
- Il colore della squadra è un nastro di stoffa verde #00FF00 (ombra #00B400), uno per oggetto; fanno eccezione la moneta di Giano (la metà verde) e i colpi in volo (la fascia verde). Nessun verde sulle icone.
- In WB-107 un foglio di icone aveva i riquadri neri delle celle e un pomello color osso al posto della mano: se ricompaiono, rigenera il foglio.

## Immagini da generare

Ogni prompt è completo e va usato così com'è.

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `bottega_lunghe` | R1, R2, R3 | 1536×1024 | 2 |
| `bottega_lame` | R1, R2, R4 | 1536×1024 | 2 |
| `bottega_corte` | R1, R2, R5 | 1536×1024 | 2 |
| `bottega_attrezzi` | R1, R2, R6 | 1536×1024 | 2 |
| `bottega_colpi` | R1, R2, R7 | 1536×1024 | 2 |
| `bottega_icone_1` | R1, R2, R8 | 1536×1024 | 2 |
| `bottega_icone_2` | R1, R2, R8 | 1536×1024 | 2 |
| `bottega_icone_3` | R1, R2, R8 | 1536×1024 | 2 |

### `bottega_lunghe`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 shows four weapons already redrawn in the approved style, "the Smith's workshop": match it exactly (same hand, same materials, same colours), only a little simpler. Image 3 shows today's versions of the objects to redraw now. Redraw these four long weapons, one per row, top to bottom, each about 1100 px long or as long as in image 3 relative to the others. Long objects lie horizontal, seen from the side, pointing RIGHT. Keep each object's proportions, length relative to the others and grip position as in image 3.

1. Sniper rifle: a very long thin barrel of dark iron with one brass band and a square iron muzzle block, a short hammered iron body with a brass scope on top (one round lens), a stock carved from one big bone, an oak grip under the body. Ribbon knotted on the barrel.
2. Swarm launcher: a round iron drum like a small forge wheel with a dark hub and two short iron spikes on top, three short iron barrels fanning out toward the right with ember-orange glowing mouths, a short oak handle at the back and a small crank under the drum. Ribbon knotted on the handle.
3. Drill: a big cone-shaped drill bit of bone-white horn spiralling to a brass tip toward the right, held in a brass collar, an oak handle at the back and an oak grip under the collar. Ribbon knotted on the handle.
4. Thunderer: a short blunderbuss: a hammered iron body with a small round glass bulb on top, a short iron barrel that opens into a wide brass trumpet mouth toward the right, an oak grip underneath. Ribbon knotted on the body.

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- SIMPLER than image 2: these are seen very small in the game. Few big shapes; at most two brass bands per object and at most three rivets per band; one ember crack per object at most; no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, dark leather, oak, bone, ember glowing in cracks.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- The team colour is one small cloth ribbon knotted on each object, pure green #00FF00 with shadow #00B400 (the game recolours it). No other green anywhere.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; clay #C0643A, dark clay #8E4526; blood red #E0384A, dark blood #8E1F2D; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- Image 3 only shows today's shapes, sizes and where each object is held: do NOT copy its flat sticker style or its green bands. No hands, no arms, no grip markers, no extra knobs or balls.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

### `bottega_lame`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 shows four weapons already redrawn in the approved style, "the Smith's workshop": match it exactly (same hand, same materials, same colours), only a little simpler. Image 3 shows today's versions of the objects to redraw now. Redraw these four weapons, one per row, top to bottom. Long objects lie horizontal, seen from the side, pointing RIGHT. Keep each object's proportions, length relative to the others and grip position as in image 3.

1. Blade: a broad short sword, hammered iron blade with one flat lighter facet along it and two notched teeth on the back near the guard, point toward the right, a brass cross-guard, a grip wrapped in dark leather, a round brass pommel. Ribbon knotted on the grip.
2. Lunge: a long oak pole ending in a three-pronged iron trident toward the right (a straight middle spike and two curved side prongs), an iron socket where the head joins the pole. Ribbon knotted just behind the head.
3. Sickle: a curved sickle blade of dark iron with the cutting edge glowing ember orange, on a short oak handle with a brass ring at its end. Ribbon knotted on the handle.
4. Titan's Fist: a big clenched fist carved from cracked bone-white stone, knuckles toward the right, one ember-orange crack across the knuckles, mounted on a short iron cuff with one brass band. Ribbon knotted on the cuff.

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- SIMPLER than image 2: these are seen very small in the game. Few big shapes; at most two brass bands per object and at most three rivets per band; one ember crack per object at most; no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, dark leather, oak, bone, ember glowing in cracks.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- The team colour is one small cloth ribbon knotted on each object, pure green #00FF00 with shadow #00B400 (the game recolours it). No other green anywhere.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; clay #C0643A, dark clay #8E4526; blood red #E0384A, dark blood #8E1F2D; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- Image 3 only shows today's shapes, sizes and where each object is held: do NOT copy its flat sticker style or its green bands. No hands, no arms, no grip markers, no extra knobs or balls.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

### `bottega_corte`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 shows four weapons already redrawn in the approved style, "the Smith's workshop": match it exactly (same hand, same materials, same colours), only a little simpler. Image 3 shows today's versions of the objects to redraw now. Redraw these four objects in a 2 by 2 grid: top left the Tar Jug, top right the Firecracker, bottom left the Bellows, bottom right the Hand Cannon. Keep each object's proportions and size relative to the others as in image 3; the Bellows and the Cannon point RIGHT.

1. Tar Jug: a round clay jug with two small ear handles and a short neck, a cork stopper, black tar dripping down from the neck, one brass band around the belly. Ribbon tied around the neck.
2. Firecracker: a fat upright tube of rolled dark leather with two brass bands, an oak plug on top, a curved wire fuse with a small ember-orange flame at its tip. Ribbon tied around the middle.
3. Bellows: a forge bellows seen from the side: two oak boards with dark leather folds between them, a brass nozzle toward the right, two short oak handles at the back. Ribbon knotted on a handle.
4. Hand Cannon: a short fat cannon barrel of hammered dark iron, wide black mouth toward the right with a brass rim, one more brass band, a round breech at the back, one small oak wheel under the breech. Ribbon tied around the barrel.

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- SIMPLER than image 2: these are seen very small in the game. Few big shapes; at most two brass bands per object and at most three rivets per band; one ember crack per object at most; no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, dark leather, oak, bone, ember glowing in cracks.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- The team colour is one small cloth ribbon knotted on each object, pure green #00FF00 with shadow #00B400 (the game recolours it). No other green anywhere.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; clay #C0643A, dark clay #8E4526; blood red #E0384A, dark blood #8E1F2D; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- Image 3 only shows today's shapes, sizes and where each object is held: do NOT copy its flat sticker style or its green bands. No hands, no arms, no grip markers, no extra knobs or balls.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

### `bottega_attrezzi`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 shows four weapons already redrawn in the approved style, "the Smith's workshop": match it exactly (same hand, same materials, same colours), only a little simpler. Image 3 shows today's versions of the objects to redraw now. Redraw these five objects: row 1 the Grapple Launcher on the left and its Hook on the right; row 2 the Teleport Orb, the Janus Coin and the Pact Chain, left to right. The Launcher, the Hook and the Chain point RIGHT. Keep proportions and relative sizes as in image 3; the Pact Chain is new, as big as the Launcher.

1. Grapple Launcher: a short pistol-shaped launcher of brass with an iron barrel, a coil of rope wound around its body, an oak grip. NO hook on it: the barrel ends empty. Ribbon knotted on the back end.
2. Hook: a three-pronged iron grappling hook pointing right with a short piece of twisted rope hanging behind it from a brass socket. No ribbon on the hook.
3. Teleport Orb: a glass sphere of void violet with a hard white highlight on the upper left, inside it a small black horned devil mask with two yellow eyes. No ribbon, no metal.
4. Janus Coin: a thick round coin with two faces in profile looking away from each other, left and right, split by a vertical line: the left half brass, the right half pure green #00FF00 with shadow #00B400 (the game recolours it). This green half is the only green on the coin; no ribbon.
5. Pact Chain: a small manacle of dark burnished iron, open, with a round glass vial of blood red set into it like a gem, and five big oval iron chain links hanging from it toward the right, alternating flat and edge-on. Ribbon knotted on the manacle.

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- SIMPLER than image 2: these are seen very small in the game. Few big shapes; at most two brass bands per object and at most three rivets per band; one ember crack per object at most; no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, dark leather, oak, bone, ember glowing in cracks.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- The team colour is one small cloth ribbon knotted on the objects that ask for it, pure green #00FF00 with shadow #00B400 (the game recolours it). The only other green is the right half of the Janus Coin.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; clay #C0643A, dark clay #8E4526; blood red #E0384A, dark blood #8E1F2D; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- Image 3 only shows today's shapes, sizes and where each object is held: do NOT copy its flat sticker style or its green bands. No hands, no arms, no grip markers, no extra knobs or balls.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

### `bottega_colpi`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 shows four weapons already redrawn in the approved style, "the Smith's workshop": match it exactly (same hand, same materials, same colours), only a little simpler. Image 3 shows today's versions of the shots in flight to redraw now. Redraw these six small objects in a 3 by 2 grid, each about 300 px, in this order. Row 1: Rune Stone, Sniper Ball, Shard. Row 2: Cannonball whole, Cannonball top half, Cannonball bottom half.

1. Rune Stone: a five-sided chunk of dark obsidian, pointed at the bottom, with one angular rune carved on the front glowing ember orange, a brass ring around its base.
2. Sniper Ball: a round ball of red-hot iron: ember orange with a hot yellow highlight on the upper left and a dark ember shadow on the lower right, a thin brass ring around it.
3. Shard: a long narrow iron splinter pointing RIGHT with an ember-orange hot tip.
4. Cannonball whole: a round black iron ball with a closed visor slit glowing white across the front, four rivets above the slit and one brass band around the lower half.
5. Cannonball top half: the same ball, same size and position in its cell, but only the upper half with the visor slit and rivets, broken along a zig-zag edge at the bottom.
6. Cannonball bottom half: the same ball, only the lower bowl with the same zig-zag edge at the top, empty and dark inside.

On objects 1, 2 and 4 the brass ring or band is replaced by a band of pure green #00FF00 with shadow #00B400 (the game recolours it): this is the only green.

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- SIMPLER than image 2: these are seen very small in the game. Few big shapes; at most two brass bands per object and at most three rivets per band; one ember crack per object at most; no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, dark leather, oak, bone, ember glowing in cracks.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- No ribbon; the only green is the band described above.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; clay #C0643A, dark clay #8E4526; blood red #E0384A, dark blood #8E1F2D; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- Image 3 only shows today's shapes, sizes and where each object is held: do NOT copy its flat sticker style or its green bands. No hands, no arms, no grip markers, no extra knobs or balls.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

### `bottega_icone_1`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 shows four weapons already redrawn in the approved style, "the Smith's workshop": match it exactly (same hand, same materials, same colours), only a little simpler. Image 3 shows today's icons of the same objects: keep each icon's idea and silhouette, redraw it in the approved style. Draw eight square game icons in two rows of four, in this order. Each icon is one single object, big, filling about four fifths of an invisible square cell of about 340 by 340 px, seen in three-quarter view, with the outline even thicker than on image 2. Long weapons lie diagonally with the recognizable part up and to the right. Each icon must stay recognizable as a pure black silhouette at 40 px: few big shapes. Do NOT draw the cells or any frame.

Row 1: 1. Sniper rifle (bone stock, brass scope, long iron barrel). 2. Swarm launcher (iron drum with two spikes and three barrels with ember mouths). 3. Titan's Fist (clenched bone-white stone fist with an ember crack, on an iron cuff). 4. Sickle (curved iron blade with ember edge, oak handle with brass ring).
Row 2: 5. Tar Jug (round clay jug, cork, black tar dripping, one drop falling). 6. Drill (bone-white spiral cone with brass tip and collar, oak handle). 7. Blade (broad iron sword with two notched teeth, brass guard, leather grip). 8. Thunderer (iron blunderbuss with a wide brass trumpet mouth, oak grip).

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- SIMPLER than image 2: these are seen very small in the game. Few big shapes; at most two brass bands per object and at most three rivets per band; one ember crack per object at most; no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, dark leather, oak, bone, ember glowing in cracks.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- No green anywhere, no ribbon.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; clay #C0643A, dark clay #8E4526; blood red #E0384A, dark blood #8E1F2D; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- Image 3 only shows today's shapes, sizes and where each object is held: do NOT copy its flat sticker style or its green bands. No hands, no arms, no grip markers, no extra knobs or balls.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

### `bottega_icone_2`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 shows four weapons already redrawn in the approved style, "the Smith's workshop": match it exactly (same hand, same materials, same colours), only a little simpler. Image 3 shows today's icons of the same objects: keep each icon's idea and silhouette, redraw it in the approved style. Draw eight square game icons in two rows of four, in this order. Each icon is one single object, big, filling about four fifths of an invisible square cell of about 340 by 340 px, seen in three-quarter view, with the outline even thicker than on image 2. Long weapons lie diagonally with the recognizable part up and to the right. Each icon must stay recognizable as a pure black silhouette at 40 px: few big shapes. Do NOT draw the cells or any frame.

Row 1: 1. Lunge (iron trident head on an oak pole with a knotted cloth of iron-blue colour). 2. Bellows (oak boards, leather folds, brass nozzle). 3. Cannonball devil (a round black iron ball with two bone horns, two yellow eyes and a smile). 4. Firecracker (leather tube with two brass bands, wire fuse with a small flame).
Row 2: 5. Grapple (a three-pronged iron hook standing up from a coiled rope). 6. Teleport Orb (void violet glass sphere with a black horned devil mask with yellow eyes inside, hard white highlight). 7. Janus Coin (round coin, two faces in profile back to back, left half brass, right half blood red). 8. Pact Chain (a ring of four big dark iron chain links closed around a blood-red drop shaped like a heart).

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- SIMPLER than image 2: these are seen very small in the game. Few big shapes; at most two brass bands per object and at most three rivets per band; one ember crack per object at most; no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, dark leather, oak, bone, ember glowing in cracks.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- No green anywhere, no ribbon.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; clay #C0643A, dark clay #8E4526; blood red #E0384A, dark blood #8E1F2D; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- Image 3 only shows today's shapes, sizes and where each object is held: do NOT copy its flat sticker style or its green bands. No hands, no arms, no grip markers, no extra knobs or balls.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

### `bottega_icone_3`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 shows four weapons already redrawn in the approved style, "the Smith's workshop": match it exactly (same hand, same materials, same colours), only a little simpler. Image 3 shows today's icons of the same objects: keep each icon's idea and silhouette, redraw it in the approved style. Draw six square game icons in two rows of three, in this order. Each icon is one single object, big, filling about four fifths of an invisible square cell of about 340 by 340 px, seen in three-quarter view, with the outline even thicker than on image 2. Long weapons lie diagonally with the recognizable part up and to the right. Each icon must stay recognizable as a pure black silhouette at 40 px: few big shapes. Do NOT draw the cells or any frame.

Row 1: 1. Rune Launcher (exactly the top weapon of image 2: iron tube, brass bands, horned gargoyle muzzle with the orange rune stone in its mouth, leather grip; nothing else attached to it). 2. Bear Trap (an open iron jaw trap with a row of big teeth and a round brass trigger plate, seen from the front). 3. Shield (a round oak shield with an iron rim, two brass rivets and an iron anvil emblem in the middle).
Row 2: 4. Spring Board (a thick iron coil spring between an oak base and a brass top plate with a small arrow pointing up). 5. Parachute (a dark leather canopy with three panels and four brass-coloured cords meeting at a small oak toggle). 6. Swap (two thick curved arrows chasing each other in a circle, one brass, one void violet).

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- SIMPLER than image 2: these are seen very small in the game. Few big shapes; at most two brass bands per object and at most three rivets per band; one ember crack per object at most; no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, dark leather, oak, bone, ember glowing in cracks.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- No green anywhere, no ribbon.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; clay #C0643A, dark clay #8E4526; blood red #E0384A, dark blood #8E1F2D; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- Image 3 only shows today's shapes, sizes and where each object is held: do NOT copy its flat sticker style or its green bands. No hands, no arms, no grip markers, no extra knobs or balls.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

## Criteri di accettazione

- [ ] ogni foglio ha tutti gli oggetti chiesti, nell'ordine chiesto, riconoscibili dalla sagoma (le icone anche a 40 px in nero)
- [ ] stessa mano e stessi materiali di R2, ma più semplici: poche forme grandi, niente graffi né venature
- [ ] proporzioni, lunghezze e impugnature come i riferimenti di oggi
- [ ] un solo nastro verde per arma in mano; nessun verde sulle icone; nessun altro verde
- [ ] magenta pulito, oggetti separati, nessuna scritta, riquadro, pomello, alone o bagliore
- [ ] i tre pezzi della palla della Cannonata hanno la stessa misura e la stessa posizione nella cella

---

## Decisione

(Claude) Approvata il 30 nov sulla scelta di Sergio. Scelte mie: un po' meno dettagli di WB-107; la Catena del Patto è un ceppo di ferro con un'ampolla di sangue e la catena (dalla descrizione del thread che l'ha fatta, PR 460); nell'icona di Giano la metà della squadra è rosso sangue, come oggi; fuori da questa scheda restano gli oggetti posati sulla mappa (molla, tagliola, scudo) e il Mestolo della Fornace.

## Consegna di Codex

Quindici PNG da 1536×1024 con i rispettivi .txt, in art/WB-110/: `bottega_lunghe_1.png`, `bottega_lame_1.png`, `bottega_lame_2.png`, `bottega_corte_1.png`, `bottega_corte_2.png`, `bottega_attrezzi_1.png`, `bottega_attrezzi_2.png`, `bottega_colpi_1.png`, `bottega_colpi_2.png`, `bottega_icone_1_1.png`, `bottega_icone_1_2.png`, `bottega_icone_2_1.png`, `bottega_icone_2_2.png`, `bottega_icone_3_1.png`, `bottega_icone_3_2.png`.

ImageGen, prompt originali e riferimenti in ordine. Dove necessario ho ridimensionato in proporzione e centrato su magenta. Un tentativo per foglio, salvo bottega_colpi_1 (tre, scelto il primo) e bottega_colpi_2 (due, scelto il secondo). ImageGen ha bloccato in moderazione di uscita bottega_lunghe_2 (moderation_blocked). Quel PNG è assente.

Controllati numero, ordine, separazione e assenza di scritte e riquadri. Nessun verde visibile nelle icone. A 40 px in nero alcuni oggetti circolari condividono la sagoma. La prima palla del Cecchino conserva la fascia in ottone. Nella seconda la fascia è verde con rivetti. Alcuni nastri appaiono avvolti a fascia. Il magenta si discosta da #FF00FF. Le proporzioni, le impugnature, l'allineamento dei gusci e la resa in gioco restano da verificare.

## Resoconto di Claude

Guardate tutte e 15 le immagini. Lo stile è quello della Bottega, più semplice di WB-107 come chiesto: stessa china, ottone, ferro, legno e osso, il nastro verde annodato.

Varianti scelte (Claude):
- `bottega_lunghe_1` (l'unica: la seconda è stata bloccata da ImageGen);
- `bottega_lame_2` (il Pugno col bracciale d'ottone);
- `bottega_corte_1`;
- `bottega_attrezzi_2` (la catena più piatta e ordinata);
- `bottega_colpi_2` (runa, palla del Cecchino e Cannonata tutte con la fascia della squadra);
- `bottega_icone_1_1`, `bottega_icone_2_1`, `bottega_icone_3_1` (il Cecchino col cannocchiale, la tagliola più netta).

In gioco: `tools/grafica/bottega.py` taglia i fogli in `art/armi/` (solo il magenta tolto, niente ricalco), `tools/grafica/armi.py` le mette alla misura. Sono in gioco:
- in mano: tutte le armi, compresa la Catena del Patto, che prima usava il disegno del Rampino; ha la sua presa nei tre personaggi, da ritoccare nell'editor;
- i colpi in volo: runa, palla, scheggia e Uovo, che ora è quello della Bottega;
- la palla della Cannonata coi due gusci, messi nel riquadro della palla;
- tutte le icone della barra, compresi il Lanciarune rifatto senza il pomello d'osso e lo scambio, che prima era disegnato a vettori.

Difetti visti:
- lo Sciame ha le due punte sul tamburo che sembrano orecchie di gatto;
- la palla intera della Cannonata ha la fascia verde e i gusci no, quindi quando si rompe la fascia sparisce.

Non sono così gravi da rifare il foglio.

Tolti `art/armi/fx_*` e `uovo_*` (non si usano più) e `tools/grafica/palla_cannonata.py`. `tools/grafica/armi_ricalcate.py` ora scrive solo i pezzi posati nel mondo. Simulazione: scenario `armi_bottega.txt`.

