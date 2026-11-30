# WB-105 · Il Limbo: l'anello che pulsa attorno ai sigilli

- **Stato:** APPROVATA
- **Data:** 2026-11-30
- **Ramo della scheda:** `claude/project-thread-gla240` (Codex la esegue da qui: `git fetch origin claude/project-thread-gla240`, non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-105`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-105` senza chiedere conferma (il repository è privato).

## Obiettivo

Nel livello 3 del Limbo, «I sette muri», i sigilli (WB-103) devono saltare all'occhio come bersagli: Sergio
vuole un **cerchietto che pulsa** attorno a ognuno. Il gioco fa pulsare da solo l'anello: lo ingrandisce e
lo fa sparire, poi ricomincia. Quindi serve un disegno solo: **un anello** sottile di brace arancione nello
stile del gioco, vuoto in mezzo. Oggi nel gioco c'è un anello liscio provvisorio (una linea arancione piatta).

Misura nel gioco: circa 55 unità del mondo di diametro, il sigillo ci sta dentro con un po' d'aria. Nel
foglio l'anello va grande **almeno 600 px** (si rimpicciolisce, mai si ingrandisce).

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-105/riferimenti/R1_cassa.png` | la cassa del gioco: lo stile (contorno nero spesso, colori pieni, una luce e un'ombra piatte) |
| R2 | `art/WB-105/riferimenti/R2_sigillo.png` | il sigillo di WB-103: l'anello gli sta attorno, stessi colori di brace |
| R3 | `art/WB-105/riferimenti/R3_livello.jpg` | il livello oggi: quanto sono piccoli i sigilli sulla mappa, non lo stile |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allega i riferimenti nell'ordine scritto: il primo è "image 1", il secondo "image 2", e così via.

| Nome file | Cosa c'è | Riferimenti | Misura | Varianti |
|---|---|---|---|---|
| `anello` | un anello di brace vuoto in mezzo | R1, R2, R3 | 1024×1024 | 2 |

Le varianti si chiamano `anello_1.png` e `anello_2.png`, in `art/WB-105/`. Per ogni foglio Codex scrive un `.txt` con lo stesso nome: cosa ha fatto e cosa non è riuscito a rispettare.

### `anello`

```
Image 1 is a supply crate from our cartoon game: thick slightly irregular black ink outline, flat colors, one flat highlight and one flat shadow, no gradients. Image 2 is a round magic seal from the same game (dark iron ring, black stone, a rune glowing like ember). Image 3 only shows how small the seals are in the game; ignore its drawing style.

Draw ONE object in the style of image 1, on plain green (#00FF00), centered, seen straight from the front: a thin perfectly round RING of ember light that will sit around the seal of image 2 and pulse, to mark it as a target to shoot. The ring band is flat ember orange (#FF8A1F) with one flat lighter stripe along its inner side (#FFE08A) and one flat darker stripe along its outer side (#C43D00), closed by a thick black ink outline on both edges. The band is about 7% of the ring's width, even all around, with four small blunt notches pointing inward at top, bottom, left and right like the marks of a sight. The middle is EMPTY: plain green inside the ring, nothing drawn there. Perfectly round, at least 600 px wide.
Nothing else: no seal inside, no rune, no letters, no numbers, no sparkles, no glow halo or soft light outside or inside the black outline.
```

## Criteri di accettazione

- [ ] un anello solo, rotondo, vuoto in mezzo (verde pieno dentro e fuori: si ritaglia)
- [ ] fascia di brace a colori pieni con contorno nero spesso su tutti e due i bordi, quattro tacche verso l'interno
- [ ] stessa mano e stessi colori del sigillo (R2), nessuna sfumatura, nessun alone, nessuna scritta
- [ ] largo almeno 600 px

---

## Decisione

Approvata da Claude il 30 nov: Sergio ha chiesto il cerchietto che pulsa attorno ai bersagli dei sette muri e
la scheda 104 per Codex (thread «Rifinire i livelli del Limbo», PR #456). Finché il disegno non c'è il gioco usa
l'anello liscio provvisorio (`client/battle/targets.lua`).

## Consegna di Codex

## Resoconto di Claude
