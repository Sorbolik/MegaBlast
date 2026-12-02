-- The game's sounds, by moment (Sergio, 30 Nov: sound identity A "Forgia a fumetto",
-- docs/suoni.md). The game names the moment, never the file:
--
--   local audio = require "ui.audio"
--   audio.play("esplosione", { gain =, speed = })   -- gain and speed multiply the moment's own
--   audio.stop("foto_carica")
--   audio.hold({ volo_runa = true })                -- the loops that sound now, every frame
--   audio.volume("effetti", 0.8)                    -- a group's volume, 0..1
--
-- Each moment says which sound component plays it (on the "game" object of
-- main/main.collection, so "#<sound>" from game.gui_script and the modules it
-- runs), its own gain, how much its pitch and gain change at random each time
-- (var: 0.06 = ±6%, so the same blow never sounds the same twice; 0 where the
-- caller plays a scale) and how many copies of it may sound together (max).
-- Today many moments share one of the 18 old sounds as a placeholder: a new
-- sound for a moment is a new .sound component in main.collection and one line
-- here, the callers don't change.
--
-- Groups (the "group" of each .sound): "effetti" (battle), "interfaccia" (menus,
-- rewards), later "musica" and "voci". The phone mutes "master" when the app
-- goes to the background (main/phone.lua), which silences every group.

local M = {}

-- at most this many sounds together, whatever they are
M.MAX_VOICES = 12
M.MAX_COPIES = 4

