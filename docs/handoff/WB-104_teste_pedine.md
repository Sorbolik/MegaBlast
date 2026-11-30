# WB-104 · Le teste delle pedine: l'apprendista e il Fabbro

- **Stato:** IMPLEMENTATA (30 nov, PR #457). APPROVATA (Sergio, 30 nov 2026: «Falla sta fantomatica scheda 104 che la passo a codex», dopo aver visto le teste ritagliate nel gioco)
- **Data:** 2026-11-30
- **Ramo della scheda:** `claude/project-thread-b3szk0` (Codex la esegue da qui: `git fetch origin claude/project-thread-b3szk0`, non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-104`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-104` senza chiedere conferma (il repository è privato).

## Obiettivo

Sulla mappa dei gironi le pedine diventano **solo le teste** dell'apprendista e del Fabbro (Sergio, 30 nov: «molto più
leggibili, con contorni più grandi, solo le teste»). Stanno sopra la moneta del livello come su un piedistallo e sono
piccole: **circa 58 px (apprendista) e 66 px (Fabbro) di larghezza nel gioco**. Oggi nel gioco c'è una bozza ritagliata
dalle pedine di WB-101 e WB-102 (R6): il mento è tagliato dritto, il contorno è aggiunto dal programma. Servono due teste
disegnate apposta, con un contorno nero molto spesso, che si leggano anche così piccole.

## Cosa teniamo e cosa scartiamo

| Teniamo | Perché |
|---|---|
| Le facce delle pedine approvate (R1, R2): stessi colori, occhi, corna, fiammella, baffi | sono i personaggi della storia |
| Vista di tre quarti, girati un po' a destra | il gioco le specchia quando vanno a sinistra |
| Contorno nero spesso e colori piatti, stile cartone | la bozza piace per questo |

| Scartiamo | Perché |
|---|---|
| Corpo, collo, sciarpa, corazza, base della pedina | Sergio: «solo le teste» |
| Dettagli piccoli, linee sottili, sfumature, luci, ombre portate | a 60 px diventano rumore |
| Espressioni d'azione (bocca aperta, urlo) | è una pedina: calma, sorriso deciso |

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-104/riferimenti/R1_pedina_apprendista.png` | la pedina dell'apprendista approvata (WB-101) |
| R2 | `art/WB-104/riferimenti/R2_pedina_fabbro.png` | la pedina del Fabbro approvata (WB-102) |
| R3 | `art/WB-104/riferimenti/R3_ritratto_apprendista.png` | il ritratto dell'apprendista delle vignette |
| R4 | `art/WB-104/riferimenti/R4_ritratto_fabbro.png` | il ritratto del Fabbro delle vignette |
| R5 | `art/WB-104/riferimenti/R5_bozza_nel_gioco.png` | la bozza nel gioco: grandezza e posto (sulla moneta 1, in basso a sinistra) |
| R6 | `art/WB-104/riferimenti/R6_bozza_teste.png` | la bozza delle due teste: l'inquadratura e lo spessore del contorno che vogliamo, **non** il ritaglio |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allega i riferimenti nell'ordine scritto: il primo è "image 1", il secondo
"image 2", il terzo "image 3". Sfondo verde pieno `#00FF00`.

| Nome file | Riferimenti | Misura | Varianti | Cos'è |
|---|---|---|---|---|
| `testa_apprendista` | R1, R3, R6 | 1024×1024 | 2 | la testa dell'apprendista, circa 58 px nel gioco |
| `testa_fabbro` | R2, R4, R6 | 1024×1024 | 2 | la testa del Fabbro, circa 66 px nel gioco |

### `testa_apprendista`

```
Image 1 is the board-game pawn of the apprentice devil of the game, image 2 is his portrait, image 3 shows the framing
and the outline thickness we want. Draw ONLY THE HEAD of this exact character as a board-game token: the same face as
image 1 and image 2 (round red head, the two small horns the same colour as the skin, the little flame on top of the
skull growing from it, big yellow eyes with black pupils, pointed ears, cream muzzle, calm confident smile). No neck,
no body, no scarf, no base: the head ends with the round chin and the cream muzzle. Front three-quarter view, facing
slightly to the right, like image 1. Bold simple shapes that stay readable when the image is shown only 58 pixels wide:
few inner lines, no small details, flat cartoon colours, no gradients, no shading, no glow, no texture. A very thick
pure black ink outline all around the whole silhouette (horns, ears and flame included), about 4% of the image width,
like a sticker, as in image 3; inner lines in the same black ink, thinner. The head fills about 80% of the image,
centred. Solid pure green #00FF00 background, nothing else in the image, no text.
```

### `testa_fabbro`

```
Image 1 is the board-game pawn of the Smith of the game, image 2 is his portrait, image 3 shows the framing and the
outline thickness we want. Draw ONLY THE HEAD of this exact character as a board-game token: the same face as image 1
and image 2 (red skin, the two big curved brown ridged horns, white bushy eyebrows, stern yellow eyes, big red nose,
the big white curled moustache and the short white beard, pointed ears). No neck, no body, no armour, no furnace, no
hammer, no base: the head ends with the bottom of the beard. Front three-quarter view, facing slightly to the right,
like image 1. Bold simple shapes that stay readable when the image is shown only 66 pixels wide: few inner lines, no
small details, flat cartoon colours, no gradients, no shading, no glow, no texture. A very thick pure black ink outline
all around the whole silhouette (horns and ears included), about 4% of the image width, like a sticker, as in image 3;
inner lines in the same black ink, thinner. The head with its horns fills about 80% of the image, centred. Solid pure
green #00FF00 background, nothing else in the image, no text.
```

## Criteri di accettazione

- [ ] solo la testa: niente collo, sciarpa, corazza o base
- [ ] la stessa faccia delle pedine approvate (R1, R2): colori, corna, fiammella, baffi
- [ ] contorno nero pieno e spesso tutto intorno, come la bozza (R6); dentro, poche linee
- [ ] si capisce chi è anche rimpicciolita a 60 px (Claude la controlla a 58/66 px e a metà)
- [ ] sfondo verde pieno, nessuna scritta, nessuna frangia verde dopo il ritaglio

---

## Decisione

Approvata da Sergio il 30 nov 2026.

## Consegna di Codex

- `art/WB-104/testa_apprendista_1.png` e `testa_apprendista_2.png`, con i rispettivi `.txt`.
- `art/WB-104/testa_fabbro_1.png` e `testa_fabbro_2.png`, con i rispettivi `.txt`.

Un tentativo per immagine con ImageGen, prompt originali e riferimenti nell'ordine indicato. I quattro PNG sono stati ridimensionati in proporzione da 1254×1254 a 1024×1024. Le teste sono intere, con contorno spesso, senza collo, corpo, base o scritte. L'Apprendista conserva corna piccole e fiammella, il Fabbro corna grandi e baffi. Le teste sono riconoscibili in anteprime da 58/66 px e a metà. Le campiture presentano lievi variazioni tonali. Il verde generato differisce da #00FF00. Lo scontorno e la resa sulla moneta del gioco restano da verificare.

## Resoconto di Claude

Usate `testa_apprendista_1` e `testa_fabbro_1`: la seconda dell'apprendista è quasi uguale, la seconda del Fabbro ha la
barba più lunga e si allontana dalla pedina approvata. Tagliate dal verde con `ritaglia` di `tools/grafica/fornace.py`
(nessuna frangia verde, controllate su bianco), rimpicciolite a 116 e 132 px (il doppio di 58 e 66), mai ingrandite,
nell'atlante `tabellone` con le mipmap. `tools/grafica/tabellone.py` ora le prende da qui: il ritaglio della bozza dalle
pedine è tolto. Simulazione `limbo_tabellone.txt` OK, guardate davanti, inclinato e nel salto.
