-- Caronte on its boat (the Limbo's keeper; sim/ferry.lua has the rules): Codex's cut-out in three
-- poses (WB-106, cut by tools/grafica/caronte.py) in place of the devil's body, the oar in its
-- hands and the boat in the river. What is under the water line doesn't show: the boat sinks a
-- step each round and its hull goes under, Caronte's robe with it.
--
--   local ferry = require "battle.ferry"
--   local f = ferry.new(world, id)              -- world: the world node; id: Caronte's robot
--   ferry.update(f, rig, rb, x, y, clock, spin, turned)   -- every frame, after scoria.update:
--                         -- rig: its scoria rig; rb: the robot (sim); x, y: where it is drawn;
--                         -- spin: the world turning (the lever); turned: hazards.turned
--   ferry.event(f, e, clock)                    -- the match's events: it swings when it attacks
--   ferry.drop(f)                               -- out of the level: the devil's body is back

local game = require "sim.game"

local M = {}

-- as big as in the world (tools/grafica/caronte.py prints them), feet in the middle at the bottom
local POSE = {
	in_piedi = { 27.6, 70.0 },
	colpo = { 50.9, 64.7 },
	caduto = { 54.0, 49.1 },
}
local BOAT, OAR = { 150, 42 }, { 96, 8.4 }
-- the oar, in front of it: where the fists grip it (from the feet), which way the blade points
-- (degrees: 0 to the left, as drawn; -90 up, like a staff), how far from the blade's end the fists
-- hold it (standing the handle goes down behind the boat's side, swinging the blade is far out) and
-- whether it goes behind the body
local GRIP = { in_piedi = { -3.5, 37.8, -90, 52, true }, colpo = { -22.3, 21, 40, 77, false } }
-- the boat under the feet: its bottom so far below them, its middle so far towards the prow
local BOAT_DOWN, BOAT_BACK = 19, 25
-- the river's surface (tools/grafica/gironi/tavole.py, the Limbo's water at 680 of 720)
local WATER = 63
-- after an attack it stays in the swing this long
local SWING = 0.55
local V = vmath.vector3()
local BIG = 4000

local function box(image, w, h, parent, pivot)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(w, h, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_pivot(n, pivot or gui.PIVOT_S)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, image)
	if parent then gui.set_parent(n, parent) end
	return n
end

-- a box that only lets through what is above the water line (its bottom edge)
local function clip(parent)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(BIG, BIG, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_pivot(n, gui.PIVOT_S)
	gui.set_clipping_mode(n, gui.CLIPPING_MODE_STENCIL)
	gui.set_clipping_visible(n, false)
	if parent then gui.set_parent(n, parent) end
	return n
end

function M.new(world, id)
	local f = { world = world, id = id, swing_until = -1 }
	f.boat_clip = clip(world)
	f.boat = box("caronte_barca", BOAT[1], BOAT[2], f.boat_clip)
	return f
end

-- the cut-out under the rig's root (it follows the devil's place, its turning and its being there)
local function build(f, rig)
	if f.rig then
		gui.set_enabled(f.rig.corpo, true)
		f.rig.cima = f.cima
	end
	f.rig, f.cima = rig, rig.cima
	gui.set_enabled(rig.corpo, false)
	f.clip = clip(rig.root)
	f.cut = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(1, 1, 0))
	gui.set_adjust_mode(f.cut, gui.ADJUST_FIT)
	gui.set_visible(f.cut, false)
	gui.set_parent(f.cut, f.clip)
	f.pose = box("caronte_in_piedi", POSE.in_piedi[1], POSE.in_piedi[2], f.cut)
	f.oar = box("caronte_remo", OAR[1], OAR[2], f.cut, gui.PIVOT_CENTER)
	f.shown = nil
	gui.move_above(f.boat_clip, rig.root)
end

local function show(f, name)
	if f.shown == name then return end
	f.shown = name
	gui.play_flipbook(f.pose, "caronte_" .. name)
	V.x, V.y, V.z = POSE[name][1], POSE[name][2], 0
	gui.set_size(f.pose, V)
	local g = GRIP[name]
	gui.set_enabled(f.oar, g ~= nil)
	if g then
		-- standing it is a staff behind it (the fists drawn over it hold it), swinging it is in front
		if g[5] then gui.move_below(f.oar, f.pose) else gui.move_above(f.oar, f.pose) end
		-- the oar's middle: from the fists, towards the blade
		local a = math.rad(g[3])
		local d = g[4] - OAR[1] / 2
		V.x, V.y, V.z = g[1] - math.cos(a) * d, g[2] - math.sin(a) * d, 0
		gui.set_position(f.oar, V)
		V.x, V.y, V.z = 0, 0, g[3]
		gui.set_euler(f.oar, V)
	end
end

function M.update(f, rig, rb, x, y, clock, spin, turned)
	if f.rig ~= rig then build(f, rig) end
	local name = "in_piedi"
	if rb.ferry == 0 and ((rb.dazed or 0) > 0 or rb.dazed_now) then
		name = "caduto"
	elseif clock < f.swing_until then
		name = "colpo"
	end
	show(f, name)
	-- drawn facing left: the other way, mirrored
	V.x, V.y, V.z = (rb.facing or -1) > 0 and -1 or 1, 1, 1
	gui.set_scale(f.cut, V)
	-- the water line, from the feet (no clipping while the world turns over)
	local still = spin == 0
	gui.set_clipping_mode(f.clip, still and gui.CLIPPING_MODE_STENCIL or gui.CLIPPING_MODE_NONE)
	V.x, V.y, V.z = 0, WATER - y, 0
	gui.set_position(f.clip, V)
	V.x, V.y, V.z = 0, y - WATER, 0
	gui.set_position(f.cut, V)
	-- the name above the head, standing also above the oar's blade
	local g = GRIP[name]
	rig.cima = g and g[5] and g[2] + g[4] or POSE[name][2]
	-- the boat: under the feet while it is aboard, else where it floats (the map turned over: the
	-- river is the other way round, the boat still on the water)
	gui.set_enabled(f.boat_clip, still)
	local bx, by
	if rb.ferry == 1 then
		bx, by = x - BOAT_BACK, y - BOAT_DOWN
	else
		bx = turned and game.WORLD_W - rb.ferry_x or rb.ferry_x
		bx, by = bx - BOAT_BACK, rb.ferry_y - BOAT_DOWN
	end
	V.x, V.y, V.z = 0, WATER, 0
	gui.set_position(f.boat_clip, V)
	V.x, V.y, V.z = bx, by - WATER, 0
	gui.set_position(f.boat, V)
end

-- whoever attacks swings the oar (the Mantice is the oar; shots too)
local SWINGS = { bellows = true, fire = true, sniper = true, grenade = true, shards = true, orb = false }

function M.event(f, e, clock)
	if e.robot == f.id and SWINGS[e.type] then f.swing_until = clock + SWING end
end

function M.drop(f)
	if f.rig then
		gui.set_enabled(f.rig.corpo, true)
		gui.delete_node(f.clip)
		f.rig.cima = f.cima
	end
	gui.delete_node(f.boat_clip)
end

return M
