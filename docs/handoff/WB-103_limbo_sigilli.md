# WB-103 · Il Limbo: i sette sigilli del livello 3

- **Stato:** IMPLEMENTATA
- **Data:** 2026-11-29
- **Ramo della scheda:** `claude/project-thread-gla240` (Codex la esegue da qui: `git fetch origin claude/project-thread-gla240`, non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-103`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-103` senza chiedere conferma (il repository è privato).

## Obiettivo

Il livello 3 del Limbo, «I sette muri», è un rompicapo. Stai fermo col Lanciarune e devi rompere sette **sigilli** appesi
vicino alle mura del castello, girando il mondo con la leva. Oggi nel gioco i sigilli sono una runa provvisoria con un
bagliore (R4). Serve il disegno vero: un **sigillo intatto** e i **due pezzi** in cui si spacca quando lo colpisci (il
gioco li fa volare via).

Il sigillo deve leggersi subito come **bersaglio da colpire**. Non deve sembrare una borchia d'acciaio della leva (quadrata, R3)
né il pomo d'oro della leva: va **rotondo**, di ferro scuro, con dentro una runa che arde di brace arancione. Il gioco lo
gira col mondo, quindi va disegnato una volta sola, dritto.

Misura nel gioco: 40 unità del mondo, allo zoom più vicino circa 130 px. Nel foglio ogni pezzo va grande **almeno 400 px**
(si rimpicciolisce, mai si ingrandisce).

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-103/riferimenti/R1_cassa.png` | la cassa del gioco: lo stile degli oggetti del mondo (contorno nero spesso, colori pieni, una luce e un'ombra piatte) |
| R2 | `art/WB-103/riferimenti/R2_mappa_limbo.jpg` | la mappa del Limbo: il ferro grigio-verde delle mura e i colori del girone |
| R3 | `art/WB-103/riferimenti/R3_leva_piastra.png` | la piastra della leva (WB-099): la stessa mano e lo stesso ferro, ma il sigillo NON deve somigliarle |
| R4 | `art/WB-103/riferimenti/R4_sigilli_segnaposto.jpg` | il livello oggi con i sigilli provvisori (le rune arancioni piccole): dove stanno e quanto sono grandi, non lo stile |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allega i riferimenti nell'ordine scritto: il primo è "image 1", il secondo "image 2", e così via.

| Nome file | Cosa c'è | Riferimenti | Misura | Varianti |
|---|---|---|---|---|
| `sigillo` | il sigillo intatto e i suoi due pezzi rotti, separati | R1, R2, R3, R4 | 1536×1024 | 2 |

Le varianti si chiamano `sigillo_1.png` e `sigillo_2.png`, in `art/WB-103/`. Per ogni foglio Codex scrive un `.txt` con lo stesso nome: cosa ha fatto e cosa non è riuscito a rispettare.

### `sigillo`

```
Image 1 is a supply crate from our cartoon game: thick slightly irregular black ink outline, flat colors, one flat highlight and one flat shadow, no gradients. Image 2 is a map of the same game (the Limbo, a ruined grey-green castle): its dark iron and grey-green stone. Image 3 is the steel plate of the lever in that map: same hand, but the seal must NOT look like it (that one is square, light steel, with rivets). Image 4 only shows the game with small orange placeholder runes where the seals hang, to show their role (targets to shoot); ignore its drawing style.

Draw THREE SEPARATE OBJECTS in the style of image 1, on plain green (#00FF00), well apart from each other, seen straight from the front, nothing touching:
1. LEFT: a round magic SEAL, a target to shoot: a thick ring of dark forged iron (#3A3F3B, highlight #6E7A72, shadow #1C1F1D) with six small blunt teeth around its outer edge like a cog, and inside it a flat disc of black stone (#1E1A1A) where one simple carved RUNE glows like molten ember (core #FFE08A, ember #FF8A1F, edge #C43D00). The rune is a bold simple sign, a vertical stroke crossed by two short slanted strokes, readable even very small. A thin ring of ember light (#FF8A1F) runs just inside the iron ring. Perfectly round, at least 450 px wide.
2. MIDDLE: the SAME seal broken in two: the LEFT HALF alone, split by a jagged crack going top to bottom through the rune, the broken rune strokes on the crack edge glowing brighter, at least 220 px wide.
3. RIGHT: the RIGHT HALF alone, its jagged edge matching the left half exactly, at least 220 px wide.
Nothing else: no wall, no chain, no floor, no letters, no numbers, no shadow on the ground, no glow halo outside the black outline, no sparkles.
```

## Criteri di accettazione

- [ ] tre oggetti separati sul verde, nessuno che si tocca: il sigillo intatto e le due metà
- [ ] il sigillo è rotondo, di ferro scuro coi denti, con la runa di brace che si legge anche piccola
- [ ] non somiglia alla piastra della leva (R3) né al suo pomo d'oro
- [ ] le due metà combaciano lungo la crepa e insieme fanno il sigillo intatto
- [ ] contorno nero spesso, colori pieni, nessuna scritta, nessun alone fuori dal contorno, fondo verde pieno (si ritaglia)

---

## Decisione

Approvata da Claude il 29 nov: Sergio ha chiesto il livello 3 coi sette bersagli (thread «Rifinire i livelli del Limbo»,
PR #456) e ha chiesto la scheda per Codex. Finché le immagini non ci sono il gioco usa la runa provvisoria
(`client/battle/targets.lua`).

## Consegna di Codex

- `art/WB-103/sigillo_1.png` e relativo `.txt` — due tentativi, selezionato il secondo.
- `art/WB-103/sigillo_2.png` e relativo `.txt` — due tentativi, selezionato il primo.

Prompt originale con ImageGen e riferimenti R1, R2, R3, R4 in ordine. Entrambi i fogli sono stati ridimensionati in proporzione e centrati su tela verde da 1536×1024. Controllati tre elementi interi e separati per foglio, sei denti sul sigillo intatto, rune di brace e assenza di scritte o bagliori esterni. Gli ingombri orizzontali sono circa 528/314/286 px e 527/354/326 px, sopra i rispettivi minimi del prompt (450/220/220 px). Entrambe le metà restano sotto i 400 px menzionati nell'obiettivo generale.

Le metà suggeriscono la stessa frattura, con profili e terminali della runa che non combaciano esattamente. Il verde si discosta da #00FF00. Scontorno e resa in gioco restano da verificare.

## Resoconto di Claude

Scelto il foglio 2: la runa è quella chiesta (un'asta tagliata da due tratti obliqui), nel foglio 1 i
tratti stanno da una parte sola e sembra una F. Tutti e due puliti, nessun difetto visibile; le due
metà non combaciano perfette lungo la crepa (lo dice anche Codex), ma nel gioco volano via subito e
non si vede. `tools/grafica/sigilli.py` ritaglia dal verde senza aloni (lo stesso taglio della leva)
e scrive `client/assets/fx/sigillo.png` (141 × 152: 44 unità del mondo a 3,2 pixel per unità),
`sigillo_sx.png` e `sigillo_dx.png` nella stessa scala: nessun pezzo ingrandito. Nel gioco
(`client/battle/targets.lua`) il sigillo respira appena e gira col mondo; rotto, si spacca e le due
metà volano ai lati girando, cadono e spariscono, sotto lo scoppio di `RM.seal`. Tolti la runa e il
bagliore provvisori. Verificato nel simulatore (scenario `limbo_livello3.txt`, foto da vicino nei
file del progetto, `limbo_livelli/livello3_sigillo_codex.jpg`); non verificato sul telefono.
