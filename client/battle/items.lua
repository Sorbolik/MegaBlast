-- Tactical items in battle: placed traps and springboards, healing circles,
-- robots' shield and status effects, and the item icons in the bar. The
-- healing circle (tools/grafica/cura.py), traps, springboards and the
-- shield bubble (tools/grafica/attrezzi.py) are vector-drawn in the battle
-- atlas; the crack is a shape. The flames of whoever burns, the frost of whoever is
-- slowed and the fire over the pitch are particles (battle/impact.lua, ambient).
-- The open parachute is drawn by the devil (battle/scoria.lua).
--
--   local o = oggetti.new(colori)             -- colori[team]
--   oggetti.nodi(o)                            -- to put in the "mondo" node
--   oggetti.update(o, g, view, clock)          -- every frame, no allocation
--   oggetti.snap(o, x, y)                      -- a trap snapped shut there
--   oggetti.where(o, kind, id)                 -- where a heal, placed item or pool was last drawn
--   oggetti.reset(o)                           -- new match

local game = require "sim.game"
local config = require "sim.config"
local ui = require "ui.ui"

local M = {}

local AMBER = vmath.vector4(1, 0.72, 0.25, 1)
local WHITE = vmath.vector4(1, 1, 1, 0.9)
local OPAQUE = vmath.vector4(1, 1, 1, 1)
-- status effect: crack on the chest
local CRACK = vmath.vector4(1, 1, 1, 0.75)
-- pool of burning pitch (Pozza di Pece): a dark flattened pool (its flames are particles)
local POOLS = 4
local PITCH = vmath.vector4(0.09, 0.06, 0.05, 0.92)
-- healing circle: a stone ring on the ground with glowing runes (cura.py, 6
-- pixels per unit), a heart floating above and sparks rising
local HEAL_PX = 6
local SPARKS = 3

local function gui_node(w, h, color, parent)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(w, h, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_color(n, color)
	if parent then gui.set_parent(n, parent) end
	return n
end

local function circle_shape(d, color, parent)
	local n = ui.disc(0, 0, d, color, parent)
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	return n
end

-- one vector for every position: no new vector3 each frame (OPT-001 B2)
local P = vmath.vector3()
local function pos(n, x, y)
	P.x, P.y = x, y
	gui.set_position(n, P)
end

-- an image from the battle atlas, as big as in the world
local function image(nome, w, h, parent)
	local n = gui_node(w, h, OPAQUE, parent)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, nome)
	return n
end

-- Trap: the open jaw trap lying on the ground (tools/grafica/attrezzi.py),
-- (drawn by Codex, WB-065), its brass pivot lit in the team colour; springboard: the Molla
-- (WB-068), a wide brass plate on four springs, with the team's triangle pointing the
-- way it launches
local TRAP_W, TRAP_H, TRAP_DY = 24, 16.3, 7.6
local MOLLA_W, MOLLA_H, MOLLA_DY = 39.2, 9.83, 4.9
-- the team-coloured triangle on the Molla's plate, turned on its side: it points
-- where the Molla launches and sits on that end of the plate (WB-068)
local ARROW_W, ARROW_H = 5.5, 9.42
local SNAP_W, SNAP_H, SNAP_DY = 18, 9.17, 4.6
local SNAPS = 2

local function trap_name(parent)
	local n = image("attrezzo_tagliola", TRAP_W, TRAP_H, parent)
	local light = image("attrezzo_tagliola_luce", TRAP_W, TRAP_H, n)
	return n, light
end

local function springboard(parent)
	local n = image("attrezzo_molla", MOLLA_W, MOLLA_H, parent)
	local arrow = image("attrezzo_molla_freccia", ARROW_W, ARROW_H, n)
	return n, arrow
end

