# Server di MegaBlast

Un nodo è un eseguibile Go (`go run ./server`) con accanto un processo `luajit`
per worker. Accetta i giocatori via WebSocket, li mette in coda per modalità e
fa girare le partite con la simulazione Lua di `client/sim/`, la stessa del
client, in LuaJIT come sul telefono. Serve `luajit` nel PATH (Windows:
`luajit.exe`), oppure `-luajit PERCORSO`.

## Come è fatto

```
connessione (goroutine) ──hello──► Lobby (una coda per modalità)
        │                               │ coda piena
        │ input                         ▼
        └──────────► Room.in ──► worker (uno per core, ticker a 60 Hz)
                                  └─ a ogni tick, per ogni sua stanza:
                                     i tasti di chi è di turno, Step
                                     della sim, tasti e stato ai giocatori
```

- **Stanze sui worker** (`sched.go`): un worker per core, ognuno con un solo
  ticker che fa avanzare tutte le sue stanze. Una stanza vive sempre sullo
  stesso worker, quindi la sua partita non ha lock; le connessioni le passano
  gli input con un canale. Le stanze nuove vanno al worker più scarico.
- **Simulazione in LuaJIT** (`proc.go`, `worker.lua`, dal 9 nov): ogni worker ha
  un processo `luajit` con le partite (e le scelte delle armi) delle sue stanze,
  per id. A ogni tick le stanze scrivono i loro comandi in un solo pacchetto
  (`open`, `draft`, `pick`, `ready`, `start`, `tick`, `remove`, `free`: tabelle
  Lua, una riga ogni 200 comandi), il worker lo manda al processo e legge le
  risposte: un solo giro per worker e tick, non uno per stanza. Ogni risposta ha
  una testa piccola che legge il Go (chi è di turno, se è finita, i tasti
  applicati) e i messaggi già in JSON (stato, scelta), che il Go manda ai
  giocatori così come sono. Le
  risposte arrivano nelle callback delle stanze, sullo stesso worker, prima del
  tick dopo: niente lock. Se il processo muore le partite del worker si chiudono
  con `error` e il tick dopo ne parte un altro. Un processo a parte (con lock)
  serve agli eventi (`rules_valid`) e ai test. I file Lua (`client/sim/`
  incorporata nell'eseguibile, `net.lua`, `worker.lua`) vanno in una cartella
  temporanea all'avvio: tutti i moduli di `client/sim/` si caricano da soli, chi
  ne aggiunge uno non tocca il server.
- **Terreno in byte** (`net.lua`): le celle stanno in un array FFI di `uint8_t`
  invece che in una tabella da 230.400 numeri (230 KB a partita invece di 3,7
  MB); la simulazione usa `t.data[i]` come sempre. Le mappe fisse si disegnano
  una volta per processo e ogni partita copia le celle (`ffi.copy`).
  `TestEngineReuseIsDeterministic` controlla che la copia non cambi la partita.
- **JSON in Lua** (`worker.lua`): lo stesso JSON di prima (interi come interi,
  gli altri numeri con due decimali, una tabella vuota è `[]`).
- **Messaggi**: ogni messaggio si costruisce una volta e va a tutti i giocatori
  della stanza. La coda di uscita di un giocatore non blocca mai la partita: se
  si riempie (client che non legge) la connessione si chiude e il client torna
  con la riconnessione, che gli rimanda tutto. Perdere un messaggio invece gli
  lascerebbe un terreno sbagliato.

## Code e scelta dell'arma

Le code normali sono `2v2` (quella di sempre, la prediletta), `1v1` e `ffa`
(tutti contro tutti: nel gioco solo come evento). I giocatori e le squadre di
ogni modo vengono da `config.MODES` della simulazione. Gli eventi con la coda
loro aggiungono una coda per occorrenza (sotto).

Finché la coda non è piena, a ogni entrata e uscita tutti quelli in coda
ricevono `{"t":"wait","of":4,"you":2,"vetrine":[{"liv":12,"bdg":[…]},{}]}`:
quanti servono alla partita, il proprio posto e i cartellini di chi aspetta,
nell'ordine della coda (la sala d'attesa del gioco, `client/menu/lobby.lua`).
Chi si scollega in coda esce dalla coda (`Lobby.Leave`).

