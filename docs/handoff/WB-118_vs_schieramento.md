# WB-118 · Il VS dello schieramento

- **Stato:** APPROVATA (Sergio ha scelto lo sfondo B, «VS acceso in mezzo», 2 dic; la scheda la approva Claude: è reversibile)
- **Data:** 2026-12-02
- **Ramo della scheda:** `claude/project-thread-xbo41a` (eseguila da questo ramo: `git fetch origin claude/project-thread-xbo41a`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-118`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-118` senza chiedere conferma (il repository è privato).

## Obiettivo

Prima di ogni partita le due squadre stanno una di fronte all'altra su uno sfondo piatto diviso in
obliquo (rosso scuro a sinistra, blu scuro a destra). In mezzo serve un **VS** disegnato, non
scritto col font: la V di brace (la squadra rossa, il fuoco) e la S di ghiaccio (la squadra blu),
nello stile a china del gioco. Va anche piccolo (60 px di altezza) fra le facce in alto nella scelta
delle armi. Fino a quando non c'è, il gioco scrive «VS» col font.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-118/riferimenti/R1_schieramento_bozza.jpg` | la bozza approvata: dove va il VS e quanto è grande (il VS lì è il font, da NON copiare) |
| R2 | `art/WB-118/riferimenti/R2_icone_del_gioco.jpg` | icone del gioco disegnate da Codex: la mano da seguire (china, due toni, brace) |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allegare R1 e R2 in quest'ordine («image 1», «image 2»).

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `vs` | R1, R2 | 1536×1024 | 2 (`vs_1`, `vs_2`) |

### `vs`

```
We make a 2D comic game set in a cartoon hell: little devils fight two against two. Before every match the two teams face each other on a flat dark background split diagonally: dark red on the left (the red team, fire), dark blue on the right (the blue team, ice). Image 1 shows the screen: the yellow-and-blue "VS" in the middle is only a placeholder written with a font. Draw the real one.

Draw the two letters "VS" as one hand-lettered comic emblem, big and centred on a fully transparent background, nothing else in the picture:
- The "V" is made of glowing forge fire: molten gold core (#FFD24A), orange (#FFB703) and ember (#F26419) toward its edges, with three or four short flame tongues licking up from its two top tips.
- The "S" is made of cracked ice: pale ice (#CAF0F8) core, bright blue (#38B6FF) and deep blue (#1A5FB0) toward its edges, with two or three small sharp icicles hanging from its lower curve and a few crack lines.
- The two letters lean forward together (about 8 degrees, the same slant as the diagonal split), the V slightly in front, overlapping the S by a little, as if clashing; a small burst of sparks and ice chips where they touch.
- Chunky, heavy, slightly irregular letter shapes, like a fighting-game title, never a typeface.

Drawing style, very strict (same hand as image 2):
- Thick black ink outline around the whole emblem, thinner inner lines, slightly wobbly like a brush.
- Each colour area is flat, with ONE hard-edged darker shadow shape on the lower right and at most one small hard-edged highlight on the upper left. No soft gradients, no glow halo outside the black outline, no drop shadow.
- It must read when shrunk to 60 px tall: big shapes, few details, nothing smaller than a twentieth of the emblem.

No other letters, no words, no background, no frame, no characters.
```

## Criteri di accettazione

- [ ] sfondo trasparente pulito, contorno nero pieno e spesso tutto intorno, nessuna scritta oltre a VS
- [ ] V di fuoco e S di ghiaccio, inclinate insieme, che si toccano
- [ ] nessun alone morbido fuori dal contorno (lo sfondo del gioco è piatto)
- [ ] si legge a 60 px di altezza

---

## Decisione

Sfondo B scelto da Sergio il 2 dicembre (pagina delle proposte: https://claude.ai/artifact/HWcgs7jyPXcjSiWBP5VyaX).

## Consegna di Codex

## Resoconto di Claude