function M.new(palette)
	local o = { colori = palette, posed_ones = {}, cure = {}, pools = {}, shields = {}, crepe = {},
		at = { heal = {}, placed = {}, pool = {} },
		snaps = {}, snap_i = 0, locks = {},
		col = vmath.vector4(), size = vmath.vector3(), rot = vmath.vector3() }
	local h = game.DISEGNO_H
	for i = 1, config.MAX_PLACED do
		local root = gui_node(0, 0, WHITE)
		local t, light = trap_name(root)
		local b, arrow = springboard(root)
		gui.set_visible(root, false)
		gui.set_enabled(root, false)
		o.posed_ones[i] = { root = root, trap = t, light = light, tramp = b, arrow = arrow, id = nil }
	end
	for i = 1, config.HEAL.max do
		local root = gui_node(0, 0, OPAQUE)
		gui.set_visible(root, false)
		local a = image("cura_anello", 336 / HEAL_PX, 124 / HEAL_PX, root)
		local sparks = {}
		for j = 1, SPARKS do sparks[j] = image("cura_scintilla", 8, 8, root) end
		local heart = image("cura_cuore", 20, 21, root)
		gui.set_enabled(root, false)
		o.cure[i] = { root = root, ring_node = a, cuore = heart, sparks = sparks }
	end
	for i = 1, POOLS do
		local root = gui_node(0, 0, WHITE)
		gui.set_enabled(root, false)
		local base = circle_shape(2, PITCH, root)
		o.pools[i] = { root = root, base = base }
	end
	for i = 1, game.MAX_PLAYERS do
		-- the shield: a bubble with hexagon mesh, in the team colour
		-- feet locked by a trap: the closed jaws at the ankles
		local lock = image("attrezzo_tagliola_chiusa", SNAP_W * 0.75, SNAP_H * 0.75)
		gui.set_enabled(lock, false)
		o.locks[i] = lock
		local s = image("attrezzo_bolla", h * 1.9, h * 1.9)
		gui.set_enabled(s, false)
		o.shields[i] = s
		local c = gui_node(0, 0, CRACK)
		gui.set_euler(gui_node(2, h * 0.7, CRACK, c), vmath.vector3(0, 0, 30))
		gui.set_euler(gui_node(2, h * 0.5, CRACK, c), vmath.vector3(0, 0, -40))
		gui.set_enabled(c, false)
		o.crepe[i] = c
	end
	-- the trap that snaps shut (it disappears from the simulation at once)
	for i = 1, SNAPS do
		local n = image("attrezzo_tagliola_chiusa", SNAP_W, SNAP_H)
		gui.set_enabled(n, false)
		o.snaps[i] = n
	end
	return o
end

local function hide(n) gui.set_enabled(n, false) end

-- A trap snapped at (x, y): the closed jaws pop up, stay a moment and fade
function M.snap(o, x, y)
	o.snap_i = o.snap_i % SNAPS + 1
	local n = o.snaps[o.snap_i]
	gui.cancel_animations(n)
	gui.set_enabled(n, true)
	pos(n, x, y + SNAP_DY)
	gui.set_color(n, OPAQUE)
	gui.set_scale(n, vmath.vector3(0.5, 0.5, 1))
	gui.animate(n, "scale", vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.18)
	gui.animate(n, "color.w", 0, gui.EASING_INQUAD, 0.5, 0.7, hide)
end

