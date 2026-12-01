-- Caronte on its boat (the Limbo's keeper; sim/ferry.lua has the rules): the character cut in
-- pieces (WB-113, battle/characters/caronte, twice the devil), its oar in hand and its boat in the
-- river (WB-106). Here the boat, which of its clips it plays (on the boat it rows, rema; when it
-- swings the oar it stretches it and strikes four times, colpo, on the beats of sim/ferry.lua) and
-- the oar drawn again in front of the boat (Sergio, 1 Dec: «il remo deve essere avanti alla barca
-- nell'asse z»). The map upside down the boat has gone with the sea (battle/sea.lua): it isn't
-- drawn, and comes back rising with it.
--
--   local ferry = require "battle.ferry"
--   local f = ferry.new(world, id)              -- world: the world node; id: Caronte's robot
--   ferry.pose(f, rb, st, clock)                -- every frame, before scoria.update: the clip in st
--   ferry.update(f, rig, rb, x, y, spin, turned, sink, sea) -- every frame, after scoria.update:
--                         -- rig: its scoria rig; rb: the robot (sim); x, y: where it is drawn;
--                         -- spin: the world turning (the lever); turned: hazards.turned;
--                         -- sink, sea: how far under its level the sea is, the sea's node
--   ferry.event(f, e, clock)                    -- the match's events: the oar's swing
--   ferry.drop(f)                               -- out of the level

local game = require "sim.game"
local scoria = require "battle.scoria"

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

-- an invisible point in the world (to read where the world is on the screen)
local function probe(world, x)
	local n = gui.new_box_node(vmath.vector3(x, 0, 0), vmath.vector3(0, 0, 0))
	gui.set_parent(n, world)
	gui.set_visible(n, false)
	return n
end

function M.new(world, id)
	local f = { world = world, id = id, swing_until = -1, swings = 0, w0 = probe(world, 0), w1 = probe(world, 1000) }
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
-- the colpo clip brings the oar down at STRIKE (its arma track at the strikes) from REMO, its angle
-- at rest (battle/scoria.lua ARMI): turned so that it comes down where the oar strikes
local REMO, STRIKE = 1.45, -1.65
function M.pose(f, rb, st, clock)
	st.clip, st.clip_n, st.weapon_turn = nil, f.swings, nil
	if clock < f.swing_until then
		local a = rb.facing == -1 and math.pi - f.angle or f.angle
		a = (a + math.pi) % (2 * math.pi) - math.pi
		st.weapon_turn = a - (REMO + STRIKE)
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
	gui.set_enabled(f.boat_clip, still and rb.ferry == 1)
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
	M.oar(f, rig, still and rb.ferry == 1)
end

-- the oar again, above the boat: where the rig has it (its ends on the screen, brought back into
-- the world), the rig's own hidden; front: on the boat with the world still, else the rig's
local function copy(f, src)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(1, 1, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_texture(n, gui.get_texture(src))
	gui.set_material(n, gui.get_material(src))
	gui.play_flipbook(n, gui.get_flipbook(src))
	gui.set_parent(n, f.world)
	return n
end

local A, B, E, SIZE, EULER, SCALE = vmath.vector3(), vmath.vector3(), vmath.vector3(), vmath.vector3(0, 0, 0),
	vmath.vector3(0, 0, 0), vmath.vector3(1, 1, 1)
function M.oar(f, rig, front)
	local p0, p1, pe, img, tint = scoria.weapon_ends(rig, "remo", front)
	local on = front and p0 ~= nil
	if on and not f.oar_img then
		f.oar_img = copy(f, img)
		f.oar_tint = tint and copy(f, tint)
	end
	if f.oar_img and f.oar_on ~= on then
		f.oar_on = on
		gui.set_enabled(f.oar_img, on)
		if f.oar_tint then gui.set_enabled(f.oar_tint, on) end
	end
	if not on then return end
	-- the world on the screen: its origin and its x axis (1000 world units), no turn (front only
	-- with the world still)
	local o, x = gui.get_screen_position(f.w0), gui.get_screen_position(f.w1)
	local k = (x.x - o.x) / 1000
	A.x, A.y = (p0.x - o.x) / k, (p0.y - o.y) / k
	B.x, B.y = (p1.x - o.x) / k, (p1.y - o.y) / k
	E.x, E.y = (pe.x - o.x) / k, (pe.y - o.y) / k
	local dx, dy = B.x - A.x, B.y - A.y
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 1 then return end
	-- its thickness: twice the edge's distance from the axis; on the other side, it is mirrored
	local mx, my = (A.x + B.x) / 2, (A.y + B.y) / 2
	local side = dx * (E.y - my) - dy * (E.x - mx)
	V.x, V.y, V.z = mx, my, 0
	SIZE.x, SIZE.y = len, 2 * math.abs(side) / len
	EULER.z = math.deg(math.atan2(dy, dx))
	SCALE.y = side < 0 and -1 or 1
	gui.set_position(f.oar_img, V)
	gui.set_size(f.oar_img, SIZE)
	gui.set_euler(f.oar_img, EULER)
	gui.set_scale(f.oar_img, SCALE)
	if f.oar_tint then
		gui.set_position(f.oar_tint, V)
		gui.set_size(f.oar_tint, SIZE)
		gui.set_euler(f.oar_tint, EULER)
		gui.set_scale(f.oar_tint, SCALE)
	end
	gui.set_color(f.oar_img, gui.get_color(img))
	if f.oar_tint then gui.set_color(f.oar_tint, gui.get_color(tint)) end
	-- above the boat
	if f.oar_over ~= f.boat_clip then
		f.oar_over = f.boat_clip
		gui.move_above(f.oar_img, f.boat_clip)
		if f.oar_tint then gui.move_above(f.oar_tint, f.oar_img) end
	end
end

-- the oar's swing (sim/ferry.lua): the colpo clip, as long as its four strikes
function M.event(f, e, clock)
	if e.robot == f.id and e.type == "oar" then
		-- the splashes: the oar comes down on the water (sim/ferry.lua)
		f.swing_until, f.angle = clock + SWING, e.water or e.angle
		f.swings = f.swings + 1
	end
end

function M.drop(f)
	gui.delete_node(f.boat_clip)
	gui.delete_node(f.w0)
	gui.delete_node(f.w1)
	if f.oar_img then gui.delete_node(f.oar_img) end
	if f.oar_tint then gui.delete_node(f.oar_tint) end
end

return M
