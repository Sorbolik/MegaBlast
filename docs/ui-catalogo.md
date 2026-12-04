# Catalogo dell'interfaccia (per scopo)

Ogni elemento grafico dei menù e dell'HUD, ordinato per **scopo** (Sergio, 23 nov:
«devono essere catalogati tutti gli elementi grafici in base allo scopo che hanno»).
La regola: **uno scopo = un pezzo del kit = un aspetto**. Un restyle cambia un posto solo.

- Il catalogo grafico (immagini vere di ogni pezzo e delle proposte) è su Figma,
  pagina «1 · Fondamenta e componenti», riquadro «CATALOGO UI · per scopo»:
  https://www.figma.com/design/i7CjXyRO8X6NQOk7ntONZh/?node-id=193-3
- Anteprime della proposta (23 nov), oggi e proposta affiancati: https://claude.ai/artifact/1Q194msz5CffxCcFgec87c
- Ogni PR che aggiunge o cambia un elemento dei menù aggiorna questo file e la pagina
  di Figma nella stessa PR.
- La proposta è approvata (Sergio, 23 nov: «mi piace tutto») e fatta. `tools/controlli/controlla_kit.py`
  (in `tutti.sh`) segnala nel client i pulsanti, le barre e le piastre fuori dal kit; una riga
  che deve restare così porta il commento `kit: eccezione` col perché.
- Regola dei pezzi disegnati da noi (Claude, 23 nov): a vettori in `tools/grafica/fucina.py`,
  identici al «Ferro liscio» (contorno d'inchiostro, colori pieni, nessun alone né sfumatura
  nostra accanto ai disegni di Codex). L'unico alone è quello della parola accesa (tab e scelte).

Colonne: **Pezzo** è la funzione di `client/ui/kit.lua` (o del modulo indicato) e i
disegni dell'atlante `fucina` che usa; **Dove** sono le schermate; **Oggi** dice se è
già allineato (✅) o se è da portare al pezzo giusto (⚠️).

Direzione (Sergio, 23 nov): tutto **lineare**, senza bump né sporcizie grafiche:
tasti, cornici, barre, linee.

---

## 1. Azione principale

Quello che la schermata fa partire (GIOCA, INDOSSA, COMPRA, CONSEGNA...). Una per schermata,
sotto il filo a destra (`kit.action`, posto fisso 948, 640, 308 × 62).

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.action`: la lastra del secondario in ferro rovente (`principale_acceso/chiaro/premuto/spento`) con l'icona grande a sinistra (`az_*`, WB-088) | tutte le schermate con un'azione (COLA e TIRA della FORNACE con la gemma), la HOME compresa (GIOCA al posto del sigillo), le vignette e il cartellino dell'arma in battaglia | ✅ |

Stati: acceso, chiaro (mouse o luce del controller sopra: `ui.lua`, `on_light`), premuto, spento.

## 2. Azione secondaria

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.secondary`: `secondario_acceso/chiaro/premuto/spento` + icona a sinistra; le scritte a `kit.BUTTON_PAD` (0,4 × altezza) dal bordo e `kit.BUTTON_GAP` (0,2) dopo l'icona, uguale per tutti; in verticale il blocco di scritte (altezza delle maiuscole, `kit.CAP`) sta al centro della faccia della lastra, con la stessa aria sopra e sotto | accanto all'azione in ogni menù (POTENZIA, PROVA, CHIAMA UN CLIENTE, CAMBIA, SCAMBIA, CALENDARIO, COI FRAMMENTI, FONDI I FRAMMENTI, FONDINE, USA UN BUONO, ACCENDI LA FIRMA, RIPROVA, ELENCO, SALTA, RIVEDI, RILEGGI, ESCI DALLA CODA, RIPRISTINA, IMPOSTAZIONI, i tasti del codice della stanza privata) | ✅ |
| `kit.button_at`: lo stesso, al centro di un nodo | menu della rotellina in battaglia (RIPROVA, ESCI, MIRA, RILEGGI), scelta armi (ESCI) | ✅ |
| `kit.plate` (`piastrina`) in fondo | CAMPAGNA gironi: i capitoli fatti | ⚠️ |
| `kit.card` usato come pulsante | ZAINO e BOTTEGA (VEDI TUTTE sotto le statistiche) | ⚠️ |

