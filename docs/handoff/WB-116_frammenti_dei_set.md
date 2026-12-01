# WB-116 · I frammenti dei set

- **Stato:** IMPLEMENTATA (Sergio ha scelto la A, scheggia del pezzo, e poi il secondo foglio, 1 dic)
- **Data:** 2026-12-01
- **Ramo della scheda:** `claude/project-thread-squ1e9` (eseguila da questo ramo: `git fetch origin claude/project-thread-squ1e9`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-116`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-116` senza chiedere conferma (il repository è privato).

## Obiettivo

I frammenti di famiglia (WB-084: gemme colorate con un simbolo scavato) non si capiscono e si
confondono con la Scaglia: quello della Fornace è arancione con la fiammella, come la Scaglia.
Servono cinque icone nuove, una per set (Corvo, Fabbro, Fornace, Leviatano, Vuoto): si deve capire
a colpo d'occhio che è **un pezzo rotto** e **di quale set**, col materiale e il segno del set.
Strada scelta: **A, la scheggia del pezzo** (un pezzo strappato dalla corazza del set, i bordi
spezzati che brillano di brace). In gioco vanno da 30 a 96 px.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-116/riferimenti/R1_pezzi_dei_set.png` | elmo e corazza dei cinque set, da sinistra: Corvo, Fabbro, Fornace, Leviatano, Vuoto. Materiali, colori e segni da seguire |
| R2 | `art/WB-116/riferimenti/R2_scaglia_e_frammenti_vecchi.png` | a sinistra la Scaglia (moneta), poi i frammenti di oggi: da NON copiare e da cui stare lontani |
| R3 | `art/WB-116/riferimenti/R3_icone_bottega.png` | le icone della Bottega: la mano da seguire (china, due toni) |
| R4 | `art/WB-116/riferimenti/R4_bozze.png` | le bozze di Claude: riga centrale = l'idea scelta (solo l'idea, non il disegno) |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allegare R1, R2, R3, R4 in quest'ordine («image 1» ... «image 4»).

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `frammenti` | R1, R2, R3, R4 | 1536×1024 | 2 (`frammenti_1`, `frammenti_2`) |

### `frammenti`

```
We make a 2D comic game set in a cartoon hell. Players wear armour sets made by the Smith; there are five sets, shown in image 1 from left to right (helmet on top, chest piece below): RAVEN (dark navy plates covered with purple feathers, cyan ring), SMITH (brown leather with crossed straps and cyan rivets, brass goggles), FURNACE (grey iron plates with an orange glowing vent grille and cyan bolts), LEVIATHAN (teal fish scales with cyan fin crest and cyan diamond studs), VOID (dark purple wrapped cloth bands with a big staring cyan eye).

To upgrade a piece you collect FRAGMENTS of its set. Draw the five fragment icons: each one is a chunk BROKEN OFF the chest piece of its set, like a shard of armour torn away in battle. Image 4, middle row, shows the idea only (rough cut-outs, do not copy them): the fragment is made of the set's own material and carries the set's most recognisable sign, big and centred.

1. RAVEN fragment: a shard of dark navy plate with three overlapping purple feathers and the small cyan ring.
2. SMITH fragment: a torn flap of brown leather with one crossing of the two straps and two cyan rivets.
3. FURNACE fragment: a broken chunk of grey iron plate with a short piece of the orange glowing vent grille (three bars) and one cyan bolt.
4. LEVIATHAN fragment: a broken patch of teal scales (five or six big scales) with one cyan diamond stud.
5. VOID fragment: a torn piece of dark purple cloth bands with the big cyan staring eye in the middle.

All five share the same "broken" language so they read as one family:
- An irregular shard silhouette, about as tall as wide, with three or four sharp straight broken edges and sharp corners. Never round, never a hexagon, never a coin, never a gem, never a whole helmet or a whole chest piece.
- Along the broken edges a thin line of glowing ember orange (#FF8A2A with a light core #FFD27A) just inside the black outline, as if the break were still hot from the forge. Leather and cloth show a frayed torn edge instead of a straight one, with the same ember line.
- One small chip flying off from one corner, about one sixth of the shard, slightly rotated, with a small gap.
- Seen from the front, slightly tilted, as if lying on a table.

Must stay far from image 2: no gold, no yellow, no coin shape, no hexagon, no symbol carved into a flat gem, no flame symbol. The Furnace fragment must be grey iron, never orange overall: only the vent bars and the broken edge glow orange.

Each icon must read when shrunk to 30 px: one big shape, the set sign large and in the middle, few details. Nothing smaller than a fifteenth of the shard.

Drawing style, very strict (same hand as image 3):
- Black ink outline: thick on the outer silhouette, thinner on inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right and at most one small hard-edged lighter highlight on the upper left.
- Colours as in image 1 for each set; cyan trims #33E0F0 with dark cyan #1A8FA0.
- No gradients except the ember line, no airbrush, no texture noise, no blur, no sparkles, no motion lines.
- Layout: the five fragments in one row from left to right (Raven, Smith, Furnace, Leviathan, Void), same size, each about 260 px tall, centred vertically, at least 40 px apart; the flying chip stays close to its own shard.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

## Criteri di accettazione

- [ ] cinque schegge in fila nell'ordine Corvo, Fabbro, Fornace, Leviatano, Vuoto, separate fra loro
- [ ] si capisce di quale set è ogni scheggia guardando R1; nessuna è tonda, esagonale, d'oro o una gemma
- [ ] la Fornace è grigia (arancione solo la griglia e il bordo spezzato)
- [ ] magenta pulito, nessuna scritta; leggibili rimpicciolite a 30 px

---

## Decisione

Sergio, 1 dic: strada A, la scheggia del pezzo (pagina delle bozze https://claude.ai/artifact/RCy4VCV1AKezmqrJ7Goaka).

## Consegna di Codex

- `art/WB-116/frammenti_1.png` e `frammenti_2.png`, coi `.txt`. Cinque schegge separate nell'ordine giusto, la Fornace grigia, nessuna scritta; spazio fra i gruppi 21-25 px (sotto i 40 chiesti), magenta #F10EF1, la brace più spessa in alcuni punti.

## Resoconto di Claude

Usato il **secondo foglio** (Sergio, 1 dic: «mi piace di più la seconda versione»), ritagliato da
`fai_frammenti` in `tools/grafica/fucina.py`: alfa dalla distanza dal magenta vero del foglio, magenta
tolto dai pixel di bordo, contorno di fuori riportato a china, schegge separate per colonne vuote (la
schegginetta resta con la sua), ognuna al centro di un quadrato di 192 px (il doppio dei 96 più grandi
sullo schermo) ridotta premoltiplicata. Controllate a 4× su fondo scuro e chiaro (niente frange) e
rimpicciolite a 96, 44 e 30 px: si riconoscono tutte. Stessi nomi di prima (`frammento_<famiglia>`),
quindi il codice non cambia. Tolti il foglio vecchio `art/WB-084/frammenti_1.png` e il primo foglio di
WB-116 (scartato); catalogo aggiornato (`docs/ui-catalogo.md`, Valuta).

