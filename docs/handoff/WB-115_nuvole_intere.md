# WB-115 · Le nuvole del Limbo intere, con le bombe anche sopra

- **Stato:** APPROVATA (Claude, 1 dic: richiesta di Sergio, reversibile)
- **Data:** 2026-12-01
- **Ramo della scheda:** `claude/project-thread-gla240` (eseguila da questo ramo: `git fetch origin claude/project-thread-gla240`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-115`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-115` senza chiedere conferma (il repository è privato).

## Obiettivo

Le tre nuvole di WB-114 (variante 1) sono nel Limbo e nell'Acheronte, ma sono piatte sopra, tagliate
dal bordo della mappa. Sergio (1 dic): «le nuvole devono avere tutto il contorno, perché quelle sono
calpestabili anche dal loro lato "in alto", quindi non devono essere piatte sopra, ma ancora con
bolle». Si ridisegnano le stesse tre nuvole, uguali, ma intere: il contorno a bombe chiuso tutto
intorno, anche sopra. Il resto della mappa (ancora, acqua) non cambia.

## Cosa teniamo e cosa scartiamo

| Teniamo | Perché |
|---|---|
| Le tre nuvole di R1-R3: larghezza, bombe di sotto, bombe interne, colori, contorno | Sergio le ha scelte (variante 1) e la hitbox di sotto è già giusta |
| Lo stile della mappa (R4): colori piatti, contorno scuro | vanno dentro la mappa dipinta |

| Scartiamo | Perché |
|---|---|
| Il lato di sopra dritto, tagliato | sopra ci si cammina: deve essere a bombe come sotto |
| Nuvole più larghe, più strette o di altra forma | gli spazi fra le nuvole contano per il gioco |
| Sfumature, bagliori, bombe piccole a bollicine | lo stile è a colori piatti, bombe grandi |

## La tavolozza (quella di WB-114)

| Parte | Colore | Ombra |
|---|---|---|
| contorno | `#1E2623` | |
| nuvola | `#E2E7E0` | `#C4CDC7`, ombra più scura `#9EABA6` |
| sfondo | magenta `#FF00FF` | |

## Riferimenti da allegare

| Nome | File | Cosa mostra |
|---|---|---|
| R1 | `art/WB-115/riferimenti/R_nuvola_1.png` | la nuvola di sinistra di oggi |
| R2 | `art/WB-115/riferimenti/R_nuvola_2.png` | la nuvola di mezzo di oggi |
| R3 | `art/WB-115/riferimenti/R_nuvola_3.png` | la nuvola di destra di oggi |
| R4 | `art/WB-115/riferimenti/R_mappa_limbo.png` | la mappa nel gioco, per lo stile |

## Immagini da generare

| File | Riferimenti | Varianti |
|---|---|---|
| `1_nuvola_1` | R1, R4 | 2 |
| `2_nuvola_2` | R2, R4 | 2 |
| `3_nuvola_3` | R3, R4 | 2 |

### `1_nuvola_1`, `2_nuvola_2`, `3_nuvola_3` (lo stesso prompt, cambia solo la nuvola allegata)

```
Image 1 is a cartoon CLOUD of our game on a flat magenta #FF00FF background. Its top edge is cut straight: that is wrong, because players walk on top of this cloud too. Image 2 is the game map where this cloud hangs at the top, only to show the style.

Redraw the SAME cloud of image 1, on a 1536x1024 canvas, at the same size and in the same place, keeping EXACTLY its width, its lower edge with its big round puffs, its inner puffs, its colors and its outline. The only change: the cloud is now COMPLETE, with a closed puffy outline all around. Where image 1 has the straight cut on top, draw BIG round puffs of different sizes, like the ones of the lower edge but a little flatter, so the top of the cloud is bumpy and walkable. The new top puffs stay inside the canvas, with a clear margin of magenta above them. The cloud may become a little taller, but no wider.

Rendering rules, very strict, because this cloud will be cut out and placed in the map:
- FLAT COLORS ONLY: cloud #E2E7E0, its shadows #C4CDC7 and the darkest shadow #9EABA6, each a hard-edged shape. No gradients, no soft shading, no blur, no glow, no texture, no hatching.
- Thick, clean, closed dark #1E2623 outline around the whole cloud, also along the new top; thinner #1E2623 lines only for a few inner puff edges.
- Background: flat pure magenta #FF00FF everywhere outside the cloud, with no halo. Nothing else in the picture: no sky, no anchor, no stars, no faces.
- No text, numbers, labels, arrows or signatures. Landscape 3:2, 1536x1024.
```

## Criteri di accettazione

- [ ] è la stessa nuvola di R1-R3: stessa larghezza, stesse bombe di sotto
- [ ] contorno chiuso tutto intorno, sopra a bombe grandi, con margine magenta sopra
- [ ] solo colori piatti della tavolozza, niente aloni sul magenta
- [ ] nessuna scritta, numero o firma

## Dopo le immagini (lo fa Claude)

Ritaglio dal magenta in `art/WB-114/scelti/` al posto delle nuvole di oggi, posizione in
`tools/grafica/limbo_nuvole.py` (le bombe di sopra dentro la griglia del terreno: le nuvole scendono di
quanto serve), dipinti, maschera e `mapdata.lua` rifatti, foto delle mappe dritte e capovolte.

---

## Decisione

Approvata da Claude, 2026-12-01: è la richiesta di Sergio, si rifanno solo le nuvole, reversibile.

## Consegna di Codex

- `1_nuvola_1_1.png` e `1_nuvola_1_1.txt`. Un tentativo. Larghezza 1397 px (riferimento 1400 px), margine superiore 48 px, scarto medio del bordo inferiore 0.4 px. Sfondo campionato #F316F3.
- `1_nuvola_1_2.png` e `1_nuvola_1_2.txt`. Un tentativo. Larghezza 1395 px (riferimento 1400 px), margine superiore 56 px, scarto medio del bordo inferiore 0.7 px. Sfondo campionato #F311F3.
- `2_nuvola_2_1.png` e `2_nuvola_2_1.txt`. Un tentativo. Larghezza 1400 px (riferimento 1400 px), margine superiore 34 px, scarto medio del bordo inferiore 0.2 px. Sfondo campionato #F30FF2.
- `2_nuvola_2_2.png` e `2_nuvola_2_2.txt`. Un tentativo. Larghezza 1401 px (riferimento 1400 px), margine superiore 30 px, scarto medio del bordo inferiore 0.2 px. Sfondo campionato #F311F3.
- `3_nuvola_3_1.png` e `3_nuvola_3_1.txt`. Un tentativo. Larghezza 1399 px (riferimento 1399 px), margine superiore 53 px, scarto medio del bordo inferiore 0.7 px. Sfondo campionato #F10FF1.
- `3_nuvola_3_2.png` e `3_nuvola_3_2.txt`. Un tentativo. Larghezza 1400 px (riferimento 1399 px), margine superiore 44 px, scarto medio del bordo inferiore 0.8 px. Sfondo campionato #F311F2.

Sei PNG da 1536 x 1024, con prompt originale e riferimenti in ordine. Controllo visivo: contorni chiusi, bombature grandi anche sopra, bordo inferiore simile al riferimento, nessuna scritta o elemento estraneo. Le misure sono stime da una maschera ricavata dal magenta. Lo sfondo e i colori interni non coincidono esattamente con la tavolozza prescritta. Scontorno, hitbox e resa in mappa da verificare.

## Resoconto di Claude

1 dic: presa la variante 1 di tutte e tre (le più vicine alle nuvole scelte in WB-114), ritagliate in
`art/WB-115/scelti/` al posto di quelle piatte di WB-114 (tolte). Le nuvole intere sono più alte: stanno
3 sotto il bordo della mappa, così le bombe di sopra sono dentro la griglia del terreno, e scendono di
circa 30 (la larghezza resta la stessa). Per questo la borchia sul fusto dell'ancora scende a y 870, i
due sigilli dei Sette muri sotto le nuvole scendono (805, 870 e 1435, 850) e i loro tiri nel test
cambiano (118° forza 17, 151° forza 33). Sotto la nuvola di destra la trave resta con 63 di spazio (un
diavoletto è alto 46).
