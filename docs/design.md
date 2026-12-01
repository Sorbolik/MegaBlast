# MegaBlast: design e architettura

MegaBlast è un gioco di artiglieria a turni per telefono, nello stile di Worms, con diavoletti al posto dei vermi. Come si muovono robot, colpi ed esplosioni: [fisica.md](fisica.md).

La regola che guida ogni scelta è il **minimalismo**: app piccola, avvio quasi istantaneo, poche dipendenze, traffico di rete minimo. Quando ci sono due strade, si sceglie quella più leggera.

---

## 1. Il gioco

### Le regole

| Elemento | Come funziona |
|---|---|
| Partita | Duello online 1 contro 1 (deathmatch). In seguito arriva una campagna single player contro bot. |
| Turni | Durano 25 s. Il giocatore di turno può muoversi e saltare per tutto il turno e fare fino a **due attacchi**: un'arma primaria (Lanciarune o un'arma trovata: fanno danno e sono le sole che lasciano effetti di stato) e una secondaria (la Lama, illimitata, o quella scelta all'inizio, coi suoi colpi che tornano colpendo un nemico con la Lama; possono spostare te o l'avversario, mai effetti di stato), in ordine libero; mai due della stessa categoria. Dopo il primo attacco restano 8 s, mai oltre la fine del turno: in tutti e 8 si può fare il secondo attacco, muoversi e usare il resto. La barra è gialla finché il secondo attacco c'è, blu quando li hai usati tutti e due, e lampeggia negli ultimi 2 s. Il turno finisce solo allo scadere di questi 8 s o del timer: chi muore nel proprio turno ricompare e continua. Tutti i numeri delle regole sono in `client/sim/config.lua`. |
| Teletrasporti | Si parte con 2 globi. Attaccare presto dà globi del teletrasporto (2 se il primo attacco arriva entro 9 s, 1 entro 17 s, mai 3; senza tetto sui globi in mano; tacche viola sul cronometro): ogni lancio ne consuma uno, e si lanciano tutti anche al primo turno. Dopo il primo attacco il secondo si può barattare con un globo (pulsante sopra il cronometro, basta un tocco). Il Rampino si usa una volta per turno, il paracadute una volta per partita, lo scudo (solo quando cade sulla mappa) e il salto in aria (solo con l'albero o il set Corvo) quando si vuole. Il Nucleo come risorsa non c'è più (Sergio, 24 ottobre 2026: non pesava sulle scelte). Nel Torneo le statistiche di albero ed equipaggiamento non contano. |
| Terreno | La terra è distruttibile: ogni esplosione scava un cratere tondo. I tubi d'acciaio sono indistruttibili e fanno da base solida. |
| Mappe | Fatte a mano, su più piani, con isole volanti. Niente vento. |
| Movimento | Salto libero (anche dritto verso l'alto) e controllo in aria a destra e sinistra. |
| Statistiche | Ogni robot ha velocità a terra, altezza del salto e velocità in aria. L'equipaggiamento le modifica. Niente inerzia: tenendo una direzione si va subito alla velocità piena, anche in aria. Oltre una caduta di 40 U si prende danno. |
| Danni | Dipendono dalla distanza dal centro dell'esplosione. Anche l'esplosione stessa spinge il robot (knockback): la spinta è massima a metà raggio e nulla nel colpo diretto. Chi si colpisce da solo prende metà danno. Chi cade dalla mappa o nell'acqua muore. |
| Collisioni | I robot non si attraversano: camminando contro un altro lo si spinge piano (30% della velocità) e chi cade su un robot gli resta in testa. Il globo del teletrasporto rimbalza sui robot e, se arriva forte, li sposta di 3 px; i globi rimbalzano anche tra loro. |
| Effetti di stato | Le Schegge rallentano (corsa, salto e velocità in aria più bassi), il Pugno incrina l'armatura (si prende il 25% di danno in più), l'Uovo brucia solo con il set Fornace (la bruciatura toglie pochissimo ma sempre, 0,4 al secondo mentre corre un turno, anche quello degli altri: 1 dicembre 2026). Durano fino alla fine del prossimo turno di chi li subisce, si vedono sul robot (fiamma, anello ai piedi, crepa), quando arrivano sale una scritta sopra il robot e sotto la vita restano scritti coi turni che mancano. Lo scudo li ferma. |
| Oggetti tattici | Cadono sulla mappa da soli, in un cubo di ferro con la loro icona (si vede cosa sono prima di andarli a prendere; si prendono toccandoli): trappola (si posa ai piedi, si arma dal turno dopo; il nemico che ci passa sopra resta coi piedi bloccati fino alla fine del suo turno, o del suo prossimo se ci cade nel turno di un altro: non cammina, non salta e non usa il Rampino, ma spara, usa gli attrezzi e il teletrasporto; niente danno né lancio; le esplosioni lo spingono lo stesso), scudo (assorbe il 30% della tua vita, 30 su 100, e dimezza le spinte fino al proprio turno dopo), trampolino, la Molla (si lancia). Paracadute (uno a partita): in aria un tocco lo apre e uno lo chiude; aperto si scende piano, ci si muove il 50% più veloci in orizzontale e non si prende danno da caduta. Rampino (uno a turno, sempre nella barra, non è un attacco): l'uncino parte dalla canna e vola dritto a 1500 px/s fino a 400 px, col filo che si allunga dietro; se non prende niente cade col filo e si dissolve. Su un robot, quello resta appeso alla fune e viene riavvolto dritto verso la tua mano (300 px/s, senza gravità) per 220 px al massimo, poi mollato dov'è: da vicino arriva fin addosso a te, da più lontano resta a metà strada e la fune si spezza con uno schiocco ("STRAPPO!", il filo cade; sopra il vuoto il nemico cade); il pavimento sotto non lo ferma (scivola e sale i gradini), un muro alto o un robot in mezzo sì; intanto ti puoi muovere e la fune segue la mano. Sul terreno sei tu che sali lungo la fune (420 px/s) fino al punto colpito e ti metti in piedi sopra la piattaforma, se la cima è entro 96 px (il fianco di un muro alto no: resti lì e cadi); se salendo in diagonale sbatti sotto la piattaforma, basta essere entro 80 px dal punto agganciato per salirci sopra lo stesso. Niente danno: serve per le uccisioni ambientali e per salire. |
| Casse della vita | Ogni 2 turni, all'inizio del turno, cade col paracadute una cassa della vita in un punto calpestabile a caso (al massimo 2 insieme), visibile. Chi la tocca riprende subito 27 di vita (cresce con la vita) e la cassa sparisce; chi ha la vita piena ci passa attraverso. Dal 1 dicembre 2026, al posto dei cerchi di cura. Numeri in `config.HEAL`. |
| Vittoria | La partita dura 5 minuti (che scendono solo nei turni: mentre si aspetta che colpi e robot si fermino fra un turno e l'altro sono fermi) e la vince la squadra con più punti (in 1 contro 1 e tutti contro tutti ogni robot è una squadra). Punti: 1 per ogni punto di vita tolto a un avversario, 50 per un'uccisione, 50 in più se è ambientale (fuori dalla mappa o caduta), -20 a chi muore, ×1,5 colpendo chi è primo (la Corona, solo dal secondo giro di turni: nel primo nessuno è primo) e 25 in più a chi lo abbatte, 10 a chi ha posato la trappola quando scatta su un avversario, mezzo punto per ogni punto di danno nemico fermato dallo scudo (al massimo 30 per scudo, che dura fino al proprio turno dopo). L'uccisione va a chi ha colpito per ultimo nei 10 s prima; contano come colpo anche il Rampino e il trampolino di un avversario. Chi muore nel proprio turno senza un colpo di un avversario nei 10 s prima (si butta giù, si colpisce da solo) perde 50 punti invece di 20, e l'uccisione (50, senza bonus ambientale) va all'avversario che gli ha fatto più danno in questa vita. Chi muore ricompare dopo 1,5 s, nello stesso turno (anche nel turno di chi l'ha ucciso, che può colpirlo ancora), con la vita piena in un punto libero a caso della mappa, e tiene teletrasporti e colpi. Il giro di turni che comincia quando ai 5 minuti manca meno di mezzo giro (50 s nel 2 contro 2) è l'**ultimo giro**: ognuno gioca un turno, **tutti i punti valgono doppio**, e alla fine del giro la partita finisce (se il tempo scade prima, il giro si finisce lo stesso). A pari punti è pareggio. Nel tabellone del 2 contro 2 il numero grande è il punteggio a turni pari: i punti di chi ha aperto la coppia di turni restano "in attesa" finché l'altra squadra non ha risposto. |
| Giocatori | Da 2 a 4: 1 contro 1, 2 contro 2 (le squadre si alternano: A1, B1, A2, B2) o tutti contro tutti. Colpire il compagno fa danno ma non dà punti. |
| Scelta d'inizio partita | Prima della partita due ventagli di 3 armi, uguali per tutti: le primarie delle casse e 3 delle 7 secondarie (Tonante, Maglio, Affondo, Mantice, Voragine, Cannonata, Petardo; 9 novembre 2026: sette secondarie, un ventaglio ne mostra 3). Si sceglie prima la primaria (2 colpi), poi la secondaria (2 colpi; ogni colpo di Lama su un nemico ne ridà uno, al massimo 2); le scelte degli altri non si vedono e i doppioni vanno bene, anche fra compagni. Il Rampino ce l'hanno tutti. Fino allo scadere dei 15 s si può cambiare; chi non ha scelto prende la prima del ventaglio. Regole in `client/sim/draft.lua`, le gira la stanza del server prima della partita. La prima scelta è alla Battaglia della Forgia, guidata e senza tempo, con le sole armi già viste. |
| Tutorial | Chi è nuovo, con GIOCA, fa **Primi passi** finché non lo finisce: un percorso senza tempo né turni (bandierina a scacchi, gradino, una cassa col Lanciarune e la sua scheda, il bersaglio; se manchi ritenti subito). Poi quattro lezioni (Il turno; Armi che ti muovono; Rampino e paracadute; Punti e Corona) e la Prima partita contro il bot, con una riga alla volta sopra il diavoletto e senza scelta delle armi (le armi nuove si scoprono dalle casse, con la loro scheda). In tutte le lezioni la prossima mossa è quasi obbligata: si accende il comando che serve e gli altri sono spenti; se il tempo sta per finire si ferma a 1 s finché non la fai; se il tentativo non serve a niente torni dov'eri e ritenti. Il turno insegna solo Lanciarune e Lama (le sole armi coi colpi infiniti): sparare presto per i globi, la Lama, il teletrasporto sull'isola (la camera si allarga), il baratto per un globo in più e il ritorno. Rampino e paracadute non stanno nelle casse: la scheda si apre da sola dopo qualche passo. Le altre armi si incontrano nel resto della campagna; l'online resta chiuso per buona parte della campagna (quando si apre è da decidere). Poi la CAMPAGNA della home: l'Addestramento (lezioni da 3 stelle; l'interfaccia si scopre a poco a poco) e i gironi (missioni contro bot con un carattere, un custode alla fine). L'ALLENAMENTO è solo contro i bot. Missioni come dati in `client/sim/levels.lua`, motore in `client/sim/missions.lua`. |

### Armi iniziali (MVP)

| Arma | Comportamento |
|---|---|
| Lanciarune (missile) | Traiettoria balistica. Esplode al primo contatto. Sempre disponibile. |
| Uovo di Fiamma (granata) | Rimbalza sul terreno ed esplode dopo una miccia di 5 s (i secondi si vedono sopra l'uovo). Esplosione più grande del missile: cratere di 5,5 U, danno da 20 al bordo a 65 al centro. Si trova nelle casse. |
| Sciame di Schegge (mitragliatrice) | Raffica di 8 schegge dritte e veloci (la potenza non conta), con danni piccoli (fino a 6 l'una, meno lontano dal centro) e crateri minuscoli. Si trova nelle casse. |
| Pugno del Titano (montante) | Corpo a corpo: il pugno sale dal basso davanti fin sopra la testa e gira con la mira. 47 di danno a chi tocca, che viene lanciato dritto in alto; anche chi colpisce si solleva un po'. Si trova nelle casse. |
| Cecchino | Proiettile che parte veloce (840 px/s) e frena (ogni secondo gli resta il 70% della velocità) mentre la gravità cresce a poco a poco (piena dopo 0,8 s): all'inizio va quasi dritto, poi cala sempre di più, così da lontano è difficile mirare. Sul terreno rimbalza come una palla, ogni volta più basso e più lento (contro la superficie tiene il 50%, lungo l'85%), al massimo 6 volte o finché quasi si ferma, e a ogni rimbalzo si schiaccia e tremola come una gelatina; la mira mostra il primo secondo di volo. Chi viene colpito prende 42 di danno ed è sbalzato nella direzione in cui andava il proiettile (280 più una spinta in alto di 80): trampolino sotto i piedi e cecchino per mandarlo via. Si trova nelle casse. |
| Trampolino, la Molla (oggetto) | Si lancia come l'Uovo e si posa dove tocca terra, o ai piedi del robot che colpisce, con una **freccina verso dove l'hai lanciato** (dritto in su: verso dove guardavi). Largo 36 px. Qualsiasi cosa ci cada sopra rimbalza a 300 px/s: robot, missili, Uova, schegge, Cecchino, globi del teletrasporto, casse e oggetti. Robot e colpi partono anche di lato a 145 px/s dalla parte della Molla: in piano si vola per circa 390 px (quanto il Rampino) e si sale di 230. Il robot lanciato tiene la spinta finché non tocca terra o apre il paracadute: i comandi la correggono solo un po' (aggiungono o tolgono la velocità in aria, 39 px/s; Sergio, 9 nov). Lancia tutti, anche il compagno e i nemici nel loro turno; tirata sotto un nemico vicino al bordo lo butta fuori, e l'uccisione è di chi l'ha tirata. Restando sopra (casse e oggetti, che cadono dritti) i salti calano del 60% a ogni rimbalzo; il missile che si ferma sopra scoppia e la porta via. Cade sulla mappa come gli altri attrezzi. |
| Giano (attrezzo di scambio, prototipo) | Si usa al posto del Rampino (per ora accanto: sono un attrezzo solo per turno, non un attacco): una moneta a due facce, una col colore di chi la lancia e una d'oro, che vola come il missile (stessa mira: angolo e forza) e **scambia di posto con il primo robot che tocca**, alleato o nemico, mai chi la lancia. Si fermano contro il terreno senza scambiare. Chi si scambia porta con sé la sua velocità e la sua caduta (chi è in aria resta in aria), niente danno, **niente merito di uccisione** (chi cade dopo lo scambio non è un'uccisione di nessuno) e scudo e blocco-piedi restano al robot. Con trappola ai piedi non si usa (come il Rampino). Il teletrasporto in un punto letale seguito da uno scambio è una prova di mira (la moneta si può mancare) e per ora non c'è la regola "solo da fermi": se serve, `config.JANUS.need_ground = true`. |
| Lama di Nucleo | Secondaria, sempre disponibile. Spadone corpo a corpo: la lama sale sopra la testa, va dietro la schiena e cala in avanti, in un arco di circa 200° che gira con la mira (mirando in basso cala dall'alto verso il basso). Colpisce sia dietro sia davanti, una volta per bersaglio: 25 di danno quando si chiude la finestra del colpo (0,8 s; il colpo intero dura 0,93 s), e ferma il bersaglio. È un attacco: dopo il colpo restano i secondi per ripararsi. |
| Tonante | Secondaria, si sceglie all'inizio. Pistola pesante: colpo dritto e istantaneo (nessun proiettile, una traccia che sfuma) fino a 600 px, si ferma al primo robot o terreno; 38 di danno, niente effetti. Il rinculo spinge chi spara dritto dalla parte opposta alla mira, di 110 px (300 px/s per 22 tick) in qualsiasi direzione, senza gravità: contro il terreno scivola lungo l'asse libero, poi si cade da fermi. Si spara anche per spostarsi. |
| Maglio | Secondaria, si sceglie all'inizio. Martello a due mani che gira attorno alla spalla: a riposo sta in spalla, mirando resta alto dietro la testa, nel colpo (12 tick, prima un piccolo slancio indietro e poi sempre più veloce) cala davanti e finisce sotto i piedi. Lungo 44 px dalla spalla, colpisce (57) una volta ogni robot che tocca lungo l'arco, davanti, sopra e sotto. La testa si ferma dove sbatte sul terreno e resta lì 12 tick. **Rimbalzo, regola unica**: se il colpo è partito in aria e la testa sbatte su un robot o sul terreno mentre cala (dalla spalla in giù), chi colpisce va in alto a 320 px/s (pogo), una volta per colpo, anche se nel frattempo è atterrato; la targa scrive RIMBALZO!. Da terra non si rimbalza mai. |
| Mantice | Secondaria, si sceglie all'inizio. Il soffio della forgia: istantaneo, un ventaglio di 35° per lato attorno alla mira lungo 170 px dal centro del robot. Ogni robot dentro (il terreno in mezzo ripara, gli altri robot no) prende 10 e viene spinto lungo la mira a 400 px/s più 100 in alto, che al bordo scendono al 35%; lo scudo dimezza la spinta. Chi soffia resta fermo. Serve a buttare giù dai bordi. |
| Affondo | Secondaria, si sceglie all'inizio. Scatto nella direzione della mira (520 px/s per 18 tick, circa 156 px) che passa attraverso i robot colpendoli una volta ciascuno (45) col corpo o con la lancia (lunga 40 px dal centro). Gradini e gobbe fino a 16 px li sale senza fermarsi; contro un ostacolo più alto scivola lungo il terreno con la parte di scatto che passa, e si ferma solo quando non passa per niente. Alla fine resta il 35% della velocità: oltre un bordo si vola. A riposo la lancia sta dritta in su. |
| Falcetto | Primaria (cassa e draft). Una falce che vola dritta fino a 400 px (o fino al primo terreno), gira e torna da chi l'ha lanciata, anche sopra il terreno. Colpisce ogni robot una volta all'andata (18) e una al ritorno (18 e armatura incrinata). Non scava. Colpisce anche i compagni. |
| Pozza di Pece | Primaria (cassa e draft). Un fiasco che si lancia come l'Uovo e si rompe solo quando tocca qualcosa, mai da solo in aria: incendia il terreno, una pozza di raggio 60 px che dura 3 turni (una sola per squadra). Chi è colpito e chi il fuoco raggiunge quando si rompe (non chi l'ha lanciato) prende il colpo pieno, 45 di danno e bruciatura; chi la tocca dopo prende bruciatura, una volta a turno (1 dicembre 2026). |
| Trapano | Primaria (cassa e draft). Vola come il razzo; quando tocca il terreno ci entra e scava dritto una galleria larga 14 px per al massimo 220 px, poi, uscendo all'aperto, prosegue dritto per altri 200 px e scoppia sul primo robot che incontra o alla fine della corsa (48 e rallentato; se incontra altro terreno ricomincia a scavare); scoppia subito anche contro un robot mentre scava; se finisce dentro il terreno scoppia piano (24). Così colpisce anche chi sta dietro al muro. |
| Voragine | Secondaria (draft), dal 15 novembre 2026 al posto della Calamita. Una sfera nera lanciata ad arco come il Lanciarune: scoppia sul primo terreno o robot che tocca, scava un cratere di raggio 110 px (il Lanciarune 39) e tira verso il centro chi è entro 130 px invece di spingerlo fuori; 30 di danno al centro, 10 al bordo, nessuno stato. |
| Cannonata | Secondaria (draft). Ti lanci come una palla di cannone (640 px/s per la forza, almeno il 35%) su un arco con la gravità all'80%, senza controllo in aria: passi attraverso i robot colpendoli una volta (40 e li spingi via), ti fermi sul terreno. Nel vuoto muori; paracadute e salti in aria funzionano dopo. |
| Petardo | Secondaria (draft). Bomba lanciata come l'Uovo che rimbalza e scoppia contro un robot (non il tuo, nei primi istanti) o dopo 1,5 s: 28 di danno, niente cratere, spinta in un raggio di 60 px per tutti, anche per te (per saltare), sempre verso l'alto: dritta e più forte (fino a 480 px/s) quando scoppia sotto i piedi, inclinata via dallo scoppio fino a 40° e più debole quando è di lato (30 nov 2026). |

### Teletrasporto (Passo d'Ombra)

Non è un'arma della barra: ha un pulsante a parte, ma si usa come un'arma (lo attivi, miri, rilasci). Lancia un globo che vola come il missile e quando tocca il terreno rimbalza e rotola. Dopo 3 secondi il robot compare nel punto del globo **nello stesso stato in cui era**: chi cade continua a cadere con la stessa velocità, il fendente in corso continua e la direzione non cambia. Lanciare il globo non chiude il turno e consuma un teletrasporto: se ne possono lanciare quanti se ne hanno, in qualsiasi momento del turno come gli oggetti (anche dopo gli attacchi e nel riposizionamento), anche mentre altri sono ancora in volo (fino a 6 insieme): ognuno ti teletrasporta allo scadere dei suoi 3 secondi, nell'ordine in cui li hai lanciati, quindi si può attaccare subito dopo. Combo tipica: colpo con la spada dietro la schiena, teletrasporto a metà fendente, colpo davanti nel punto d'arrivo. Il teletrasporto avviene sempre: se il punto è troppo stretto per il robot si compare nel punto libero più vicino, e se il globo è uscito dalla mappa ci si finisce dietro e si cade.

### Casse

Dal secondo turno, a ogni turno può cadere una cassa in un punto calpestabile a caso, a qualsiasi altezza (una colonna a caso, poi una a caso delle sue superfici; mai nel vuoto né nel mare), lontano dai robot: 90% se non ce ne sono, 50% con una, 30% con due; con tre in mappa non ne cadono altre. Eventi e missioni possono chiedere invece una cassa ogni tanti turni. Compare nell'aria sopra il suo punto e scende piano col paracadute (dal 1 dicembre 2026: prima cadeva dal cielo e si posava sul terreno più alto, sul Limbo sempre sulle nuvole); se un'esplosione le scava sotto, ricade; quando la mappa si gira resta sul suo blocco, sull'altra faccia. Chi la tocca (anche se viene sbalzato addosso fuori dal suo turno) trova un colpo di un'arma a caso tra Uovo di Fiamma, Sciame di Schegge, Pugno del Titano e Cecchino; il contenuto resta segreto finché non si apre. Gli attrezzi (trappola, scudo, Molla) cadono allo stesso modo ma a parte, la metà delle volte (45% se non ce ne sono, 25% con uno, mai più di 2; con le casse ogni tot turni, ogni doppio di quei turni), ognuno con la stessa probabilità, in un cubo di ferro con la loro icona: si vede cosa sono. Punto e arma vengono dal generatore della partita, quindi server e client sono d'accordo.

### Cosa curiamo in particolare

- **Movimento**: niente robot che si incastrano. Il robot "scala" automaticamente i gradini piccoli (fino a 10,5 pixel) e scivola sui pendii troppo ripidi.
- **Niente pay-to-win**: in partita contano solo abilità e strategia. Eventuali personalizzazioni sono solo estetiche.

### Controlli touch

- **Due levette**: a sinistra il movimento (in alto salta), a destra la mira (direzione = angolo, distanza = potenza, lasci e parte il colpo, riportata al centro annulla). Dettagli in [fisica.md](fisica.md#i-comandi); al computer tastiera e mouse, e c'è anche il [controller](controller.md).
- **Mira**: si vedono solo angolo e potenza, mai la traiettoria (la traiettoria intera solo come aiuto nell'Addestramento).
- **Armi**: una barra in basso al centro con le armi che hai, in tre gruppi col nome sopra: primarie (color brace: Lanciarune sempre, le armi delle casse col numero di colpi rimasti), secondarie (color acciaio: Lama di Nucleo sempre, più quella scelta all'inizio) e oggetti. Finiti i colpi l'arma sparisce dalla barra; usata un'arma, il suo gruppo si spegne per il resto del turno.

---

## 2. Architettura generale

```
┌──────────────────────┐   WebSocket (binario)    ┌──────────────────────┐
│  Client Defold (Lua) │ ◄──────────────────────► │  Server Go           │
│  - rendering         │   input / eventi         │  - matchmaking       │
│  - input touch       │                          │  - una goroutine     │
│  - predizione locale │                          │    per partita       │
│  - sim/ (Lua puro)   │                          │  - sim/ (stesso Lua  │
└──────────────────────┘                          │    in LuaJIT)        │
                                                  └──────────────────────┘
```

Il **server è autoritativo**: decide lui dove cade il colpo, i danni e le posizioni finali. Il client predice localmente per non far percepire attese, poi si allinea a quello che dice il server. Così si elimina il cheating e i due telefoni non vanno mai fuori sincronia.

### Una sola simulazione, scritta una volta

La logica di gioco (fisica, collisioni col terreno, armi, danni) vive in `client/sim/`, scritta in **Lua puro** e senza API di Defold. Sta dentro il progetto Defold perché Defold può caricare solo moduli che si trovano nel progetto, e il server la legge da lì.

- Il **client** Defold la usa direttamente.
- Il **server** Go la esegue con LuaJIT, come il telefono: un processo `luajit` per worker accanto all'eseguibile Go (fino al 9 nov era [gopher-lua](https://github.com/yuin/gopher-lua), un interprete scritto in Go, 4-20 volte più lento).

In questo modo client e server usano lo stesso identico codice e non serve riscrivere la fisica due volte. La simulazione gira a passo fisso di 60 tick al secondo.

---

## 3. Client: Defold

**Perché Defold**: il motore pesa circa 2–3 MB, l'app finita resta sotto i 10 MB e parte in meno di un secondo. Un solo progetto esporta su Android, iOS, desktop e web, ed è gratuito e open source. Si scrive in Lua.

Alternative scartate:
- **Godot**: buon motore, ma l'app parte da circa 30 MB.
- **Unity**: parte da oltre 40 MB e ha tempi di avvio più lunghi.
- **raylib/C**: è ancora più leggero, ma interfaccia, input touch e porting su iOS andrebbero scritti tutti a mano.

### Terreno distruttibile

- La mappa è una **maschera a 1 bit per pixel** (pieno o vuoto), ad esempio 2048×1024, cioè 256 KB in memoria.
- Un'esplosione azzera i pixel dentro un cerchio, quindi un cratere è un'operazione di pochi microsecondi.
- Le collisioni sono letture sulla maschera, senza motore fisico.
- **Rendering**: la maschera viene applicata come canale alfa sopra una texture di terreno disegnata. Quando c'è un cratere si aggiorna solo il rettangolo toccato della texture (`resource.set_texture` con regione).
- **Celle**: 0 vuoto, 1 terra (si scava), 2 acciaio (non si scava mai).
- **Mappe**: sono in `client/sim/maps.lua`. Ogni mappa carica la sua maschera da `client/sim/mapdata.lua` (generato da `tools/grafica/mappa_in_lua.py` dalla `maschera.png` 640×360 di `tools/grafica/mappe_dipinte.py`: nero vuoto, bianco terra, rosso indistruttibile); le arene delle lezioni si disegnano a rettangoli (`client/sim/missions.lua`). Tutte sono dipinte. Nelle partite online e sullo stesso telefono la mappa la sceglie il seed fra quelle di `maps.ROTATION`, le mappe ufficiali della campagna: "pavimento" (La Forgia) e "fossa" (La fossa del Fabbro); in allenamento la sceglie il giocatore fra quelle della campagna, cioè anche "cortile" (Il cortile, la mappa del Duello con Favilla, non ancora in rotazione: `client/menu/training.lua`). Le mappe vecchie (Forgia dei Titani, Il Crogiolo, colline casuali) sono state tolte il 3 nov: test e scenari usano le mappe della campagna.

### Dipendenze del client

Ce n'è una sola: [extension-websocket](https://github.com/defold/extension-websocket), l'estensione ufficiale Defold per i WebSocket.

---

## 4. Server: Go

**Perché Go**: produce un unico eseguibile statico di pochi MB, avvia in millisecondi e gestisce migliaia di connessioni con poca RAM. Il deploy consiste nel copiare un file.

### Struttura

- **Lobby e matchmaking**: una coda in memoria per modalità. Quando una coda ha abbastanza giocatori si crea una partita.
- **Partita (stanza)**: la sua simulazione sta nel processo LuaJIT del suo worker. Le stanze girano su un worker per core che le fa avanzare tutte a ogni tick, con un solo giro col processo: niente lock nel ciclo di gioco.
- Architettura, riconnessione, numeri di carico e come crescere su più server: [server.md](server.md).
- **Persistenza**: nessuna per l'MVP, perché le partite vivono in memoria. Quando serviranno account e classifiche si aggiunge SQLite: un file, zero amministrazione.

### Dipendenze del server

- [coder/websocket](https://github.com/coder/websocket), una libreria WebSocket minimale.
- [LuaJIT](https://luajit.org) installato accanto al server (`luajit` nel PATH).

Alternativa per più avanti: **Nakama** (open source, in Go) ha già account, matchmaking, amici e classifiche, oltre a un client ufficiale Defold. È più pesante perché richiede un database PostgreSQL o CockroachDB, quindi lo valutiamo solo se quelle funzioni diventano necessarie.

---

## 5. Rete e protocollo

Per ora i messaggi sono **JSON** su WebSocket: sono facili da leggere e da fare il debug, e anche così il traffico resta di pochi KB al secondo. Quando il gioco sarà stabile li si può passare in formato binario.

| Messaggio | Direzione | Contenuto |
|---|---|---|
| `{"t":"hello","v":11,"mode":"2v2","profilo":"12.<chiave>"}` | C → S | primo messaggio: versione del protocollo, coda (`2v2`, `1v1` o la coda di un evento, [server.md](server.md#eventi)) e profilo ospite (o `"tok"` per tornare in partita) |
| `{"t":"error","e":"version"}` | S → C | errore: `version` (aggiorna il gioco), `expired` (partita finita), `draining` (server in spegnimento) |
| `{"t":"wait","of":4,"you":1,"vetrine":[…],"bot_in":25}` | S → C | sei in coda: quanti servono, il tuo posto, i cartellini di chi aspetta (a ogni entrata e uscita); `bot_in` i secondi prima che arrivino i bot (solo nelle code normali) |
| `{"t":"draft","offer":[…],"offer2":[…],"offer3":[…],"p":[…],"p2":[…],"p3":[…],"pr":[…],"sw":[…],"you":1,"tok":…,"players":[…],"left":900}` | S → C | scelta delle armi d'inizio partita: primarie, secondarie e attrezzi, scelte di tutti, proposte di scambio (vedi [server.md](server.md)) |
| `{"t":"pick","w":"shards"}` / `{"t":"swap","to":3}` | C → S | scelgo un'arma (primaria, secondaria o attrezzo, lo dice l'arma) / propongo lo scambio al compagno (`"to":0` ritira la proposta) |
| `{"t":"start","seed":…,"map":"forgia","you":1,"tok":…,"resume":false,"cur":1,"players":[{"team":1},…],"regole":null,"vetrine":[…]}` | S → C | la partita parte: mappa, seed, quale robot sei, chi comincia (`cur`), le squadre, le regole dell'evento (o `null`), i cartellini di tutti e il gettone per tornare se cadi |
| `{"t":"k","n":120,"k":["r","r","jn","fmissile,1.2,0.7"],"m":1.2}` | C → S | nel proprio turno: i tasti dei tick giocati sul telefono da `n` in poi, uno per tick (`client/sim/netkeys.lua`: `l` `r` `j` sinistra, destra, salto, `h`/`n` salto tenuto o lasciato, `f<arma>,<angolo>,<forza>` lo sparo), e `m` dove mira (gli altri lo vedono, la forza no) |
| `{"t":"k","n":120,"k":[…],"cur":1,"si":false,"m":1.2}` | S → C | a tutti, tre volte al secondo o più: i tasti dei tick giocati sul server da `n` in poi, come li ha applicati (anche quelli dei bot; `x2;` davanti: il robot 2 è uscito prima di quel tick), chi è di turno, se gioca un bot al suo posto (`si`), dove mira |
| `{"t":"state",…,"n":150,"fp":123456}` | S → C | ogni mezzo secondo: lo stato della partita (fase, turno, robot, …) col tick `n` e l'impronta `fp` (`game:fingerprint`): il telefono controlla di avere la stessa |
| `{"t":"away","robot":2}` / `{"t":"back","robot":2}` | S → C | un giocatore ha perso la connessione / è tornato |
| `{"t":"leave"}` | C → S | esco dalla partita (ESCI DALLA PARTITA della rotellina, anche durante la scelta): il posto non si tiene, il robot sparisce (evento `gone`, `gn` nello stato) |
| `{"t":"left","robot":2}` | S → C | è uscito o non è tornato in tempo (20 s): è fuori; la partita continua finché restano due squadre |

### Flusso di un turno

Online ogni telefono gioca la stessa partita del server (la simulazione è deterministica, uguale su telefono, browser e server), tick per tick, con gli stessi tasti (dal 22 nov, Sergio: «voglio vedere in tempo reale quello che faccio, senza input lag»).

1. Nel proprio turno il telefono **guida**: muove subito il robot coi tasti del giocatore, come in locale, e li manda al server (`k`). Il server aspetta quei tasti e fa avanzare la sua partita con quelli (fino a 4 tick per tick se arrivano insieme).
2. Il server rimanda a tutti i tasti come li ha applicati (`k`); gli altri telefoni li giocano qualche tick dopo, a passo regolare (3-10 tick di margine contro il WiFi). Chi ha guidato controlla che siano i suoi.
3. Nei turni dei bot e di chi è caduto la partita va al passo del server.
4. Ogni mezzo secondo lo stato col tick e l'impronta: se qualcosa non torna (tasti diversi, impronta diversa, tick mancanti) il telefono si ricollega e rigioca tutti i tasti dall'inizio senza disegnarli.

Il terreno non viene mai inviato: ogni client lo genera dallo stesso seed e scava gli stessi crateri giocando la partita.

Durante un turno di movimento il traffico è di pochi KB.

---

## 6. Struttura del repository

```
client/        progetto Defold (game.project, main/, input/)
client/sim/    simulazione condivisa in Lua puro (usata da client e server)
server/        server Go (server.go, lobby.go, room.go, sched.go, proc.go, net.lua, worker.lua)
go.mod         modulo Go (alla radice, così il server incorpora client/sim/)
tests/         test della simulazione
docs/          design e note di sviluppo
```

---

## 7. Roadmap

1. **Prototipo locale** (fatto): un client Defold con terreno distruttibile, un robot che cammina e salta e il missile. Hot-seat, cioè due giocatori sullo stesso telefono. Nessun server.
2. **Simulazione condivisa** (fatto): la logica in `client/sim/` gira anche nel server Go.
3. **Online** (fatto, in rete locale): matchmaking 1v1, turni a tempo e il protocollo sopra.
4. **Tutte le armi dell'MVP**, l'equipaggiamento con le statistiche e altre mappe fatte a mano.
5. **Rifinitura**: grafica, suoni, mappe.
6. **Più avanti**: campagna contro bot, account e classifiche.