Icone (`az_*`, scelte fra le due varianti di WB-088): gioca, indossa, potenzia, consegna, pronto,
salva, torna, esci, chiama, scambia, cambia, prova, riprova, elenco, salta, vedi, mira, rileggi,
tasti, profilo, annulla, ripristina, uno_contro_uno, via.

## 3. Indietro

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.header`: la piastra `indietro` con la `freccina` bianca (a vettori, la punta unita) + dove porta | tutti i menù; nella coda (CERCO GIOCATORI) porta ai menu e resti in coda («MENU · RESTI IN CODA»): per uscire c'è ESCI DALLA CODA a destra | ✅ |
| `kit.piece("ingranaggio")` | HOME (IMPOSTAZIONI al posto dell'indietro) | ✅ |

## 4. Porte della home

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.secondary` con `kind = "porta_<id>_"` e `door`: il Ferro liscio tinto del colore del posto (`fai_porte` in `fucina.py`), l'icona grande di WB-089 senza cornice sul capo verso il bordo, le scritte contro l'altro capo; tutte larghe uguali | HOME (CAMPAGNA, ALLENAMENTO, EVENTI, BOTTEGA) | ✅ (la bancarella col fondo di assi di WB-091) |
| il piedistallo dell'apprendista: la roccia del Limbo coi due sassolini (`piedistallo`, WB-090 2B; via la grata di WB-050 e lo zainetto di WB-048) | HOME | ✅ |
| il cielo della home all'ora del telefono (`ui/limbo_sky.lua`: mattina, mezzogiorno, pomeriggio, sera, notte; strati bianchi colorati dal gioco, da `tools/grafica/cielo.py`) | HOME | ✅ |

## 5. Tab (le sezioni di una schermata)

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.tabs`: la scritta incandescente, l'aperta oro con l'alone (sempre: le piastrine non ci sono più) | ZAINO, BOTTEGA (COMMESSE, FORNACE, BANCO), PROFILO, EVENTI, CAMPAGNA (ADDESTRAMENTO, LA FORGIA, LA STORIA), GIOCA ONLINE (2 CONTRO 2, TUTTI CONTRO TUTTI, 1 CONTRO 1, STANZA PRIVATA, sotto il titolo; un modo con un evento con la coda sua ha «EVENTO IN CORSO» in ghiaccio sotto) | ✅ |

## 6. Scelta (una fra poche opzioni)

| Pezzo | Dove | Oggi |
|---|---|---|
| i poteri dei SIGILLI («lo specchio», Sergio 2 dic, `menu/seals.lua`): una via alla volta (le tre vie come parole in alto, si cambia toccando o scorrendo col dito), i gradini in colonna col numero al centro (rosso: da scegliere) e i due poteri a sinistra e a destra come parole: lo scelto incandescente (`kit.hot_word`), l'altro freddo, i chiusi quasi spenti. Niente card né piastre né strade | ZAINO SIGILLI | ✅ |
| `kit.choice`: le parole in fila, la prima allineata alla sua etichetta, una colonna larga `w` ciascuna; la scelta incandescente (`kit.hot_word`) | ALLENAMENTO (MODO e DIFFICOLTÀ, una sotto l'altra come la riga MAPPA), GIOCA ONLINE (CODA: di sempre o l'evento con la coda sua), stanza privata, IMPOSTAZIONI | ✅ |
| cartolina della mappa (`map_card` in `training.lua`): la miniatura col bordo d'inchiostro e il nome sotto, scelta accesa col nome incandescente, le altre spente; A CASO col «?»; chiusa col lucchetto | ALLENAMENTO (riga MAPPA, una fila che scorre col dito, la rotella o la luce del controller, senza frecce) | ✅ |
| `kit.hot_text`: una parola che si sceglie dentro una riga (incandescente con l'alone se scelta, fredda se no), allineata a sinistra | ARMI (il nome di ogni arma: si sceglie toccando la riga, icona accesa e nome incandescente, mai una card) | ✅ |
| `gear_ui.loadouts`: 1 2 3 come parole (`kit.hot_word`) | ZAINO (ASSETTO) | ✅ |
| `kit.switch` (`interruttore_sx`/`_dx`, a vettori in `fai_interruttore`): una pista scura col contorno d'inchiostro e l'ombra dei pulsanti, divisa a metà, la metà scelta nel ferro rovente del principale, moneta e parola in ognuna; solo per **due modi della stessa azione** | finestra POTENZIA (pagare il livello in Scaglie o in frammenti) | ✅ |

## 7. Filtro ed etichetta

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.thread_chip`: un filo sottile intorno (`filo_fondo` + `filo_bordo` tinto), oro l'attivo | filtri di ZAINO e PROFILO (`gear_ui.chips`) | ✅ |
| `kit.label(..., backed)`: la parola in un filo del suo colore | CAMPAGNA (BERSAGLI, DUELLO, RECORD), podio | ✅ |