-- moment = { sound component (or a list: one at random each time, never the same
-- twice in a row), gain, random pitch/gain, copies at most }
M.MOMENTS = {
	-- turn
	turno = { s = "turno" },                        -- your turn starts (and the VIA after 3-2-1)
	conto = { s = "conto" },                        -- 3-2-1 before your turn (a scale)
	annuncio = { s = "annuncio" },                     -- a big announcement on the battlefield
	-- battle
	esplosione = { s = { "esplo1", "esplo2", "esplo3" }, var = 0.05 },
	colpo = { s = { "botta1", "botta2", "botta3" }, var = 0.05 }, -- a blow on a body
	crollo = { s = "crollo", var = 0.05, max = 2 }, -- the ground collapses
	cassa = { s = "cassa", var = 0.04 },            -- a crate picked up
	-- the devil (battle/scoria.lua)
	passo = { s = { "passo1", "passo2", "passo3", "passo4", "passo5" }, var = 0.06, max = 6 },
	salto = { s = "salto", var = 0.06 },
	atterra = { s = "atterra", var = 0.05 },
	-- the battle's controls
	equipaggia = { s = "equipaggia", var = 0.04 },  -- a weapon taken in hand
	rifiuto = { s = "rifiuto", var = 0.04 },        -- a weapon or move that can't be used now
	cannonata = { s = "esplo2", gain = 0.8, var = 0.04 },
	ko = { s = "ko", gain = 0.9 },
	terra_scossa = { s = "leva" },                 -- the lever: the map turns half a circle and lands
	carica = { s = "carica", max = 2 },             -- a notch of the shot's power (a scale)
	ultimi = { s = "ultimi" },                      -- each of the turn's last 5 seconds
	vittoria = { s = "vittoria" },                  -- end of the match
	sconfitta = { s = "sconfitta" },
	cura = { s = "cura", var = 0.03 },              -- someone heals: the life notch climbs
	-- items, effects and the shots' other moments
	teletrasporto = { s = "teletrasporto", var = 0.04 },
	testa = { s = "testa", var = 0.04 },            -- a shot on the head
	fenice = { s = "fenice" },                      -- the Sigilli's Fenice
	rinascita = { s = "rinascita" },                -- back after a KO
	paracadute = { s = "paracadute", var = 0.05 },
	paracadute_chiude = { s = "paracadute_chiude", var = 0.05 },
	scudo = { s = "scudo", var = 0.04 },
	scudo_colpo = { s = "scudo_colpo", var = 0.05 },
	scudo_rotto = { s = "scudo_rotto", var = 0.04 },
	posa = { s = "posa", var = 0.05 },              -- a trap or item placed
	tagliola = { s = "tagliola", var = 0.04 },      -- a trap snaps
	libera = { s = "libera", var = 0.05 },          -- out of a trap
	molla = { s = "molla", var = 0.06 },            -- a springboard
	miccia = { s = "miccia" },                      -- into the cannon, the fuse
	palla = { s = "palla", var = 0.05 },            -- the cannonball lands
	aggancio = { s = "aggancio", var = 0.05 },      -- the Rampino hooks
	risucchio = { s = "risucchio", var = 0.05, max = 1 }, -- the Catena del Patto drains
	ricarica = { s = "ricarica", var = 0.04 },      -- a shot given back
	scavo = { s = "scavo", var = 0.06, max = 2 },   -- the Drill in and out of the ground
	cassa_cade = { s = "cassa_cade", var = 0.05 },  -- a crate arrives
	ultimo_giro = { s = "ultimo_giro" },            -- the last lap, double points
	remo = { s = "remo", var = 0.06 },              -- Caronte's oar
	chiave = { s = "chiave" },                      -- a level's key taken: it flies up to the HUD and lands
	voragine = { s = "voragine", var = 0.04, max = 2 }, -- the Voragine pulls everything in (its ring)
	morso = { s = "morso", var = 0.05 },            -- the Catena del Patto bites whoever it reaches
	catena_manca = { s = "aggancio", gain = 0.6, var = 0.05 }, -- or hits nothing: iron sparks
	sfuma = { s = "sfuma", var = 0.05 },            -- a shot that fizzles out (the Giano that can't swap)
	esce = { s = "indietro" },                      -- a player leaves the match (online): cold glass
	caronte_cade = { s = "atterra" },               -- Caronte thrown ashore by the flip
	caronte_sale = { s = "remo" },                  -- and back on the boat
	-- statuses, and the last moments of a devil
	brucia = { s = "brucia", var = 0.05 },
	lento = { s = "lento", var = 0.05 },
	incrinato = { s = "incrinato", var = 0.05 },
	catena_rotta = { s = "catena_rotta", var = 0.05 }, -- the Catena del Patto snaps
	resiste = { s = "resiste" },                    -- the last stand
	-- the maps' hazards
	raffica = { s = "raffica", var = 0.04 },
	grandine = { s = "grandine", var = 0.04 },
	massi = { s = "massi", var = 0.04 },
	acqua = { s = "acqua", var = 0.04 },
	tombe = { s = "tombe", var = 0.04 },
	ponte = { s = "ponte", var = 0.04 },
	ali = { s = "ali", var = 0.05 },
	-- the weapons: the shot leaving, what it does when it lands
	sparo = { s = "sparo", var = 0.05 },            -- Rune launcher, Drill
	lancio = { s = "lancio", var = 0.06 },          -- a throw: Uovo, Giano, orb, Falcetto, Vortice, Maglio, Pugno
	schegge = { s = "schegge", var = 0.05 },
	cecchino = { s = "cecchino", var = 0.04 },      -- Cecchino, Tonante
	rimbalzo = { s = "rimbalzo", var = 0.06 },      -- the sniper's shot bounces
	mantice = { s = "mantice", var = 0.05 },
	fendente = { s = "fendente", var = 0.06 },      -- the Blade swung, the Falcetto turning back
	lama = { s = "lama", var = 0.05 },              -- the Blade or the Falcetto cutting someone
	pugno = { s = "pugno", var = 0.05 },
	maglio = { s = "maglio", var = 0.05 },
	affondo = { s = "affondo", var = 0.06 },
	catena = { s = "catena", var = 0.05 },
	rampino = { s = "rampino", var = 0.05 },
	pece = { s = "pece", var = 0.05 },
	petardo = { s = "petardo", var = 0.05 },
	-- shots in flight: loops (looping .sound), on while audio.hold names them
	volo_runa = { s = "volo_runa" },
	volo_miccia = { s = "volo_miccia" },            -- the fuse of Uovo, Pece, Petardo
	volo_falcetto = { s = "volo_falcetto" },
	volo_vortice = { s = "volo_vortice" },
	volo_trapano = { s = "volo_trapano" },
	sigillo = { s = "stella" },                      -- a shot's seal: stars, a note higher each
	giano = { s = "scambio", var = 0.04 },            -- the Giano swaps two places
	globo = { s = "globo" },                        -- the orbs of the turn clock (a scale)
	strappo = { s = "strappo", var = 0.05 },        -- the Rampino's rope snaps
	punti = { s = "punto" },                        -- the points ticking up (a scale)
	-- end of match, rewards
	podio_tic = { s = "punto" },
	fine_tic = { s = "punto" },
	moneta = { s = "scaglia", max = 8 },            -- Scaglie and Ossidiana fly in (a scale)
	xp = { s = "xp", max = 8 },
	livello = { s = "livello" },
	foto_carica = { s = "scatto_carica" },          -- the step photo (ui/step_scene.lua)
	foto_colpo1 = { s = "scatto_colpo1" },
	foto_colpo2 = { s = "scatto_colpo2" },
	foto_colpo3 = { s = "scatto_colpo3" },
	foto_boom = { s = "scatto_boom" },
	foto_titolo = { s = "scatto_titolo" },
	foto_riga = { s = "scatto_riga" },
	-- online
	coda_arriva = { s = "arriva" },                  -- someone joins the queue
	partita_trovata = { s = "trovata" },
	sala_entra = { s = "arriva" },                   -- a player joins the private room
	-- menus
	porta = { s = "porta", var = 0.05 },            -- a home door's page sliding (ui/door_pass.lua)
	scheda = { s = "scheda", var = 0.05 },          -- a tab changes (ui/kit.lua tabs)
	prova = { s = "prova", var = 0.05 },            -- a piece tried on in the ZAINO
	indossa = { s = "indossa", var = 0.04 },        -- and worn
	finestra = { s = "finestra", var = 0.04 },      -- POTENZIA opens over the screen
	sigilli_tic = { s = "punto", max = 2 },         -- SIGILLI: a − or + held repeats (a scale)
	-- the campaign: the board's pawns, the vignettes
	pedina = { s = "pedina", var = 0.06, max = 4 },
	segreto = { s = "segreto" },                    -- the board's secret road draws itself
	vignetta = { s = "vignetta", var = 0.04 },      -- the big vignette opens
	pagina = { s = "pagina", var = 0.05 },          -- its next page
	vai = { s = "vai", var = 0.04 },                -- VAI! closes it
	battuta = { s = "battuta", var = 0.06 },        -- a line drops in the strip
	tocco = { s = "tocco", var = 0.06 },            -- a plate of the kit touched (ui/kit.lua)
	indietro = { s = "indietro", var = 0.05 },      -- back, close: cold glass
	compra = { s = "compra", var = 0.04 },
	potenzia = { s = "potenzia", var = 0.04 },
	firma = { s = "martello", var = 0.04 },
	firma_xp = { s = "xp" },                        -- lighting a signature (ui/sign_light.lua)
	firma_livello = { s = "livello", gain = 0.6 },
	firma_moneta = { s = "scaglia" },
	commessa_colpo = { s = "martello" },            -- the delivery's hammer blows (a scale)
	commessa_premio = { s = "scaglia" },
	baratto = { s = "compra", var = 0.04 },
	fondi = { s = "compra", var = 0.04 },
	-- the Fornace (menu/forge_ui.lua)
	fornace_goccia = { s = "colpo" },
	fornace_lampada = { s = "scaglia", var = 0.04 },
	fornace_colpo = { s = "martello", var = 0.04 },  -- jackpot, the mould filled, the heap bursts
	fornace_moneta = { s = "scaglia", var = 0.05, max = 8 },
	fornace_salto = { s = "salto_goccia" },
	fornace_gemma = { s = "gemma", var = 0.05 },
	fornace_fusione = { s = "fusione", var = 0.04 },  -- the molten metal pours into the mould
	fornace_rintocco = { s = "martello", var = 0.04 },
	fornace_muro = { s = "toc", var = 0.05 },
}

-- moment -> start times of the copies sounding; a copy leaves when its sound ends
-- (the callback) or, should that never come, after STALE seconds
M.STALE = 6
local playing = {}

local function count(name, now)
	local list = playing[name]
	if not list then list = {}; playing[name] = list end
	for i = #list, 1, -1 do
		if now - list[i] > M.STALE then table.remove(list, i) end
	end
	return list
end

local function total(now)
	local n = 0
	for name in pairs(playing) do n = n + #count(name, now) end
	return n
end

local function jitter(v)
	return 1 + (math.random() * 2 - 1) * v
end

-- true if it sounds
function M.play(name, opts)
	local m = M.MOMENTS[name]
	if not m then
		print("audio: momento sconosciuto " .. tostring(name))
		return false
	end
	local now = socket.gettime()
	local list = count(name, now)
	if #list >= (m.max or M.MAX_COPIES) or total(now) >= M.MAX_VOICES then return false end
	local var = m.var or 0
	local gain = (m.gain or 1) * (opts and opts.gain or 1) * jitter(var * 2)
	local speed = (opts and opts.speed or 1) * jitter(var)
	list[#list + 1] = now
	local s = m.s
	if type(s) == "table" then
		local i = math.random(#s - 1)
		if m.last and i >= m.last then i = i + 1 end
		m.last, s = i, s[i]
	end
	sound.play("#" .. s, { gain = math.min(1, gain), speed = speed }, function()
		table.remove(list, 1)
	end)
	return true
end

-- stops every copy of the moment's sound (its count goes down with the callbacks)
function M.stop(name)
	local m = M.MOMENTS[name]
	if not m then return end
	for _, s in ipairs(type(m.s) == "table" and m.s or { m.s }) do sound.stop("#" .. s) end
end

-- The loops sounding: wanted names the moments that must sound now (or nil:
-- none), the others stop. Called every frame; a loop refused by the voice limit
-- is tried again at the next one
local held = {}
function M.hold(wanted)
	for name in pairs(held) do
		if not (wanted and wanted[name]) then
			M.stop(name)
			held[name] = nil
		end
	end
	if not wanted then return end
	for name in pairs(wanted) do
		if not held[name] and M.play(name) then held[name] = true end
	end
end

function M.volume(group, v)
	for _, g in ipairs(sound.get_groups()) do
		if g == hash(group) then sound.set_group_gain(g, v) end
	end
end

return M