-- The nodes to put in the world, in drawing order
function M.nodes(o)
	local list = {}
	for _, c in ipairs(o.cure) do list[#list + 1] = c.root end
	for _, p in ipairs(o.pools) do list[#list + 1] = p.root end
	for _, p in ipairs(o.posed_ones) do list[#list + 1] = p.root end
	for _, n in ipairs(o.snaps) do list[#list + 1] = n end
	for _, n in ipairs(o.locks) do list[#list + 1] = n end
	for _, n in ipairs(o.shields) do list[#list + 1] = n end
	for _, n in ipairs(o.crepe) do list[#list + 1] = n end
	return list
end

-- Remember where a thing is drawn, by id: the simulation says only the id when it
-- goes away, and by then it is no longer in its list. One small table per id, kept.
local function mark(o, kind, id, x, y)
	if not id then return end
	local t = o.at[kind]
	local p = t[id]
	if not p then
		p = {}
		t[id] = p
	end
	p[1], p[2] = x, y
end

-- A new match: the ids start again, the old positions go
function M.reset(o)
	for _, t in pairs(o.at) do
		for id in pairs(t) do t[id] = nil end
	end
end

-- Where the heal / placed item / pool with that id was last drawn (nil if never),
-- and forget it
function M.where(o, kind, id)
	local p = o.at[kind][id]
	if not p then return nil end
	o.at[kind][id] = nil
	return p[1], p[2]
end


function M.update(o, g, view, clock)
	-- healing circles: the ring pulses, the heart floats and sways, the
	-- sparks rise from the ring and fade
	for i, c in ipairs(o.cure) do
		local h = g.heals[i]
		gui.set_enabled(c.root, h ~= nil)
		if h then
			mark(o, "heal", h.id, h.x, h.y)
			pos(c.root, h.x, h.y)
			local p = 1 + 0.04 * math.sin(clock * 2.5 + i)
			o.size.x, o.size.y = p, p
			o.size.z = 1
			gui.set_scale(c.ring_node, o.size)
			pos(c.cuore, 0, 18 + 3 * math.sin(clock * 2.2 + i))
			o.rot.z = 8 * math.sin(clock * 1.7 + i)
			gui.set_euler(c.cuore, o.rot)
			for j, sc in ipairs(c.sparks) do
				local u = (clock * 0.45 + j / SPARKS + i * 0.37) % 1
				local a = math.sin(u * math.pi)
				pos(sc, math.sin(j * 2.1 + i) * 16 + math.sin(clock * 2 + j) * 2, 2 + u * 30)
				o.col.x, o.col.y, o.col.z, o.col.w = 1, 1, 1, a
				gui.set_color(sc, o.col)
				o.size.x, o.size.y = 0.5 + 0.6 * a, 0.5 + 0.6 * a
				gui.set_scale(sc, o.size)
			end
		end
	end
	-- pools of pitch: the flattened pool (the flames over it: impact.ambient)
	for i, pl in ipairs(o.pools) do
		local pool = g.pools[i]
		gui.set_enabled(pl.root, pool ~= nil)
		if pool then
			mark(o, "pool", pool.id, pool.x, pool.y)
			pos(pl.root, pool.x, pool.y)
			o.size.x, o.size.y, o.size.z = pool.r, pool.r * 0.16, 1
			gui.set_scale(pl.base, o.size)
		end
	end
	-- traps (in the team color, they blink when armed) and springboards
	for i, p in ipairs(o.posed_ones) do
		local it = g.placed[i]
		gui.set_enabled(p.root, it ~= nil)
		if it then
			mark(o, "placed", it.id, it.x, it.y)
			gui.set_enabled(p.trap, it.kind == "trap")
			gui.set_enabled(p.tramp, it.kind == "trampoline")
			if it.kind == "trap" then
				-- not armed yet: grey plate; armed: the plate glows in the team colour
				local c = o.colori[it.team]
				if it.armed then
					o.col.x, o.col.y, o.col.z, o.col.w = c.x, c.y, c.z, 0.75 + 0.25 * math.sin(clock * 6 + i)
				else
					o.col.x, o.col.y, o.col.z, o.col.w = 0.5, 0.5, 0.5, 0.8
				end
				gui.set_color(p.light, o.col)
				pos(p.root, it.x, it.y + TRAP_DY)
			else
				pos(p.root, it.x, it.y + MOLLA_DY)
				-- the triangle points where it launches (none while in flight), in the team colour
				local d = it.flying and 0 or (it.dir or 0)
				o.size.x, o.size.y, o.size.z = d < 0 and -1 or 1, 1, 1
				gui.set_scale(p.arrow, o.size)
				-- on the plate's end on that side: in the middle the robot standing on it hides it
				pos(p.arrow, d * (MOLLA_W - ARROW_W) * 0.5 - d * 1.2, (MOLLA_H + ARROW_H) * 0.5 - 0.6)
				local c = o.colori[it.team] or AMBER
				o.col.x, o.col.y, o.col.z, o.col.w = c.x, c.y, c.z, 1
				gui.set_color(p.arrow, o.col)
				gui.set_enabled(p.arrow, d ~= 0)
			end
		end
	end
	-- shield around the robot, trap on its feet
	for i = 1, game.MAX_PLAYERS do
		local rb, v = g.robots[i], view[i]
		local locked = rb ~= nil and not rb.dead and rb.trapped ~= nil
		gui.set_enabled(o.locks[i], locked)
		if locked then pos(o.locks[i], v.x, v.y + SNAP_DY * 0.5) end
		local shield = rb ~= nil and not rb.dead and rb.shield ~= nil
		gui.set_enabled(o.shields[i], shield)
		if shield then
			local c = o.colori[rb.team]
			o.col.x, o.col.y, o.col.z, o.col.w = c.x, c.y, c.z, 0.3 + 0.3 * math.min(1, rb.shield / config.SHIELD.hp)
				+ 0.05 * math.sin(clock * 3 + i)
			gui.set_color(o.shields[i], o.col)
			pos(o.shields[i], v.x, v.y + game.DISEGNO_H / 2)
		end
		-- status effects (burning and frost: impact.ambient)
		local st = rb ~= nil and not rb.dead and rb.status or nil
		local cracked = st and st.cracked
		gui.set_enabled(o.crepe[i], cracked ~= nil)
		if cracked then pos(o.crepe[i], v.x, v.y + game.DISEGNO_H * 0.55) end
	end
end

return M