## 8. Card da scegliere e 9. card da leggere

| Pezzo | Dove | Oggi |
|---|---|---|
| card minimale (`pannello`, a vettori in `fai_card_filo`): fondo scuro, un filo nella cornice, un punto in ogni angolo. Il filo dice lo stato: ferro (riposo), oro `pannello_caldo` (scelta, il tuo), gelo, brace, spento | `kit.card`, `kit.panel`: la cornice del muro e SUL MURO della FORNACE, le famiglie da fondere, missioni, armi, posti, record, partite, statistiche, eventi, impostazioni, cartellini dei giocatori (tutti col filo di ferro: il tuo si riconosce da «TU»; si guardano soltanto, mai pulsanti), conto | ✅ |
| card dei pezzi grande `gear_ui.card` (27 nov, `fai_cornice_pezzo`): fondo scuro, cornice d'inchiostro con la fascia nel colore del posto (`gear_ui.TINT`, accesa sulla card scelta), la luce che passa su tutte insieme (`ui/sheen.lua`, la fascia del piedistallo), una linea d'oro dentro se lo indossi, il livello come «+24» in alto a destra (niente pallino: sembrava una notifica), dentro le righe del pezzo (nomi corti `armory.stats_short`); nella BOTTEGA il prezzo (o TUO) sotto il disegno e il bollino dello sconto. Due per riga in una finestra che scorre (`menu/card_list.lua`), quelle indossate prima e una linea d'oro coi punti | ZAINO INVENTARIO, BOTTEGA BANCO, il regalo della BOTTEGA del girone (`menu/gift.lua`: tre card in colonna, senza scorrere) | ✅ (oggetti) |
| card dei pezzi piccola `gear_ui.mini`: la stessa cornice, solo il disegno e il «+N»; vuota: l'ombra del posto | colonna di quello che indossi (`gear_ui.tokens`, ZAINO e BOTTEGA: il pezzo in prova al suo posto, che ondeggia), finestra POTENZIA, cartellini dei giocatori | ✅ (oggetti) |
| finestra POTENZIA (`bench.window`): `kit.card` grande su un velo scuro, esce dalla card toccata due volte (il controller: Y); in alto a destra quanto hai (Scaglie e frammenti della famiglia, sulle piastrine del portafoglio) e la X; in basso a sinistra ACCENDI LA FIRMA, a destra un solo +1 LIVELLO con sopra l'interruttore SCAGLIE / FRAMMENTI (`kit.switch`, il prezzo nel pulsante segue la moneta) | ZAINO | ✅ |
| la X che chiude una finestra (`croce`/`croce_premuta`, a vettori in `fai_croce`): senza lastra, contorno d'inchiostro, faccia di ferro chiara, l'ombra nera dei pulsanti; premuta scende sull'ombra | finestra POTENZIA | ✅ |
| `kit.paper`: il cartellino di carta col chiodo (WB-085) | COMMESSE, FORNACE (la regola della colata) | ✅ (oggetto del Fabbro) |
| `kit.plate(..., fill = SAND)` → `pannello_chiaro` | CAMPAGNA (ritratto), storia (didascalie), targhette ROSSO / BLU | ⚠️ piastre chiare |
| `kit.plate` piastra calda | cartolina della missione, storia (la foto) | ⚠️ |

