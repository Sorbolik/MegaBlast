-- The campaign: chapters of missions. The levels themselves, all data, are in
-- sim/levels.lua (the Copione, tools/copione, edits them); here the
-- chapters, in order, and what opens them.

local levels = require "sim.levels"

local M = {}

-- serve: the stars (from all chapters) needed to open the chapter
M.CAPITOLI = {
	{ id = "addestramento", titolo = "Addestramento", serve = 0, missioni = levels.addestramento, aspetta = true },
	{ id = "girone_1", titolo = "La Forgia", serve = 9, missioni = levels.girone_1 },
	-- the Limbo, the first circle of Hell (Sergio, 27 Nov 2026). material: the girone's, one for
	-- the first win of each of its levels (Sergio, 2 Dec: so its keeper's first order is surely
	-- full once every level is played; sim/orders.lua, campaign_won)
	{ id = "girone_2", titolo = "Il Limbo", serve = 9, missioni = levels.girone_2, material = "piuma" },
}

-- The bots' pieces, a sawtooth like their grades (Sergio, 29 Nov 2026; docs/campagna_gironi.md):
-- for each chapter from the Forgia on, how many levels it will have, the level of the enemies'
-- pieces at its first level and at its keeper, how many pieces they wear (first, last) and the
-- family of the circle. Never over 20. The chapters past the last row (Purgatorio, Paradiso)
-- keep the last one (sim/missions.lua, bot_gear).
M.CIRCLES = {
	{ levels = 7, gear = { 1, 3 }, pieces = { 1, 2 }, family = "fabbro", liv = { 1, 3 }, rami = "forgia" },        -- La Forgia
	{ levels = 6, gear = { 2, 5 }, pieces = { 2, 3 }, family = "vuoto", liv = { 2, 6 }, rami = "limbo" },          -- I Limbo
	{ levels = 6, gear = { 4, 7 }, pieces = { 2, 3 }, family = "corvo", liv = { 5, 10 }, rami = "lussuria" },      -- II Lussuria
	{ levels = 6, gear = { 5, 9 }, pieces = { 3, 4 }, family = "leviatano", liv = { 8, 14 }, rami = "gola" },      -- III Gola
	{ levels = 6, gear = { 7, 11 }, pieces = { 4, 4 }, family = "fabbro", liv = { 12, 18 }, rami = "avarizia" },   -- IV Avarizia
	{ levels = 6, gear = { 8, 13 }, pieces = { 4, 4 }, family = "leviatano", liv = { 16, 23 }, rami = "ira" },     -- V Ira
	{ levels = 6, gear = { 10, 15 }, pieces = { 4, 4 }, family = "fornace", liv = { 20, 28 }, rami = "eresia" },   -- VI Eresia
	{ levels = 7, gear = { 11, 17 }, pieces = { 4, 4 }, family = "fornace", liv = { 24, 33 }, rami = "violenza" }, -- VII Violenza
	{ levels = 7, gear = { 13, 18 }, pieces = { 4, 4 }, family = "vuoto", liv = { 28, 38 }, rami = "frode" },      -- VIII Frode
	{ levels = 6, gear = { 15, 20 }, pieces = { 4, 4 }, family = "corvo", liv = { 33, 45 }, rami = "tradimento" }, -- IX Tradimento
}
-- The bots' character (Sergio, 30 Nov: «dei rami delle statistiche che danno un carattere ai bot di
-- ogni girone»): their level (liv above, a sawtooth too; one Sigilli point a level) goes into these
-- paths of the Sigilli (sim/skills.lua), the first up to its top, then the next; the numbers are the
-- power picked at each threshold of that path (1 the left one, 2 the right one)
M.RAMI = {
	-- the Forgia's devils: they hit and push
	forgia = { { "forge", 1, 1, 1, 1, 1 }, { "armor", 1, 1, 1, 1, 1 } },
	-- the Limbo's souls, light and suspended: long jumps, one more parachute and orb, soft falls
	limbo = { { "wings", 2, 2, 2, 2, 1 }, { "armor", 2, 1, 1, 1, 1 } },
	-- the Lussuria's storm: always moving, the air jump, the double rope
	lussuria = { { "wings", 1, 1, 1, 1, 2 }, { "forge", 1, 1, 1, 1, 1 } },
	-- the Gola's heavy ones: life, roots, healing
	gola = { { "armor", 1, 1, 1, 2, 2 }, { "forge", 1, 1, 1, 1, 1 } },
	-- the Avarizia's hoarders: traps and full crates
	avarizia = { { "forge", 1, 1, 2, 1, 1 }, { "armor", 1, 1, 1, 1, 1 } },
	-- the Ira's brawlers: burning blasts, the finishing blow
	ira = { { "forge", 1, 2, 1, 1, 1 }, { "wings", 1, 1, 1, 1, 1 } },
	-- the Eresia's fire: burning that lasts and bites twice, skin that doesn't burn
	eresia = { { "forge", 1, 2, 1, 1, 2 }, { "armor", 1, 1, 2, 1, 1 } },
	-- the Violenza's: hard to put down, they explode when they die
	violenza = { { "armor", 1, 2, 2, 1, 1 }, { "forge", 1, 2, 1, 1, 1 } },
	-- the Frode's tricksters: quick orbs, long rope, the shadow trail; then traps
	frode = { { "wings", 1, 1, 1, 1, 1 }, { "forge", 1, 1, 1, 1, 1 } },
	-- the Tradimento's ice: frozen in place, shields, the last breath
	tradimento = { { "armor", 2, 2, 1, 1, 2 }, { "wings", 1, 1, 1, 1, 1 } },
}
-- Your allies (the Fabbro, Favilla) are always the same (Sergio, 29 Nov): this grade, the whole
-- family at this level. Better than the first circles' bots, worse than the last ones'.
M.ALLIES = { grade = 6, level = 10, family = "fabbro" }

return M
