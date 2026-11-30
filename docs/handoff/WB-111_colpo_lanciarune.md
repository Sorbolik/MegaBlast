# WB-111 · Il colpo del Lanciarune in volo

- **Stato:** APPROVATA (Claude, 30 nov: Sergio «c'è da rifare il missile del lanciarune, lo puoi fare anche tu da solo, non mi piace quello di prima, non mi piace proprio»; solo immagini nuove, reversibile)
- **Data:** 2026-11-30
- **Ramo della scheda:** `claude/project-thread-p0feey` (eseguila da questo ramo: `git fetch origin claude/project-thread-p0feey`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-111`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-111` senza chiedere conferma (il repository è privato).

## Obiettivo

Il colpo del Lanciarune in volo (oggi la pietra d'ossidiana con la runa, WB-110) a Sergio non piace per niente. Va rifatto nello stile della Bottega, legato al Lanciarune che lo spara: il cannone col muso di gargoyle che tiene in bocca una gemma di brace. Un foglio con quattro proposte diverse; Claude sceglie quella che si legge meglio piccola in volo e la mette in gioco.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-111/riferimenti/R1_diavoletto_stile.png` | il diavoletto: la mano da seguire |
| R2 | `art/WB-111/riferimenti/R2_lanciarune.png` | il Lanciarune approvato che spara il colpo: stile, materiali, colori, e la gemma che ha in bocca |
| R3 | `art/WB-111/riferimenti/R3_runa_di_oggi.png` | il colpo di oggi, che NON va bene: solo per sapere cosa evitare |

## Regole

- Un foglio 1536×1024, due varianti (`colpo_lanciarune_1`, `colpo_lanciarune_2`), ognuna col suo `.txt` del prompt in `art/WB-111/`.
- Allegare le tre immagini in quest'ordine: R1, R2, R3 («image 1», «image 2», «image 3»).

## Immagini da generare

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `colpo_lanciarune` | R1, R2, R3 | 1536×1024 | 2 |

### `colpo_lanciarune`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith, in his workshop. Image 2 is the approved Rune Launcher: an iron cannon ending in a horned gargoyle head that holds a glowing ember-orange faceted gem in its open mouth. Draw the SHOT this launcher fires, as it flies: four different proposals, one per row, top to bottom, each lying horizontal, seen from the side, flying toward the RIGHT, each about 380 px long and at most 170 px tall. Image 3 is today's shot (a dark obsidian stone): we do NOT like it, do not draw anything like it.

1. Ember Gem: the faceted gem from the gargoyle's mouth in image 2, stretched into a pointed teardrop toward the right, ember orange with a hot yellow core facet, held at the back in a small dark-iron claw cap with two short brass fins.
2. Gargoyle Rocket: a small dark-iron rocket whose nose toward the right is a tiny gargoyle head like the one in image 2 (two bone horns swept back, open mouth with an ember-orange glow inside), a short body with one band, three brass fins at the back.
3. Rune Bolt: a heavy dark-iron crossbow bolt with a broad arrowhead toward the right, one angular rune glowing ember orange on the arrowhead, a short shaft with one band and three brass fins at the back.
4. Horn Shell: a curved bone horn shell like the gargoyle's horns, pointed toward the right, its open back end filled with ember glow, a brass ring near the back and one band.

On each shot the one band is pure green #00FF00 with shadow #00B400 (the game recolours it): this is the only green.

Drawing style, very strict (same hand as images 1 and 2):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower side and at most one small hard-edged lighter highlight on the upper side. Chunky, soft, slightly asymmetric comic shapes.
- Simple: these are seen very small in the game. Few big shapes, a bold readable silhouette, at most three rivets; no scratches, no tiny ornaments. Nothing smaller than a twentieth of the object.
- Materials only from the Smith's workshop: hammered dark iron, brass, bone, ember glowing.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no flames or smoke trails behind, no motion lines (the game adds the trail).
- No ribbon; the only green is the band described above.
- Colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; bone shadow #C9B48E, bone #EFE3C8; dark ember #C2410C, ember orange #FF7A1A, hot yellow #FFD15A; white #FFFFFF; black #000000.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- No hands, no launcher, no text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

## Criteri di accettazione

- [ ] quattro colpi diversi, uno per riga, che volano verso destra, riconoscibili dalla sagoma anche piccoli
- [ ] stessa mano e stessi materiali del Lanciarune di R2
- [ ] una sola fascia verde per colpo, nessun altro verde
- [ ] niente scie, fiamme, aloni o bagliori attorno; magenta pulito, oggetti separati, nessuna scritta

---

## Decisione

(Claude) Approvata il 30 nov su richiesta di Sergio («lo puoi fare anche tu da solo»). Scelte mie: il colpo nasce dal Lanciarune (la gemma che ha in bocca, un razzo-gargoyle, un dardo con la runa, un corno); quattro proposte invece di una, così scelgo quella che si legge meglio in volo e la metto in gioco senza un altro giro.

## Consegna di Codex

- `art/WB-111/colpo_lanciarune_1.png` e relativo `.txt` — due tentativi, selezionato il secondo.
- `art/WB-111/colpo_lanciarune_2.png` e relativo `.txt` — un tentativo.

Due fogli da 1536×1024, prompt originale con R1, R2, R3 in ordine. Ridimensionati in proporzione e centrati su tela magenta. Ogni foglio contiene quattro proposte separate e rivolte a destra, ciascuna con una fascia verde. Non si vedono scie, riquadri o scritte. Gli ingombri sono circa 312–439 px di lunghezza e 129–162 px di altezza. Il magenta campionato differisce da #FF00FF. Ritaglio, ricolorazione e resa in volo restano da verificare.

## Resoconto di Claude

Scelta di Sergio (30 nov): la Gemma di Brace. Si prende quella del secondo foglio
(`colpo_lanciarune_2`, l'artiglio di ferro a C come nella sua scelta), tagliata da
`tools/grafica/bottega.py` come `razzo` al posto di quello di WB-110 e messa alla misura
del gioco da `tools/grafica/armi.py` (27 x 15 unità in volo, punta in avanti). La fascia
verde prende il colore della squadra. La scia ora parte dal retro della gemma e non le
passa più sopra. Le altre tre proposte restano nei fogli e non si usano. Scenario
`tools/simula/scenari/razzo_volo.txt`: la gemma si legge bene mentre sale, in cima e
mentre scende.
