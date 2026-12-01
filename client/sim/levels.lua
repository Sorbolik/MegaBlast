-- The levels of the campaign, chapter by chapter: all data, the script of
-- each level (sim/missions.lua defines the format and runs it). The Copione
-- (tools/copione, the campaign's dashboard) shows them, edits them and
-- writes them back here: nothing in here may be a function (tools/copione/
-- controlla.lua checks it), so a level can travel as JSON to the web build
-- and be played before it is saved.
--
-- Chapter 0 is the Addestramento, the lessons: small puzzles that
-- teach one thing only and can't be finished without using it. Then the
-- circles (gironi): each circle a map and a mechanic, closed by its keeper (a
-- bot with a personality, sim/bot.lua M.PERSONALITIES). A chapter opens with the
-- stars earned in the ones before (serve). Sergio's choices of 29 October 2026
-- (https://claude.ai/artifact/DaLXhFApbxLpa1reyPtenC).
--
-- World coordinates (1920 x 1080, y up). Arenas are steel, so craters don't
-- break the puzzle. The circle numbers (life, turns, stars) are checked by the
-- bot trial (tools/arena/collaudo.lua): the second star is at the median
-- point lead of the normal bot playing in your place (Sergio, 31 Oct: in the
-- circles points count, turns don't).
-- Circle opponents are grades (sim/bot.lua M.GRADES, 1 to 10): the Forgia goes
-- from 2 up to 5 (Sergio, 30 Oct); Favilla, your ally, is a 3 in Fuori portata
-- and a 5 in the Battaglia.

local M = {}

M.addestramento = {
	-- The cortile of the Forgia (Sergio, 3 Nov: the level plan
	-- https://claude.ai/artifact/12CRugbQCR2oB32LHt6aS2; redone 6 Nov, the overview
	-- https://claude.ai/artifact/UsfnsDYJBp7fuEiorbLKUP): six short lessons with
	-- Favilla and three short matches against her (the sfide) with only what you
	-- already know. Every new move has four beats: she explains it (a big
	-- vignette), she does it (her path, or the turn passes to her: insegna,
	-- dimostra), you do it (the step with nuova = true), she says bravo (a line
	-- with her face, or the lesson's bravo). At most two new moves per lesson; the
	-- sfide explain nothing. No stars: «Fatta» and, where there's a real
	-- challenge, her optional medal. Nothing shows up before it's needed.
	-- 1 · Stammi dietro: walk after her, jump the step, reach her at the gate.
	-- Favilla the puppet on her path (guida). The medal: the spark above the step,
	-- taken only holding the jump to the end
	{
		id = "primi_passi",
		titolo = "Stammi dietro",
		tipo = "corsa",
		goal_text = "Stammi dietro, nuovo! Ti aspetto al cancello: {cammina}",
		highlight = "cammina",
		-- a step higher than you can walk up, lower than the jump
		arena = { { 240, 0, 1440, 150 }, { 1100, 150, 580, 30 } },
		spawns = { { x = 480, from = 600 }, { x = 300, from = 600 } },
		-- the game wants two robots: the second isn't there (nascosti)
		giocatori = { { team = 1 }, { team = 2, dummy = true } },
		nascosti = { 2 },
		vedi = {},
		no_weapons = true, without_time = true,
		-- she runs ahead at your pace, waits at the step, then at the gate
		guida = { parte = 0, percorso = {
			{ x = 560, y = 150, t = 0 }, { x = 560, y = 150, t = 1.5 }, { x = 1040, y = 150, t = 13.9 },
			{ x = 1140, y = 180, t = 14.6, salto = 25 }, { x = 1520, y = 180, t = 24.4 },
		} },
		-- your body touches it at the top of a full jump from the step (feet up to ~223),
		-- not at the top of a short one (~208) (the held jump, JUMP_CUT; sim/missions.lua)
		scintilla = { x = 1300, y = 268 },
		medaglia = { conta = "scintille", at_least = 1, testo = "LA SCINTILLA" },
		obiettivo = {
			{ reach = { x = 900, y = 150 }, nuova = true, testo = "Stai dietro a Favilla" },
			{ reach = { x = 1100, y = 180 }, nuova = true, testo = "Salta sul gradino" },
			{ reach = { x = 1460, y = 180 }, testo = "Raggiungi Favilla al cancello" },
		},
		righe = {
			{ testo = "Così, stammi dietro!", faccia = "ride", secondi = 2, quando = { passo = 1 } },
			{ testo = "Il gradino è troppo alto per camminarci sopra: {salta}", mostra = "grande", highlight = "salta",
				quando = { passo = 1 }, fino = { passo = 2 } },
			{ testo = "Saltato, bravo! Vedi la scintilla lassù? Tieni premuto il salto fino in fondo e prendila!",
				faccia = "ride", quando = { passo = 2 }, fino = { evento = "spark" } },
			{ testo = "Presa! Più tieni premuto, più salti in alto", faccia = "fiera", quando = { evento = "spark" } },
		},
		bravo = "Eccoti al cancello: sei veloce!",
	},
	-- 2 · Il mio vecchio Lanciarune: the crate she throws down; she shoots the near
	-- target from the ledge, then you; then the far one by her. No medal
	{
		id = "lanciarune",
		titolo = "Il mio vecchio Lanciarune",
		tipo = "bersagli",
		goal_text = "Ti butto giù il mio vecchio Lanciarune: prendilo!",
		arena = { { 240, 0, 1440, 150 }, { 1300, 150, 380, 80 } },
		spawns = { { x = 480, from = 600 }, { x = 860, from = 600 }, { x = 1580, from = 600 }, { x = 1400, from = 600 } },
		giocatori = { { team = 1 }, { team = 2, dummy = true }, { team = 2, dummy = true },
			{ team = 1, insegna = true, nome = "Favilla", pelle = "favilla" } },
		vedi = { "missile" },
		no_weapons = true, without_time = true,
		casse = { { dopo = 0, arma = "missile", x = 640 } },
		-- she shows the shot on the near target, from the ledge
		dimostra = {
			{ quando = { passo = 1 }, mosse = {
				{ dice = "Guarda: miro e lascio andare!" },
				{ arma = "missile", angolo = 160, potenza = 0.6 },
				{ posa = "vittoria", secondi = 1 },
			} },
		},
		obiettivo = {
			{ prendi = "missile", testo = "Prendi la cassa" },
			{ hit = 2, con = "missile", nuova = true, testo = "Colpisci il fantoccio vicino" },
			{ hit = 3, con = "missile", testo = "Colpisci il fantoccio sul ballatoio" },
		},
		righe = {
			{ testo = "Si mira così, guarda me! Poi tocca a te: {mira}",
				mostra = "grande", highlight = "mira", quando = { passo = 1 } },
			-- while aiming: how to cancel
			{ testo = "Più allunghi la mira, più forte parte. Se cambi idea, {annulla}", highlight = "annulla",
				subito = true, quando = { passo = 1, tocca = "mira" },
				fino = { uno = { { tocca = "annulla" }, { usato = "primaria" } } } },
			{ testo = "Bel colpo! Ora quello quassù, vicino a me", faccia = "ride", quando = { passo = 2 } },
		},
		bravo = "Due su due: hai la mano ferma!",
	},
	-- 3 · A turno: the timer shows from here. She plays a whole turn first (the
	-- Lanciarune, the Lama, then behind the low wall), then you: two attacks,
	-- then take cover (the 8 seconds after the first attack). No medal
	{
		id = "turno",
		titolo = "A turno",
		tipo = "bersagli",
		goal_text = "Qui si gioca a turni: il cronometro in basso indica il tempo rimanente. In un turno hai due attacchi, uno con un'arma primaria e uno con la secondaria. Guarda me!",
		highlight = "missile",
		arena = {
			{ 150, 0, 1450, 150 },
			{ 1090, 150, 20, 180 },
		},
		spawns = {
			{ x = 970, from = 620 },
			{ x = 760, from = 590 },
			{ x = 580, from = 620 },
		},
		giocatori = {
			{ team = 1 },
			{ team = 2, dummy = true },
			{ team = 1, nome = "Favilla", pelle = "favilla", insegna = true },
		},
		vedi = { "missile", "sword", "teleport", "tempo" },
		globi = 1,
		globi_tempo = true,
		cards = { { dopo = 1, arma = "sword" } },
		dimostra = {
			{ mosse = {
				{ dice = "Primo attacco: il Lanciarune" },
				{ arma = "missile", angolo = 22, potenza = 0.4 },
				{ cammina = 700 },
				{ dice = "Secondo: la Lama" },
				{ arma = "sword", angolo = -12, potenza = 0.1 },
			} },
			{ quando = { passo = 3 }, mosse = {
				{ cammina = 700 },
				{ arma = "teleport", angolo = 60, potenza = 0.6 },
				{ cammina = 1215 },
				{ dice = "Ti aspetto dall'altro lato!" },
			} },
		},
		obiettivo = {
			{ hit = 2, con = "missile", only = { "missile" }, testo = "Colpisci il fantoccio col Lanciarune" },
			{ hit = 2, con = "sword", only = { "sword" }, nuova = true, testo = "Secondo attacco: colpiscilo con la Lama" },
			{ reach = { x = 1020, y = 150 }, only = { "sword" }, zoom = 2, testo = "Mettiti al riparo dietro il muretto" },
			{ reach = { x = 1120, y = 150 }, only = { "teleport" }, nuova = true, testo = "Raggiungi Favilla oltre il muretto" },
		},
		righe = {
			{ testo = "Ora prova tu!", quando = { evento = "demo_end" } },
			{ highlight = "sword", testo = "Ora il secondo attacco: vai vicino e colpiscilo con la Lama",
				quando = { passo = 1 }, fino = { passo = 2 } },
			{ testo = "Due colpi in un turno, così si fa!", faccia = "ride", secondi = 2, quando = { passo = 2 } },
			{ testo = "Dopo l'attacco restano pochi secondi: mettiti al riparo dietro quel muretto!",
				quando = { passo = 2 }, fino = { passo = 3 } },
			{ mostra = "grande", highlight = "teleport", faccia = "ride", quando = { passo = 3 },
				testo = "Impossibile, dici? Con l'ultima trovata del Fabbro ci arrivi in un attimo: i globi del teletrasporto. Ne guadagni uno ogni volta che risparmi tempo. Guarda me!" },
		},
		bravo = "Al sicuro. Così si gioca un turno!",
	},
	-- I globi: attacking early gives orbs, and an orb carries you where it
	-- falls. She attacks at once and throws hers onto the island, then you; there
	-- the target falls at the first hit. The medal: two orbs in one turn
	{
		id = "tempo",
		titolo = "I globi",
		tipo = "bersagli",
		goal_text = "Attacca presto: i secondi che avanzano diventano un globo. Col tasto viola lo lanci e arrivi dove cade. Guarda me!",
		highlight = "missile",
		arena = { { 300, 0, 600, 150 }, { 1200, 100, 320, 50 } },
		spawns = { { x = 600, from = 600 }, { x = 660, from = 600 }, { x = 1350, from = 610 }, { x = 820, from = 600 } },
		giocatori = {
			{ team = 1 },
			{ team = 2, dummy = true },
			{ team = 2, dummy = true },
			{ team = 1, nome = "Favilla", pelle = "favilla", insegna = true },
		},
		vita = { [3] = 10 },
		vedi = { "teleport", "tempo", "missile", "sword" },
		globi = 0,
		globi_tempo = true,
		medaglia = { testo = "DUE GLOBI IN UN TURNO", at_least = 2, conta = "globi_turno" },
		obiettivo = {
			{
				globi = 1,
				usa = "globi",
				only = { "missile" },
				testo = "Spara presto col Lanciarune: guadagni un globo",
				zoom = 3,
			},
			{
				reach = { x = 1200, y = 150 },
				only = { "teleport" },
				zoom = 2,
				nuova = true,
				testo = "Lancia il globo sull'isola",
			},
			{ hit = 3, only = { "missile", "sword" }, testo = "Colpisci il fantoccio sull'isola" },
		},
		righe = {
			{
				highlight = "teleport",
				testo = "Ora il tasto viola: mira l'isola e lascia, arrivi dove cade il globo",
				quando = { passo = 1 },
				fino = { evento = "teleport" },
			},
			{ secondi = 2, testo = "Eccoti! Ora finiscilo", faccia = "ride", quando = { passo = 2 } },
		},
		dimostra = {
			{
				mosse = {
					{ dice = "Attacco subito..." },
					{ arma = "missile", angolo = 180, potenza = 0.4 },
					{ dice = "...globo! E lo lancio sull'isola" },
					{ arma = "teleport", angolo = 46, potenza = 0.55 },
					{ cammina = 1390 },
					{ arma = "sword", angolo = 179, potenza = 0.1 },
					{ dice = "Ora tu!" },
				},
			},
		},
		bravo = "Così si usano i globi!",
	},
	-- Prima sfida: a short match against Favilla with only what you know (Sergio,
	-- 6 Nov: battles in between, to take the moves in hand). Lanciarune and Lama,
	-- down her once. Nothing explained
	{
		id = "prima_sfida",
		titolo = "Prima sfida",
		tipo = "duello",
		goal_text = "Una sfida veloce, con quello che sai: Lanciarune e Lama. Abbattimi una volta!",
		arena = {
			{ 150, 0, 1450, 150 },
			{ 1090, 150, 20, 180 },
			{ 10, 0, 140, 380 },
			{ 1600, 0, 80, 310 },
		},
		spawns = {
			{ x = 460, from = 620 },
			{ x = 1380, from = 630 },
		},
		giocatori = {
			{ team = 1 },
			{ team = 2, nome = "Favilla", pelle = "favilla", bot = 4, carattere = "codardo" },
		},
		vedi = { "missile", "sword", "teleport", "tempo" },
		globi = 1,
		globi_tempo = true,
		obiettivo = {
			{ testo = "Abbatti Favilla", down = 2, only = { "primaria", "teleport", "missile", "sword" } },
		},
		righe = {
			{ testo = "Prova a prendermi!", quando = { evento = "teleport", di = "altri" } },
		},
		bravo = "Non pensavo che ci riuscissi così in fretta!",
		bravo_faccia = "sorpresa",
	},
	-- 4 · Il burrone. Grapple and parachute (Sergio, 30 Oct): no crates, because
	-- they aren't found there. She hooks the platform first, then you; she jumps
	-- off and glides across, then you. No timer
	{
		id = "attrezzi",
		titolo = "Il burrone",
		tipo = "corsa",
		goal_text = "Il Rampino ce l'hai sempre: toccalo, mira il bordo della piattaforma e lascia. Guarda me!",
		highlight = "hook",
		arena = {
			{ 0, 0, 770, 150 },
			{ 900, 300, 320, 30 },
			{ 1440, 10, 480, 140 },
		},
		spawns = {
			{ x = 490, from = 290 },
			{ x = 650, from = 300 },
		},
		giocatori = {
			{ team = 1 },
			{ team = 1, nome = "Favilla", pelle = "favilla", insegna = true },
		},
		vedi = {},
		without_time = true,
		cards = {
			{ dopo = 0, arma = "hook", give = true },
			{ dopo = 2, arma = "parachute", give = true },
		},
		medaglia = { testo = "PIEDI ASCIUTTI", at_most = 0, conta = "morti" },
		obiettivo = {
			{ usa = "rampino", only = { "hook" }, testo = "Aggancia il bordo col Rampino", zoom = 3 },
			{ reach = { x = 900, y = 330 }, nuova = true, testo = "Sali sulla piattaforma" },
			{ usa = "paracadute", only = { "parachute" }, testo = "Salta nel vuoto e apri il paracadute" },
			{ reach = { x = 1490, y = 150 }, only = { "parachute" }, nuova = true, testo = "Atterra dall'altra parte" },
		},
		righe = {
			{ secondi = 2, testo = "Visto? Il Rampino ti porta su", faccia = "ride", quando = { passo = 2 } },
			{
				highlight = "parachute",
				testo = "Salta nel vuoto ({salta}) e in aria tocca il paracadute: atterri piano. Guarda me!",
				mostra = "grande",
				quando = { passo = 2 },
				stops = false,
			},
		},
		dimostra = {
			{
				mosse = {
					{ cammina = 760 },
					{ arma = "hook", angolo = 23, potenza = 1 },
					{ dice = "Su! Ora tu" },
				},
			},
			{
				quando = { passo = 2 },
				mosse = {
					{ dice = "Guarda: mi butto e apro" },
					{ cammina = 1160 },
					{ cammina = 1210 },
					{ salta = "destra", in_aria = true },
					{ arma = "parachute", verso = "destra" },
					{ cammina = 1580 },
					{ dice = "Ora tu!" },
				},
			},
		},
		bravo = "Piano piano, senza un graffio. Il paracadute è uno a partita: usalo bene",
	},
	-- 5 · Arriva in cima: two of the secondaries that move you, one crate at a
	-- time (the Affondo comes in the Forgia). She climbs her own lane on the left
	-- with the real weapon first, then you. No timer
	{
		id = "spostano",
		titolo = "Le secondarie",
		tipo = "corsa",
		goal_text = "Arriviamo in cima! Prendi la cassa: dentro c'è un'arma secondaria che ti porta lassù",
		-- the first pillar higher than the jump, the second higher than the kickback;
		-- on the left Favilla's lane, two pillars of the same heights (the second
		-- wider: her bounce carries her a bit further)
		arena = { { 230, 0, 1370, 150 }, { 1000, 150, 160, 110 }, { 1160, 150, 300, 310 },
			{ 330, 150, 50, 110 }, { 230, 150, 100, 310 } },
		spawns = { { x = 640, from = 600 }, { x = 470, from = 600 } },
		giocatori = { { team = 1 }, { team = 1, insegna = true, nome = "Favilla", pelle = "favilla" } },
		vedi = {},
		without_time = true,
		casse = {
			{ dopo = 0, arma = "eagle", x = 760 },
			{ dopo = 3, arma = "mallet", x = 1080 },
		},
		dimostra = {
			{ quando = { passo = 1 }, mosse = {
				{ cammina = 420 },
				{ salta = "su", in_aria = true },
				{ arma = "eagle", angolo = 300, subito = true },
				{ dice = "Su! Ora tu" },
			} },
			{ quando = { passo = 4 }, mosse = {
				{ cammina = 350 },
				{ salta = "su", in_aria = true },
				{ arma = "mallet", angolo = 270, subito = true, verso = "sinistra", fino_a = 325 },
				{ posa = "vittoria", secondi = 1 },
			} },
		},
		medaglia = { conta = "misses", at_most = 0, testo = "SENZA SBAGLIARE UN COLPO" },
		obiettivo = {
			{ prendi = "eagle", testo = "Prendi la cassa" },
			{ usa = "kickback", testo = "Salta e spara col Tonante verso il basso" },
			{ reach = { x = 1000, y = 260 }, nuova = true, testo = "Sali sul primo pilastro" },
			{ prendi = "mallet", testo = "Prendi la cassa" },
			{ usa = "pogo", testo = "Salta e colpisci il pilastro col Maglio" },
			{ reach = { x = 1160, y = 460 }, nuova = true, testo = "Sali in cima" },
		},
		righe = {
			{ testo = "Il Tonante ha il rinculo: salta ({salta}) e in aria spara verso il basso, ti spinge in alto. Guarda me!",
				mostra = "grande", highlight = "eagle", quando = { passo = 1 }, fino = { passo = 2 } },
			{ testo = "Su! Adesso il Maglio", faccia = "ride", secondi = 2, quando = { passo = 3 } },
			{ testo = "Il Maglio: salta e colpisci il pilastro sotto di te, rimbalzi in alto. Guarda me!",
				mostra = "grande", highlight = "mallet", quando = { passo = 4 }, fino = { passo = 5 } },
		},
		bravo = "Sei arrivato in cima!",
	},
	-- Sfida sul burrone: the second short match, on a map with gaps where the
	-- tools count: Rampino, parachute and the Tonante next to the Lama. No orbs,
	-- no crates. She uses the Maglio. Down her once
	{
		id = "sfida_burrone",
		titolo = "Sfida sul burrone",
		tipo = "duello",
		goal_text = "Un'altra sfida, sopra il burrone: hai il Rampino, il paracadute e il Tonante. Abbattimi una volta!",
		-- two banks and the platform in the middle, over the lava
		arena = { { 200, 0, 700, 150 }, { 1020, 260, 300, 30 }, { 1440, 0, 480, 150 } },
		spawns = { { x = 500, from = 600 }, { x = 1680, from = 600 } },
		giocatori = {
			{ team = 1, secondary = "eagle" },
			{
				team = 2,
				bot = 3,
				nome = "Favilla",
				battute = "favilla",
				pelle = "favilla",
				secondary = "eagle",
				pick = "missile",
			},
		},
		vedi = { "primarie", "secondarie", "hook", "parachute", "teleport", "tempo", "eagle" },
		globi = 1,
		globi_tempo = true,
		obiettivo = { { down = 2, testo = "Abbatti Favilla" } },
		righe = {
			{ testo = "I colpi del Tonante sono contati: ogni colpo a segno con la Lama te ne ridà uno!", quando = { turno = 2, di_turno = "tu" } },
			{ testo = "Bel colpo! Con la Lama hai ricaricato un colpo del Tonante", faccia = "ride", quando = { evento = "sword_hit", di = "tu" } },
			{ testo = "Si rinasce subito, e il turno continua", quando = { evento = "death", di = "tu" } },
		},
		regole = { crate_every = 1000 },
	},
	-- Duello con Favilla, the third sfida and the chapter exam: a first real match,
	-- short, with everything (Sergio, 29 Oct: the last of the Addestramento). No
	-- explanations any more (6 Nov): she plays and comments. You win by downing
	-- her twice, and the points count. The medal: without being downed
	{
		id = "guidata",
		titolo = "Duello con Favilla",
		tipo = "duello",
		goal_text = "Un duello a punti, quello vero! Fammi vedere cosa hai imparato",
		mappa = "cortile",
		-- in the first turns the orbs fly slowly, to be watched
		globi_lenti = true,
		giocatori = {
			{ team = 1, secondary = "lunge" },
			{
				team = 2,
				bot = 4,
				secondary = "mallet",
				nome = "Favilla",
				battute = "favilla",
				pelle = "favilla",
				carattere = "cecchino",
			},
		},
		vedi = {
			"primarie",
			"secondarie",
			"teleport",
			"parachute",
			"tempo",
			"punti",
			"eagle",
			"hook",
			"mallet",
			"lunge",
			"missile",
			"sword",
		},
		secondi = 180,
		plans = { { due_attacchi = true }, { attacca_entro = 4, poi = "teletrasporto" } },
		medaglia = { conta = "morti", at_most = 0, testo = "INTOCCABILE" },
		obiettivo = { { win = true, testo = "Vinci il duello con Favilla" } },
		righe = {
			{
				testo = "L'Affondo: scatti in avanti con un fendente per colpire e avvicinarti!",
				mostra = "grande",
				highlight = "lunge",
				quando = { turno = 1, di_turno = "tu" },
			},
			{
				testo = "Guarda: due attacchi, una primaria e una secondaria",
				quando = { turno_altri = 1, di_turno = "altri" },
			},
			{
				testo = "Ho attaccato subito: i secondi che avanzano diventano globi",
				quando = { turno_altri = 2, evento = "teleports", di = "altri" },
			},
			{
				testo = "Si rinasce subito, e il turno continua",
				quando = { evento = "death", di = "tu" },
			},
		},
		globi = 2,
		globi_tempo = true,
		bravo = "Migliori in fretta!",
		bravo_faccia = "fiera",
	},
}

-- Circle I: the Forgia (Sergio, 15 Nov: redone). After the Addestramento only
-- two things are left to learn, the baratto and the crates: the Fabbro teaches
-- them in a lesson (no points, no stars), then every mission is a full match,
-- with crates and points, to win. The bots go up the sawtooth of
-- docs/campagna_gironi.md, grades 2 -> 5. Stars: the win, then the points the
-- player made (collaudo: the normal bot's median and 80th percentile in its wins).
M.girone_1 = {
	-- Il baratto del Fabbro: the lesson of the circle, the Fabbro's four beats.
	-- A crate falls from the sky: inside, the Uovo, your first attack; the second
	-- one swapped for an orb carries you onto the island (time gives none here)
	{
		id = "baratto",
		titolo = "Il baratto del Fabbro",
		tipo = "bersagli",
		lezione = true,
		goal_text = "Il secondo attacco si può barattare con un globo: tocca le due frecce sopra il cronometro. E dal cielo cadono casse con le armi. Guarda me!",
		highlight = "baratto",
		arena = { { 200, 0, 720, 150 }, { 1240, 120, 460, 50 } },
		spawns = { { x = 560, from = 600 }, { x = 300, from = 600 }, { x = 760, from = 600 } },
		giocatori = {
			{ team = 1 },
			{ team = 2, dummy = true },
			{ team = 1, nome = "Il Fabbro", insegna = true },
		},
		vedi = { "missile", "teleport", "tempo", "baratto" },
		globi = 0,
		globi_tempo = false,
		casse = { { dopo = 0, arma = "grenade", x = 440 } },
		dimostra = {
			{ mosse = {
				{ dice = "Primo attacco..." },
				{ arma = "missile", angolo = 140, potenza = 0.5 },
				{ dice = "...e il secondo lo baratto: globo!" },
				{ arma = "swap" },
				{ cammina = 880 },
				{ arma = "teleport", angolo = 40, potenza = 0.5 },
				{ dice = "Ora tu!" },
			} },
		},
		obiettivo = {
			{ prendi = "grenade", testo = "Prendi la cassa caduta dal cielo" },
			{ hit = 2, con = "grenade", only = { "grenade" }, testo = "Primo attacco: colpisci il fantoccio con l'Uovo" },
			{ usa = "baratto", only = { "baratto" }, nuova = true, testo = "Baratta il secondo attacco con un globo" },
			{ reach = { x = 1240, y = 170 }, flag = true, only = { "teleport" }, zoom = 2, testo = "Lancia il globo sull'isola" },
		},
		righe = {
			{ testo = "Le casse cadono dal cielo anche in partita: dentro c'è un'arma. Prendila!",
				quando = { evento = "demo_end" }, fino = { passo = 1 } },
			{ highlight = "baratto", testo = "Ora tocca le due frecce sopra il cronometro: il secondo attacco diventa un globo",
				quando = { passo = 2 }, fino = { passo = 3 } },
			{ testo = "Ecco il globo! Lancialo sull'isola", faccia = "ride", secondi = 3, quando = { passo = 3 } },
		},
		bravo = "Hai imparato tutto. Da qui si fa sul serio!",
		bravo_faccia = "fiera",
	},
	-- Primo sangue: the first full match, a duel against a grade 2. The points
	-- show for the first time (the Duello con Favilla has none)
	{
		id = "primo_sangue",
		titolo = "Primo sangue",
		tipo = "duello",
		goal_text = "La prima partita vera: vince chi fa più punti",
		mappa = "pavimento",
		giocatori = { { team = 1 }, { team = 2, bot = 2 } },
		globi_tempo = true,
		stelle = { punti = { 532, 614 } },
		obiettivo = { { win = true, testo = "Vinci la partita" } },
		-- in the circles the game never stops: strip only, the Fabbro's face
		righe = {
			{ testo = "Da qui contano i punti: danno = punti, abbattere vale 50, buttare nel vuoto altri 50",
				quando = { turno = 1, di_turno = "tu" } },
			{ testo = "Eccoli, i tuoi primi punti!", faccia = "ride", secondi = 2, quando = { evento = "points", di = "tu" } },
			{ testo = "Hai la Corona: sei primo. I colpi su chi è primo valgono 1,5 e abbatterlo 25 in più",
				quando = { corona = "tu" } },
		},
	},
	-- Fuori portata: 2 v 2 with Favilla, the sniper on the island. Without orbs
	-- you can't get there: the baratto is needed, nobody says it again
	{
		id = "fuori_portata",
		titolo = "Fuori portata",
		tipo = "squadra",
		goal_text = "Il cecchino sta sull'isola: per arrivarci servono i globi",
		arena = { { 200, 0, 720, 150 }, { 1240, 120, 460, 50 } },
		spawns = { { x = 500, from = 600 }, { x = 1520, from = 600 }, { x = 320, from = 600 }, { x = 1330, from = 600 } },
		giocatori = { { team = 1 }, { team = 2, bot = 3, carattere = "cecchino" }, { team = 1, bot = 6, nome = "Favilla", battute = "favilla_compagna", pelle = "favilla" }, { team = 2, bot = 2 } },
		globi_tempo = true,
		-- whoever falls comes back on their bank: the sniper on its island
		al_posto = true,
		-- the second enemy is half-done: with two full bots the normal bot won 43% (collaudo)
		vita = { [4] = 50 },
		stelle = { punti = { 556, 664 } },
		obiettivo = { { win = true, testo = "Vinci la partita con Favilla" } },
	},
	-- Giù dal bordo: a duel on the Fabbro's pit against the bot that evolved to
	-- throw into the void (the spingitore). The sawtooth goes back to 3
	{
		id = "giu_dal_bordo",
		titolo = "Giù dal bordo",
		tipo = "duello",
		goal_text = "Questo ti vuole buttare nella lava: stai lontano dal bordo, e buttaci lui",
		mappa = "fossa",
		giocatori = { { team = 1 }, { team = 2, bot = 3, carattere = "spingitore", nome = "Lo spingitore" } },
		globi_tempo = true,
		stelle = { punti = { 626, 783 } },
		obiettivo = { { win = true, testo = "Vinci la partita" } },
		righe = {
			{ testo = "Chi cade nella lava è abbattuto subito: altri 50 punti a chi ce l'ha buttato",
				quando = { turno = 1, di_turno = "tu" } },
		},
	},
	-- Il codardo: the bot evolved to die as little as possible, it flees with the orb
	{
		id = "il_codardo",
		titolo = "Il codardo",
		tipo = "duello",
		goal_text = "Ha paura di farsi male: colpisce e scappa col globo. Stanalo",
		mappa = "pavimento",
		globi_tempo = true,
		-- the real bot that learned to shelter: the evolved specialist (sim/bot.lua, Sergio 15 Nov)
		giocatori = { { team = 1 }, { team = 2, bot = 4, carattere = "sopravvissuto", nome = "Il codardo", battute = "codardo" } },
		stelle = { punti = { 580, 670 } },
		obiettivo = { { win = true, testo = "Vinci la partita" } },
	},
	{
		id = "il_fabbro",
		titolo = "Il Fabbro",
		tipo = "custode",
		goal_text = "Il custode della Forgia: tanta vita e il Maglio. Buttarlo nella fossa di lava fa prima",
		-- the lava pit in the middle of the floor: that's where you throw them (Sergio, 2 Nov)
		mappa = "fossa",
		giocatori = {
			{ team = 1 },
			{ team = 2, bot = 5, carattere = "testa_calda", secondary = "mallet", nome = "Il Fabbro",
				battute = "fabbro" },
		},
		-- 180 (docs/campagna_gironi.md): with 240 the normal bot won 30% (collaudo)
		vita = { [2] = 180 },
		globi_tempo = true,
		stelle = { punti = { 660, 760 } },
		obiettivo = { { win = true, testo = "Batti il Fabbro" } },
	},
	-- the end of the circle: a full 2 v 2 match, with Favilla at your side
	{
		id = "battaglia_forgia",
		titolo = "Battaglia della Forgia",
		tipo = "squadra",
		goal_text = "Una partita vera, 2 contro 2: tu e Favilla contro il Fabbro e il cecchino",
		mappa = "pavimento",
		-- the first weapon draft, guided, with the weapons already seen (Sergio, 30 Oct)
		draft = true,
		globi_tempo = true,
		giocatori = {
			{ team = 1 },
			{ team = 2, bot = 5, carattere = "testa_calda", secondary = "mallet", nome = "Il Fabbro",
				battute = "fabbro" },
			{ team = 1, bot = 6, nome = "Favilla", battute = "favilla_compagna", pelle = "favilla" },
			{ team = 2, bot = 3, carattere = "cecchino" },
		},
		stelle = { punti = { 280, 560 } },
		obiettivo = { { win = true, testo = "Vinci la partita con Favilla" } },
	},
}

-- Circle I: the Limbo (docs/campagna_gironi.md; Sergio, 27 Nov 2026: the gravity no longer low but
-- upside down, with the lever on the map, sim/hazards.lua). The first level only lets you get to
-- know the lever: the Fabbro at your side says it once, at the start, then it is a normal match on
-- points; when someone flies off he comments (battle/quips.lua, vola).
M.girone_2 = {
	{
		id = "lasciate_ogne_speranza",
		titolo = "Lasciate ogne speranza",
		tipo = "squadra",
		goal_text = "Nel Limbo c'è una leva: colpiscila o toccala e la mappa si capovolge. Tu e il Fabbro contro due anime",
		mappa = "limbo",
		-- the opening line has the drawing of the lever (battle/vignette.lua, DRAW.leva)
		disegno = "leva",
		-- a regular match (Sergio, 29 Nov): the draft, and the only scripted thing is the first lever,
		-- on the stud a short walk to your right (the 14th, maps.lua limbo); you start on the step
		-- before it, not on it
		draft = true,
		regole = { lever = 14, spawns = { { x = 390, from = 400 } } },
		giocatori = {
			{ team = 1 },
			{ team = 2, bot = 3, nome = "Un'anima" },
			{ team = 1, bot = 6, nome = "Il Fabbro", battute = "fabbro_limbo" },
			{ team = 2, bot = 2, nome = "Un'anima" },
		},
		globi_tempo = true,
		-- from the collaudo (luajit tools/arena/collaudo.lua 12, 29 Nov)
		stelle = { punti = { 265, 324 } },
		obiettivo = { { win = true, testo = "Vinci la partita col Fabbro" } },
		righe = {
			{ testo = "Qui nel Limbo la gravità è fuori di testa! Colpisci la leva, o toccala, e tutto si capovolge.",
				quando = { turno = 1, di_turno = "tu" } },
		},
	},
	-- a normal duel (Sergio, 29 Nov). In the niche under the arch in the middle of the map there is a
	-- key: with the map upright you can't jump into it, with the map upside down you can; the
	-- Rampino doesn't take it. Won with the key and the map upside down at the end, it opens the
	-- secret door to level 4 on the Limbo's board (missions.secret): nobody says anything
	{
		id = "sottosopra",
		titolo = "Sottosopra",
		tipo = "duello",
		goal_text = "Un'ombra che tira da lontanissimo: battila",
		mappa = "limbo",
		draft = true,
		giocatori = {
			{ team = 1 },
			-- it likes the map upright (dritta: rights it a little more willingly), and in the last round it
			-- leaves the lever alone, so the last word is yours (Sergio, 29 Nov; sim/bot.lua, lever)
			{ team = 2, bot = 3, carattere = "cecchino", nome = "Un'ombra", pesi = { dritta = 10, leva_ultima = 1000 } },
		},
		chiave = { x = 960, y = 430 },
		globi_tempo = true,
		-- from the collaudo (luajit tools/arena/collaudo.lua 12 sottosopra, 29 Nov: the normal bot wins 67%)
		stelle = { punti = { 526, 614 } },
		obiettivo = { { win = true, testo = "Vinci il duello" } },
	},
	-- a puzzle (Sergio, 29 Nov): you can't move, no turn time, only the Lanciarune and ten shots.
	-- From where you stand four seals can be hit only with the map upright, three only upside down
	-- (where you land after the lever): seven seals, the lever, two to spare. The lever doesn't jump,
	-- it stays on the arch in the middle and is in reach both ways. One star: done. The seals were
	-- chosen with the real trajectories (tests/campaign_test.lua checks them)
	{
		id = "sette_muri",
		titolo = "I sette muri",
		tipo = "bersagli",
		goal_text = "Sette sigilli sulle mura e dieci colpi. Da lì non ti muovi: per arrivare agli altri, gira il mondo con la leva",
		disegno = "leva",
		mappa = "limbo",
		giocatori = { { team = 1 }, { team = 2, dummy = true } },
		nascosti = { 2 },
		regole = { lever = 10, lever_fixed = true, lever_wide = true, spawns = { { x = 520, from = 1000 }, { x = 1750, from = 1000 } } },
		vedi = { "missile" },
		solo = "missile",
		fermo = true,
		without_time = true,
		colpi = 10,
		bersagli = {
			{ x = 125, y = 215 }, { x = 655, y = 255 }, { x = 1125, y = 265 }, { x = 965, y = 265 },
			{ x = 805, y = 870 }, { x = 235, y = 735 }, { x = 1435, y = 850 },
		},
		obiettivo = { { rompi = 7, testo = "Rompi i sette sigilli" } },
		righe = {
			{ testo = "Hai i piedi murati: da qui non ti muovi, spari e basta. Dieci colpi, conta bene",
				quando = { di_turno = "tu" }, fino = { conta = "bersagli", almeno = 4 } },
			{ testo = "Di qua non ci arrivi più: colpisci la leva e gira il mondo!",
				quando = { conta = "bersagli", almeno = 4 }, fino = { evento = "flip" } },
		},
	},
	-- two normal 2 v 2 with the Fabbro (Sergio, 30 Nov): the draft, the lever where it falls, the
	-- enemies' grades up the sawtooth (docs/campagna_gironi.md, Numeri)
	{
		id = "ruscello",
		titolo = "Il ruscello",
		tipo = "squadra",
		goal_text = "Due ombre lungo il ruscello. Tu e il Fabbro: battetele",
		mappa = "limbo",
		draft = true,
		giocatori = {
			{ team = 1 },
			{ team = 2, bot = 4, nome = "Un'ombra" },
			{ team = 1, bot = 6, nome = "Il Fabbro", battute = "fabbro_limbo" },
			{ team = 2, bot = 3, nome = "Un'ombra" },
		},
		globi_tempo = true,
		-- walled in the pillar over the bridge, at the height of a body walking there: break
		-- the wall and walk through. Won with it, the ford to Caronte opens (Sergio, 30 Nov)
		chiave = { x = 933, y = 849, murata = true },
		-- from the collaudo (luajit tools/arena/collaudo.lua 12, 30 Nov)
		stelle = { punti = { 301, 352 } },
		obiettivo = { { win = true, testo = "Vinci la partita col Fabbro" } },
	},
	{
		id = "spiriti_magni",
		titolo = "Gli spiriti magni",
		tipo = "squadra",
		goal_text = "Due spiriti magni, i più antichi del Limbo. Tu e il Fabbro contro di loro",
		mappa = "limbo",
		draft = true,
		giocatori = {
			{ team = 1 },
			{ team = 2, bot = 4, nome = "Uno spirito magno" },
			{ team = 1, bot = 6, nome = "Il Fabbro", battute = "fabbro_limbo" },
			{ team = 2, bot = 4, nome = "Uno spirito magno" },
		},
		globi_tempo = true,
		-- from the collaudo (luajit tools/arena/collaudo.lua 12, 30 Nov)
		stelle = { punti = { 288, 342 } },
		obiettivo = { { win = true, testo = "Vinci la partita col Fabbro" } },
	},
	-- The keeper (Sergio, 30 Nov: «per Caronte mi fido della tua proposta», «La barca si ribalta»):
	-- a duel on the Acheronte, the Limbo with the river wide in the middle. On its boat Caronte sails
	-- the river and strikes four times with the oar, stretched far (sim/ferry.lua, Sergio 1 Dec:
	-- «molto forte in barca»); you can stand on the boat, but not when its turn starts. The boat
	-- floats on the water, never in the air (Sergio, 1 Dec: «lo vedo fluttuante in aria, non sul
	-- fiume»). The lever turns the map, the sea falls away with the boat: ashore Caronte is a normal
	-- bot with a shorter oar and the orbs; at its second turn ashore it pulls
	-- the lever itself and is on the boat again. Nobody explains the lever here
	{
		id = "caronte",
		titolo = "Caronte",
		tipo = "custode",
		goal_text = "Il traghettatore dell'Acheronte: in barca è fortissimo. Fallo scendere",
		mappa = "acheronte",
		-- the draft as always (Sergio, 1 Dec: «mi sembra un debuff togliere il draft da questo livello»)
		draft = true,
		giocatori = {
			{ team = 1 },
			-- it never turns the map upside down itself (dritta)
			{ team = 2, bot = 7, nome = "Caronte", pelle = "caronte", secondary = "bellows", battute = "caronte", pesi = { dritta = 1000 } },
		},
		vita = { [2] = 200 },
		regole = { ferry = { robot = 2, x = 990, y = 66 }, spawns = { { x = 540, from = 400 }, { x = 1380, from = 400 } } },
		globi_tempo = true,
		-- from the collaudo (luajit tools/arena/collaudo.lua 12 caronte, 1 Dec, the ferryman stronger:
		-- longer oar through walls, splashes like missiles; the normal bot, without the draft, wins
		-- 50%: harder, as Sergio asked, and the draft gives the player more)
		stelle = { punti = { 512, 542 } },
		obiettivo = { { win = true, testo = "Batti Caronte" } },
	},
}

return M