**Bot che riempiono la coda** (Sergio, 3 nov): nelle code normali, se la coda
non è piena `BotAfter` dopo l'entrata del primo (25 s, flag `-bot-dopo`, 0 =
mai), la stanza parte coi posti vuoti presi dai bot. Il `wait` ha allora anche
`"bot_in":N`, i secondi che mancano (il gioco li conta da solo). Le persone
prendono i posti di `config.MODES` nell'ordine, che alterna le squadre: due
persone in un 2 contro 2 finiscono in squadre diverse. Il grado del bot
(`sim/bot.lua`, `M.GRADES`) è 3 + il livello medio delle persone / 5, al massimo
8 (`botGrade`). Nella scelta delle armi il bot sceglie subito (`bot.choose`), il
suo cartellino è `{"bot":true}` e in `players` ha `"bot":G`; in partita
`N.step` usa i suoi tasti (`bot.input`). Dal 9 nov (LuaJIT) il bot pensa come
sul telefono, 400 tick simulati per tick; in gopher-lua ne aveva 100 (con 400
una stanza da 4 bot costava 2,2 ms a tick con punte di 50 ms), pensava fino a
8 s fermo e online giocava peggio. Dopo `N.THINK_MAX` = 120 tick (2 s) di
pensiero gioca comunque la mossa migliore trovata fino lì (`think_max` del
livello in `sim/bot.lua`, che sul telefono non c'è). Mentre pensa
il bot mostra dove mira (`aim` nello stato, `bot.shown_aim`). Le stanze coi bot girano su
worker loro (`botSched`), così le punte non rallentano le partite fra persone;
`/health` dice `bot_rooms` e `bot_late_ticks`. Una stanza resta aperta finché
c'è almeno una persona. Le code degli eventi non hanno bot.


Quando una coda è piena la stanza apre la scelta delle armi (`sim/draft.lua`):
ognuno riceve `{"t":"draft","offer":[…],"offer2":[…],"p":"","p2":"","rd":[0,1],"you":1,"tok":…,"players":[{"team":1,"eq":{…}},{"team":2,"bot":4,"eq":{…}},…],"vetrine":[{"liv":12,"bdg":[…]},…],"left":1200}`
(`offer` le primarie, `offer2` le secondarie; `p` e `p2` le **sue** scelte:
quelle degli altri non si mandano, Sergio 30 ott; `rd` chi ha premuto PRONTO,
1 o 0 per ogni robot; `left` i tick rimasti; `players` squadra, grado dei bot e
`eq`, quello che indossa ognuno: i bot sono forti quanto le persone, come in allenamento,
fatti dal server con `sim/loadout.lua` `dress_bots`, Sergio 22 nov;
`vetrine` il cartellino di ognuno, livello, badge e pezzi indossati, arrivati col `hello` e
controllati dal server) e
manda `{"t":"pick","w":"shards"}` per ognuna (l'arma dice la categoria; si può
cambiare, i doppioni vanno bene anche fra compagni). La conferma torna solo a
chi ha scelto. L'attrezzo non si sceglie: il Rampino ce l'hanno tutti.
**PRONTO** (Sergio, 16 nov): con tutte e due le armi scelte il client manda
`{"t":"ready"}` e il `draft` torna a tutti con `rd` aggiornato (la spunta verde
sul nome); una scelta diversa toglie il pronto (e il `draft` torna di nuovo a
tutti), l'arma di prima no. I bot sono pronti subito. Quando sono pronti tutti la
partita parte al tick dopo, senza aspettare il tempo. Il tempo resta il limite: allo
scadere di `config.DRAFT_SECONDS` chi non ha scelto prende la prima arma di ogni
ventaglio e parte la partita, pronti o no. Chi è caduto o uscito durante la
scelta non è pronto: lì si aspetta il tempo. La versione del protocollo non
cambia: un client vecchio non manda `ready` e aspetta il tempo come prima. Il tempo della scelta comprende anche i
`config.LINEUP_SECONDS` dello schieramento (i cartellini di tutti, prima
di scegliere: `client/menu/lineup.lua`), in cui si può già scegliere
(`start`, anche lui con `vetrine`, e con `players`: squadra e scelte di
ognuno, `[{"team":1,"pick":"shards","secondary":"eagle"},…]`, e `regole`, quelle
dell'evento o `null`, così il client crea la sua copia della partita con le
stesse armi e le stesse regole). Chi esce dalla
rotellina in partita manda `{"t":"leave"}`: il server lo toglie subito (come chi
non torna in tempo, senza aspettare), chiude la sua connessione e manda `left`
agli altri; il suo robot sparisce dalla partita (`game:remove`: evento `gone`,
`gn` nello stato, non rinasce e non ha più turni) e si continua finché restano
almeno due squadre. Lo stesso `leave` mandato mentre si è ancora in coda
(ESCI DALLA CODA, o un'altra coda) toglie subito dalla coda e chiude la
connessione, così chi esce non resta primo della fila (l'orologio dei bot) né
prende un posto nella partita dopo. Il client la
mostra con la schermata dello stesso telefono (`client/menu/pick.lua`). Nello stato ogni robot
porta la sua secondaria in `sw` (i suoi colpi in `ss`), l'attrezzo in `at` (e `lu`, `ml`: tick di Affondo e Maglio in
corso, `ms` e `md`: dove si è fermata la testa del Maglio e il suo lato; `hk`: chi lo tira col Rampino, o -1 se è appeso al terreno nel punto
`hx`, `hy`; `gs`: il suo uncino del Rampino è in volo, in `gx`, `gy`; `kn`: sbalzato da un colpo; `tr`: piedi bloccati da una trappola; `la`: direzione dello scatto
dell'Affondo). Il Giano (attrezzo di scambio, `fire.weapon = "janus"`) non ha campi suoi: in volo è il proiettile `p` con `k = "janus"` (i colpi più vecchi ancora in volo, quando se ne tira un altro, stanno in `pf` con gli stessi campi), lo scambio arriva come evento `janus_swap` e le posizioni nello stato dopo. Nelle casse (`c`) il contenuto resta segreto, tranne per gli attrezzi che cadono sulla mappa
(trappola, scudo, Molla, dal 9 nov): `w` è l'attrezzo, e l'evento `crate` lo porta in `item`; `h` è una cassa della vita (dal 1 dic, al posto dei cerchi di cura `hl`), e l'evento `crate` porta `heal`, l'evento `heal` dove stava (`x`, `y`). Ogni trampolino posato
(`pl`) porta in `d` il lato verso cui è inclinato (1 destra, -1 sinistra).
Il pericolo della mappa (`hz`, `client/sim/hazards.lua`) va nello stato così com'è, una tabella di numeri e liste: `dir` (la bufera: da che parte soffierà la prossima raffica), `marks` e `stones` (la grandine e la pioggia di fuoco: le ombre dove cadranno i chicchi e quelli in volo con `x`, `y`), `rocks` (i massi di Avarizia in corsa: `x`, `y`, `dir`, `v`, `hit`), `level` e `rise` (l'acqua di Ira: la superficie e se salirà a fine giro), `phase` (le tombe di Eresia: quale metà è aperta), `t` e `solid` (i ponti che crollano: tick che mancano, -1 = caduto), `vel` e `prev` (il ghiaccio, per robot); nelle mappe senza pericolo manca. La raffica e la grandine arrivano anche come eventi `gust`, `hail`, `boulders`, `water` e `tombs` (solo per i messaggi); il crollo di un ponte arriva come eventi `carve` (cerchietti, il client scava uguale) e `collapse`, più `bridge_shaking` e `wings`. Gravità, fango, sangue, punti di partenza dei massi, livello iniziale dell'acqua, rettangoli delle tombe, ponti e ghiaccio stanno nei dati della mappa, che il client ha già. Ricetta: [pericoli_mappe.md](pericoli_mappe.md).

## Partite private

Per provare con gli amici o coi bot (Sergio, 6 nov; `server/private.go`, nel
gioco PARTITA PRIVATA in DOVE GIOCHI?, `client/menu/private.lua`). Il `hello`
con `"privata":"nuova"` apre una stanza e le dà un codice di 4 cifre; con
`"privata":"4821"` si entra in quella stanza, al posto del primo bot (codice
sbagliato: `{"t":"error","e":"codice"}`; stanza piena di persone: `"piena"`).
La stanza ha un posto per ogni giocatore del modo (`config.MODES`, quindi le
squadre), ognuno una persona o un bot di un grado da 1 a 10 (`sim/bot.lua`
`GRADES`; all'inizio quello della coda, `botGrade`). A ogni cambio tutti
ricevono
`{"t":"privata","code":"4821","mode":"2v2","you":1,"host":1,"posti":[{"team":1,"vetrina":{…}},{"team":2,"bot":5},…]}`.
Chi ha creato la stanza (`host`) manda `{"t":"modo","mode":"1v1"}` (le persone
vanno nei primi posti), `{"t":"bot","i":3,"g":7}` e `{"t":"via"}`; tutti
possono mandare `{"t":"posto","i":3}` per passare al posto di un bot (il bot
prende il loro: così si sceglie la squadra, con o contro i bot) e
`{"t":"leave"}`. Se l'host esce, lo diventa la prossima persona; una stanza
vuota sparisce. Col `via` la stanza diventa una stanza normale (`newRoom` con
i posti come sono, `seatSpec`): scelta delle armi, schieramento e partita come
in coda; con dei bot gira sui worker dei bot.

La stanza resta finché c'è qualcuno (Sergio, 22 nov: «non facciamo ricreare la
stanza ogni volta»). Durante la partita il codice resta suo e chi prova a
entrare riceve `{"t":"error","e":"partita"}`. Quando la partita si chiude (fine
normale, avversari usciti, errore) il server non chiude le connessioni di chi
è ancora collegato: tornano nella stessa stanza, negli stessi posti, con gli
stessi bot e lo stesso host (`privateOver`, chiamata da `closeExcept`); i posti
di chi è uscito o caduto diventano bot. Chi torna ha `"podio":true` nel suo
posto finché il telefono, chiuso il podio, non manda `{"t":"torna"}`: fino ad
allora il `via` aspetta, così nessuno viene tirato fuori dai risultati. Nel
gioco il podio (o il tocco a fine partita) porta di nuovo alla stanza invece
che alla home (`CP.leave_end`). Nessun cambio di versione: un client vecchio a
fine partita chiude la connessione ed esce dalla stanza come prima.

## Eventi

Il calendario lo fa Sergio nel **pannello degli eventi** (Worker di Cloudflare
`megablast-eventi`, [tools/eventi](../tools/eventi/README.md)): il
server lo scarica ogni 30 secondi
(`go run ./server -eventi https://megablast-eventi.….workers.dev/eventi.json`,
con l'ETag) e nella domanda dice quale versione ha preso e, se l'ha rifiutata,
perché, così il pannello lo mostra. Oppure da un file JSON
(`go run ./server -eventi eventi.json`) che il server rilegge da solo quando
cambia. In tutti e due i casi un calendario sbagliato non sostituisce quello
buono e l'errore va nel log (`server/events.go`, formato nel commento in cima). Un evento ha `id`, `tipo`
(`mod` = modificatore con la coda sua, `torneo`, `sfida`, `xp` = su una coda
normale, `coda`, di base `2v2`), `nome`, `riga`, `da` e `a` (ora di Roma,
`"2026-11-02 10:00"`), `ogni` (settimane fra una volta e l'altra, 0 = una
volta), `fino` (l'ultimo giorno in cui può ricominciare, vuoto = per sempre),
per i modificatori `modo` (le squadre) e `regole`, e `premi`/`obiettivo` che il
server passa al gioco così come sono. Le **regole** sono solo valori di una
lista bianca (`client/sim/rules.lua`: `casse`, `cure`, `livello`, `armi`,
`punti`, `tetto`; su una coda normale solo `tetto`, il tetto ai livelli dei
pezzi, che non cambia la partita e conta quando online arrivano gli assetti): il server le controlla col Lua quando legge il file, le usa per la
scelta delle armi e per la partita, e le manda nello `start` perché il client
faccia la stessa partita.

`GET /eventi` dà `{"ora":…,"eventi":[…]}`: le occorrenze in corso e quelle che
cominciano nei prossimi 14 giorni, ognuna con `id` (`maglio-20261102`), `da`,
`a`, `torna` (la volta dopo), `coda` (da mettere nel `hello`: l'id stesso per un
modificatore, `2v2` per un Torneo), `modo` e `giocatori`. Il gioco le chiede
nella schermata d'ingresso, prima di aprire la home (`client/ui/entry.lua`),
poi tornando alla home, aprendo la bacheca e DOVE GIOCHI?, e ogni minuto nella
home. La risposta ha `Cache-Control: no-store`: mai una copia vecchia. Un
`hello` con la coda di un evento non in corso riceve `{"t":"error","e":"evento"}`.
Una partita conta per tutti gli eventi della sua coda (classifiche e premi col
passo 2, quando ci sono gli account).

Per provarli sul PC: `python3 tools/simula/eventi_prova.py` scrive
`simulazione/eventi.json` col calendario di prova alle date di oggi, poi
`go run ./server -eventi simulazione/eventi.json`.

## Spawn casuali e conto 3-2-1 (9 nov)

`N.new` (server/net.lua) passa a `game.new` `random_spawns = true` e `intro = game.INTRO_TICKS`
(180 tick): i punti di partenza li sceglie la simulazione dal seme, uguali sul client, che
passa le stesse opzioni nello `start`. Nello stato c'è `ai` (tick di conto rimasti, assente a conto finito):
il client lo mette in `g.intro` per mostrare 3-2-1 e fermare i comandi.

## Server in pari con main

Regola permanente di Sergio (29 ottobre): il server è sempre in pari con
`main`. Ogni PR che cambia regole, simulazione o protocollo aggiorna anche il
server nella stessa PR. La simulazione la incorpora da solo (tutti i moduli di
`client/sim/`), ma ogni volta si controlla:

1. **Tasti** (`client/sim/netkeys.lua`): dal 22 nov online ogni telefono gioca
   la stessa partita coi tasti di ogni tick, quindi la simulazione nuova arriva
   da sola su telefono e server. Un campo nuovo dell'input di `game:step` (un
   tasto, un dato dello sparo) va nel codice di `netkeys`, se no online non
   arriva a nessuno. Un'arma nuova passa da sola (`f<arma>,…`, se è in
   `game.WEAPONS`).
2. **Messaggi** (`room.go`, `server.go`): niente di quello che il telefono
   cambia nella partita deve stare fuori dai tasti (`game:step`): online gli
   altri non lo saprebbero e le partite si separano (l'impronta se ne accorge,
   e il telefono si ricollega ogni volta). Lo stato (`N.snapshot`) serve solo
   al controllo e ai test.
3. **Dati del client**: quello che il client passa a `game.new` o a
   `draft.new` solo in locale (assetto, profilo) online deve arrivare col
   `hello` o restare fuori consapevolmente. Dal 18 nov le statistiche
   dell'equipaggiamento arrivano: il `hello` porta `eq` (Sigilli, pezzi con
   livelli e firme, livello del giocatore), il server controlla che sia
   giocabile (`sim/loadout.lua`, `net_clean`) e ne fa le statistiche del robot;
   `start` lo rimanda a tutti (`players[i].eq`) e ogni telefono rifà gli stessi
   conti. Dal 19 nov (protocollo 10) il `hello` non porta più `eq` né
   `vetrina`: porta `profilo` («<numero>.<chiave>» del profilo ospite) e il
   server prende pezzi, Sigilli, livello e badge dal suo database
   (`Accounts.Cards`, `CMD.profile_cards`). Senza profilo valido: statistiche di
   base e cartellino vuoto. I bot hanno le statistiche di base.
4. **Prove**: un test in `server/server_test.go` per il comportamento nuovo e
   l'online nel simulatore (`tools/simula/scenari/scelta_online.txt`:
   server vero e giocatori finti).
