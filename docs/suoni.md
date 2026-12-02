# Suoni e musiche

Il piano del suono, approvato da Sergio il 30 nov («Mi piacciono le consigliate nei suoni
della fucina, procediamo») sulla pagina https://claude.ai/artifact/GQaHsvw2qoJzFapipP1scE ,
che ha anche la lista completa dei momenti sonori (circa 100, con la priorità) e gli
esempi da ascoltare.

## Identità: A, Forgia a fumetto

Metallico, esagerato, ironico, caldo. Incudine, mantice, catene e braci suonati come in un
cartone animato: attacco netto, coda corta, piccole esagerazioni. Si deve capire cosa
succede anche a occhi chiusi, e i suoni devono essere dello stesso mondo dei disegni
(Filo di brace).

- **Quello che conferma è caldo** (metallo battuto, brace); **quello che annulla o chiude è
  freddo** (vetro, ghiaccio).
- Ogni famiglia d'armi ha il suo materiale anche nel suono (quando si equipaggia, quando spara).
- Niente parole vere nelle voci: battute dei bot, Favilla e Fabbro farfugliano a sillabe
  inventate, una voce per personaggio.
- Scartate: B "Inferno giocattolo" (piacevole nei menu, ma le esplosioni perdono forza e il
  fuoco sembra finto) e C "Ferro e brace" (epica e pesante: sul telefono i bassi si perdono,
  stanca nelle partite corte, non ha l'ironia dei disegni).

## Da dove vengono

- **Effetti**: librerie gratuite con licenza commerciale libera (Kenney CC0, Sonniss GDC Game
  Audio Bundle, Freesound solo CC0) più generatori AI per i suoni particolari (Voragine,
  Giano, leva del Limbo...), con la licenza commerciale del piano usato. Ogni file nuovo
  scrive da dove viene in `client/assets/README.md`.
- **Musica**: un compositore, per ultima, quando gli effetti hanno fissato lo stile; prima
  si fanno prove con l'AI solo come riferimenti da dargli.
- Ordine: prima i P1 (si sentono in ogni partita: turno, salto, passi, spari, esplosione,
  colpo, KO, tocco dei pulsanti, equipaggiare, vittoria e sconfitta), poi P2 e P3 a ondate
  per area.

## Nel gioco: `client/ui/audio.lua`

Il gioco nomina il **momento**, mai il file: `audio.play("esplosione", { gain =, speed = })`.
Nel modulo ogni momento dice quale suono suona (un componente `.sound` dell'oggetto `game`
di `client/main/main.collection`), il suo volume, quanto cambiano a caso tono e volume ogni
volta (`var`, ±6% al massimo; 0 dove chi chiama suona una scala, come i punti che salgono) e
quante copie possono suonare insieme (`max`, di base 4; 12 suoni in tutto).

Oggi molti momenti usano come segnaposto uno dei 18 suoni vecchi. Un suono nuovo per un
momento è un componente `.sound` nuovo in `main.collection` e una riga in `M.MOMENTS`: chi
chiama non cambia.

Gruppi (il campo `group` dei `.sound`): `effetti` (battaglia), `interfaccia` (menu e premi),
poi `musica` e `voci`. Il volume di un gruppo: `audio.volume("effetti", 0.8)`; i cursori
nelle IMPOSTAZIONI arrivano con i primi suoni nuovi ([impostazioni.md](impostazioni.md)).
Con l'app in secondo piano `client/main/phone.lua` abbassa `master`, che tace tutto.

Formati: effetti in OGG mono, corti; musica in OGG stereo a qualità media, caricata solo
quando serve. Budget indicativo: 3-4 MB di effetti, 1-2 MB per brano.

Da fare quando arriva la musica: abbassarla da sola sotto un'esplosione grossa, un KO o una
vignetta grande. Quando arrivano gli effetti nel mondo: volume e lato (sinistra o destra)
che seguono la camera.

## Suoni fatti finora e da dove vengono

Prima ondata dei P1 (30 nov), 19 file fatti da `python3 tools/suoni/forgia.py CARTELLA` con
i pacchetti di Kenney (kenney.nl, licenza **CC0**: nessun obbligo, nemmeno di citarli):
Impact Sounds, RPG Audio, Interface Sounds; la seconda (1 dic) anche Sci-fi Sounds (solo
lo splat della Pece) e Music Jingles. Gli zip sono nella cartella del progetto
(`suoni/kenney/`), non nel repository. Ogni suono è una ricetta di strati (file, ritardo,
volume, tono, a volte solo un pezzo del file) scritta in `forgia.py`: per ritoccarne uno si
cambia la ricetta e si rilancia.

| Momento | File | Fatto con |
|---|---|---|
| Il tuo turno (e il VIA) | `turno` | campana pesante + metallo pesante |
| Conto 3-2-1 | `conto` | metallo leggero + click |
| Passi | `passo1`...`passo5` | passi sull'erba, più bassi e smorzati, volume basso (1 dic, Sergio: sembravano tacchi) |
| Salto | `salto` | stoffa, solo il primo fruscio |
| Atterraggio | `atterra` | impatto morbido + un filo di passo, smorzato |
| Arma presa in mano | `equipaggia` | fibbia di metallo + coltello sfoderato |
| Non si può | `rifiuto` | legno leggero, più basso |
| Colpo sul corpo | `botta1`...`botta3` | pugno + un filo di latta |
| Terreno che crolla | `crollo` | piccone su roccia |
| Cassa presa | `cassa` | tavola + click di metallo |
| Tocco di una piastra dei menu | `tocco` | click morbido + un filo di metallo, volume basso (1 dic, Sergio: il primo era «troppo invasivo») |
| Indietro, esci, chiudi | `indietro` | vetro, più basso |
| Partita trovata | `trovata` | due campane, la seconda una quarta sopra |
| Esplosione (anche Cannonata e la leva) | `esplo1`...`esplo3` | pouf sordo sintetizzato + sassi + tonfo morbido |
| KO | `ko` | tonfo morbido + rintocco lontano + pouf |
| Sparo del Lanciarune e della Trivella | `sparo` | sbuffo d'aria + tonfo morbido |
| Lanci (Uovo, Giano, globo, Falcetto, Vortice, Maglio, Pugno) | `lancio` | fwip d'aria leggero |
| Schegge | `schegge` | tre fwip piccoli in fila |
| Cecchino e Tonante | `cecchino` | toc di legno + sbuffo stretto |
| Rimbalzo del Cecchino | `rimbalzo` | toc di legno leggero |
| Mantice | `mantice` | sbuffo lungo + cigolio appena |
| Lama che fende (e il Falcetto che torna) | `fendente` | fwip sottile |
| Lama o Falcetto che prendono | `lama` | coltello, smorzato |
| Pugno che prende | `pugno` | pugno + tonfo morbido |
| Maglio che batte | `maglio` | legno pesante + tonfo morbido |
| Affondo | `affondo` | soffio rapido |
| Catena del Patto lanciata | `catena` | sbuffo e maglie che tintinnano mentre vola (2 dic) |
| Rampino | `rampino` | fibbia + fwip |
| Pece | `pece` | splat smorzato |
| Petardo | `petardo` | pouf piccolo + toc |
| Cura | `cura` | tre colpetti di metallo che salgono (do-mi-sol) + campana + luccichio d'aria |
| Carica della forza | `carica` | tic + filo di metallo, più acuto a ogni tacca del 5% |
| Ultimi 5 secondi per agire | `ultimi` | tic d'orologio + metallo, più acuto a ogni secondo |
| Vittoria, sconfitta | `vittoria`, `sconfitta` | stacchetti di tamburo d'acciaio (STEEL02 che sale, STEEL07 che scende) |
| In volo (anelli): Lanciarune, Uovo/Pece/Petardo, Falcetto, Vortice, Trivella | `volo_runa`, `volo_miccia`, `volo_falcetto`, `volo_vortice`, `volo_trapano` | soffi d'aria sintetizzati: caldo con qualche scintilla, sibilo crepitante (miccia), che pulsa girando, basso e lento, che vibra veloce |

| Il cartello IL TUO TURNO che atterra | `annuncio` | tonfo morbido + fwip |
| Teletrasporto | `teletrasporto` | aria risucchiata + pop |
| Giano che scambia | `scambio` | due fwip che si incrociano + tin |
| Stelle del sigillo | `stella` | campanella, più acuta a ogni stella |
| Colpo in testa | `testa` | bonk di legno + ding |
| Paracadute che si apre, che si chiude | `paracadute`, `paracadute_chiude` | stoffa |
| Scudo su, colpito, rotto | `scudo`, `scudo_colpo`, `scudo_rotto` | piastra + metallo; piastra pesante; vetro |
| Trappola posata, che scatta, che si libera | `posa`, `tagliola`, `libera` | cuoio; scatto + metallo; clic + stoffa |
| Rinascita dopo il KO | `rinascita` | soffio che sale + campanella |
| Fenice dei Sigilli | `fenice` | vampata che crepita + campana |
| Cannonata: la miccia, la palla che atterra | `miccia`, `palla` | clic + sfrigolio; tavola + tonfo |
| Rampino che aggancia | `aggancio` | clic + metallo |
| Catena che risucchia | `risucchio` | soffio che scende |
| Leva (la mappa che gira e atterra) | `leva` | scatto, cigolio, soffio lungo, pouf + sassi |
| Pericoli: raffica, grandine, massi, acqua, tombe, ponte, ali | `raffica`, `grandine`, `massi`, `acqua`, `tombe`, `ponte`, `ali` | soffio lungo; colpetti fitti; rimbombo + sassi; splash + soffio; pietra + cigolio; cigolii; due battiti di stoffa |
| Ultimo giro (punti doppi) | `ultimo_giro` | due rintocchi |
| Arma che torna (Lama) | `ricarica` | clic + metallo |
| Trampolino | `molla` | tavola + fwip |
| Trivella nel terreno | `scavo` | piccone smorzato |
| Cassa che arriva | `cassa_cade` | tavola + cuoio |
| Remo di Caronte | `remo` | soffio + splash |
| Porte della home e ZAINO | `porta` | soffio |
| Qualcuno in coda o nella sala | `arriva` | campanella |
| Comprare, barattare, fondi | `compra` | manciata di monete |
| Potenziare | `potenzia` | incudine + campanella |
| Fornace: la goccia che salta, la gemma | `salto_goccia`, `gemma` | tonfo; campanella acuta |
| Tabellone: pedina che atterra | `pedina` | legno leggero |
| Stelle di fine livello | `stella` | campanella, più acuta a ogni stella |
| Vignette: si apre, pagina, VAI, battuta nella striscia | `vignetta`, `pagina`, `vai`, `battuta` | libro che si apre, pagina, libro che si chiude + filo di metallo, foglio posato |
| Menu: scheda che cambia, pezzo provato, indossato, POTENZIA | `scheda`, `prova`, `indossa`, `finestra` | pagina; cintura; fibbia + scatto; soffio + legno |
| Stati: brucia, lento, incrinato | `brucia`, `lento`, `incrinato` | soffio che crepita; soffio che scende; piastra + vetro |
| Catena che si spezza, ultima resistenza | `catena_rotta`, `resiste` | pentola + monete; campana bassa + tonfo |
| Punti che salgono | `punto` | click + filo di metallo |
| Monete, Ossidiana | `scaglia` | metallo leggero acuto, smorzato |
| Esperienza | `xp` | metallo leggero, smorzato |
| Livello | `livello` | tre campane che salgono |
| Martello (firma, commesse, Fornace) | `martello` | metallo medio + legno |
| Globo | `globo` | due colpetti di metallo, il secondo più acuto |
| Goccia della Fornace sul muro | `toc` | piastra leggera, smorzata |
| Goccia della Fornace | `colpo` | tonfo morbido + legno |
| Fune che si spezza | `strappo` | colpo d'accetta + fwip che cade |
| Scatto di un pezzo | `scatto_carica`, `scatto_colpo1`...`3`, `scatto_boom`, `scatto_titolo`, `scatto_riga` | fibbia e mantice che sale; tre colpi d'incudine; pouf; legno e piastra; colpetto |
| Voragine: il cerchio che risucchia | `voragine` | soffio che gira e scende verso il centro, poi un pouf sordo (al posto dell'esplosione) |
| Catena del Patto che arriva: morde, o manca | `morso`; `aggancio` piano | scatto di ferro + colpo sordo; clic e metallo |
| Chiave presa: vola nell'HUD e si posa | `chiave` | scatto + campanella, fwip lungo l'arco, tin quando si posa |
| Giano che non scambia (anche sulla barca di Caronte) | `sfuma` | soffio che crepita e si spegne |
| Un giocatore esce dalla partita | `indietro` più basso | vetro (freddo: chi se ne va) |
| Caronte sbalzato a terra, di nuovo sulla barca | `atterra`; `remo` | |
| Strada segreta del tabellone che si disegna | `segreto` | incudine bassa + tre campanelle lontane che salgono, luccichio |
| SIGILLI: − e + tenuti premuti che ripetono | `punto` | lo stesso clic dei punti, più acuto col +, più basso col − |
| Fornace: la colata nello stampo | `fusione` | bolle + sfrigolio |

1 dic, Sergio: «troppo futuristici [...] mi servono suoni semplici, come soffi di un colpo
che si muove in aria, non così impattanti [...] tutto più soft e meno esagerato» e «quelli
futuristici vanno cambiati tutti, anche quelli precedenti». Niente laser, motori né note
sintetizzate: soffi e tonfi d'aria (`soffio` e `pouf` in `forgia.py`, rumore filtrato), legno,
stoffa, e il metallo solo dove conferma. Volumi della battaglia più bassi.

I suoni in volo sono `.sound` con `looping: 1`: il gioco ogni frame dice quali devono suonare
(`audio.hold`, dai colpi in volo della simulazione) e il modulo accende e spegne.

Con la seconda ondata i P1 ci sono tutti. Poi: i P2 (menu, premi, Fornace) e i cursori del
volume.

Il motore tiene di base 32 componenti suono: `[sound] max_component_count` in
`client/game.project` è a 128, come i suoni diversi (`max_sound_data`): oggi ne usiamo 123 (quinto giro, 2 dic). Alzarlo a 192 (1 dic) blocca la home nella simulazione (il 2 dic con 192 lo scenario base è passato: va riprovato quello della home): prima di superare 128 va capito perché.


Ritardo (1 dic, Sergio: «ho la sensazione che ogni tanto i suoni lagghino»): il motore manda
all'altoparlante blocchi di `[sound] sample_frame_count` campioni e ne tiene alcuni in coda;
di base 768 (circa 17 ms l'uno), ora 512 (circa 11 ms), così la coda pesa un terzo in meno.
Se sul telefono si sentono scricchiolii, si torna a 768. I file partono dove il suono arriva
al 2% del picco (`forgia.py`), non dal primo fruscio quasi muto. Online il tuo colpo suona
quando il server lo rimanda indietro, come si vede: lì il ritardo è quello della rete.