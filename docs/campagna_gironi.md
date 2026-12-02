# La campagna dei gironi

Documento di riferimento per la campagna dopo il Cortile e la Forgia: nove gironi
dell'inferno, Lucifero, poi purgatorio e paradiso. Approvato da Sergio l'11 novembre 2026
(tutte e otto le scelte consigliate, più i due ritocchi qui sotto). La pagina con le
schermate disegnate, i grafici e le alternative scartate è
https://claude.ai/artifact/2GwyRT7Q7b1XD86KXFNTCh (stesso indirizzo sempre).
Le decisioni sono in [decisioni/progressione.md](decisioni/progressione.md); questo file
è la descrizione completa. Chi tocca la campagna lo legge prima e lo aggiorna.

## Le regole di Sergio che valgono per tutti

1. **Sulla mappa della campagna si vedono tutti e nove i gironi** (Sergio, 11 nov, 17:15,
   che sostituisce la regola del mattino «non si vede oltre il prossimo bloccato»: gli piaceva
   di più la mappa con tutti i gironi visibili). I gironi bloccati si capisce che sono
   disabilitati (più scuri), il lucchetto con «si apre battendo il custode» sta a destra del
   girone o dentro il girone stesso, e **si espande solo un girone sbloccato**: chi è arrivato al
   Limbo può espandere solo il Limbo; sbloccati gli altri, si espandono. Purgatorio e paradiso
   restano invisibili: sulla mappa ci sono solo i nove gironi (il finale non deve sembrare
   un finale a metà). Il numero dei gironi non è più un segreto.
2. **I pericoli dei gironi valgono anche online** (Sergio, 11 nov, ritocco alla scelta 8):
   bufera, grandine, massi, acqua che sale, ghiaccio e ponti entrano nelle mappe della
   rotazione online per dare varianza, non solo nella campagna. Quindi ogni pericolo è
   nella simulazione (`client/sim/`), il server va in pari nella stessa PR (terreno in
   Go compreso, `go test ./server/`) e il protocollo si aggiorna se serve.
3. **Le mappe di tutti i livelli si fanno subito e per ora si vedono tutte in ALLENAMENTO**
   (Sergio, 11 nov). Più avanti si sbloccheranno in Allenamento man mano che le vedi in
   campagna, ma finché non si decide si vedono tutte.
