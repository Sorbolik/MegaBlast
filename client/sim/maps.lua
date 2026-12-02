-- Maps. Each map loads its collision mask from sim/mapdata.lua (or, the
-- mission arenas, draws it with rectangles: sim/missions.lua) and says where
-- the robots appear. Steel cells are indestructible.
-- spawns: four points, one per robot in turn order. 1 and 3 on the left, 2
-- and 4 on the right, so in 2v2 teammates start on the same side. from is the
-- height from which the ground below is searched.
--
-- To add a map: draw it with tools/grafica/mappe_dipinte.py (painting and
-- mask), bring the mask into sim/mapdata.lua (mappa_in_lua.py) and add it
-- below. World coordinates: 1920 x 1080, y up.

local mapdata = require "sim.mapdata"

local M = {}

M.maps = {}
M.order = {}

local function add(id, name, def)
	def.id, def.name = id, name
	M.maps[id] = def
	M.order[#M.order + 1] = id
end

-- The painted campaign maps (tools/grafica/mappe_dipinte.py, the
-- apprentice maps document): the floor, a single ground with the islands
-- above, and the pit, the same floor with a lava pit in the middle (the
-- Smith). No side walls: you can fall off the edges (Sergio, 11 Nov: the
-- walls stay only in the courtyard). Sergio's choices, 2 November 2026; the only maps of real matches
-- since 3 November (the old ones are gone), chosen in Training
-- (menu/training.lua).
local PAVIMENTO_SPAWNS = { { x = 225, from = 300 }, { x = 1650, from = 585 }, { x = 630, from = 390 }, { x = 1260, from = 300 } }

-- respawns: where you come back after dying (game:spawn_spot), 12 points on the iron of each
-- map, asymmetric like the iron (Sergio, 26 November 2026: Forgia A, Fossa B, Cortile A of the
-- proposals); x and the top of the steel under the feet, in the world (y upwards)
add("pavimento", "La Forgia", { spawns = PAVIMENTO_SPAWNS,
	respawns = { { x = 518, y = 810 }, { x = 714, y = 870 }, { x = 844, y = 870 }, { x = 1112, y = 465 }, { x = 1156, y = 585 },
		{ x = 1264, y = 585 }, { x = 1484, y = 525 }, { x = 1612, y = 525 }, { x = 1740, y = 525 }, { x = 520, y = 330 },
		{ x = 760, y = 330 }, { x = 1020, y = 240 } },
	build = function(t) t:load(mapdata.pavimento) end })
add("fossa", "La fossa del Fabbro", { spawns = PAVIMENTO_SPAWNS,
	respawns = { { x = 220, y = 630 }, { x = 310, y = 630 }, { x = 1112, y = 465 }, { x = 1496, y = 735 }, { x = 1596, y = 735 },
		{ x = 510, y = 330 }, { x = 610, y = 330 }, { x = 810, y = 330 }, { x = 980, y = 240 }, { x = 714, y = 870 },
		{ x = 844, y = 870 }, { x = 1220, y = 585 } },
	build = function(t) t:load(mapdata.fossa) end })

add("cortile", "Il cortile", { spawns = { { x = 210, from = 450 }, { x = 1710, from = 450 }, { x = 600, from = 380 }, { x = 1320, from = 380 } },
	respawns = { { x = 130, y = 585 }, { x = 220, y = 585 }, { x = 2006, y = 510 }, { x = 456, y = 465 }, { x = 1274, y = 735 },
		{ x = 140, y = 330 }, { x = 284, y = 330 }, { x = 560, y = 240 }, { x = 680, y = 240 }, { x = 960, y = 870 },
		{ x = 780, y = 537 }, { x = 1070, y = 537 } },
	build = function(t) t:load(mapdata.cortile) end })

-- The first circles of the campaign (docs/campagna_gironi.md): one map for each, shared by its
-- levels, with the circle's hazard (sim/hazards.lua, docs/pericoli_mappe.md). In the rotation
-- too, so they also bring variety online (Sergio, 11 Nov).
-- Limbo: the lever (Sergio, 27 Nov 2026): hit it with a shot or touch it and the whole map turns
-- upside down (sim/hazards.lua, lever); then it jumps to another of the 20 spots (levers: the point on
-- the face and the face it sticks out of). The spots were steel studs: since 2 Dec 2026 (Sergio) only
-- the places are left, nothing is drawn there.
-- As big as the Fabbro's pit, 12 respawns on the steel beams and on the anchor, free on both faces: y2 is
-- the top when the map is upside down. The three blocks hanging from the top are clouds and the T is an
-- anchor (Sergio, 1 Dec 2026, WB-114): the spots in the clouds (sky = true) are gone, the lever never goes
-- there (the indices stay, the levels name spots by number). The anchor is long and steel (Sergio, 2 Dec
-- 2026: a devil passes between its arms and the cloud), the two beams under it are gone and their three
-- respawns are on its arms. The sea in front of the blocks at the
-- bottom (river: its surface, 88 from the bottom face) drowns whoever touches it with the map upright;
-- upside down it has fallen away (sim/hazards.lua river_level, drawn by battle/sea.lua).
add("limbo", "Il Limbo", { hazard = "lever", river = 88,
	spawns = { { x = 540, from = 400 }, { x = 1665, from = 400 }, { x = 150, from = 400 }, { x = 1800, from = 400 } },
	respawns = { { x = 90, y = 780, y2 = 324 }, { x = 180, y = 780, y2 = 324 }, { x = 375, y = 420, y2 = 684 },
		{ x = 480, y = 420, y2 = 684 }, { x = 855, y = 714, y2 = 405 }, { x = 990, y = 714, y2 = 405 },
		{ x = 1020, y = 717, y2 = 402 }, { x = 1207.5, y = 555, y2 = 549 }, { x = 1350, y = 405, y2 = 699 },
		{ x = 1470, y = 405, y2 = 699 }, { x = 1800, y = 750, y2 = 354 }, { x = 1887, y = 297, y2 = 138 } },
	levers = { { x = 225, y = 960, dx = 0, dy = -1, sky = true }, { x = 420, y = 897, dx = 0, dy = -1, sky = true }, { x = 1050, y = 681, dx = 0, dy = -1 },
		{ x = 900, y = 810, dx = -1, dy = 0 }, { x = 1650, y = 885, dx = 0, dy = -1, sky = true }, { x = 1350, y = 975, dx = 0, dy = -1, sky = true },
		{ x = 300, y = 585, dx = 0, dy = 1 }, { x = 180, y = 570, dx = -1, dy = 0 }, { x = 960, y = 462, dx = 0, dy = -1 },
		{ x = 960, y = 510, dx = 0, dy = 1 }, { x = 1545, y = 561, dx = 0, dy = -1 }, { x = 1725, y = 615, dx = 1, dy = 0 },
		{ x = 675, y = 993, dx = 0, dy = -1, sky = true }, { x = 570, y = 237, dx = 0, dy = 1 }, { x = 1027.5, y = 177, dx = 0, dy = -1 },
		{ x = 1275, y = 120, dx = 1, dy = 0 }, { x = 1635, y = 237, dx = 0, dy = 1 }, { x = 1500, y = 930, dx = 0, dy = -1, sky = true },
		{ x = 1830, y = 942, dx = 0, dy = -1, sky = true }, { x = 90, y = 210, dx = 0, dy = 1 } },
	-- the steel inside the clouds (Sergio, 2 Dec 2026): the painting has the cloud over it, the game
	-- shows it when the cloud around breaks (battle/hazards.lua; only drawing, the server ignores it):
	-- x0, x1, y0, y1 the steel cells, the drawing (tools/grafica/limbo_nascosti.py) with its middle and size
	hidden = {
		{ 1851, 1920, 942, 966, image = "nascosta_trave", x = 1885.5, y = 954, w = 73.8, h = 28.8 },
		{ 897, 966, 887, 972, image = "nascosta_ancora", x = 932, y = 929.1, w = 71.7, h = 86.7 },
	},
	build = function(t) t:load(mapdata.limbo) end })
-- The Acheronte, where Caronte keeps the Limbo (Claude, 30 Nov 2026): the Limbo without the arched
-- bridge, the river wide between the two banks, for its boat (sim/ferry.lua). The same lever, the
-- same respawns and spots, less the two spots that were on the bridge. Campaign only (M.OFFLINE)
do
	local limbo, levers = M.maps.limbo, {}
	for _, s in ipairs(limbo.levers) do
		if not ((s.x == 1027.5 and s.y == 177) or (s.x == 1275 and s.y == 120)) then levers[#levers + 1] = s end
	end
	add("acheronte", "L'Acheronte", { hazard = "lever", river = limbo.river, spawns = limbo.spawns, respawns = limbo.respawns, levers = levers,
		hidden = limbo.hidden,
		build = function(t) t:load(mapdata.acheronte) end })
end
-- Lussuria: the storm moves everyone a step at the end of each round; the steel spikes are
-- for the Rampino, the gorge in the middle kills.
add("lussuria", "La bufera", { hazard = "wind",
	spawns = { { x = 150, from = 600 }, { x = 1665, from = 550 }, { x = 285, from = 480 }, { x = 1340, from = 300 } },
	build = function(t) t:load(mapdata.lussuria) end })
-- Gola, Sabbione and Cocito are a little smaller than the others (the same drawing narrowed by 0.8
-- around the middle, tools/grafica/mappe_dipinte.py PICCOLA): a trial to see the whole map better
-- (Sergio, 11 Nov); the camera frames the terrain, so at the farthest zoom it shows it bigger.
-- Gola: the hail falls where a shadow announced it a round before; the two pools of mud
-- (world rectangles x0, x1, y0, y1 around the ground of the pool, as painted by
-- tools/grafica/mappe_dipinte.py GOLA_POZZE) slow whoever stands in them.
add("gola", "La piova eterna", { hazard = "hail", mud = { { 720, 840, 279, 309 }, { 1080, 1200, 279, 309 } },
	spawns = { { x = 336, from = 522 }, { x = 1572, from = 450 }, { x = 632, from = 410 }, { x = 960, from = 386 } },
	build = function(t) t:load(mapdata.gola) end })

-- Avarizia: at the end of each round a boulder starts from the top of each slope and rolls
-- down towards the middle (rocks: where it starts, which way it goes).
add("avarizia", "La valle dei massi", { hazard = "boulders", rocks = { { x = 195, dir = 1 }, { x = 1620, dir = -1 } },
	spawns = { { x = 90, from = 720 }, { x = 1800, from = 620 }, { x = 750, from = 400 }, { x = 1500, from = 540 } },
	build = function(t) t:load(mapdata.avarizia) end })
-- Ira: from the third round the water of the swamp rises at the end of every round (water.y is
-- where it starts, config.lua WATER): whoever it reaches drowns.
add("ira", "La palude Stige", { hazard = "water", water = { y = 90 },
	spawns = { { x = 90, from = 290 }, { x = 1800, from = 290 }, { x = 810, from = 290 }, { x = 1500, from = 290 } },
	build = function(t) t:load(mapdata.ira) end })
-- Eresia: the four tombs (world rectangles x0, x1, y0, y1 of the hollow in the floor, as painted by
-- tools/grafica/mappe_dipinte.py ERES_TOMBE) open and close two by two, round after round; an open one
-- sets alight whoever is in it.
add("eresia", "La città di Dite", { hazard = "tombs",
	tombs = { { 237, 363, 350, 390 }, { 687, 813, 245, 285 }, { 972, 1098, 245, 285 }, { 1302, 1428, 245, 285 } },
	spawns = { { x = 105, from = 470 }, { x = 1875, from = 330 }, { x = 892, from = 380 }, { x = 1650, from = 330 } },
	build = function(t) t:load(mapdata.eresia) end })
-- Violenza: the Flegetonte (the river of blood kills, three stones to cross it, the dead trunks stop
-- the shots until you break them, two pools of blood burn: blood, world rectangles like the mud,
-- tools/grafica/mappe_dipinte.py FLEG_SANGUE) and the Sabbione (flat, no cover, the fire rain).
add("flegetonte", "Il Flegetonte", { blood = { { 600, 720, 285, 315 }, { 1200, 1275, 225, 255 } },
	spawns = { { x = 150, from = 560 }, { x = 1800, from = 590 }, { x = 465, from = 450 }, { x = 1440, from = 420 } },
	build = function(t) t:load(mapdata.flegetonte) end })
add("sabbione", "Il Sabbione", { hazard = "fire_rain",
	spawns = { { x = 312, from = 394 }, { x = 1632, from = 466 }, { x = 640, from = 458 }, { x = 1428, from = 394 } },
	build = function(t) t:load(mapdata.sabbione) end })
-- Frode: the Malebolge, two pits of pitch crossed by cracked bridges that fall (bridges: world
-- rectangle of each, x0, x1, y0, y1; BOLGE_PONTI in tools/grafica/mappe_dipinte.py)
add("malebolge", "Le Malebolge", { hazard = "bridges", bridges = { { 495, 576, 357, 375 }, { 1260, 1341, 252, 270 } },
	spawns = { { x = 150, from = 450 }, { x = 1800, from = 420 }, { x = 375, from = 450 }, { x = 1500, from = 350 } },
	build = function(t) t:load(mapdata.malebolge) end })
-- Tradimento: the Cocito, thin slabs of ice over the cold water: everyone slides, the blasts break them
add("cocito", "Il Cocito", { hazard = "ice", ice = true,
	spawns = { { x = 312, from = 370 }, { x = 1608, from = 394 }, { x = 552, from = 370 }, { x = 1272, from = 346 } },
	build = function(t) t:load(mapdata.cocito) end })
-- Lucifero's arena (three phases, a mission): the lake with the well in the middle; the ice slides and the
-- six wings push everyone away from the middle at the end of each round. Not in the rotation.
add("lucifero", "Il lago di Lucifero", { hazard = "ice", ice = true, wings = true,
	spawns = { { x = 260, from = 380 }, { x = 1700, from = 380 }, { x = 560, from = 380 }, { x = 1400, from = 380 } },
	build = function(t) t:load(mapdata.lucifero) end })

-- The circles' maps Training shows even though no campaign level plays them yet, in
-- the order of the circles (Sergio, 11 Nov: all visible for now; they will open as the
-- campaign meets them: menu/training.lua)
M.CIRCLES = { "limbo", "lussuria", "gola", "avarizia", "ira", "eresia", "flegetonte", "sabbione", "malebolge", "cocito", "lucifero" }
-- the ones that are not in the online rotation (arenas of a single level)
M.OFFLINE = { lucifero = true, acheronte = true }

M.DEFAULT = "pavimento"

-- The maps of real matches (online and on the same phone): if no map is asked
-- for, the match seed picks it, so server and client (which share the seed)
-- play on the same one.
M.ROTATION = { "pavimento", "fossa", "limbo", "lussuria", "gola", "avarizia", "ira", "eresia", "flegetonte", "sabbione", "malebolge", "cocito" }

function M.pick(seed)
	return M.ROTATION[math.floor(seed) % #M.ROTATION + 1]
end

-- Maps out of rotation and out of M.order (the mission arenas,
-- sim/missions.lua): they are played only when asked for by name.
function M.register(id, def)
	def.id, def.name = id, def.name or id
	M.maps[id] = def
end

function M.get(id)
	return M.maps[id] or M.maps[M.DEFAULT]
end

return M
