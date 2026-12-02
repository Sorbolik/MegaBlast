# WB-117 · L'incudine del regalo e la faccia del Limbo senza il guado

- **Stato:** APPROVATA (Claude, 2 dic: scelta B di Sergio sulla pagina delle proposte, reversibile)
- **Data:** 2026-12-02
- **Ramo della scheda:** `claude/project-thread-700w3t` (eseguila da questo ramo: `git fetch origin claude/project-thread-700w3t`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-117`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-117` senza chiedere conferma (il repository è privato).

## Obiettivo

Sul tabellone del Limbo c'è un solo passaggio segreto (dal livello 2 al 4) e sulla sua strada il
regalo del Fabbro (Sergio, 2 dic). Servono due cose:

1. **L'incudine** del regalo: la moneta d'oro del regalo è come quella del custode (R3, moneta
   d'oro con la corona), ma al posto della corona ha un'incudine. Si disegna solo l'emblema, nella
   stessa mano della corona; la moneta la compone il gioco (`tools/grafica/tabellone.py`).
2. **La faccia del Limbo ritoccata**: il guado non c'è più, quindi va tolto il pezzo della strada
   grigia scura che va dal ponticello sul ruscello fino al bordo destro vicino al mare (in rosso in
   R2). Il resto della strada grigia (in blu in R2) resta uguale: è la strada segreta.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-102/limbo_faccia_v4b.png` | la faccia del Limbo di oggi, da ritoccare |
| R2 | `art/WB-117/riferimenti/R2_strada_da_togliere.png` | la stessa faccia, ritagliata: in rosso il pezzo di strada grigia da togliere, in blu quello che resta |
| R3 | `art/WB-117/riferimenti/R3_moneta_custode_corona.png` | la moneta del custode e la sua corona: la mano da seguire per l'incudine |

## Immagini da generare

Ogni prompt è completo e va usato così com'è.

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `incudine` | R3 | 1024×1024 | 2 (`incudine_1`, `incudine_2`) |
| `limbo_faccia_v5` | R1, R2 | 1536×1024 (come R1) | 2 (`limbo_faccia_v5_1`, `limbo_faccia_v5_2`) |

### `incudine`

Allegare R3 («image 1»).

```
We make a 2D comic game set in a cartoon hell. On the map of the first circle each level is a brass coin; the keeper's coin (image 1, left) is gold with a CROWN emblem in the middle (image 1, right, shown big). Draw a new emblem in exactly the same hand to go on a gold coin: a blacksmith's ANVIL, the Smith's gift.

The anvil: classic blacksmith anvil seen from the front, slightly from above: a horn pointing to the left, a flat top face, a narrow waist and a wide foot. One single bold shape, as wide as the crown and a little less tall, filling the same area the crown fills.

Drawing style, very strict (same as the crown in image 1):
- Thick black ink outline, smooth and even, rounded corners, like the crown.
- Body in the same dark plum-grey as the crown (#3B3240) with ONE soft lighter highlight on the upper left of the top face (#7A6E80), like the crown's shine.
- One gold band like the crown's (#F5B800 with a thin darker edge #B87A00): a gold strip along the flat top face of the anvil.
- No gradients except the single highlight, no texture, no sparkles, no hammer, no fire, no text.
- Centred, about 600 px wide, on a flat pure magenta #FF00FF background everywhere, no halo, no shadow on the ground.
```

### `limbo_faccia_v5`

Allegare R1 e R2 («image 1», «image 2»).

```
Image 1 is the painted map of the first circle of hell, seen from above as a tilted oval slice of land. Retouch it and give it back at the same size, with everything identical except one thing.

Remove the DARK GREY road segment marked in RED in image 2: it starts at the small stone bridge over the stream in the middle and runs to the right, under the round green meadow with the seated souls, until the right edge near the sea. Where it was, continue the ground that is around it: the same cracked pale stone pavement with small green grass patches, in the same style, so that nobody can tell a road was there. Keep the small stone bridge on the stream.

Keep exactly as they are: the dark grey road marked in BLUE in image 2 (from the left, under the anvil, to the bridge), the wide sandy main road, the anvil, every tree, ruin, column, soul, the stream, the sea, the oval rim and its black outline, the colours and the line work. Same size as image 1, same framing, same transparent or background pixels outside the oval. No text, no labels, no new objects.
```

## Criteri di accettazione

- [ ] incudine: una sola forma leggibile a 30 px, contorno e colori come la corona, banda d'oro, magenta pulito, nessuna scritta
- [ ] faccia: sparita la strada grigia dal ponticello al mare (in rosso in R2), il resto identico pixel per pixel a occhio; stessa misura di R1
- [ ] nessun difetto visibile nel punto ritoccato (macchie, ripetizioni, bordo dell'ovale rovinato)

---

## Decisione

Sergio, 2 dic: icona del regalo B (moneta d'oro come quella del custode, con l'incudine) e via il
guado; Claude scrive la scheda e la approva (reversibile).

## Consegna di Codex

- `art/WB-117/incudine_1.png` e `incudine_2.png`, con i relativi `.txt`. Un tentativo per variante. Ridimensionate in proporzione e centrate da 1536 × 1024 a 1024 × 1024, con emblemi larghi circa 611 e 598 px. Entrambe leggibili a 30 px, con corno a sinistra e fascia dorata. La prima ha due riflessi. Magenta campionato #F60AF6 e #F60BF6.
- `art/WB-117/limbo_faccia_v5_1.png` e `limbo_faccia_v5_2.png`, con i relativi `.txt`. Un tentativo per variante. Entrambe da 1536 × 1024. Il tratto rosso è sostituito da pietra chiara e chiazze d’erba. Il ponticello e la strada grigia a sinistra restano visibili. Il confronto con R1 mostra piccole variazioni di colore e di tratto anche fuori dal ritocco. A occhio il bordo dell’ovale è integro.

Prompt originali e riferimenti nell’ordine della scheda. Nessuna scritta visibile. Scontorno, composizione della moneta e resa sul tabellone da verificare.

## Resoconto di Claude
