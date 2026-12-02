# Lo stampino: pezzi nuovi per il diavoletto

Teste, corazze, maglie, ali, code, elmi o un personaggio intero si disegnano
sopra lo stesso foglio, lo **stampino**, e il gioco li monta sullo scheletro del
diavoletto: si muovono con le stesse animazioni (`client/battle/characters/<personaggio>/animations.lua`)
senza toccare il codice.

## Lo scheletro e i posti

Lo scheletro è quello del diavoletto a vettori (`tools/grafica/diavoletto.py`,
`PUNTI`): ogni posto è un pezzo che gira attorno a un perno. Sullo stampino ogni
posto ha una casella con dentro, in grigio, il pezzo del personaggio del gioco
(il **manichino**: dal 12 nov l'apprendista, `PERSONAGGIO` in `stampino.py`, dai suoi
disegni in `pelli/svg`; dove non ha un pezzo, come l'ala, quello di base) e
il perno (croce rossa). Il pezzo nuovo si disegna sopra il manichino, nella sua
casella, con lo stesso perno: la spalla dove c'è la spalla, il collo dove c'è
il collo.

| Riga | Posti |
|---|---|
| 1 | `testa`, `testa_colpita`, `testa_felice`, `testa_ko` |
| 2 | `busto`, `ala`, `coda` (intera, a riposo) |
| 3 | `braccio`, `braccio_dietro`, `gamba`, `gamba_dietro`, `pugno` |
| fuori riga | `mantello`, fra busto e ala (aggiunto dopo: le altre caselle non si sono spostate) |

Caselle e perni in pixel del foglio (3072 x 2048, 3,5 pixel per unità del
disegno; il diavoletto è alto 200 unità): `foglio.json`.

## Le regole

- **Una pelle, una categoria.** Le categorie che *sostituiscono* i pezzi di base:
  `personaggio`, `testa`, `corpo`, `ali`, `coda`. Quelle che vanno *sopra*, in
  quest'ordine: `pantaloni`, `stivali`, `maglia`, `corazza`, `guanti`, `elmo`, `corna`, `mantello`.
  Le `corna` sono un pezzo a parte sopra l'elmo (la testa del personaggio non le ha):
  così ogni elmo si disegna chiuso e le corna escono sempre sopra; si spostano
  dall'editor delle animazioni come ogni pezzo (WB-041, 14 nov).
  Il diavoletto porta al massimo una pelle per categoria.
- **Il mantello si disegna intero** nella casella `mantello`, appeso dritto dietro le
  spalle col bordo in alto sulla croce rossa. `taglia.py` lo salva intero in
  `client/assets/capes/` (fuori dall'atlante), 1,35 volte la casella (`GRANDE_MANTELLO`:
  alla misura della casella sull'apprendista restava dietro il corpo). Nel gioco pende da una catena di sei punti
  simulata (`client/battle/cloth.lua`: peso, aria, non entra nel corpo né nel terreno) e
  uno shader (`client/battle/cape.fp`) piega tutto il disegno lungo la catena: resta
  indietro nella corsa, si alza cadendo, sbatte col rinculo e coi colpi. Solo grafica.
  La casella si usa solo con `--categoria mantello`, e il mantello solo da quella casella.
  Prova: scenario `tools/simula/scenari/mantello.txt` (con `mantello_vuoto`, il mantello del Vuoto
  di WB-032; c'è anche `mantello_vuoto_forgiato`).
- **Un mantello disegnato da solo, grande** (come in WB-032), non sta nella casella: si
  taglia con `--mantello-px N`, dove N sono i pixel del foglio per unità del gioco, lo stesso
  numero per tutti i fogli della scheda (così base e forgiata hanno la stessa misura). Il
  mantello, appeso dritto, deve finire sopra i piedi: se tocca terra la catena si piega ad
  angolo e il disegno si spezza.
  L'attacco è in mezzo al bordo in alto, 4 unità sotto (`ATTACCO_GIU`). I mantelli si salvano
  a 4,5 pixel per unità (`PX_MANTELLO`), sempre dal disegno più grande, mai ingranditi:
  `python3 tools/stampino/taglia.py art/WB-032/vuoto_base_B.png --nome mantello_vuoto --categoria mantello --mantello-px 7.2`
- **I mantelli piatti di WB-119** (stesi dritti e simmetrici, sfondo magenta) si tagliano allo
  stesso modo; `taglia.py` misura anche la larghezza naturale in alto e in fondo (`top`, `hem` in
  `skins.lua`), così la grandezza vera la decide `client/battle/cape_tuning.lua` per famiglia:
  `python3 tools/stampino/taglia.py art/WB-119/fabbro_base_1.png --nome mantello_fabbro --categoria mantello --mantello-px 14.6`
- **I pezzi di una famiglia addosso all'apprendista** (cuffia o cappuccio, corazza con le spalline,
  stivali: WB-041, WB-042, WB-055) non passano dallo stampino: Codex li disegna sui fogli
  dell'apprendista e li taglia `python3 tools/stampino/addosso.py tools/stampino/addosso/<famiglia>.json`
  (con `--prova CARTELLA` non tocca il gioco e fa `anteprima.png`), poi `taglia.py --rifai`. La
  ricetta dice fogli, riferimenti, tavolozza e colori del pezzo; come funziona è scritto in cima allo script.
- **La corazza va sopra la gamba davanti** (strada A, Sergio 2 dic): `addosso.py` la ritaglia solo
  lei, col suo orlo, nel posto `busto_sopra`, e mette sotto il busto nudo senza fazzoletto
  (`apprendista_nuovo_busto_nudo`, dal foglio di riferimento, uno per tutte). Nel gioco
  `busto_sopra` sta nel giunto del busto, sopra il busto e la gamba davanti. I contratti di
  giuntura sono in `giunture.json` e li controlla `python3 tools/stampino/giunture.py`
  (con `--foto DIR` la posa peggiore di ogni corazza): un orlo non finisce mai dentro la zona
  dell'anca, la copre tutta o ne resta fuori. Regole dei prompt in `docs/handoff/PERSONAGGI.md`.
- **Niente buchini nei pezzi** (Sergio, 2 dic, sempre): ogni forellino trasparente sotto l'1%
  del pezzo si chiude col nero del tratto, perché da lì si vedrebbe il corpo. Lo fa `addosso.py`
  su ogni pezzo, a mano `python3 tools/stampino/buchi.py`; lo controlla `giunture.py`.
- **Si disegnano solo le caselle che cambiano.** Le vuote restano come sono.
- **Le facce:** una testa nuova senza le altre facce le fa tutte (non cambia
  espressione). Un elmo disegnato sulla `testa` sta su tutte le facce.
- **I pezzi di dietro** (`braccio_dietro`, `gamba_dietro`) se mancano li fa `taglia.py` da quelli davanti, più scuri.
- **La coda si disegna intera**, nella posa che si vuole a riposo, con la
  radice (il capo più spesso) verso il corpo e il tridente in fondo: `taglia.py`
  la segue dalla radice alla punta e la divide in cinque segmenti in proporzione
  a quelli di base (il tridente tutto nell'ultimo), più un disco attorno a ogni
  giunto grande quanto è spessa la coda lì. La pelle si tiene lunghezze e angoli
  disegnati: a riposo la coda è com'è disegnata e ondeggia a segmenti come
  quella di base.
- **Giunti senza giunture.** I segmenti della coda diventano due strati come
  quelli di base: il bordo (il pezzo intero) e il colore (lo stesso senza il
  contorno). Il gioco disegna prima tutti i bordi e poi tutti i colori, quindi
  piegati non mostrano la riga fra i segmenti. Sullo stampino i cerchi verdi tratteggiati segnano
  questi giunti: lì il disegno deve restare tondo e pieno.
- **Il colore della squadra:** le parti dipinte di **verde acceso** (`#00ff00`,
  con le sue ombre) diventano del colore della squadra, come la fiammella. Il
  verde acceso non va usato per altro.
- **Il contorno** nero, spesso come quello del manichino.

## Come si fa

```bash
python3 tools/stampino/stampino.py      # rifà lo stampino (serve cairosvg)
```

Scrive in `simulazione/stampino/`: `stampino.png` (caselle, perni, giunti, nomi
e le regole in breve, per disegnare in Procreate), `stampino_ai.png` (il manichino su magenta, da dare a
ChatGPT), `manichino.png` (il manichino montato, per far capire come stanno
insieme i pezzi).

- **Procreate (consigliato):** `stampino.png` come livello di sotto, si
  disegna in un livello nuovo, si esporta solo quello in PNG trasparente.
  Per i pezzi che vanno sopra il manichino non serve ricopiarlo.
- **ChatGPT:** gli si dà `stampino_ai.png` e `manichino.png` e si chiede di
  ridisegnare i pezzi nelle stesse caselle, sullo stesso magenta. ChatGPT non
  rispetta mai le caselle: si taglia con `--allinea`. Per le categorie che
  sostituiscono, ogni pezzo staccato va al posto con la casella più vicina, si
  scala fino all'area del manichino (le facce con la scala della testa) e prende
  il perno nello stesso punto della sua scatola in cui il manichino ha il suo:
  basta che i pezzi siano nell'ordine dello stampino, uno per casella, staccati
  fra loro. Per quelle sopra ogni casella si sposta e si scala poco, finché
  combacia col manichino: meglio Procreate.

```bash
python3 tools/stampino/taglia.py elmo.png --nome elmo_corna --categoria elmo
python3 tools/stampino/taglia.py chatgpt.png --nome testa_drago --categoria testa --allinea
python3 tools/stampino/taglia.py --togli elmo_corna
python3 tools/stampino/taglia.py --ritocchi ritocchi.json   # i ritocchi fatti nell'editor delle animazioni
```

`taglia.py` ritaglia ogni casella cambiata, toglie il manichino (per quelle
sopra), allinea se serve, divide la coda, separa bordo e colore dei pezzi in
catena e il colore della squadra, e scrive `client/assets/skins/<nome>_<posto>.png`,
`tools/stampino/pelli/<nome>.json`, `client/battle/skins.lua` e l'atlante
del diavoletto, che contiene base e pelli insieme (si disegna in una volta).

## Le tavolozze

Un personaggio a colori ha la sua tavolozza in `tavolozze/<nome>.json`: i colori, dal basso in
alto, e qualche regola del ricalco quando i fogli di ChatGPT la chiedono (Favilla):
`macchie_min` e `macchie_ombra_min` (le macchioline più piccole, in pixel del foglio largo
3072, prendono il colore intorno), `righe_max` (sotto quale canale più forte un pixel scuro può
diventare riga nera: più basso se il personaggio ha marroni scuri). Con `vettoriale.py ...
--senza colore,colore` un foglio si ricalca senza i colori che non ha (il foglio delle teste
senza la camicia), così due colori vicini non si scambiano.

## Fogli a pezzi liberi (personaggi a tre quarti)

I fogli di maschio, femmina e Favilla (`art/pezzi_tre_quarti/`) non sono sullo
stampino: 12 pezzi staccati su magenta, in 3 righe da 4 (testa, faccia, maglietta,
pantaloncini o gonna; due braccia e due pugni; due gambe e due scarpe).
`pezzi_liberi.py` li rimonta sullo stampino (la faccia sulla testa dove sta nel
disegno a tre quarti, i pantaloncini sotto la maglietta, il pugno in fondo al
braccio, la scarpa in fondo alla gamba, braccia e gambe girate dritte) e poi si
tagliano come quelli di ChatGPT. Questi personaggi non hanno ala e coda:
`--senza ala,coda` mette al loro posto un pezzo trasparente.

```bash
python3 tools/stampino/pezzi_liberi.py art/pezzi_tre_quarti/maschio_1.jpg art/WB-006/riferimenti/R1_maschio_tre_quarti.png simulazione/tre_quarti/maschio_1.png
python3 tools/stampino/taglia.py simulazione/tre_quarti/maschio_1.png --nome maschio_1 --categoria personaggio --allinea --senza ala,coda
```

La versione vettoriale degli stessi set (`maschio_1_vett` ecc.) passa prima da
`vettoriale.py`, che ricalca il foglio con potrace (sagoma in bianco, sopra il nero)
e scrive l'SVG accanto al foglio e un PNG pulito al doppio della misura:

```bash
python3 tools/stampino/vettoriale.py art/pezzi_tre_quarti/maschio_1.jpg art/pezzi_tre_quarti/maschio_1.svg simulazione/tre_quarti/maschio_1_vett.png
python3 tools/stampino/pezzi_liberi.py simulazione/tre_quarti/maschio_1_vett.png art/WB-006/riferimenti/R1_maschio_tre_quarti.png simulazione/tre_quarti/maschio_1_vett_stampino.png
python3 tools/stampino/taglia.py simulazione/tre_quarti/maschio_1_vett_stampino.png --nome maschio_1_vett --categoria personaggio --allinea --senza ala,coda
```

## Nel gioco e nell'editor

`scoria.new(colore, { "elmo_corna", "testa_drago" })` veste il diavoletto. Per
provarle: `[megablast] prova_pelli elmo_corna,testa_drago` in `game.project` o
`imposta prova_pelli ...` in uno scenario di `tools/simula`. Nell'editor
delle animazioni (`tools/animazioni/prepara.py`) c'è una scelta per ogni
categoria che ha pelli.

Se cambia lo scheletro (un perno in `diavoletto.py`) si rifà lo stampino e i
pezzi già disegnati vanno ricontrollati.

## Le palpebre (il battito degli occhi)

`python3 tools/stampino/palpebre.py [--prova CARTELLA]` prende dai fogli di WB-040
(`art/WB-040/occhi_socchiusi_1.png`, `occhi_chiusi_1.png`) solo la zona degli occhi
di ogni testa con gli occhi aperti, la ricalca in vettoriale e la mette sulla testa
del gioco (`client/assets/skins/palpebre_*.png`, `client/battle/eyelids.lua`, in
frazioni dell'immagine della testa). Poi `taglia.py --rifai` (o solo l'atlante) le
mette nell'atlante. Se cambiano le teste si rifanno anche le palpebre. Nel gioco:
scenari `battito.txt` e `battito_socchiusi.txt` (`imposta prova_battito shut` o `half`).