## 10. Barra di progresso

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.bar`: il `solco` (a vettori, l'incavo dello stendardo) + `barra_stendardo` (brace, com'è disegnata) o `barra_stendardo_chiara` tinta | HOME (esperienza), COMMESSE, PROFILO (danno per arma, legenda), scelta armi, editor dell'HUD, conto dei punti | ✅ |
| `kit.bar_parts`: lo stesso, a pezzi colorati | STATISTICHE (zaino, bottega, cartellino), PROFILO (vittorie e sconfitte) | ✅ |
| `ingots`: trenta perle sul filo (WB-074) | livello dei pezzi | ✅ (contatore) |
| `kit.pips` | sala, scelta armi | ✅ (contatori) |
| `kit.bar` sottile (12) nel colore della via, fra − e + | SIGILLI | ✅ |

## 11. Valuta

| Pezzo | Dove | Oggi |
|---|---|---|
| `coins.wallet`, `coins.vouchers`: piastra + moneta | HOME, ZAINO, BOTTEGA, PROFILO, i tiri della FORNACE (le gemme partono da qui) | ⚠️ piastra bombata |
| il frammento della famiglia (`frammento_<famiglia>`, WB-116, Sergio 1 dic): una scheggia strappata dalla corazza del set, col suo materiale e il suo segno (piume del Corvo, cinghie del Fabbro, griglia della Fornace, squame del Leviatano, occhio del Vuoto), i bordi spezzati di brace e una schegginetta che salta via; mai tonda né d'oro, così non si confonde con la Scaglia | finestra POTENZIA, BOTTEGA (COI FRAMMENTI), COMMESSE, FORNACE | ✅ |

## 12. Stato della coda

| Pezzo | Dove | Oggi |
|---|---|---|
| `ui/pill.lua`: un filo oro intorno, il punto che respira piatto; **infilata sul filo al centro** in ogni menù (`low` e `foot`), in alto nel podio (`head`) e in battaglia (`top`) | mentre sei in coda | ✅ |
| `score.lua` PRONTO (`pillola`) | battaglia online | ⚠️ |

## 13. Titoli e scritte di stato

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.title`, `kit.caption`, `kit.heading`, `kit.foot_text` | tutti i menù | ✅ |
| lo sfondo `schieramento` (`ui/flat_backdrops.lua`, `"schieramento:1C0E12,0E1322"`): una fascia scura per squadra divisa in obliquo (8°), col VS acceso in mezzo (`lineup.versus`: per ora il font, poi il disegno di Codex WB-118) | schieramento, ARMI, la coda; tutti contro tutti: quattro fasce, niente VS; contro un custode (Caronte) il suo emblema e il nome, niente cartellino | ✅ (VS col font) |

## 14. Regolatori

| Pezzo | Dove | Oggi |
|---|---|---|
| `kit.stepper`, `kit.round` (`tondo_ferro`) | stanza privata | ✅ |
| il − e il + senza tondo (`segno_meno`/`segno_piu` e `_premuto`, a vettori in `fai_croce`: lo stesso ferro della X che chiude), velati quando non si può; tenuti premuti ripetono, sempre più veloci (`menu/seals.lua`) | SIGILLI | ✅ |

## 15. Linee

| Pezzo | Dove | Oggi |
|---|---|---|
| il filo di brace e la fascia sotto (`kit.THREAD`, `kit.BAND`) | tutti i menù | ✅ |

## 16. HUD della battaglia

