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