5. **Versione**: se un client vecchio non capirebbe i messaggi nuovi, si alza
   `protocolVersion` (e `PROTOCOL` nel client).

## Protocollo

Il primo messaggio del client è `{"t":"hello","v":11,"mode":"2v2","profilo":"12.<chiave>"}` (dal 22 nov la versione 11: online in lockstep coi tasti, vedi sotto; dal 19 nov la 10; prima `v` 9 con `vetrina` ed `eq` dichiarati dal telefono). Col profilo di prova (FINE GIOCO, DA ZERO) il telefono non manda `profilo` ma `"prova":{eq}`, quello che indossa: online conta, anche per vestire i bot, e non paga premi (Sergio, 22 nov; da chiudere prima del lancio, chi lo sceglie entra con tutto). Fino al 18 nov era `{"t":"hello","v":9,"mode":"2v2","vetrina":{"liv":12,"bdg":[{"id":"mira","grado":2}]}}`
(`mode`: la coda scelta in DOVE GIOCHI?, o la `coda` di un evento; `vetrina`:
livello e al massimo tre badge, il server tiene solo i valori validi, livello
1-999, badge di lettere minuscole con grado 1-4; dal 16 nov anche `"pz":[{"set":"corvo","liv":24},…]`,
i pezzi indossati, uno per posto nell'ordine di `equip.SLOTS`: il server ne tiene quattro, con nome di
lettere minuscole e livello 1-30, il resto diventa posto vuoto `{"set":"","liv":0}`; servono solo a
mostrarli sui cartellini, online non cambiano ancora le statistiche, e senza profili sul server non si
può sapere se il giocatore li possiede; un client vecchio non manda `pz` e ignora quello degli altri,
la versione del protocollo resta 9). Se la
versione non è quella del server la risposta è `{"t":"error","e":"version"}` e
il client chiede di aggiornare il gioco. **Stessa simulazione** (23 nov): l'APK e la build web
portano l'impronta della loro `client/sim` (`git rev-parse HEAD:client/sim`, scritta da
`apk.yml` e `tools/web/build.sh` in `megablast.sim`) e la mandano nel saluto (`"sim":"…"`); il
server calcola la sua dai file che incorpora (`server/simtree.go`, è lo stesso hash di git) e, se
sono diverse, risponde `{"t":"error","e":"sim"}`: il telefono dice di aggiornare il gioco invece di
entrare in una partita che si separerebbe da quella del server. Chi non manda `sim` (simulatore,
build dall'editor) non è controllato. La versione (`protocolVersion` in
`server.go`, `PROTOCOL` nel client) va alzata quando i messaggi cambiano in un
modo che un client vecchio non capirebbe. Gli altri messaggi sono in
[design.md](design.md#5-rete-e-protocollo).

### Riconnessione

Con `start` il client riceve un gettone. Se la connessione cade (sui telefoni
succede, per questo il server manda anche un ping ogni 10 s), gli altri
ricevono `away` e la partita va avanti: se era il suo turno, il tempo scorre
(un telefono che guida e tace per più di 5 s vale come assente). **Un bot al suo posto, il posto resta suo** (Sergio, 17 nov): in
partita il posto è del giocatore fino alla fine. Se quando arriva il suo turno è assente da
più di 5 s (`StandInTicks`; anche a turno già cominciato) lo gioca un bot col suo stesso
robot, armi e pezzi, del grado dei bot della stanza o di quello della coda per quelle
persone (`Room.standIn`, `N.stand_in`). Può tornare in qualsiasi momento: se rientra a metà
del suo turno il bot lo finisce (`si` nei tasti: il client lascia i comandi al bot e lo
dice) e dal turno dopo i tasti sono di nuovo suoi. La stanza resta aperta finché almeno una
persona c'è; se sono tutte assenti da più di 60 s (`EmptyTicks`) si chiude (Sergio, 18 nov:
i bot non la giocano fino alla fine per nessuno) e chi torna dopo trova il gettone scaduto; chi esce con ESCI DALLA PARTITA
(`leave`) invece è fuori subito, come prima. Si può tornare anche durante la scelta
dell'arma (il gettone arriva già col primo `draft`): lì dopo 20 s (`ReconnectTicks`) senza
tornare il giocatore è fuori (`left`). Il client riprova da solo per tutta la partita con
`{"t":"hello","v":11,"tok":…}`; il server gli rimanda `start` con
`"resume":true` e tutti i tasti dall'inizio (`k` con `n` 0): il telefono rifà la partita
dal seed e li rigioca senza disegnarli (un pezzo per frame), poi riprende da dov'è.
**Il guardiano del client**: se in partita non arriva niente per 8 s, o qualcosa non torna
(i tasti che ha guidato applicati diversi, l'impronta dello stato diversa, tick mancanti),
il gioco chiude la connessione e rientra così (`CP.resync`): non resta mai fermo
né su una partita diversa da quella del server. Al rientro dice al server perché era caduto
(`{"t":"nota","w":"…"}`: motivo, turno, tick, coda), e il server lo scrive nel log insieme a
«ha perso la connessione» e «è tornato dopo N s». Questi log si leggono senza entrare sul VPS: Actions >
«Log del server» > Run workflow (`log.yml`; testo `nota del client`, oppure la data, per esempio
`2026-11-23`, per avere tutte le righe). **Mai un giro di rientri** (Sergio, 23 nov: 17 cadute in
due minuti, sempre «stato diverso»): se la partita torna diversa dopo un rientro, prima che un
controllo sia andato bene, rientrare la rigiocherebbe di nuovo fino allo stesso punto; il telefono
allora si ferma, manda la nota, lascia il posto a un bot e torna al menu (`CP.give_up`).

## Numeri

Prova di carico (`go test ./server/ -run Load -v -carico 100 -durata 15s`):
partite 1v1 con giocatori finti collegati via WebSocket che camminano, saltano
e sparano a caso. I giocatori finti girano nello stesso processo, quindi
rubano CPU al server: i numeri veri sono un po' migliori. Macchina: 4 core
Xeon a 2,8 GHz.

| | Prima | Adesso |
| --- | --- | --- |
| Creare una partita | 144 ms di CPU | meno di 1 ms |
| Memoria per partita | 6–10 MB | 0,9 MB |
| Scrivere uno stato in JSON | 150 µs | 29 µs |
| CPU per partita e tick | 560–670 µs | 230 µs |
| 100 partite insieme | worker pieni, 10–15% dei tick in ritardo | 34% dei worker, 0,5% in ritardo |

Con le regole competitive (teletrasporti, due attacchi, oggetti tattici, effetti di
stato, partite che finiscono solo a tempo):

| Modo | CPU per partita e tick | Partite per core | Giocatori per core |
| --- | --- | --- | --- |
| 1v1 | 220 µs | circa 75 | circa 150 |
| Tutti contro tutti (4) | 320 µs | circa 50 | circa 200 |

Un server da 4 core reggeva circa 300 partite 1v1 o 200 partite a 4, cioè
600–800 giocatori. Il collo di bottiglia era la
simulazione stessa in gopher-lua (lettura delle costanti del modulo e
chiamate di funzione): metà del tempo del tick andava lì. Per questo dal 9 nov
la simulazione gira in LuaJIT (sotto).

**Partite con i bot** (`-bot`: una persona per partita, i bot della coda negli
altri posti, come online quando si è in pochi; le partite girano sui worker dei
bot). Misure del 9 nov, 4 core, `-carico 30 -durata 20s -modo 2v2 -bot`:

| | CPU per partita e tick | Partite per core | Tick in ritardo |
| --- | --- | --- | --- |
| 2v2, una persona e 3 bot | circa 1.200 µs | circa 14 | 8–9% con 30 partite |

Rifatta dopo #240 (il bot riusa le copie della partita: sul telefono molta meno
spazzatura): sul server uguale, circa 1.250 µs, perché in gopher-lua il tempo
non va nel creare le copie ma nel farle avanzare. Una partita coi bot costa quasi 5 volte una fra persone: è il bot che pensa
provando le mosse su copie della partita (`sim/bot.lua`), in gopher-lua. Finché
online si è in pochi quasi ogni partita ha bot, quindi un server da 4 core regge
circa **50 persone** che giocano contro i bot. Le leve sono nel bot (meno copie,
ricerca più corta: le condivide col telefono) o LuaJIT (sotto, «Crescere»).