| Pezzo | Dove | Oggi |
|---|---|---|
| caselle delle armi, anelli, facce del punteggio (`score.face`) | battaglia; le stesse facce, col colore della squadra, nome accanto e spunta verde del pronto sotto la testa, nella striscia in alto delle ARMI | ✅ (restyle dell'HUD a parte) |
| avvisi (`ui.panel`) | battaglia | ⚠️ |
| la chiave presa (Sergio, 2 dic): vola dalla mappa in arco, girando, sotto la scritta dell'obiettivo in alto e lì resta fino alla fine (`client/battle/key.lua`) | battaglia | ✅ |
| il custode che diventa cliente: sopra la fine del livello, sul foglio delle commesse, il busto che chiede, le sue parole e la sua carta di benvenuto già piena; CONSEGNA (azione principale) e poi busto contento, righe del premio, «Le commesse sono aperte», AVANTI (`client/menu/keeper_client.lua`) | fine del livello | ✅ |

## 17. La fucina della FORNACE

Il minigioco della Fornace (`client/menu/forge_ui.lua`, docs/commesse.md «La Fornace»): un mondo suo
sotto una cornice a stampo (in vetrina la cornice del muro, mentre si tira tutto lo schermo).

| Pezzo | Dove | Oggi |
|---|---|---|
| il Banco degli Usurai (Codex WB-097 e WB-098, 26 nov): il Sabbione dipinto in tre strati, l'argine davanti con la sporgenza dell'apprendista, la parete di roccia a destra (la sponda), i calderoni dello strozzino (gli stampi di WB-093, sei colori, grandi e piccoli; tornati il 26 nov al posto delle borse), quelli alti appesi a catene che salgono dietro la trave, quelli bassi sulla sabbia dell'argine, davanti all'argine, le falde di fuoco che scendono | FORNACE | ✅ |
| la trave dei conti in alto: trave di legno incastrata nella roccia ai due capi, un piolo ogni 95 col suo cordino annodato (lungo e corto a turno, nappa rossa o di corda): i riferimenti per mirare, solo sopra i calderoni | FORNACE | ✅ |
| il bancone dei cambiavalute nella fascia bassa: assi su due cavalletti, i mucchi del bottino della colata (monete; cristalli tinti col colore della famiglia) col cartellino sotto, il vaso delle perle di vetro col cartellino sopra; si piega a ogni calderone preso (fino al quarto, anche in più colate), al jackpot si spezza (crepa, le metà cadono, i mucchi scivolano ai piedi) | FORNACE | ✅ |
| l'INCASSA: il bancone si svuota un mucchio dopo l'altro, ognuno scoppia (scintille d'oro e brace, scossa, martellata) e le monete volano in arco nel portafoglio (`coins.fly`, fino a 28 per mucchio, il portafoglio conta e si gonfia); alla fine lampo caldo e «+N INCASSATE» grande che ondeggia, i frammenti salgono sotto il portafoglio con «+N FAMIGLIA»; il portafoglio non si muove finché non incassi: COLA ANCORA non incassa (il bancone si somma), al muro pieno si incassa da solo e poi il riepilogo ha solo CHIUDI; il riepilogo si chiama SUL BANCONE | FORNACE | ✅ |
| lo strozzino del banco (Codex WB-098; derubato: il bottino è suo): seduto in fondo al bancone col libro dei conti, tre facce (zitto, che parla, che paga); le sue battute: testo semplice sopra la testa con l'ombra di china, grande uguale a ogni zoom (come le battute dei bot) | FORNACE | ✅ |
| i disegni di Codex (WB-097 e quelli rimasti di WB-092..096) nell'atlante `fornace` (`client/menu/fornace.atlas`, con le mipmap: si vede a tanti zoom) e i dipinti `client/paintings/fornace/` (`tools/grafica/fornace.py`; da vicino, nella colata, i dipinti si avvicinano solo fino ai loro pixel: mai ingranditi) | FORNACE | ✅ |
| il cartellino del premio sopra il calderone: l'icona (scaglia o frammento della famiglia) e il numero, sempre grandi uguali sullo schermo; il calderone fortunato col numero oro e DOPPIO. Lo stesso cartellino sotto i mucchi del bancone | FORNACE | ✅ |
| I MURI DI OGGI nella vetrina: tre stampi piccoli in fila (quello del muro pagato col coperchio e PIENO, quello di adesso incandescente come lo stampo colpito, quelli dopo spenti) col premio sotto, e NUOVI FRA col conto alla rovescia; sul foglio del Fabbro la regola dei tre muri | FORNACE | ✅ |
| i TIRI in alto a sinistra: una goccia per tiro, quelle usate spente | FORNACE | ✅ |
| la mira: la stessa della battaglia, disegno e conti (`battle/aim.lua`: lancetta, numeri, dal dito ad angolo e forza; col controller la levetta di mira e SPARA di `battle/sticks.lua`) più i puntini del primo tratto del volo | FORNACE | ✅ |
| la levetta di mira del telefono: lo stesso pezzo della battaglia (`battle/stick_pad.lua`, disco velato col bordo azzurro, rosso quando lasciando si tira), in basso a destra | FORNACE, BATTAGLIA | ✅ |
| il calderone preso: dopo la fiammata il coperchio di Codex WB-094 cade sulla bocca rimbalzando, l'icona del premio sul pomolo | FORNACE | ✅ |
| la fiammata quando la goccia entra (come la pagina delle animazioni scelta da Sergio): velo scuro e lampo caldo sullo schermo, i quattro fotogrammi di Codex WB-094 (alta tre stampi) che salgono, bruciano e ricadono, scintille tonde d'oro, magenta e viola, l'anello d'oro dell'onda d'urto, il calderone incandescente (il suo disegno ripetuto in somma, color brace) che trema, «CENTRO!» grande in alto | FORNACE | ✅ |
| il jackpot del muro pieno: i calderoni accesi uno dopo l'altro (incandescenti che pulsano, luce d'oro sul coperchio), lampo, scossa, «JACKPOT!» enorme che ondeggia (la scritta grande di `shout`), «MURO PIENO», pioggia di Scaglie e frammenti che cade su tutto lo schermo | FORNACE | ✅ |
| la sponda in fondo al muro, dove la goccia rimbalza col «toc»: la parete di roccia di WB-097, impilata fino in cima (un pezzo sì e uno no capovolto, così il contorno continua) | FORNACE | ✅ |
| le medaglie dei rintocchi (Codex WB-095: 6 bronzo, 10 argento; WB-096: 8 acciaio): saltano fuori sotto la scritta la prima volta, una riga nel riepilogo; nel PROFILO sono badge come quella del jackpot (atlante `fucina`, 128 px); da cinque badge in su, due righe dentro la card | FORNACE, PROFILO | ✅ |
| le scritte che saltano fuori (CENTRO!, DOPPIO!, 3 SU 3!, 6 RINTOCCHI!, JACKPOT!): una sola funzione (`shout`), testo incandescente con l'ombra di china, misura per importanza | FORNACE | ✅ |
| la medaglia «Jackpot della Fornace» (Codex WB-094): salta fuori al centro al primo jackpot, ed è l'icona della sua riga nel riepilogo; nel PROFILO è un badge (atlante `fucina`, 128 px), dopo quelli dei clienti, e si mette accanto al nome | FORNACE, PROFILO | ✅ |
| il riepilogo della colata: `kit.card` sul velo, titolo incandescente, una riga per premio (icona, nome, numero) che entra una alla volta, COLA ANCORA (`kit.secondary` con la gemma) e INCASSA (`kit.secondary`): tutti e due incassano il bancone | FORNACE | ✅ |
| le scritte che saltano (3 SU 3!, DOPPIO!, PERLA DI VETRO): parola incandescente con l'ombra d'inchiostro | FORNACE | ✅ |

## 18. Il girone sulla mappa dei gironi

La mappa dei gironi della CAMPAGNA (`client/menu/campaign.lua`) è una pila che segue il dito su e giù
e, lasciata, si ferma sul girone più vicino: quello davanti cresce e si inclina fin quasi a vederlo
dall'alto, col bordo acceso del suo colore; gli altri restano schiacciati, visti di lato (Sergio,
28-29 nov). Il Limbo si gioca sulla sua fetta (`client/menu/limbo_board.lua`, WB-102, atlante
`tabellone` con le mipmap); non è più fra le schede della CAMPAGNA.

