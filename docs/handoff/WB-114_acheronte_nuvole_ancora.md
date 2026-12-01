# WB-114 · L'Acheronte: tre nuvole, l'ancora e l'acqua davanti

- **Stato:** APPROVATA (Claude, 1 dic: Sergio ha approvato la direzione sullo schizzo, «ottima l'ancora [...] la direzione è corretta»)
- **Data:** 2026-12-01
- **Ramo della scheda:** `claude/project-thread-gla240` (eseguila da questo ramo: `git fetch origin claude/project-thread-gla240`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-114`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-114` senza chiedere conferma (il repository è privato).

## Obiettivo

Nella mappa di Caronte (l'Acheronte, livello 6 del Limbo) si deve capire a colpo d'occhio che in
alto c'è il cielo e in basso il mare, così quando la mappa si capovolge si legge cosa succede
(Sergio, 1 dic). I tre blocchi di pietra attaccati al bordo in alto diventano **nuvole**, con la
**stessa impronta** dei blocchi (gli spazi fra loro restano quelli della mappa: «mantieni meglio lo
spazio tra di loro più o meno com'era»), bombe grandi e naturali, disegnate anche dentro. Il
pilastro a T in mezzo diventa un'**ancora gigante di ferro** che trafigge la nuvola di mezzo, con la
stessa forma del pilastro. In basso l'acqua passa **davanti** alla base di tutti i blocchi, da un
bordo all'altro (anche nel Limbo normale).

Lo schizzo approvato (R5, R6) dice solo la direzione: le forme vere le disegna Codex.

## Come si usano le sagome

Ogni nuvola e l'ancora hanno la loro sagoma (R1-R4): il blocco della mappa in bianco su magenta,
ingrandito. **Il disegno deve coprire la sagoma bianca e restarci quasi dentro**: le bombe del bordo
possono uscire al massimo di poco (circa un ventesimo dell'altezza della sagoma) e possono anche
rientrare un po'. Le nuvole toccano il bordo alto dell'immagine come la sagoma. I piccoli quadratini
che sporgono dalle sagome delle nuvole sono borchie d'acciaio della mappa: ignorali, la nuvola li
copre con una bomba normale. Claude rimette ogni disegno al suo posto nella mappa e ne ricava la
hitbox, quindi la forma che disegni è quella su cui si cammina.

## Cosa teniamo e cosa scartiamo

| Teniamo | Perché |
|---|---|
| L'impronta esatta dei blocchi (R1-R4) | la mappa è bella così e gli spazi fra i blocchi contano per il gioco |
| Nuvole da fumetto: contorno d'inchiostro spesso, bombe grandi rotonde, poche bombe interne disegnate con un'ombra netta sotto ognuna | Sergio: «molto più naturali [...] le bombature più grandi», «disegnate anche al centro» |
| L'ancora di ferro scuro, un po' arrugginita, con le marre che salgono ai lati e la punta sotto | è il segno di Caronte e ha la forma del pilastro |
| Lo stile della mappa (R7): colori piatti, contorno scuro, nessun tratteggio | va dentro la mappa dipinta |

| Scartiamo | Perché |
|---|---|
| Nuvole staccate, spostate o più grandi dei blocchi | Sergio le ha bocciate: cambiavano la mappa |
| Bombe piccole e tutte uguali (a bollicine) | sembrano schiuma |
| Sfumature, bagliori, nuvole morbide sfocate | lo stile è a colori piatti |
| Catena, anello e scritte sull'ancora fuori dalla sagoma | l'ancora è la piattaforma: deve restare nella sua forma |

## La tavolozza

| Parte | Colore | Ombra |
|---|---|---|
| contorno | `#1E2623` | |
| nuvola | `#E2E7E0` | `#C4CDC7`, ombra più scura `#9EABA6` |
| ferro dell'ancora | `#4E5654` | `#343A39` |
| ruggine | `#965C34` | |
| acqua | `#34545A` | `#2C484F` |
| cresta e schiuma dell'acqua | `#A9C6CC` | `#78A0A6` |
| sfondo | magenta `#FF00FF` | |

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-114/riferimenti/R_sagoma_nuvola_1.png` | la sagoma della nuvola di sinistra |
| R2 | `art/WB-114/riferimenti/R_sagoma_nuvola_2.png` | la sagoma della nuvola di mezzo (solo la parte larga in alto) |
| R3 | `art/WB-114/riferimenti/R_sagoma_nuvola_3.png` | la sagoma della nuvola di destra |
| R4 | `art/WB-114/riferimenti/R_sagoma_ancora.png` | la sagoma dell'ancora (il gambo e la traversa del pilastro a T) |
| R5 | `art/WB-114/riferimenti/R_schizzo_mappa.jpg` | lo schizzo approvato, tutta la mappa: solo la direzione |
| R6 | `art/WB-114/riferimenti/R_schizzo_ancora.jpg` | lo schizzo dell'ancora sotto la nuvola: solo la direzione |
| R7 | `art/WB-114/riferimenti/R_mappa_acheronte.png` | la mappa dipinta di oggi: lo stile |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allega i riferimenti nell'ordine scritto: il primo è
"image 1", il secondo "image 2" e così via. Sfondo magenta pieno `#FF00FF` (eccezione ad
`AGENTS.md`), perché lo usa lo strumento di taglio. Tutte le immagini 1536×1024, come le sagome.

| Nome file | Riferimenti | Varianti |
|---|---|---|
| `1_nuvola_1` | R1, R5, R7 | 2 |
| `2_nuvola_2` | R2, R5, R7 | 2 |
| `3_nuvola_3` | R3, R5, R7 | 2 |
| `4_ancora` | R4, R6, R7 | 2 |
| `5_acqua` | R5, R7 | 2 |

### `1_nuvola_1`, `2_nuvola_2`, `3_nuvola_3` (lo stesso prompt, cambia solo la sagoma allegata)

```
Image 1 is a SHAPE GUIDE: a white silhouette on a flat magenta #FF00FF background. Image 2 is a rough sketch of the level, only to show the idea: at the top of the map, stone blocks turned into clouds. Image 3 is the painted map of our game: copy its rendering (flat colors, thick dark outline, no texture).

Draw ONE big cartoon CLOUD that fills the white silhouette of image 1 exactly, on the same 1536x1024 canvas, in the same place and at the same size. The cloud must COVER the whole white silhouette and stay almost inside it: its puffy edge may bulge out of the silhouette only a little (about one twentieth of the silhouette's height) and may also go a little inside it. It touches the top edge of the picture exactly where the silhouette does. Ignore the small square notches sticking out of the silhouette: cover them with a normal puff.

The cloud is natural and generous: its edge is made of BIG round puffs of different sizes (not small bubbles, not all the same), and inside the cloud a few more big puffs are drawn, each with a hard-edged darker crescent of shadow on its lower side, so the cloud has volume. The lower edge of the cloud is the most bulging part.

Rendering rules, very strict, because this cloud will be cut out and placed in the map:
- FLAT COLORS ONLY: cloud #E2E7E0, its shadows #C4CDC7 and the darkest shadow #9EABA6, each a hard-edged shape. No gradients, no soft shading, no blur, no glow, no texture, no hatching.
- Thick, clean, closed dark #1E2623 outline around the whole cloud, thinner #1E2623 lines only for a few inner puff edges.
- Background: flat pure magenta #FF00FF everywhere outside the cloud, with no halo. Nothing else in the picture: no sky, no stars, no rain, no faces.
- No text, numbers, labels, arrows or signatures. Landscape 3:2, 1536x1024.
```

### `4_ancora`

```
Image 1 is a SHAPE GUIDE: a white T-shaped silhouette on a flat magenta #FF00FF background. Image 2 is a rough sketch showing the idea: a giant iron ANCHOR hanging from a cloud, its shank going up into the cloud. Image 3 is the painted map of our game: copy its rendering (flat colors, thick dark outline, no texture).

Draw ONE giant cartoon iron SHIP ANCHOR that fills the white T silhouette of image 1, on the same 1536x1024 canvas, in the same place and at the same size, hanging straight down: the vertical SHANK fills the vertical bar of the T (its top end is cut flat at the top edge of the silhouette, as if it went up into a cloud), and the curved ARMS fill the horizontal bar of the T, with the two pointed flukes at the ends turning a little upwards and a short pointed crown under the middle. The anchor covers the whole white silhouette and stays inside it, except the fluke tips, which may stick out upwards a little. No ring, no chain, no rope.

It is old dark iron with a few rust streaks and some round rivets.

Rendering rules, very strict, because this anchor will be cut out and placed in the map:
- FLAT COLORS ONLY: iron #4E5654, iron shadow #343A39 (one hard-edged shadow shape per part), rust #965C34 in a few thin streaks. No gradients, no soft shading, no glow, no texture, no hatching.
- Thick, clean, closed dark #1E2623 outline around the whole anchor, thinner #1E2623 lines only for inner details (rivets, the joint of shank and arms).
- Background: flat pure magenta #FF00FF everywhere outside the anchor, with no halo. Nothing else in the picture.
- No text, numbers, labels, arrows or signatures. Landscape 3:2, 1536x1024.
```

### `5_acqua`

```
Image 1 is a rough sketch of a level of our game: at the bottom, a dark teal river in front of the stone blocks, from one side of the map to the other. Image 2 is the painted map of our game: copy its rendering (flat colors, thick dark outline, no texture).

Draw a STRIP OF RIVER WATER, seen from the side, that fills the whole width of a 1536x1024 canvas and is about 300 pixels tall, placed at the bottom of the canvas. The top edge is a gentle wavy line with a light crest, the body is dark teal with a few short horizontal streaks of foam and one hard-edged darker band lower down. The strip must TILE seamlessly from left to right: the wave and the streaks at the left edge continue exactly at the right edge.

Rendering rules, very strict:
- FLAT COLORS ONLY: water #34545A, deeper band #2C484F, crest and foam #A9C6CC, darker foam #78A0A6. No gradients, no soft shading, no glow, no reflections, no texture.
- A thin dark #1E2623 line only along the top of the crest.
- Background: flat pure magenta #FF00FF above the water, with no halo. Nothing else in the picture: no boat, no rocks, no fish.
- No text, numbers, labels, arrows or signatures. Landscape 3:2, 1536x1024.
```

## Criteri di accettazione

- [ ] ogni nuvola copre la sua sagoma e ne esce al massimo di poco; tocca il bordo alto come la sagoma
- [ ] bombe grandi e diverse, alcune disegnate dentro con l'ombra netta; niente bollicine tutte uguali
- [ ] l'ancora riempie la T: gambo tagliato in alto, braccia curve con le marre in su, punta sotto; niente anello né catena
- [ ] l'acqua si ripete senza giunta da sinistra a destra
- [ ] solo colori piatti della tavolozza, contorno `#1E2623`, sfondo magenta pieno senza aloni
- [ ] nessuna scritta, numero o firma

## Dopo le immagini (lo fa Claude)

1. Ritaglio dal magenta e rimpicciolimento alla misura della sagoma (scala scritta sotto), al posto
   giusto nella mappa: nuvola 1 a (177, 0) larga 546, nuvola 2 a (837, 0) larga 486, nuvola 3 a
   (1422, 0) larga 681, ancora a (957, 108) larga 309, nelle coordinate del dipinto 2280×1080.
2. La maschera del terreno dell'Acheronte (`tools/grafica/mappe/acheronte.png`) presa dai disegni:
   la hitbox segue le bombe. Mappa dipinta, cartolina e miniature rifatte.
3. L'acqua davanti ai blocchi in battaglia, ripetuta per tutta la larghezza, anche nel Limbo.
4. Simulazione e foto per Sergio, dritta e capovolta.

---

## Decisione

Approvata da Claude, 2026-12-01: Sergio ha approvato l'ancora e la direzione delle nuvole sullo
schizzo (https://claude.ai/artifact/Me5nkfMYhJJNoqzYnLRUZY). Scelte di Claude: una immagine per
nuvola sulla sua sagoma, così la forma resta quella della mappa; le borchie dentro le nuvole spariscono
(niente leve sulle nuvole), quelle dell'ancora restano; l'acqua come striscia ripetibile.

## Consegna di Codex

- `1_nuvola_1_1.png` e `1_nuvola_1_2.png`, con i relativi `.txt`. Nuvola sinistra: circa 15% e 13% di area oltre R1, rispetto all’area della sagoma.
- `2_nuvola_2_1.png` e `2_nuvola_2_2.png`, con i relativi `.txt`. Nuvola centrale: circa 34% e 22% di area oltre R2. È quella che si discosta di più dal profilo, soprattutto in basso.
- `3_nuvola_3_1.png` e `3_nuvola_3_2.png`, con i relativi `.txt`. Nuvola destra: circa 19% e 13% di area oltre R3, soprattutto lungo il bordo inferiore.
- `4_ancora_1.png` e `4_ancora_2.png`, con i relativi `.txt`. Ancora: gambo piatto, marre verso l’alto, punta, rivetti e ruggine. Senza anello né catena. In entrambe circa il 12% della T resta scoperto; le marre e la punta escono dalla sagoma.
- `5_acqua_1.png` e `5_acqua_2.png`, con i relativi `.txt`. Acqua: strisce a tutta larghezza con cresta chiara, schiuma e fascia più scura. La cresta inizia alla stessa altezza nella prima variante e con 1 px di scarto nella seconda. I pixel dei due bordi differiscono in entrambe, quindi il raccordo non è esatto.

Dieci PNG da 1536×1024 in `art/WB-114/`. Tre tentativi ImageGen per variante, sempre con il prompt originale e i riferimenti in ordine. Ho tenuto le versioni con il miglior confronto di sagoma o di raccordo per ciascuna variante. Il confronto usa una maschera ricavata dal magenta, quindi le percentuali sono indicative.

Tutte le nuvole toccano il bordo alto e hanno bombature grandi anche all’interno. Nessuna scritta o firma visibile. Il magenta e i colori interni presentano lievi variazioni rispetto alla tavolozza prescritta. Scontorno, hitbox e resa in mappa da verificare.

## Resoconto di Claude