4. **Il girone dopo si apre battendo il custode**, non con le stelle: le stelle danno premi.
5. **La campagna non dà più pezzi** (Sergio, 11 nov, 18:10, scelte 22-25 di
   https://claude.ai/artifact/F5TiCLHXAqgPe7XUBi138A): i custodi non lasciano cadere l'elmo, le
   stelle dei gironi non danno stivali né sbloccano famiglie (stanno tutte nel negozio da
   subito; i custodi le indossano solo per figura). La campagna dà invece un **Buono del
   Fabbro**, che vale un pezzo a scelta: uno per la Battaglia della Forgia (insieme agli
   stivali del Fabbro e all'apertura dell'ARMERIA) e uno per la finale di ogni girone. Le
   stelle restano premi, ma senza pezzi.
6. Il Cortile (l'Addestramento) è l'antinferno; la Forgia viene dopo. Sull'imbuto
   stanno in alto, sopra i nove gironi.
7. Niente bot che barano: la difficoltà sale con i gradi del bot (1-10, `bot.GRADES`)
   e con regole che si vedono (più nemici, pericoli più forti, custodi con più vita).
   L'aiuto silenzioso dopo tre sconfitte resta.
8. **Le regole del Limbo valgono per tutti i gironi** (Sergio, 29 nov: «ricordiamoci queste regole
   per tutti i gironi»; gli altri gironi aggiungeranno poi le loro particolarità):
   - **Bot:** gradi e livelli dei pezzi a dente di sega dentro ogni girone (tabella in [Numeri](#numeri)),
     al massimo livello 20; i nemici portano il set della famiglia del girone, gli alleati (il Fabbro,
     Favilla) sono sempre uguali: grado 6 e i quattro pezzi del Fabbro al livello 10.
   - **Livelli:** una partita regolare, col draft. Scriptato solo quello che insegna il pericolo
     la prima volta (per il Limbo la prima leva vicina) e le vignette di chi ti guida, col disegno
     della mossa; chi parte non sta mai già sopra il pericolo.
   - **Disegni (Codex, schede WB-101 e WB-102):** solo arte di Codex, niente forme o sfumature disegnate
     da noi in mezzo ai suoi pezzi. Lo stile è quello della fetta del girone: china spessa, colori
     pieni, una luce e un'ombra piatte, nessuna scritta, nessun bagliore o texture. Disegni semplici,
     un luogo di Dante per livello, riconoscibile anche piccolo.
   - **Il girone sulla mappa:** la faccia vista dall'alto con la strada disegnata da Codex (pallini,
     nomi e tratteggio li mette il gioco); bordo a ellisse pulita con un contorno nero uniforme, che
     il gioco accende col colore del girone quando è in primo piano; muro esterno a strisce curve
     già piegate. Niente di alto sulla faccia (si schiaccia quando il girone si allontana): porte,
     castelli, ponti e custodi sono ritagli a parte. I personaggi sono pedine ferme che fanno solo un
     saltello, il Fabbro è quello vero della storia.
   - **Un solo segreto per girone, e porta al regalo** (Sergio, 2 dic): una sola strada segreta fra due
     livelli (Limbo: dal 2 al 4), e sulla strada c'è il regalo del Fabbro, la moneta d'oro con
     l'incudine (WB-117): il regalo è il premio per averla trovata. Non si spiega mai al giocatore e
     sul tabellone non ci sono scritte; lo suggeriscono solo le nuvole messe sopra la strada (nel Limbo:
     la strada si fa a testa in giù). La strada non si vede finché non la trovi (Sergio, 2 dic, proposta A):
     la prima volta che torni sul tabellone dopo il segreto si disegna puntino per puntino dal livello di
     partenza, accende il regalo quando ci passa e arriva al livello d'arrivo; dopo resta lì. Nel disegno
     di Codex quindi non c'è (WB-117, secondo giro). Il regalo è un pezzo a scelta fra tre, solo dei set di lancio,
     scelti in base a quello che hai (`wallet.BOARD_GIFTS`, sotto «La Bottega» del Limbo).
   - **La chiave in partita:** chi la prende la vede volare sotto l'obiettivo, in alto, e lì resta
     finché la partita non finisce (`client/battle/key.lua`).
   - **Materiali e custode cliente** (Sergio, 2 dic): la prima vittoria di ogni livello del girone dà
     1 materiale del girone (Limbo: la Piuma), così la commessa di benvenuto del custode è già piena
     quando lo batti. Battuto la prima volta, il custode diventa tuo cliente in un momento solo: sopra
     la fine del livello il suo busto chiede, la sua commessa è già piena, CONSEGNA la consegna lì e
     una riga dice che le commesse sono aperte (`client/menu/keeper_client.lua`, [commesse.md](commesse.md)).

## La trama

Favilla (l'aspetto è la versione B di WB-008, scelta da Sergio) è l'apprendista più
grande della Forgia: nell'Addestramento ti spiega le basi, nella Battaglia della Forgia è
la tua compagna di squadra, il Fabbro è il maestro fin dall'inizio. Vinta la Battaglia,
un artiglio di ghiaccio la prende e la porta nel Cocito: Lucifero, piantato nel lago fino
al petto, le ruba il calore per liberarsi (la sua fiamma bianco-azzurra è la più calda
dell'inferno). Il Fabbro ti guida fino al pozzo dei giganti, poi si ferma («il ghiaccio
spegne il fuoco»): da lì si va da soli. Lucifero si batte in tre fasi; quando cade, titoli
di coda e FINE, come se non ci fosse altro. Dopo i titoli la mappa si capovolge e
l'imbuto diventa la montagna del purgatorio; purgatorio e paradiso si fanno in 2 contro 2
con Favilla, contro l'Ombra di Lucifero. Le tavole illustrate seguono il fumetto a capitoli
del 4 novembre (nessuna animazione, solo vignette in grande).

## Numeri

| Capitolo | Livelli | Gradi del bot |
|---|---|---|
| Cortile (Addestramento) e Forgia | quelli che ci sono | 2 → 5 |
| I Limbo | 6 | 3 → 5 |
| II Lussuria | 6 | 3 → 6 |
| III Gola | 6 | 4 → 6 |
| IV Avarizia | 6 | 4 → 7 |
| V Ira | 6 | 5 → 7 |
| VI Eresia | 6 | 5 → 8 |
| VII Violenza | 7 | 6 → 8 |
| VIII Frode | 7 | 7 → 9 |
| IX Tradimento (con Lucifero) | 6 | 8 → 10 |
| Purgatorio | 9 | 7 → 9, con Favilla (alleata, grado 6) |
| Paradiso | 8 | 8 → 10, con Favilla (alleata, grado 6) |

**Pezzi dei bot, a dente di sega come i gradi** (Sergio, 29 nov): in ogni girone il livello dei pezzi
dei bot nemici sale verso il custode e nel girone dopo riparte un po' più in alto, mai oltre il 20;
anche quanti pezzi. Ogni girone ha la sua famiglia. I numeri stanno in `client/sim/campaign.lua`
(`CIRCLES`):

| Capitolo | Livello dei pezzi | Pezzi | Famiglia |
|---|---|---|---|
| Forgia | 1 → 3 | 1 → 2 | Fabbro |
| I Limbo | 2 → 5 | 2 → 3 | Vuoto |
| II Lussuria | 4 → 7 | 2 → 3 | Corvo |
| III Gola | 5 → 9 | 3 → 4 | Leviatano |
| IV Avarizia | 7 → 11 | 4 | Fabbro |
| V Ira | 8 → 13 | 4 | Leviatano |
| VI Eresia | 10 → 15 | 4 | Fornace |
| VII Violenza | 11 → 17 | 4 | Fornace |
| VIII Frode | 13 → 18 | 4 | Vuoto |
| IX Tradimento | 15 → 20 | 4 | Corvo |

**Livello e carattere dei bot** (Sergio, 30 nov: «oltre all'equip anche i livelli devi gestire dei bot,
con dei rami delle statistiche che danno un carattere ai bot di ogni girone»): anche il livello del
giocatore dei bot nemici va a dente di sega, e i suoi punti dei Sigilli vanno nei rami del girone, il
primo fino in cima e poi il secondo, coi poteri scelti (scelte di Claude, `campaign.RAMI`). I pezzi, il
livello e i rami si vedono sulle carte prima della partita e i pezzi anche addosso ai bot.

| Capitolo | Livello | Rami (carattere) |
|---|---|---|
| Forgia | 1 → 3 | Fucina, poi Corazza: colpiscono e spingono |
| I Limbo | 2 → 6 | Ali (salto lungo, ali e globo di riserva, piedi di gatto), poi Corazza: anime leggere, sospese |
| II Lussuria | 5 → 10 | Ali (corsa, salto in aria, globo lesto, doppio Rampino), poi Fucina: sempre in movimento, come nella bufera |
| III Gola | 8 → 14 | Corazza (vita, radici, cura, radici profonde, scudo doppio), poi Fucina: pesanti |
| IV Avarizia | 12 → 18 | Fucina (trappole, cassa piena), poi Corazza: accumulano |
| V Ira | 16 → 23 | Fucina (uovo che brucia, colpo di grazia), poi Ali: attaccabrighe |
| VI Eresia | 20 → 28 | Fucina (brucia e brucia il doppio), poi Corazza (pelle di brace): il fuoco delle tombe |
| VII Violenza | 24 → 33 | Corazza (scudo pronto, pelle di brace, fenice), poi Fucina: duri da buttare giù |
| VIII Frode | 28 → 38 | Ali (globo lesto, corda lunga, scia d'ombra), poi Fucina: ingannano |
| IX Tradimento | 33 → 45 | Corazza (ossa di pietra, scudo pronto, ultimo respiro, scudo doppio), poi Ali: il ghiaccio |

Il giocatore atteso del collaudo ha lo stesso livello e gli stessi rami dei bot.

**Gli alleati** (il Fabbro, Favilla) sono sempre uguali (Sergio, 29 nov): grado 6 e i quattro pezzi
del Fabbro al livello 10, più forti dei bot dei primi gironi e più deboli di quelli degli ultimi.
L'aiuto silenzioso non li tocca (`ALLIES`).

Ogni girone ha la stessa ossatura: scopri il pericolo (intro o fuga), usalo in un duello o
in un rompicapo, un 2 contro 2 col Fabbro o un'orda, poi il custode. I tipi di livello:
intro, fuga, duello, rompicapo, squadra, orda, resisti, raccolta, speciale, passaggio,
custode. I verbi che mancano nel motore (`resisti`, `raccogli`, `proteggi`, `arriva primo`)
si aggiungono come dati in `client/sim/missions.lua`.

## Interfaccia

Dalla home la CAMPAGNA apre la mappa a imbuto in sezione, già sul girone dove sei; si
scorre in verticale. Tre schermate: l'imbuto (tutti e nove i gironi: finiti con le stelle, aperti, bloccati disabilitati col
lucchetto a destra o dentro), la porta del girone (numero romano, nome, verso di Dante, pericolo, cosa
conviene, custode, ENTRA) e il sentiero (i livelli in fila sul bordo dell'anello, il
custode si apre dopo i primi quattro). Battuto il custode l'anello si incrina e la camera
scende (solo la prima volta, saltabile). Tutto disegnato in codice come il resto dell'interfaccia
(`client/ui/kit.lua`); lo stile finale dei custodi e dei colori lo decide Gabriella.

## I gironi

Colori, pericoli, livelli e custodi di ogni girone. Le anime e i nomi sono di Dante, il
tono è da cartone: niente supplizi crudi. Le mappe dei livelli vanno disegnate con la regola
dei colori della campagna (sfondo più scuro e spento del terreno, terreno più spento dei
personaggi; attenzione al rosso della squadra sui gironi rossi).

### Forgia — la casa dei diavoletti, dopo il Cortile

- Verso: «Per me si va ne la città dolente» (Inf. III, 1)
- Storia: Esiste già. Cambia il nome del capitolo e la Battaglia della Forgia finisce col rapimento di Favilla (prima tavola).
- Mappa: Forgia dei Titani (c'è).
- Pericolo: Nessuno: si imparano le basi.
- Conviene: Le basi; dalle casse le armi che l'Addestramento non presenta. Gradi del bot: 2 → 5.
- Colori: #2a1410 #5a2a1a #ff7a1a #ffd27a
- Livelli (rifatti il 15 nov, Sergio: dopo l'Addestramento restano da insegnare solo il baratto e
  le casse; poi solo partite vere, con le casse e i punti, da vincere):
  1. **Il baratto del Fabbro** (lezione, senza punti né stelle): il Fabbro spiega e mostra il
     baratto (il secondo attacco scambiato con un globo) e la cassa che cade dal cielo
  2. **Primo sangue** (duello): contro il grado 2
  3. **Fuori portata** (squadra): con Favilla (grado 3) contro il cecchino sull'isola (grado 3)
     e uno di grado 2
  4. **Giù dal bordo** (duello): sulla fossa contro lo spingitore (grado 3, il dente della sega)
  5. **Il codardo** (duello): grado 4, il bot evoluto per morire poco (lo specialista «sopravvissuto»)
  6. **Il Fabbro** (custode): grado 5
  7. **Battaglia della Forgia** (squadra): con Favilla (grado 5) contro il Fabbro (grado 5) e il
     cecchino (grado 3); alla fine l'artiglio prende Favilla
- Custode **Il Fabbro** (vita 180): Com'è oggi: tanta vita e il Maglio. È l'esame del maestro. Dopo il rapimento diventa la tua guida fino al pozzo dei giganti (il ruolo di Virgilio) e tuo compagno nei 2 contro 2 dell'inferno.

### I · Limbo — Il castello dei sette muri

- Verso: «sanza speme vivemo in disio» (Inf. IV, 42)
- Storia: Anime sospese, né buone né cattive. Per passare nel vero inferno bisogna attraversare l'Acheronte, e Caronte i diavoletti non li traghetta.
- Mappa: Mura a gradoni di un castello in rovina, colonne spezzate, un ruscello in basso, nebbia grigio-verde e luce pallida dall'alto. Quasi simmetrica: va bene anche online.
- Pericolo: La leva (Sergio, 27 nov 2026, al posto della gravità ridotta): sta su una borchia d'acciaio qualsiasi; chi la colpisce o la tocca capovolge la mappa, il tempo si ferma un secondo per vedere dove si atterra, poi tutti cadono. Dopo salta su un'altra borchia, lontano da chi l'ha tirata. Regole in [pericoli_mappe.md](pericoli_mappe.md).
- Conviene: Paracadute, pensare a dove si cade, tiri sulla leva al momento giusto. Gradi del bot: 3 → 5.
- Colori: #1d2522 #55665e #d9cfa8 #a9bdb3
- Livelli:
  1. **Lasciate ogne speranza** (squadra, nel gioco dal 27 nov): tu e il Fabbro (grado 3) contro due anime normali (gradi 3 e 2), partita ai punti. Il Fabbro dice la leva una volta sola, al primo turno; poi solo una battuta quando qualcuno vola fuori (Sergio). Dal 29 nov è una partita regolare, col draft (Sergio): scriptati solo la prima leva, sulla borchia 14 a pochi passi alla tua destra (parti sul gradino prima), e la vignetta d'apertura del Fabbro, col disegno della leva.
  2. **Sottosopra** (duello; era «Senza peso»): Un'ombra testa calda che tira da lontanissimo. Per il resto è un livello normale (Sergio, 29 nov). Nella nicchia sotto l'arco in mezzo alla mappa c'è la chiave: si prende solo passandoci sopra (anche saltando), non col rampino attraverso il bordo, quindi il modo buono è con la mappa capovolta. Chi vince con la chiave e con la mappa sottosopra alla fine apre il passaggio segreto dal 2 al 4. Al giocatore non si dice niente. L'ombra preferisce un po' la mappa dritta (tira anche alla leva per rimetterla dritta, circa una volta su tre quando la trova capovolta) e all'ultimo giro non tocca la leva, neanche per un errore di mira: l'ultima parola è tua (Sergio, 29 nov).
  3. **I sette muri** (rompicapo, una stella sola: fatto): non ti muovi, niente tempo né turni, solo il Lanciarune e dieci colpi (sette sigilli, la leva, due di margine). Quattro sigilli si raggiungono solo a mappa dritta e tre solo capovolta, dal punto dove ricadi dopo il giro; la leva resta sulla sua borchia e la colpisci da tutti e due i versi. Nessuno ti fa male (Sergio, 29 nov). Sigilli provvisori: le rune, finché Codex non disegna i veri (WB-103).
  4. **Il ruscello** (squadra): un 2 contro 2 normale col Fabbro, col draft, contro due ombre (gradi 4 e 3) (Sergio, 30 nov). La chiave murata e il guado dal 4 a Caronte non ci sono più (Sergio, 2 dic: un solo segreto per girone).
  5. **Gli spiriti magni** (squadra): un altro 2 contro 2 normale col Fabbro, contro due spiriti magni (gradi 4 e 4) (Sergio, 30 nov; era un'orda).
  6. **Caronte** (custode): Sull'Acheronte, la mappa del Limbo senza il ponte ad arco: il fiume largo in mezzo fra le due rive.
- **La Bottega** (la moneta d'oro con l'incudine sul tabellone, sulla strada segreta dal 2 al 4) non è un livello: è un regalo del Fabbro (Sergio, 30 nov: «non farei un livello, ma un regalo ... puoi scegliere tra 3 pezzi»). Dal 2 dic (Sergio) si apre solo trovando il segreto di Sottosopra ed è il premio della strada segreta. Tre pezzi da scegliere, solo dei set di lancio (per ora le cinque famiglie: fabbro, corvo, fornace, leviatano, vuoto), con la regola «completa quello che hai»: prima le famiglie di cui hai più pezzi, un pezzo che non hai per famiglia, tre famiglie diverse finché ce ne sono; al livello dei pezzi degli ultimi nemici del girone (+5). Li provi addosso come nello ZAINO, PRENDI ne fa tuo uno e lo indossa, la Bottega chiude. Uscendo senza scegliere il regalo aspetta. Se hai già tutto, il regalo è un Buono del Fabbro (`wallet.BOARD_GIFTS`, `wallet.LAUNCH_SETS`).
- Custode **Caronte** (vita 200): Sta sulla barca in mezzo al fiume e colpisce col remo, che spinge come il Mantice verso l'acqua. Il fiume butta fuori. A ogni giro la barca affonda di un gradino: lui diventa più facile da colpire, ma anche tu sei più vicino all'acqua. **Piano del livello** (Sergio, 30 nov: «per Caronte mi fido della tua proposta», la proposta «La barca si ribalta»): duello sulla mappa del Limbo, con la leva. Caronte non cammina: sta in piedi sulla barca nel fiume, a ogni suo turno tira col remo (spinge come il Mantice, verso l'acqua) o lancia da lontano. A ogni giro la barca scende di un gradino, fino al bordo dell'acqua. Se colpisci la leva la mappa si capovolge e Caronte cade dalla barca: per un turno resta a terra, non attacca, prende il doppio dei danni e si può spingere fuori; al turno dopo torna sulla barca. Nessuna vignetta spiega la leva: è la stessa dei livelli prima. In battaglia Caronte è un ritaglio a tre pose (in piedi, colpo, caduto) con remo e barca a parte, dal personaggio di WB-086: scheda WB-106. **Nel gioco** (Claude, 1 dic): la mappa `acheronte` (il Limbo senza ponte e senza le sue due borchie, solo campagna); le regole in `client/sim/ferry.lua` (sulla barca niente lo sposta; capovolto cade, salta il turno dopo, prende il doppio; al turno dopo tira lui la leva e torna a bordo), il remo è il suo Mantice più lungo e forte, e i suoi colpi fanno 1,5 volte il danno. La barca **parte in alto sopra il fiume, più su delle rive, e scende di 22 a giro fino all'acqua**: dal fiume, sotto le rive, non colpiva quasi mai (il bot normale vinceva il 92-100%); così il bot normale ne vince il 75%. Disegno in `client/battle/ferry.lua` (pose, remo come bastone dietro di lui, barca tagliata dall'acqua) e la sua testa nell'ordine dei turni; i ritagli da `tools/grafica/caronte.py` (fogli 2 di WB-106). **Bot vero** (Sergio, 1 dic: «deve essere capace di navigare veramente a destra e sinistra»): in barca naviga fra le rive e allunga il remo per 4 colpi; i colpi che non toccano nessuno sbattono sull'acqua e lanciano uno schizzo a pallonetto (l'onda); sulla barca si può stare, ma chi c'è all'inizio del suo turno prende la furia (4 colpi pieni e una spinta in acqua). A mappa girata la barca cade col mare: Caronte è a terra, un bot normale col remo corto (260) e il teletrasporto; al suo secondo turno a terra tira lui la leva col remo e torna in barca. Niente più barca che scende né stordito. **Più forte** (Sergio, 1 dic): remo 420 attraverso i muri, schizzi che partono dall'acqua e volano come i missili (il bot calcola angolo e forza), col draft, senza doppio danno a terra; il bot normale senza draft vince il 50%.

### II · Lussuria — La bufera

- Verso: «La bufera infernal, che mai non resta» (Inf. V, 31)
- Storia: Minosse giudica chi entra. Con due diavoletti non sa cosa fare, allora ti giudica a modo suo.
- Mappa: Scogliere spezzate a zig-zag, una gola in mezzo, nubi viola e lampi. Spuntoni d'acciaio indistruttibili dove aggrapparsi col Rampino.
- Pericolo: La bufera: a fine giro una raffica sposta tutti i corpi (non i colpi) di un passo a destra o a sinistra. Una freccia dice per tutto il giro da che parte soffierà. L'eccezione al «niente vento», solo qui e da Lucifero.
- Conviene: Rampino, Mantice, uccisioni nel vuoto.. Gradi del bot: 3 → 6.
- Colori: #1b1229 #4b2d6b #e05fa8 #c9b8ff
- Livelli:
  1. **La bufera infernal** (resisti): Resta sulle scogliere per tre giri: il bot vuole solo buttarti giù.
  2. **Coppie nel vento** (squadra): Tu e il Fabbro contro due anime legate (Paolo e Francesca): si muovono sempre insieme.
  3. **Aggrappati** (rompicapo): Tre bersagli oltre la gola: ci si arriva solo col Rampino sugli spuntoni.
  4. **Spingi col vento** (duello): I punti valgono doppio se il nemico cade nel vuoto con la raffica.
  5. **La ruina** (duello): Un cecchino sulla scogliera più alta, col vento contro.
  6. **Minosse** (custode): Sul trono in mezzo alla gola.
- Custode **Minosse** (vita 220): La coda è un rampino lunghissimo: nel suo turno afferra chi vede più vicino e lo scaglia su una cengia più in basso. Dietro un riparo non ti trova. Mentre la coda è tesa prende danno doppio.

### III · Gola — La piova eterna

- Verso: «Io sono al terzo cerchio, de la piova etterna, maladetta, fredda e greve» (Inf. VI, 7-8)
- Storia: Fango, grandine e neve nera. Cerbero sbarra la strada con tre bocche affamate.
- Mappa: Una conca di fango con tre collinette e una sporgenza alta da un lato. Pozze di fango che rallentano (lo stato «lento» c'è già).
- Pericolo: La grandine: a ogni giro tre chicchi enormi cadono dove un'ombra li annuncia dal giro prima. È la caduta delle casse, ma fa male.
- Conviene: Uovo (nel fango non rimbalza), Mantice.. Gradi del bot: 4 → 6.
- Colori: #1a1d1a #4a4931 #9aa36a #d8dde0
- Livelli:
  1. **Grandine** (intro): Arriva sulla sporgenza senza farti centrare: le ombre ti dicono dove non stare.
  2. **Nel fango** (duello): Duello fra le pozze: chi ci finisce è lento.
  3. **Il banchetto** (raccolta): Cinque casse cadono dal cielo: prendine più del bot.
  4. **Le tre bocche** (orda): Tre cagnacci piccoli e veloci: la prova di Cerbero.
  5. **Ciacco** (duello): Un'anima grassa con tanta vita: si fa prima a spingerla nel fango alto.
  6. **Cerbero** (custode): In mezzo alla conca.
- Custode **Cerbero** (vita 3 × 90): Un corpo enorme fermo al centro e tre teste, ognuna con vita, arma (Lanciarune, Uovo, Tonante) e turno suoi. Un'esplosione in una pozza vicina gli butta il fango in bocca e quella testa salta il turno, come fa Virgilio.

### IV · Avarizia — I massi

- Verso: «Pape Satàn, pape Satàn aleppe!» (Inf. VII, 1)
- Storia: Avari e prodighi spingono massi enormi e si scontrano urlando. Plutone, seduto sull'oro, ti vuole far pagare il passaggio.
- Mappa: Una valle a V con due pendii lunghi e un piano in mezzo; monete d'oro sparse, massi in cima.
- Pericolo: I massi: a ogni giro ne parte uno da ogni pendio e rotola verso il centro. Fanno male a chi trovano e, fermi, fanno da riparo. Sono un colpo grosso e lento che rotola.
- Conviene: Maglio (rimbalza), Tonante.. Gradi del bot: 4 → 7.
- Colori: #22180c #6e4a22 #e8b84a #a7782d
- Livelli:
  1. **Perché tieni?** (intro): Sali in cima al pendio contro i massi che scendono.
  2. **Avari e prodighi** (squadra): 2 contro 2 col Fabbro, i massi passano in mezzo.
  3. **Il tesoro** (raccolta): Più monete del bot in quattro giri.
  4. **Rotola** (rompicapo): Butta tre massi su tre bersagli, un colpo per masso.
  5. **Il prodigo** (duello): Un bot che usa tutto subito: piovono casse.
  6. **Plutone** (custode): Sul mucchio d'oro.
- Custode **Plutone** (vita 250): Ogni colpo che prende gli fa cadere monete. Nel suo turno, se ci arriva, le raccoglie e si cura. Se le prendi tu fai punti e lui resta ferito. Si vede tutto: le monete sono a terra.

### V · Ira — La palude Stige

- Verso: «Tutti gridavano: «A Filippo Argenti!»» (Inf. VIII, 61)
- Storia: Gli iracondi si picchiano nel fango, gli accidiosi borbottano sott'acqua. In fondo brillano rosse le mura di Dite. Flegiàs arriva di corsa sulla sua barca.
- Mappa: Isolotti nella palude, due torri con le fiaccole, le mura rosse di Dite sullo sfondo.
- Pericolo: L'acqua sale: dal terzo giro la palude sale di un gradino per giro e chi ci cade è fuori. Il finale classico dei giochi d'artiglieria, qui dentro la missione.
- Conviene: Globi del teletrasporto, Rampino, Affondo.. Gradi del bot: 5 → 7.
- Colori: #0d1a1c #23484a #4f8b8a #e0532f
- Livelli:
  1. **La palude** (intro): Arriva in cima alla torre prima dell'acqua.
  2. **Gli iracondi** (orda): Tre teste calde che si picchiano anche fra loro: tutti contro tutti.
  3. **Filippo Argenti** (duello): Il bot più rabbioso dell'inferno: attacca sempre, non si ripara mai.
  4. **I segnali** (rompicapo): Accendi le fiaccole delle due torri prima che l'acqua le spenga.
  5. **La barca** (squadra): 2 contro 2 col Fabbro sugli isolotti, con l'acqua che sale.
  6. **Flegiàs** (custode): Sulla palude.
- Custode **Flegiàs** (vita 260): Nel suo turno sperona: corre dritto sull'acqua da un lato all'altro (un Affondo lunghissimo) e travolge chi sta in basso. Prima di partire la scia si illumina: sali in alto e ti passa sotto. Dopo resta fermo e scoperto.

### VI · Eresia — La città di Dite

- Verso: «s'appressa la città c'ha nome Dite» (Inf. VIII, 68)
- Storia: Le porte di ferro rovente ti si chiudono davanti: ora è l'inferno intero a non volerti. Le Furie gridano dalle torri.
- Mappa: Dentro le mura: file di tombe aperte con le fiamme, torri di ferro (travi indistruttibili, come in Blastron), un cancello rovente.
- Pericolo: Le arche: le tombe si aprono e si chiudono a giri alterni. Chi sta dentro un'arca aperta brucia (lo stato c'è già); chiuse sono ripari.
- Conviene: Ripari, Uovo, bruciatura.. Gradi del bot: 5 → 8.
- Colori: #170b09 #3b1712 #ff5a1f #ffcc33
- Livelli:
  1. **Le porte chiuse** (intro): Supera le mura col Rampino e apri il cancello da dentro.
  2. **Le Furie** (orda): Tre cecchine sulle torri, tu sotto.
  3. **Le arche** (duello): Duello fra le tombe: aspetta che si chiudano.
  4. **Farinata** (speciale): Un'anima che non si muove mai, dritta nella sua tomba, ma con la mira perfetta.
  5. **Il messo** (squadra): 2 contro 2 col Fabbro: il cancello si è aperto.
  6. **Medusa** (custode): In cima alla torre più alta.
- Custode **Medusa** (vita 240): Alla fine del suo turno guarda: chi lei vede (linea dritta, nessun muro in mezzo) diventa di pietra e nel turno dopo non si muove, può solo sparare. Un raggio mostra prima dove guarda. Nascondersi conta più che colpire.

### VII · Violenza — Sangue, selva e sabbia

- Verso: «l'infamia di Creti» (Inf. XII, 12)
- Storia: Tre gironi in uno: il fiume di sangue bollente coi centauri, il bosco dei suicidi con le arpie, il deserto sotto la pioggia di fuoco. Il Minotauro fa la guardia.
- Mappa: Due mappe: il Flegetonte con la selva (fiume rosso in basso, alberi secchi che si spezzano) e il Sabbione (piatto, senza ripari).
- Pericolo: Il sangue bollente brucia chi ci cade; gli alberi fermano i colpi finché non li spezzi; sul sabbione piove fuoco (la grandine della Gola, ma brucia).
- Conviene: Cecchino, Lama, Affondo.. Gradi del bot: 6 → 8.
- Colori: #1a090c #8e1b22 #6b6274 #f2a65a
- Livelli:
  1. **Il Flegetonte** (fuga): Attraversa il fiume sui sassi sotto le frecce di tre centauri.
  2. **Nesso** (duello): Un centauro velocissimo: a ogni turno si sposta tantissimo.
  3. **La selva** (rompicapo): Spezza gli alberi giusti per aprire il tiro sui nidi.
  4. **Le arpie** (orda): Uccellacci che a ogni giro piombano su chi sta allo scoperto.
  5. **Il sabbione** (squadra): 2 contro 2 col Fabbro sotto la pioggia di fuoco, senza ripari.
  6. **Il Minotauro** (custode): Sul ciglio della frana.
  7. **Gerione** (passaggio): In groppa a Gerione: tre turni di caduta a spirale, colpisci i bersagli sulle pareti mentre passi.
- Custode **Il Minotauro** (vita 320): Nel suo turno carica in linea dritta (tre volte un Affondo). Se sbatte contro un muro resta stordito un giro e prende danno doppio. Mettiti davanti a un muro e salta all'ultimo.

### VIII · Frode — Le Malebolge

- Verso: «Luogo è in inferno detto Malebolge» (Inf. XVIII, 1)
- Storia: Dieci fossati di pietra con i ponti sopra. Comandano i Malebranche: diavoli come te, ma grossi e bugiardi, i bulli che da sempre prendono in giro i diavoletti.
- Mappa: Fossati a gradoni con archi di pietra indistruttibili; in fondo la pece nera che bolle.
- Pericolo: Ponti falsi: alcuni archi crollano appena ci metti piede; un colpo li fa tremare e te lo dice. La pece: chi ci cade resta incollato ed è fuori.
- Conviene: Tutto; gioco di squadra.. Gradi del bot: 7 → 9.
- Colori: #101112 #3a3d40 #9fbf3f #ff8a2a
- Livelli:
  1. **Malebolge** (fuga): Attraversa i ponti: alcuni crollano.
  2. **I Malebranche** (squadra): Tu e il Fabbro contro tre Malebranche.
  3. **La pece** (duello): Barbariccia: buttalo nella pece prima che ci butti te.
  4. **Il ponte che non c'è** (rompicapo): Malacoda ti indica la strada nella nuvoletta. Mente.
  5. **La fiamma antica** (speciale): Una fiamma che parla (Ulisse) racconta del suo ultimo viaggio verso una montagna in mezzo al mare. Proteggila da due Malebranche per tre giri.
  6. **I ladri** (duello): Ogni volta che lo colpisci, il ladro si scambia di posto con te.
  7. **Malacoda e la banda** (custode): Sopra la pece.
- Custode **Malacoda** (vita 4 × 100): Quattro Malebranche, due alla volta: quando uno cade un altro salta fuori dalla pece. Tu sei col Fabbro. Malacoda parla a ogni turno e metà di quello che dice è falso. Dopo, il Fabbro si ferma: «Il ghiaccio spegne il fuoco. Da qui vai da solo».

### IX · Tradimento — Il lago di Cocito

- Verso: «E quindi uscimmo a riveder le stelle» (Inf. XXXIV, 139)
- Storia: Il lago gelato, quattro zone sempre più fredde. Al centro, nel ghiaccio fino al petto, Lucifero. Il ghiaccio scricchiola: sta bevendo il calore di Favilla.
- Mappa: Lastre di ghiaccio piatte e larghe, facce di anime sotto la superficie (solo decoro), crepe. Al centro il pozzo.
- Pericolo: Ghiaccio: si scivola, e le esplosioni lo rompono. Sotto c'è acqua gelata: chi ci cade è fuori.
- Conviene: Precisione, Cecchino, Paracadute.. Gradi del bot: 8 → 10.
- Colori: #0a1424 #1f4e79 #bfe9ff #d4202a
- Livelli:
  1. **I giganti** (fuga): Nembrot parla una lingua che non esiste («Raphèl maì amècche zabì almi») e lancia massi. Arriva alla mano di Anteo, che ti cala giù.
  2. **Caina** (duello): Duello sul ghiaccio che scivola.
  3. **Antenora** (orda): Traditori che escono dal ghiaccio quando passi vicino.
  4. **Tolomea** (resisti): Ogni due giri ti congeli: puoi solo sparare. Resisti cinque giri.
  5. **Giudecca** (duello): Il bot più forte del gioco (grado 10), da solo, sul ghiaccio più sottile.
  6. **Lucifero** (custode): Al centro del lago. Vedi la sezione 7.
- Custode **Lucifero** (vita 3 fasi): Tre facce, sei ali, la gabbia con Favilla. Tre fasi con ripartenza: le facce, il disgelo, due fiamme.

## Lucifero (girone IX, un livello in tre fasi)

Un gigante piantato nel ghiaccio fino al petto, tre facce (rossa, gialla, nera), sei ali
che col vento di fine giro spingono tutti verso i bordi; al petto una gabbia con Favilla.
Se perdi riparti dalla fase in cui sei. Fase 1, le tre facce: ognuna è un bersaglio con la
sua vita e il suo turno (rossa Lanciarune a pioggia, gialla cecchino, nera soffio di ghiaccio
che rallenta). Fase 2, il disgelo: il ghiaccio si spacca in lastre e l'acqua sale a ogni
giro, le mani spazzano il lago; colpisci la gabbia finché si apre. Fase 3, due fiamme:
Favilla torna a combattere con te, due contro uno; si vince buttandolo nel pozzo al centro
(uccisione ambientale) o finendogli la vita.

## Purgatorio (9 livelli, dopo i titoli)

Alba, mare, erba e pietra chiara. Sempre 2 contro 2 con Favilla. Ogni cornice ha **una sola
regola** della lista bianca delle regole degli eventi, così costa poco. Sette segni sulle
corna del diavoletto che si chiudono uno alla volta.

| # | Cornice | Livello | Regola |
|---|---|---|---|
| 0 | Spiaggia | Catone | Tu e Favilla resistete tre giri contro Catone (insegna il 2 contro 2 con lei) |
| 1 | Superbia | I massi sulle spalle | Doppia vita, si muovono piano e saltano basso |
| 2 | Invidia | Lo specchio | I nemici copiano il tuo draft |
| 3 | Ira | Il fumo | La camera resta vicina: vedi solo attorno a te |
| 4 | Accidia | Di corsa | Metà tempo per turno, globi doppi |
| 5 | Avarizia | Faccia a terra | Niente salto: si cammina, Rampino e globi |
| 6 | Gola | L'albero | Le casse sono appese a un albero: solo il Rampino ci arriva; nemici magri e veloci |
| 7 | Lussuria | Il muro di fuoco | Un muro di fuoco taglia la mappa: i diavoli passano, le ombre nemiche no |
| 8 | Eden | Il Drago | Custode: i morsi scavano pezzi enormi di terreno e la mappa si rimpicciolisce |

## Paradiso (8 livelli)

Il più breve: cerchi concentrici di luce verso il centro. Pochi duelli, molte prove; gli
spiriti sono avversari leali. Il cattivo resta l'Ombra di Lucifero, fino al Primo Mobile.

| # | Cielo | Livello | Cosa succede |
|---|---|---|---|
| 1 | Luna | Le macchie | Rompicapo: metà dei bersagli sono riflessi, colpirli non conta |
| 2 | Mercurio e Venere | Le luci che danzano | Bersagli che si spostano e saltano a ogni giro |
| 3 | Sole | La corona | Dodici luci in cerchio, da colpire nell'ordine che si legge sopra |
| 4 | Marte | La croce | 2 contro 2 leale contro due spiriti guerrieri, senza globi |
| 5 | Giove | L'Aquila | Custode: sei luci con la loro vita, ogni due giri cambiano forma e posto |
| 6 | Saturno | La scala d'oro | Corsa in salita contro due ombre: vince chi arriva prima in cima |
| 7 | Stelle fisse | L'esame | Tre prove che ricordano l'Addestramento: un colpo, resisti, salva Favilla |
| 8 | Primo Mobile | L'Ombra | Custode finale: a ogni giro la gravità si gira; poi l'Empireo senza battaglia |

## Cosa serve nel motore

Basso: gravità diversa per missione, pioggia annunciata (come le casse), spinta a fine giro
con freccia, zone che bruciano o rallentano (gli stati ci sono), stati pietra e congelato,
i verbi nuovi, le regole a lista bianca. Medio: acqua che sale, massi che rotolano, ghiaccio
che scivola e si rompe, ponti che crollano, custodi grandi o a più pezzi, fasi con
ripartenza. Tutto quello che tocca il terreno va anche in `server/terreno.go`. Scartati
perché troppo cari: barche e mappe che si muovono davvero (si usano trucchi che si vedono
uguale: barca che affonda, scia annunciata, gravità che si gira).

## Ordine di lavoro

1. La mappa a imbuto coi nove gironi visibili, i bloccati disabilitati e solo gli sbloccati espandibili.
2. Le mappe di tutti i livelli e i pericoli, a blocchi (Limbo-Lussuria-Gola, Avarizia-Ira-
   Eresia, Violenza-Frode-Tradimento, purgatorio e paradiso), tutte in ALLENAMENTO.
3. I pericoli in `client/sim/` con il server in pari; poi nelle rotazioni online.
4. Favilla, il Fabbro, i nemici e i custodi come pelli; Lucifero per ultimo.
5. Le missioni vere in `client/sim/levels.lua` (via Copione), un girone alla volta, tarate
   con `tools/arena/collaudo.lua`.

## Scartato (dettagli sulla pagina)

Stile pixel come la reference; mappa a spirale; schede orizzontali; mappa a rami;
capitoli bloccati in grigio (spoiler); gironi che si aprono con le stelle; 81 livelli;
purgatorio e paradiso lunghi come l'inferno; scene animate; Virgilio come guida (il
Fabbro fa lo stesso ruolo); vento vero sui colpi (la raffica sposta solo i corpi);
supplizi crudi; angeli come nemici; Lucifero come bot grosso o come scena da guardare;
barche e mappe che si muovono davvero; trama dello sfratto.
