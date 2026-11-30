-- The game's sounds, by moment (Sergio, 30 Nov: sound identity A "Forgia a fumetto",
-- docs/suoni.md). The game names the moment, never the file:
--
--   local audio = require "ui.audio"
--   audio.play("esplosione", { gain =, speed = })   -- gain and speed multiply the moment's own
--   audio.stop("foto_carica")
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

-- moment = { sound component, gain, random pitch/gain, copies at most }
M.MOMENTS = {
	-- turn
	conto = { s = "punto" },                        -- 3-2-1 before your turn
	annuncio = { s = "punto" },                     -- a big announcement on the battlefield
	-- battle
	esplosione = { s = "boom", var = 0.05 },
	colpo = { s = "colpo", var = 0.05 },            -- a blow on a body
	cannonata = { s = "boom", gain = 0.8, var = 0.04 },
	ko = { s = "ko", gain = 0.9 },
	terra_scossa = { s = "boom", gain = 0.6 },     -- the lever's map turn lands
	sigillo = { s = "punto" },                      -- a shot's seal: stars, a note higher each
	giano = { s = "globo", var = 0.04 },            -- the Giano swaps two places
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
	coda_arriva = { s = "punto" },                  -- someone joins the queue
	partita_trovata = { s = "punto" },
	sala_entra = { s = "punto" },                   -- a player joins the private room
	-- menus
	compra = { s = "scaglia", var = 0.04 },
	potenzia = { s = "scaglia", var = 0.04 },
	firma = { s = "martello", var = 0.04 },
	firma_xp = { s = "xp" },                        -- lighting a signature (ui/sign_light.lua)
	firma_livello = { s = "livello", gain = 0.6 },
	firma_moneta = { s = "scaglia" },
	commessa_colpo = { s = "martello" },            -- the delivery's hammer blows (a scale)
	commessa_premio = { s = "scaglia" },
	baratto = { s = "scaglia", var = 0.04 },
	fondi = { s = "scaglia", var = 0.04 },
	-- the Fornace (menu/forge_ui.lua)
	fornace_goccia = { s = "colpo" },
	fornace_lampada = { s = "scaglia", var = 0.04 },
	fornace_colpo = { s = "martello", var = 0.04 },  -- jackpot, the mould filled, the heap bursts
	fornace_moneta = { s = "scaglia", var = 0.05, max = 8 },
	fornace_salto = { s = "punto" },
	fornace_gemma = { s = "punto", var = 0.05 },
	fornace_fusione = { s = "scaglia", var = 0.04 },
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

function M.play(name, opts)
	local m = M.MOMENTS[name]
	if not m then
		print("audio: momento sconosciuto " .. tostring(name))
		return
	end
	local now = socket.gettime()
	local list = count(name, now)
	if #list >= (m.max or M.MAX_COPIES) or total(now) >= M.MAX_VOICES then return end
	local var = m.var or 0
	local gain = (m.gain or 1) * (opts and opts.gain or 1) * jitter(var * 2)
	local speed = (opts and opts.speed or 1) * jitter(var)
	list[#list + 1] = now
	sound.play("#" .. m.s, { gain = math.min(1, gain), speed = speed }, function()
		table.remove(list, 1)
	end)
end

-- stops every copy of the moment's sound (its count goes down with the callbacks)
function M.stop(name)
	local m = M.MOMENTS[name]
	if m then sound.stop("#" .. m.s) end
end

function M.volume(group, v)
	for _, g in ipairs(sound.get_groups()) do
		if g == hash(group) then sound.set_group_gain(g, v) end
	end
end

return M
