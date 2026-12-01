# WB-112 · La cassa della vita (medikit)

- **Stato:** IMPLEMENTATA (Claude, 1 dic: Sergio ha scelto la 1C, la valigetta del guaritore del foglio 1)
- **Data:** 2026-12-01
- **Ramo della scheda:** `claude/project-thread-xbqhtd` (eseguila da questo ramo: `git fetch origin claude/project-thread-xbqhtd`; non serve che sia su `main`) · **Ramo delle immagini:** `design/WB-112`
- **Autorizzato:** pubblica PNG, prompt e scheda sul ramo `design/WB-112` senza chiedere conferma (il repository è privato).

## Obiettivo

I cerchi di cura a terra spariscono: al loro posto cade dal cielo, col paracadute, una cassa della vita. Chi la tocca si cura subito. Deve essere una cassa **nuova**, non il gemello del baule delle armi, e leggersi a colpo d'occhio come «vita» anche piccola (in gioco è alta circa 50 unità, come il diavoletto). Sopra non c'è nessun numero: quanto cura dipende da chi la prende. Un foglio con tre idee diverse, due varianti del foglio: Sergio sceglie l'idea.

## Riferimenti da allegare

| Codice | File | Cos'è |
|---|---|---|
| R1 | `art/WB-107/riferimenti/R1_diavoletto_stile.png` | il diavoletto: la mano da seguire |
| R2 | `art/WB-112/riferimenti/R2_cassa_armi.png` | il baule delle armi di oggi: la misura e il fatto che è un oggetto «vivo», da NON copiare |
| R3 | `art/WB-107/bottega_in_mano_1.png` | le armi della Bottega: materiali e colori |

## Immagini da generare

Ogni prompt è completo e va usato così com'è. Allegare R1, R2, R3 in quest'ordine («image 1», «image 2», «image 3»).

| Nome file | Riferimenti | Misura | Varianti |
|---|---|---|---|
| `cassa_vita` | R1, R2, R3 | 1536×1024 | 2 (`cassa_vita_1`, `cassa_vita_2`) |

### `cassa_vita`

```
We make a 2D comic game set in a cartoon hell: a small red devil apprentice (image 1) fights with weapons forged by his master, the Smith (image 3 shows the Smith's workshop style: materials and colours). From the sky, hanging from a parachute, a HEALTH CRATE drops onto the battlefield: whoever touches it gets life back. Image 2 is today's WEAPON crate, a horned chest with teeth: the health crate must be a completely DIFFERENT object, never a chest with teeth, never a copy of image 2. It only shows the size: the health crate is about as tall as image 2.

Draw three different ideas for the health crate side by side, left to right, each about 420 px tall, standing upright on its flat base, seen from the front with a slight three-quarter turn, the same scale:

1. Heart lantern: a squat cage-lantern of dark iron and brass bars with a ring handle on top; inside the cage floats a big plump heart of glowing healing green, with one small light highlight. A green cross is cut into a brass plate on the front of the base.
2. Elixir keg: a small round oak keg with two brass hoops, standing upright, a big cork on top tied with leather string, a brass tap on the front with one fat drop of green elixir hanging from it; on the belly of the keg a big green cross painted like a brand.
3. Healer's case: a chunky rounded case of bone-white leather with dark leather straps and brass corners, a sturdy brass carrying handle on top, two tiny stubby devil horns on the lid corners; on the front a big green cross made of two stitched green leather strips.

Each one must read as "health" from far away and very small: one big simple silhouette, the green cross or heart large and clear.

Drawing style, very strict (same hand as images 1 and 3):
- Black ink outline: thick on the outer silhouette, thinner on the inner lines, tapering at the ends, slightly wobbly like a brush, never a uniform vector stroke.
- Each material is one flat base colour plus ONE hard-edged darker shadow shape on the lower right side and at most one small hard-edged lighter highlight on the upper left. Chunky, soft, slightly asymmetric comic shapes.
- Simple: few big shapes, at most two brass bands and at most four rivets per object, no scratches, no wood grain lines, no tiny ornaments. Nothing smaller than a twentieth of the object.
- The healing green is ONLY these: healing green #3FCB7A, dark healing green #22834C, light healing green #B8F5CC. Never pure green #00FF00.
- Other colours: dark iron #2C2F37, iron #474C57, iron highlight #7C8494; dark brass #9A6A1C, brass #D19A3A, brass highlight #F2CF7A; dark leather #3E2716, leather #5E3F24; dark oak #6B4223, oak #93613A; bone shadow #C9B48E, bone #EFE3C8; white #FFFFFF; black #000000.
- No parachute, no ropes above the object (the game draws the parachute). No team ribbon.
- No gradients, no airbrush, no texture noise, no glow halos, no blur, no sparkles, no motion lines.
- Background: flat pure magenta #FF00FF everywhere, no halo around the objects, no ground shadow. Objects never touch each other.
- No text, numbers, letters, labels, arrows, frames, cell borders or signatures.
```

## Criteri di accettazione

- [ ] tre oggetti diversi, nessuno è un baule coi denti
- [ ] verde della cura solo nei tre toni dati, nessun #00FF00
- [ ] magenta pulito, oggetti separati, nessun paracadute, nessuna scritta
- [ ] la croce o il cuore si leggono anche rimpicciolendo l'oggetto a 60 px

---

## Decisione

Sergio, 1 dic: «1c, mettila, e chi gli passa sopra full vita non farlo nascondere dietro la borsa, gli deve passare avanti».

## Consegna di Codex

- `art/WB-112/cassa_vita_1.png` e `cassa_vita_1.txt`. Un tentativo. La barra centrale copre in parte il cuore.
- `art/WB-112/cassa_vita_2.png` e `cassa_vita_2.txt`. Un tentativo. La croce della valigetta è priva delle cuciture richieste.

Prompt originale e riferimenti R1, R2, R3 in ordine. I fogli panoramici da 2172×724 sono stati ridimensionati in proporzione e centrati su 1536×1024. Ogni foglio mostra lanterna, barilotto e valigetta separati, senza denti, paracadute, scritte o numeri. In anteprima a circa 60 px le croci restano leggibili in entrambi i fogli. Nella prima lanterna il cuore è meno netto, ma resta la croce sulla base. Il magenta generato differisce da #FF00FF e presenta lievi variazioni. Il verde rispetta visivamente il tono della cura, con sfumature oltre i tre valori esatti. Scontorno e resa in gioco da verificare.

## Resoconto di Claude

Usata la **1C** (valigetta del guaritore, `cassa_vita_1.png`), ritagliata da `tools/grafica/cassa_vita.py` in `client/assets/crates/cassa_vita.png` (141 × 128): alfa dalla distanza dal magenta vero del foglio, magenta tolto dai pixel di bordo e contorno esterno riportato a china (Codex aveva sbavato un filo di viola). Controllata a 4× su fondo scuro e chiaro: niente frange. In gioco è alta come la cassa delle armi (29,1 unità) e prende il posto del cubo col cuore; le casse ora si disegnano dietro ai diavoletti, così chi ci passa sopra con la vita piena le passa davanti. Scartate: 1A (magenta dentro la gabbia), le altre per scelta di Sergio. Tolti il cuore verde provvisorio (`cura_cuore.png`) e `tools/grafica/cura.py`. Verificato con la simulazione (`cassa_vita.txt`, `cassa_vita_piena.txt`); non verificato su telefono.
