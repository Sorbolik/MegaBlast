# WB-107 · Armi della Bottega del Fabbro: prova di stile su 4 armi

- **Stato:** APPROVATA (Claude, 30 nov: Sergio ha scelto «China e ombra» per le esplosioni e «La bottega del Fabbro» per le armi e ha detto «vai»; solo immagini nuove, reversibile)
- **Data:** 2026-11-30
- **Ramo della scheda:** `claude/project-thread-p0feey` (eseguila da questo ramo: `git fetch origin claude/project-thread-p0feey` e leggi la scheda e i riferimenti da lì; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-107`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-107` senza chiedere conferma (il repository è privato).
- **Pagina della proposta:** https://claude.ai/artifact/WJ8UXBdfUH7eMWpFNqQQmd (Fucina degli scoppi: stili delle esplosioni e temi delle armi)

## Obiettivo

Le armi di WB-063…068 sono adesivi piatti: contorno tutto uguale, nessuna ombra, una fascia verde neon. Il diavoletto invece ha l'ombra a due toni e la china che si assottiglia, e le armi sembrano incollate sopra. Questa scheda prova il tema scelto, **la bottega del Fabbro** (ferro battuto, ottone, cuoio, brace nelle crepe), dipinto con la mano del diavoletto, su quattro armi: Lanciarune, Uovo, Voragine e Maglio. Se a Sergio piacciono, una seconda scheda fa tutte le altre allo stesso modo.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-107/riferimenti/R1_diavoletto_stile.png` | il diavoletto: la mano da seguire (china spessa fuori e sottile dentro, ombra piatta a due toni) |
| R2 | `art/WB-107/riferimenti/R2_fabbro_materiali.png` | il Fabbro: solo i materiali (ferro battuto, ottone, cuoio, brace); NON il suo tratteggio fitto |
| R3 | `art/WB-107/riferimenti/R3_misure_di_oggi.png` | le quattro armi di oggi alla misura del gioco: lunghezza e dove sta la mano (il cerchio grigio). Lo stile no |

## Regole comuni a tutti i fogli

- Ogni foglio è 1536×1024, con le varianti della tabella (`nome_1`, `nome_2`); ognuna col suo `.txt` del prompt in `art/WB-107/`.
- Allegare sempre R1, R2, R3 in quest'ordine.
- Il colore della squadra non è più una fascia: è **un nastro di stoffa annodato sull'impugnatura**, verde puro #00FF00 con l'ombra #00B400 (il gioco lo ricolora). Uno solo per oggetto, piccolo. Nessun altro verde.
- Il disegno resta chiaro rimpicciolito: niente dettagli più piccoli di un ventesimo dell'oggetto.

## Immagini da generare

Ogni prompt è completo e va usato così com'è.

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `bottega_in_mano` | R1, R2, R3 | 1536×1024 | 2 |
| `bottega_icone` | R1, R2, R3 | 1536×1024 | 2 |

### `bottega_in_mano`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith (image 2), in his workshop. Image 3 shows four of today's weapons at the right size relative to each other; the grey circle is where the devil's hand holds each one. Redraw these same four weapons as if the Smith had forged them, painted in exactly the same drawing style as the devil of image 1.

Layout on one sheet: row 1 the Rune Launcher, row 2 the Maul, row 3 the Fire Egg on the left and the Void Orb on the right. Long weapons lie horizontal, seen from the side, pointing RIGHT; keep the lengths of image 3 relative to each other (Rune Launcher about 700 px long, Maul about 1150 px long, Egg about 260 px tall, Orb about 260 px wide) and keep the grip where the grey circle is in image 3. No hands, no arms: only the objects.

1. Rune Launcher: a short thick tube of hammered dark iron with a few flat hammer facets, three brass bands with round rivets, a small grip wrapped in dark leather under the tube, the muzzle forged as a horned gargoyle head of iron with its jaw wide open toward the right and two short bone-white horns; angular rune grooves carved along the barrel glow ember orange like hot cracks in the metal, and a glowing orange rune stone sits in the gargoyle's mouth. A small green cloth ribbon is knotted around the grip.
2. Maul: a long oak handle with a dark leather wrap at the bottom end and a green cloth ribbon knotted on the wrap; the head is a heavy block of hammered dark iron shaped like a small anvil, with two brass bands and rivets, the flat striking face toward the right, one ember-orange crack glowing in the striking face.
3. Fire Egg: a cast-iron egg like a small forge bomb, upright, wider at the bottom, a riveted brass band around the belly, zig-zag cracks glowing ember orange and hot yellow, a short fuse of twisted iron wire on top with a small flame. A small green cloth ribbon is tied around the brass band.
4. Void Orb: a heavy sphere of black obsidian with a hard-edged white highlight on the upper left, held in a cage of two crossing brass bands with rivets; on the front a deep violet crack opens like an eye on an empty starry void with two or three tiny white star specks. No glow around it. A small green cloth ribbon is tied to the brass cage.

Drawing style, very strict (same hand as image 1):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- From image 2 take ONLY the materials and their colours (hammered iron, brass, leather, oak, ember cracks); do NOT copy its fine hatching, scratches or realistic texture.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; team ribbon pure green #00FF00 with shadow #00B400; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- No text, numbers, letters, labels, arrows or signatures.
```

### `bottega_icone`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith (image 2). Image 3 shows four of today's weapons. Draw four square game icons of these same four weapons as if the Smith had forged them, in a row of four cells of about 340 by 340 px, in this order: Rune Launcher, Maul, Fire Egg, Void Orb. Each icon is one single object, big, filling about four fifths of its cell, seen in three-quarter view, with the outline even thicker than on the devil. Long weapons lie diagonally with the recognizable part up and to the right. Each icon must stay recognizable as a pure black silhouette at 40 px: few big shapes, no detail smaller than a twentieth of the icon. No green ribbon on the icons.

1. Rune Launcher: the iron gargoyle head with open jaw, two bone-white horns and the glowing orange rune stone in the mouth, with the hammered iron tube going down-left, brass bands, ember rune grooves.
2. Maul: the anvil-shaped hammered iron head with brass bands and an ember crack in the face, the oak handle going down-left.
3. Fire Egg: the cast-iron egg with the riveted brass band, glowing zig-zag cracks and the small flame on the wire fuse.
4. Void Orb: the black obsidian sphere in its crossing brass cage, the violet void eye with tiny white stars, a hard white highlight.

Drawing style, very strict (same hand as image 1):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- From image 2 take ONLY the materials and their colours; do NOT copy its fine hatching, scratches or realistic texture.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; obsidian #15121A, obsidian sheen #3A3446; void violet #5B3591, void light #A77CF0; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- No text, numbers, letters, labels, arrows or signatures.
```

## Criteri di accettazione

- [ ] ci sono tutte e quattro le armi, nell'ordine chiesto, e si riconoscono dalla sagoma (icone anche a 40 px in nero)
- [ ] stessa mano del diavoletto R1: china che si assottiglia, ombra piatta netta in basso a destra, colori piatti
- [ ] materiali della bottega (ferro battuto, ottone, cuoio, quercia, brace nelle crepe), senza il tratteggio fitto di R2
- [ ] lunghezze e impugnatura come R3
- [ ] un solo nastro verde #00FF00 sulle armi in mano, nessun verde sulle icone
- [ ] magenta pulito, oggetti separati, nessuna scritta, nessun alone o bagliore

---

## Decisione

(Claude) Approvata il 30 nov dopo la scelta di Sergio («mi piacciono le proposte consigliate, quindi china e ombra e le armi da bottega del fabbro, vai»). È una prova: le altre dodici armi, i colpi in volo e gli oggetti vanno in una scheda successiva solo se Sergio approva queste quattro.

## Consegna di Codex

- `art/WB-107/bottega_in_mano_1.png` e `bottega_in_mano_2.png`, con i rispettivi `.txt` — un tentativo per variante.
- `art/WB-107/bottega_icone_1.png` e `bottega_icone_2.png`, con i rispettivi `.txt` — tre tentativi per la prima variante (scelto il secondo) e uno per la seconda.

Quattro PNG da 1536×1024. Prompt originali eseguiti con ImageGen e allegati R1, R2, R3 in ordine. Le armi in mano sono a misura nativa. Le icone sono state ridimensionate in proporzione e centrate su tela magenta.

Verificati ordine, separazione e assenza di scritte. I nastri verdi compaiono sulle armi in mano e le icone sono senza nastri. Nelle anteprime in nero da 40 px si distinguono le quattro sagome, con la testa del Maglio più simile a un martello squadrato che a un'incudine. La prima variante delle icone ha ancora riquadro e divisori neri. Il magenta generato si discosta da #FF00FF e le tinte non sono certificate ai valori esatti della scheda. Lunghezze relative, punti d'impugnatura e ricolorazione dei nastri restano da verificare in gioco.

## Resoconto di Claude