| Pezzo | Dove | Oggi |
|---|---|---|
| la faccia del girone vista dall'alto (WB-102, Nuova 2), schiacciata secondo quanto è davanti | CAMPAGNA | ✅ |
| la parete lungo il bordo davanti: il disegno di Codex già curvato sul bordo (ogni colonna spostata, mai stirata), tre volte, per il girone davanti, a metà e visto di lato; fermo è un'immagine sola, tonda, mentre scorre è in tessere (più strette ai lati, mai sovrapposte) che seguono il bordo. Se ne vede solo la parte alta: alta di lato, bassa davanti (come nella pagina dello scorrimento), tagliata lungo l'ellisse del bordo di sotto col suo contorno d'inchiostro | CAMPAGNA | ✅ |
| la luce del bordo, bianca tinta col colore del girone, accesa solo davanti | CAMPAGNA | ✅ |
| i puntini al centro delle strade disegnate da Codex (trovate dal colore: chiari sulla strada, azzurri sulla strada segreta (solo quando è trovata); velati fin dove è chiuso; bozze di Claude) | CAMPAGNA | 🟡 |
| i livelli come monete d'ottone con lo spessore e l'anello inciso (Sergio, 29 nov, proposta B), larghe 42 e 56 dove sei (con l'alone), il numero centrato sul disegno delle cifre; grigie se chiuse, senza lucchetto (toccata, la moneta trema); il custode d'oro, 52, con la corona centrata; si accendono appena le tocchi, crescono sotto il mouse; dove sei le pedine ci stanno sopra come su un piedistallo | CAMPAGNA | ✅ |
| il cartellino del livello (Sergio, 30 nov): numero e nome liberi a 16 col contorno scuro (senza riquadro), sotto sempre le stelle che il livello dà (accese quelle prese, vuote le altre), sopra il girone, più in alto di alberi e rovine (Sergio: «non devono interferire con la mappa»), appeso a un filo che scende sempre dritto in verticale alla sua moneta (Sergio, 2 dic); ognuno sopra la sua moneta, su una delle due altezze, la più bassa dove non tocca altri cartellini e nessun filo li attraversa (al massimo spostato di lato finché la moneta resta sotto il cartellino); oro dove sei, grigio se chiuso; toccarlo è toccare il livello; sparisce in dissolvenza quando le pedine partono e quando il girone si inclina | CAMPAGNA | ✅ |
| le pedine: le teste dell'apprendista e del Fabbro col contorno d'inchiostro spesso (Sergio, 30 nov; bozza ritagliata dalle pedine di WB-101 e WB-102 finché Codex non fa WB-104): saltano dritte di livello in livello lungo la strada (dal 3 all'1 passano dal 2, una scorciatoia aperta la prendono), ogni salto da 0,16 a 0,38 s secondo la distanza, il Fabbro subito dopo; su un luogo chiuso l'apprendista fa no e la moneta trema | CAMPAGNA | 🟡 |
| il nome del girone «I · LIMBO» al centro della parete | CAMPAGNA | ✅ |
| le nuvole sopra la strada segreta (WB-115, Sergio 2 dic, proposta A): due nuvole del Limbo dritte, sempre lì, dicono senza scritte che la strada si fa a testa in giù | CAMPAGNA | ✅ |
| il regalo del Fabbro sulla strada segreta, sotto l'incudine: moneta come quella del custode con l'incudine al posto della corona (WB-117), pulsa finché il regalo aspetta, grigia prima e dopo | CAMPAGNA | ✅ |
| la strada segreta che si svela (Sergio, 2 dic): nascosta finché non trovi il segreto, poi la prima volta si disegna puntino per puntino (0,045 s l'uno, ognuno con un piccolo rimbalzo) dal livello di partenza; passando dal regalo la moneta diventa d'oro con le scintille e il suono della moneta; ricordata sul telefono (`p.svelati`) | CAMPAGNA | ✅ |
| GIOCA in basso a destra col livello dove stanno le pedine, o «LUOGO · IN ARRIVO» | CAMPAGNA | ✅ |

