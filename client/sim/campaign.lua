-- The campaign: chapters of missions. The levels themselves, all data, are in
-- sim/levels.lua (the Copione, tools/copione, edits them); here the
-- chapters, in order, and what opens them.

local levels = require "sim.levels"

local M = {}

-- serve: the stars (from all chapters) needed to open the chapter
M.CAPITOLI = {
	{ id = "addestramento", titolo = "Addestramento", serve = 0, missioni = levels.addestramento, aspetta = true },
	{ id = "girone_1", titolo = "La Forgia", serve = 9, missioni = levels.girone_1 },
	-- the Limbo, the first circle of Hell: one level for now (Sergio, 27 Nov 2026)
	{ id = "girone_2", titolo = "Il Limbo", serve = 9, missioni = levels.girone_2 },
}

-- The bots' pieces, a sawtooth like their grades (Sergio, 29 Nov 2026; docs/campagna_gironi.md):
-- for each chapter from the Forgia on, how many levels it will have, the level of the enemies'
-- pieces at its first level and at its keeper, how many pieces they wear (first, last) and the
-- family of the circle. Never over 20. The chapters past the last row (Purgatorio, Paradiso)
-- keep the last one (sim/missions.lua, bot_gear).
M.CIRCLES = {
	{ levels = 7, gear = { 1, 3 }, pieces = { 1, 2 }, family = "fabbro" },     -- La Forgia
	{ levels = 6, gear = { 2, 5 }, pieces = { 2, 3 }, family = "vuoto" },      -- I Limbo
	{ levels = 6, gear = { 4, 7 }, pieces = { 2, 3 }, family = "corvo" },      -- II Lussuria
	{ levels = 6, gear = { 5, 9 }, pieces = { 3, 4 }, family = "leviatano" },  -- III Gola
	{ levels = 6, gear = { 7, 11 }, pieces = { 4, 4 }, family = "fabbro" },    -- IV Avarizia
	{ levels = 6, gear = { 8, 13 }, pieces = { 4, 4 }, family = "leviatano" }, -- V Ira
	{ levels = 6, gear = { 10, 15 }, pieces = { 4, 4 }, family = "fornace" },  -- VI Eresia
	{ levels = 7, gear = { 11, 17 }, pieces = { 4, 4 }, family = "fornace" },  -- VII Violenza
	{ levels = 7, gear = { 13, 18 }, pieces = { 4, 4 }, family = "vuoto" },    -- VIII Frode
	{ levels = 6, gear = { 15, 20 }, pieces = { 4, 4 }, family = "corvo" },    -- IX Tradimento
}
-- Your allies (the Fabbro, Favilla) are always the same (Sergio, 29 Nov): this grade, the whole
-- family at this level. Better than the first circles' bots, worse than the last ones'.
M.ALLIES = { grade = 6, level = 10, family = "fabbro" }

return M
