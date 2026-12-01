# WB-106 · Il Limbo: Caronte in battaglia, la barca e il remo

- **Stato:** APPROVATA
- **Data:** 2026-11-30
- **Ramo della scheda:** `claude/project-thread-gla240` (Codex la esegue da qui: `git fetch origin claude/project-thread-gla240`, non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-106`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-106` senza chiedere conferma (il repository è privato).

## Obiettivo

Il custode del Limbo è Caronte (livello 6, «La barca si ribalta», scelto da Sergio il 30 nov). In battaglia sta in piedi
sulla barca in mezzo al fiume e colpisce col remo; se la mappa si capovolge cade dalla barca e resta a terra un turno.
Non è un personaggio animato a pezzi: è un **ritaglio a tre pose** (in piedi, colpo, caduto), con il **remo** a parte
(il gioco lo fa girare attorno alle mani) e la **barca** a parte (il gioco la fa affondare un gradino a giro). Il
personaggio è quello già approvato da Sergio (WB-086, variante 2), ridisegnato nello stile pulito degli oggetti della
battaglia: contorno nero spesso, colori pieni, niente tratteggio né pergamena.

Misure nel gioco, allo zoom più vicino: Caronte alto circa 240 px, la barca lunga circa 520 px, il remo lungo circa 300 px.
Nei fogli ogni pezzo va **più grande** di così (si rimpicciolisce, mai si ingrandisce).

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-106/riferimenti/R1_caronte_approvato.png` | Caronte approvato da Sergio (WB-086): il PERSONAGGIO da copiare (corna, naso, barba, tunica verde con le toppe, moneta al collo, barca, remo). Non lo stile del tratto |
| R2 | `art/WB-106/riferimenti/R2_cassa.png` | la cassa del gioco: lo STILE da usare (contorno nero spesso, colori pieni, una luce e un'ombra piatte) |
| R3 | `art/WB-106/riferimenti/R3_mappa_limbo.jpg` | la mappa del Limbo dipinta dal gioco: i colori del mondo in cui sta |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allega i riferimenti nell'ordine scritto: il primo è "image 1", il secondo "image 2", il terzo "image 3".

| Nome file | Cosa c'è | Riferimenti | Misura | Varianti |
|---|---|---|---|---|
| `caronte_pose` | Caronte in tre pose, senza remo | R1, R2, R3 | 1536×1024 | 2 |
| `barca_e_remo` | la barca vuota e il remo, separati | R1, R2, R3 | 1536×1024 | 2 |

Le varianti si chiamano `caronte_pose_1.png`, `caronte_pose_2.png`, `barca_e_remo_1.png`, `barca_e_remo_2.png`, in
`art/WB-106/`. Per ogni foglio Codex scrive un `.txt` con lo stesso nome: cosa ha fatto e cosa non è riuscito a rispettare.

### `caronte_pose`

```
Image 1 shows Charon, the ferryman, a character of our cartoon game: copy THE CHARACTER exactly (two long curved ram horns swept back, long hooked nose, pointed ears, long thin white beard, grey-green skin, glowing amber eyes, ragged hooded green robe with two stitched tan patches, rope belt, a big bronze coin hanging from a rope around his neck). Do NOT copy its drawing style: no hatching, no engraving lines, no parchment. Image 2 is a supply crate from the same game: draw in THIS style, thick slightly irregular black ink outline, flat colors, one flat highlight and one flat shadow per area, no gradients, no texture. Image 3 is the grey-green ruined castle where he stands, only for the mood of the colors.

Draw the SAME Charon THREE TIMES, full body from horns to the hem of the robe, side by side on plain green (#00FF00), well apart, nothing touching, each figure at least 800 px tall, all seen in the same three-quarter view FACING LEFT. He holds NOTHING: no oar, no stick, no boat, no water, no ground.
1. LEFT, STANDING: upright, a little hunched, both hands closed in front of his chest one above the other as if gripping an invisible vertical pole, stern look.
2. MIDDLE, STRIKING: leaning forward on a bent front leg, both arms stretched forward and down to the left with the hands closed together as at the end of a big swing, robe and beard flying back, angry open mouth.
3. RIGHT, FALLEN: sitting on the ground, legs forward under the robe, leaning back on one hand, the other hand on his head, horns tilted, dazed look with small eyes.
Colors: skin #8E9A86 with shadow #6B7566, robe #2F7A5E with shadow #1F5644, patches #B89A62, horns #9C6B3A, beard #E9E4D8, coin #D98A2B, eyes #FFB703. The robe ends in ragged points and hides the feet. Nothing else: no letters, no numbers, no shadow on the ground, no glow, no drops.
```

### `barca_e_remo`

```
Image 1 shows Charon the ferryman with his boat and his oar: copy THE BOAT (a small dark wooden rowing boat of overlapping planks, with a tall bow that ends in a curl) and THE OAR (a long wooden oar, a rope ring near the top, a broad blade with a chipped notch). Do NOT copy its drawing style: no hatching, no engraving lines, no parchment. Image 2 is a supply crate from the same game: draw in THIS style, thick slightly irregular black ink outline, flat colors, one flat highlight and one flat shadow per area, no gradients, no texture. Image 3 is the grey-green ruined castle of the level, only for the mood of the colors.

Draw TWO SEPARATE OBJECTS on plain green (#00FF00), well apart from each other, nothing touching:
1. TOP: the EMPTY BOAT seen exactly from the side, the curled bow on the LEFT, the low stern on the right, at least 1200 px long and about 330 px tall at the bow. The whole hull is drawn down to the keel (the game hides the part under water). Dark wood #4A3A33 with highlight #6E5A4E and shadow #2B211D, a few planks and nail heads, a rim along the top edge. Nobody inside, no water, no drips, no oar.
2. BOTTOM: the OAR alone, lying perfectly horizontal, the handle on the RIGHT and the blade on the LEFT, at least 1100 px long. Wood #9C6B3A with highlight #C08A52 and shadow #6E4826, the rope ring #D9B36A near the blade, the blade broad with one chipped notch.
Nothing else: no figure, no hands, no letters, no numbers, no shadow on the ground, no glow.
```

## Criteri di accettazione

- [ ] `caronte_pose`: tre figure intere separate sul verde, lo stesso personaggio di R1 (corna, naso, barba, tunica con le toppe, moneta), tutte girate a sinistra, nessuna tiene il remo
- [ ] in piedi le mani sono chiuse una sopra l'altra davanti al petto; nel colpo sono unite in avanti in basso; caduto è seduto a terra
- [ ] `barca_e_remo`: barca vuota di lato con la prua a ricciolo a sinistra, intera fino alla chiglia; remo orizzontale con la pala a sinistra
- [ ] stile della cassa (R2): contorno nero spesso, colori pieni, niente tratteggio, niente pergamena
- [ ] nessuna scritta, nessun alone, nessuna goccia, fondo verde pieno (si ritaglia)

---

## Decisione

Approvata da Claude il 30 nov: Sergio ha scelto la proposta «La barca si ribalta» («per Caronte mi fido della tua
proposta») e il personaggio è quello che ha già approvato in WB-086. Scelto da Claude: Caronte in battaglia è un
ritaglio a tre pose e non un personaggio a pezzi sullo stampino (non deve camminare né saltare: sta sulla barca).

## Consegna di Codex

- `art/WB-106/caronte_pose_1.png` e `caronte_pose_2.png`, con i rispettivi `.txt`.
- `art/WB-106/barca_e_remo_1.png` e `barca_e_remo_2.png`, con i rispettivi `.txt`.

Quattro PNG da 1536×1024 con i prompt originali e R1, R2, R3 in ordine. Tre tentativi per ciascun foglio, selezionato il primo. Ho ridotto i soli margini verdi laterali e ridimensionato in proporzione.

Controllati separazione, assenza di scritte, tre pose rivolte a sinistra a mani vuote, barca intera con prua a ricciolo e remo con pala a sinistra. Le pose misurano circa 454–743 px di altezza, sopra i 240 px previsti in gioco ma sotto gli 800 px del prompt. Le barche misurano circa 1282–1333 px e i remi circa 1503 px, sopra i rispettivi minimi del prompt. Il verde si discosta da #00FF00. L'allineamento del remo alle mani e la resa in battaglia restano da verificare.

## Resoconto di Claude

Claude, 1 dic. Le quattro immagini sono buone: contorno, colori e personaggio come R1, nessuna frangia verde dopo il ritaglio. Scelti `caronte_pose_2` (le tre pose più uguali fra loro) e `barca_e_remo_2` (borchie più regolari). Ritagliati con `tools/grafica/caronte.py` in `client/assets/fx/caronte_*.png` (Caronte alto 70 nel mondo, barca 150, remo 96, più la testa per l'ordine dei turni). Il remo in piedi si tiene come un bastone dietro di lui (i pugni disegnati sopra lo tengono), nel colpo sta davanti. Simulazione: scenario `tools/simula/scenari/limbo_caronte.txt`.