Il 9 nov (analisi https://claude.ai/artifact/Ru2WqL6KzafQbuYYzkBY1e):
- lo stato riusa le tabelle dei robot (`net.lua`, stesso JSON di prima) e il
  raccoglitore di Go parte con `GOGC` = 200 (`main.go`, se non è nell'ambiente):
  1v1 da circa 265 a 245 µs per tick (-8%); con i bot non si vede, è tutto pensiero;
- il carico di un worker è la media degli ultimi 32 tick, non l'ultimo: un bot
  che pensa 30 ms in un tick non fa più rispondere 503 a `/health`; le stanze
  nuove vanno al worker meno carico per tempo misurato, non per numero di stanze
  (una partita con 3 bot ne vale 5 senza);
- al più 30 messaggi al secondo per connessione (60 di fila), il resto si butta:
  un client rotto non riempie la coda della stanza facendo perdere i tasti agli
  altri; il rientro di chi si riconnette ha una coda sua e non si perde più;
- `-pprof 127.0.0.1:6060` accende i profili di Go sul server vero (solo in
  locale: `go tool pprof http://127.0.0.1:6060/debug/pprof/profile`).

**Con LuaJIT** (9 nov, stessa macchina, processi `luajit` accanto al Go; il
tempo misurato è quello del worker, giro col processo compreso):

| Prova | gopher-lua | LuaJIT |
| --- | --- | --- |
| 1v1, `-carico 100 -durata 15s` | circa 245 µs | **70 µs** (circa 230 partite per core) |
| 2v2 coi bot, `-carico 30 -durata 20s -modo 2v2 -bot` | circa 1.250 µs, bot con 100 | **280–300 µs** con bot a 400 (circa 55 partite per core) |

Coi bot il server fa 4 volte il lavoro di prima (il pensiero del telefono) con
meno di un quarto della CPU: un server da 4 core regge circa 220 partite coi bot,
cioè circa **220 persone** contro i bot invece di 50, e circa 900 partite 1v1
fra persone. La memoria del Go è quasi solo connessioni (0,1–0,2 MB a partita);
nei processi `luajit` una 2v2 coi bot sta in circa 1 MB (34 MB in tutto i
quattro processi con 30 partite).

## Ricette delle partite del telefono (17 nov)

Primo passo dei profili ospite (piano https://claude.ai/artifact/UTmrfNCuWCLBgDtuG8PTbU):
a fine allenamento il telefono manda la ricetta della partita (`client/sim/replay.lua`,
`M.encode`: una tabella Lua coi numeri a 17 cifre, che il server legge come dati puri con un piccolo parser, `M.decode`: non la carica mai come codice) con `POST /ricetta?p=<telefono>&j=<Lua>`
(`client/main/recipe_check.lua`, senza aspettare la risposta). Il server la rigioca in un
processo `luajit` a parte (`server/verify.lua`, con la priorità più bassa, una ricetta alla volta: un'altra che arriva intanto riceve 503 e non entra in coda; al massimo 60 s,
4 MB), due volte: coi tasti dei bot scritti nella ricetta (torna la fisica?) e coi bot che
ripensano (tornano anche i bot?), e scrive nel log ogni richiesta che arriva (anche quelle rifiutate: «arrivata, N byte», «rifiutata, …») e l'esito, per esempio
«ricetta da Android SM-A525F (LuaJIT 2.1.0-beta3): fisica: torna, bot: torna, 21600 tick
(360.0 s di partita), rigiocata in 180 + 1500 ms». Con `-ricette CARTELLA` tiene quelle che
non tornano; con `-partite CARTELLA` (sul VPS `/var/lib/megablast/partite`) tiene tutte quelle
che arrivano, appena arrivano (anche se il server è occupato e risponde 503): sono le partite
giocate dalle persone, materiale per l'allenamento dei bot. Il workflow «Partite registrate»
(`.github/workflows/partite.yml`, ogni notte e a mano) le copia nel ramo `partite-registrate`,
cartella `partite/`. Per ora non paga e non salva niente: misura se la stessa partita torna uguale
sul telefono (ARM, o Lua normale nella build web) e sul server (x86). Le missioni della
campagna non si mandano ancora: il loro copione cambia la partita fuori dalla ricetta.
In allenamento contro i bot la ricetta porta anche cosa indossa ognuno (`eq` dei giocatori,
come online): le statistiche escono da lì (`replay.match`), e i bot il server se li
ricostruisce dal seme e dall'`eq` del giocatore (`loadout.rival`), senza fidarsi del telefono.
Scenario `tools/simula/scenari/ricetta_server.txt`.

Risultato (18 nov): sei partite di allenamento di Sergio, cinque dal telefono (Android,
LuaJIT 2.1) e una dal browser (Lua 5.1), tutte uguali sul server, fisica e bot. Per i
passi dopo il server ha anche le regole del profilo: portafoglio (`client/sim/wallet.lua`),
traguardi (`client/sim/milestones.lua`) e profilo (`client/sim/profile.lua`: esperienza,
livelli, missioni, statistiche, `upgrade` per i salvataggi vecchi) stanno nella parte
condivisa, e `TestProfileRules` (`server/profile_test.go`) controlla che sul server
facciano gli stessi conti del telefono. Il telefono tiene in `client/menu/profile.lua`
solo salvataggio, impostazioni e profili di prova.

## Profili ospite «in ombra» (18 nov)

Passo 3 del piano dei profili ospite (https://claude.ai/artifact/UTmrfNCuWCLBgDtuG8PTbU,
`server/accounts.go`). Con `-profili FILE` (sul VPS `/var/lib/megablast/megablast.db`) il
server tiene i profili in SQLite (driver in Go puro, niente cgo): tabella `giocatori` (numero,
impronta della chiave, nome, profilo, `rev`, la copia del telefono) e tabella `registro` (ogni
nascita, import e copia che cambia i numeri, con livello, Scaglie, Ossidiana, pezzi e stelle).
Il profilo viaggia e sta nel database come il testo delle ricette (`client/sim/replay.lua`,
`write`/`read`: solo dati, mai codice).

| Richiesta | Cosa manda il telefono | Cosa risponde |
|---|---|---|
| `POST /profilo/nuovo?p=<telefono>` | il suo profilo (o niente) | `{id, chiave, nome, rev, profilo}` |
| `POST /profilo` | intestazione `Authorization: Profilo <id>.<chiave>` | `{id, nome, rev, profilo}` |
| `POST /profilo/copia?p=<telefono>` | la stessa intestazione e il suo profilo | `{ok}` |

- **Identità**: numero e chiave casuale lunga (48 cifre esadecimali); il server tiene solo
  l'impronta SHA-256 della chiave. La chiave passa nell'intestazione, mai nell'indirizzo (Caddy
  scrive gli indirizzi nel suo log). Al massimo 10 profili nuovi all'ora dallo stesso indirizzo.
- **Import** (scelta 1A): il profilo del telefono entra una volta sola, alla nascita, tagliato
  ai tetti (`client/sim/profile.lua`, `import`: livello 30, 20.000 Scaglie, 200 Ossidiana,
  pezzi al 20, 10 buoni) e controllato come un dato da fuori: pezzi, livelli, armi e statistiche
  che non esistono si tolgono, i Sigilli devono stare nei punti del livello, si indossano solo
  i pezzi posseduti. Restano sul telefono le ultime partite, i replay e le impostazioni. Il
  nome è a caso («Diavoletto 4821», scelta 5A).
- **In ombra**: per ora vale il profilo del telefono (`client/main/account.lua`). Alla prima
  apertura con la rete chiede l'identità (file `identita` accanto al profilo), poi manda una
  copia a ogni avvio e dopo i salvataggi (al massimo ogni 30 s). Il server tiene la sua (quella
  dell'import) e l'ultima copia; nel log «profili: 12 nato da …, importato: livello 23, …» e
  «profili: copia di 12 da …: livello 24, …» quando i numeri cambiano. I profili di prova
  (FINE GIOCO, RISORSE) non vanno mai sul server.
- **Copie**: la copia notturna del VPS (`megablast-copia`, 4:30) prende anche il database
  (`sqlite3 .backup`) e, se ci sono i segreti `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`,
  `R2_ENDPOINT` e la variabile `R2_BUCKET` di GitHub, la manda su Cloudflare R2 (scelta 3B,
  `rclone`), dove resta 30 giorni.
- Prove: `TestGuestProfiles` (`server/accounts_test.go`), `tests/guest_test.lua`; nel simulatore
  il server parte sempre con un database nuovo (`simulazione/profili.db`).

Il protocollo resta 9: sono richieste nuove, il gioco online non cambia. Col passo 4 il server
diventa il padrone del profilo (protocollo 10).

## Il server padrone del profilo (19 nov)

Passi 4 e 5 del piano (scelta di Sergio del 19 nov: insieme, in una PR). Vale il profilo del
server; il telefono fa le cose subito e le manda come **azioni** (`client/sim/progress.lua`):
`compra`, `buono`, `potenzia`, `firma`, `zaino` (assetti e Sigilli), `partita`, `missione`,
`statistiche` (una battaglia della campagna persa). Ogni azione ha un numero `n`; il telefono le
tiene nel file `azioni` finché il server non risponde (al massimo 200) e poi prende il profilo del
server rifacendo sopra quelle ancora in viaggio (`client/main/account.lua`, `adopt`). Senza rete
l'Armeria si guarda ma non compra («serve la rete»); le partite si giocano e aspettano.

| Richiesta | Cosa manda il telefono | Cosa risponde |
|---|---|---|
| `POST /profilo/nuovo?p=<telefono>` | il suo profilo (o niente) | `{id, chiave, nome, rev, profilo}` |
| `POST /profilo/fai?p=<telefono>` | `Authorization: Profilo <id>.<chiave>` e `{azioni={…}}` (testo delle ricette) | `{id, nome, rev, ultima, fatte, profilo}` |

- Il server fa ogni azione con le sue regole (`CMD.profile_do` in `server/worker.lua`) e salta
  quelle con `n` ≤ `ultima`: mandata due volte, conta una volta. Al massimo 200 azioni e 5
  partite per richiesta (il telefono manda a gruppi), 8 MB.
- **Le partite si rigiocano** (`client/sim/judge.lua`): campagna, lezioni, allenamento e stesso
  telefono portano la ricetta (con `missione`, `tocchi` e l'impronta finale). Il server rifà la
  partita dal suo profilo (pezzi, Sigilli, i bot che ne escono, la missione com'è in
  `sim/levels.lua`), coi bot che ripensano, controlla tutte le impronte e rifà i conti (punti,
  premi, stelle, statistiche). Se non torna: «non valida» nel log, niente premio. La stessa
  ricetta paga una volta (`pagate`, le ultime 200). La risposta porta in `rifiutate` i numeri
  delle partite non pagate: sul riquadro GUADAGNI del podio e della fine missione in alto a destra
  c'è «IN ATTESA DEL SERVER…», poi «CONFERMATI» o «PARTITA NON VALIDA» coi numeri a +0
  (`ui/receipt.lua`, `verdict`; proposta A scelta da Sergio il 19 nov).
- **Online** il server conta durante la partita (`CMD.tick`, `sim/tally.lua`) e alla fine dà a
  ogni giocatore col profilo il suo premio (`CMD.prizes`, `Accounts.Award`): manda
  `{"t":"premio","g":{…}}` prima di chiudere, e il telefono mostra quello sul podio.
- Alla prima richiesta un profilo del passo 3 prende l'ultima copia del telefono (tagliata ai
  tetti) e diventa del server (`padrone`). Nel registro: `padrone`, `azioni`, `online`.
- Prove: `TestGuestProfiles`, `tests/guest_test.lua`, `tests/judge_test.lua`; nel simulatore
  `imposta prova_identita 1` (scenario `profilo_server.txt`, nel log «ha fatto partita») e
  `armeria_senza_rete.txt`.
- Resta separata la ricetta mandata a `/ricetta` (`client/main/recipe_check.lua`): serve ad
  allenare i bot.

## Ritrovare il profilo (19 nov)

Passo 6 del piano (`server/recovery.go`).

| Richiesta | Cosa manda il telefono | Cosa risponde |
|---|---|---|
| `POST /profilo/codice` | `Authorization: Profilo <id>.<chiave>` | `{codice}`: 12 lettere (`ABCD-EFGH-JKMN`, senza 0/O e 1/I/L); quello vecchio smette di valere |
| `POST /profilo/recupera` | il codice (maiuscole o no, trattini e spazi non contano) | `{id, chiave, nome, rev, ultima, profilo}` con una chiave nuova: quella del telefono vecchio smette di valere |

- Il server tiene solo l'impronta del codice (colonna `codice`); il telefono lo tiene accanto
  all'identità per mostrarlo. Al massimo 10 tentativi di recupero all'ora dallo stesso indirizzo.
- Dopo un recupero il telefono riparte coi numeri delle azioni da `ultima` (e lo stesso a ogni
  risposta, per un telefono rimesso dal backup di Android, che è acceso: il manifest non lo spegne).
- **Pannello** (Actions > Profili, `.github/workflows/profili.yml`): sul VPS, come l'utente del
  servizio, `megablast-server -profili FILE profili COMANDO ARG`: `cerca` (numero o pezzo del nome),
  `registro N`, `blocca N` / `sblocca N` (un profilo bloccato non fa azioni, non prende premi e
  non si recupera; online gioca con le statistiche di base), `reimporta N` (di nuovo dall'ultima
  copia del telefono del passo 3, coi tetti). Tutto finisce nel registro.
- Sul telefono: IMPOSTAZIONI > IL MIO PROFILO (`client/menu/settings.lua`): il nome, il codice
  (chiesto la prima volta), NUOVO CODICE e HO GIÀ UN PROFILO col codice scritto dalla
  tastiera del telefono (si apre toccando il codice; va anche quella del computer).
- Prove: `TestRecovery` (`server/recovery_test.go`), `tests/guest_test.lua`, scenario
  `tools/simula/scenari/codice_profilo.txt` (server vero: codice, codice sbagliato, codice nuovo).

## Sul VPS (17 nov)

Il server pubblico gira su un VPS Hetzner Cloud (Ubuntu 24.04, Germania,
`megablast-1`): servizio systemd `megablast` con un utente senza privilegi,
in ascolto solo su `127.0.0.1:8080`, e Caddy davanti sulle porte 80 e 443
(WebSocket su `/ws`, TLS automatico quando c'è il dominio). A ogni merge su main
che tocca `server/` o `client/sim/` il workflow **Server sul VPS** lo ricompila,
lo riavvia (lo spegnimento aspetta la fine delle partite, `KillMode=mixed` lascia
vivi i processi `luajit` fino ad allora) e controlla `/health`. Script, segreti e
variabili in [tools/vps/README.md](../tools/vps/README.md). L'APK cerca il server
nella variabile `SERVER_URL` di GitHub; editor e build del PC lo cercano sul VPS
(`client/game.project`, 25 nov: niente server in locale sul PC), il simulatore
sul suo server di prova (`127.0.0.1:8090`, `tools/simula/simula.py`). Allo stesso indirizzo Caddy serve anche il gioco web
(workflow **Gioco web sul VPS**, a ogni merge che tocca il client): chi gioca dal
browser, come Gabri, apre `http://49.13.44.34/`.

## Crescere

- **Più core**: i worker sono uno per core (`-workers`), basta una macchina più
  grande.
- **Più server**: ogni nodo è indipendente, non condivide stato con gli altri.
  Si mettono N nodi dietro un bilanciatore: `/health` risponde 503 quando il
  nodo è pieno (worker oltre l'80% del tick, in media sugli ultimi 32 tick) o si sta spegnendo, `/stats` dà
  giocatori, coda, stanze e carico. Il gettone di riconnessione comincia col
  nome del nodo (`-node eu1`), così il bilanciatore può rimandare chi torna al
  nodo giusto. Quando i nodi saranno tanti, la coda passa a un matchmaker
  centrale che assegna la stanza a un nodo; le stanze non cambiano.
- **Aggiornare senza interrompere**: con SIGTERM il nodo smette di prendere
  partite (chi è in coda riceve `draining` e cerca un altro nodo) e si spegne
  quando le partite in corso sono finite.
- **LuaJIT** (fatto il 9 nov): processi accanto al Go invece di cgo, così
  l'eseguibile resta Go puro e si compila ovunque; basta `luajit` installato.
