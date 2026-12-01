-- Caronte on its boat (the Limbo's keeper; sim/ferry.lua has the rules): the character cut in
-- pieces (WB-113, battle/characters/caronte, twice the devil), its oar in hand and its boat in the
-- river (WB-106). Here only the boat and which of its clips it plays: on the boat it rows (rema),
-- when it attacks it stretches the oar and hits (colpo), fallen ashore it lies dazed (caduto).
--
--   local ferry = require "battle.ferry"
--   local f = ferry.new(world, id)              -- world: the world node; id: Caronte's robot
--   ferry.pose(f, rb, st, clock)                -- every frame, before scoria.update: the clip in st
--   ferry.update(f, rig, rb, x, y, spin, turned) -- every frame, after scoria.update:
--                         -- rig: its scoria rig; rb: the robot (sim); x, y: where it is drawn;
--                         -- spin: the world turning (the lever); turned: hazards.turned
--   ferry.event(f, e, clock)                    -- the match's events: it hits when it attacks
--   ferry.drop(f)                               -- out of the level

local game = require "sim.game"

local M = {}

-- the boat, as big as in the world (tools/grafica/caronte.py prints it)
local BOAT = { 240, 67.1 }
-- the boat under the feet: its bottom so far below them, its middle so far towards the prow
local BOAT_DOWN, BOAT_BACK = 6, 40
-- where the hull meets the water: the sea (battle/sea.lua) has its surface at map.river 88, the hull shows down to here
local WATER = 63
-- the attack: the colpo clip (battle/characters/caronte/animations.lua, colpo_remo) plays this long
local SWING = 2.45
local V = vmath.vector3()
local BIG = 4000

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
	local f = { world = world, id = id, swing_until = -1, swings = 0 }
	f.boat_clip = clip(world)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(BOAT[1], BOAT[2], 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_pivot(n, gui.PIVOT_S)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, "caronte_barca")
	gui.set_parent(n, f.boat_clip)
	f.boat = n
	return f
end

-- the clip it plays (battle/scoria.lua st.clip): nil, the usual ones
function M.pose(f, rb, st, clock)
	st.clip, st.clip_n = nil, f.swings
	if rb.ferry == 0 and ((rb.dazed or 0) > 0 or rb.dazed_now) then
		st.clip = "caduto"
	elseif clock < f.swing_until then
		st.clip = "colpo"
	elseif rb.ferry == 1 then
		st.clip = "rema"
	end
end

-- sink: how far under its level the sea still is (battle/sea.lua, rising after the map turns back);
-- sea: the sea's node, drawn over the robots: the boat goes over it, its hull on the water
function M.update(f, rig, rb, x, y, spin, turned, sink, sea)
	-- the boat in front of the devil (the hull hides the legs) and of the sea
	local over = sea or rig.root
	if f.over ~= over then
		f.over = over
		gui.move_above(f.boat_clip, over)
	end
	-- the boat: under the feet while it is aboard, else where it floats (the map turned over: the
	-- river is the other way round, the boat still on the water); no clipping while the world turns
	local still = spin == 0
	gui.set_enabled(f.boat_clip, still)
	local bx, by
	if rb.ferry == 1 then
		bx, by = x - BOAT_BACK, y - BOAT_DOWN
	else
		bx = turned and game.WORLD_W - rb.ferry_x or rb.ferry_x
		bx, by = bx - BOAT_BACK, rb.ferry_y - BOAT_DOWN
	end
	local water = WATER - (sink or 0)
	V.x, V.y, V.z = 0, water, 0
	gui.set_position(f.boat_clip, V)
	V.x, V.y, V.z = bx, by - water, 0
	gui.set_position(f.boat, V)
end

-- whoever attacks hits with the oar (the Mantice is the oar; shots too)
local SWINGS = { bellows = true, fire = true, sniper = true, grenade = true, shards = true }

function M.event(f, e, clock)
	if e.robot == f.id and SWINGS[e.type] then
		f.swing_until = clock + SWING
		f.swings = f.swings + 1
	end
end

function M.drop(f)
	gui.delete_node(f.boat_clip)
end

return M
