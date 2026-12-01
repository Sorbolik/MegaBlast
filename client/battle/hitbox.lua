-- Where the robots get hit, drawn over them (sim/body.lua, sim/game.lua
-- hurt_near): the head's circle and the body's capsule. A test view to tune
-- them (Sergio, 30 Nov 2026): IMPOSTAZIONI, HITBOX, or in the simulator
-- "imposta prova_hitbox si" (scenario hitbox.txt).
local game = require "sim.game"
local ui = require "ui.ui"

local M = {}

local HEAD = vmath.vector4(1, 0.36, 0.2, 0.95)
local BODY = vmath.vector4(0.3, 0.85, 0.95, 0.95)
local LINE = 1.6
local P = vmath.vector3()
local function pos(n, x, y)
	P.x, P.y = x, y
	gui.set_position(n, P)
end

local function ring(d, color, parent)
	local n = ui.ring_node(0, 0, d, LINE, color, parent)
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	return n
end

local function side(x, y, h, parent)
	local n = gui.new_box_node(vmath.vector3(x, y, 0), vmath.vector3(LINE, h, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_color(n, BODY)
	gui.set_parent(n, parent)
	return n
end

-- the shapes of a robot (its own if it has them: Caronte, sim/game.lua own_hit), in a node of
-- their own under root
local function shapes(root, hr, hy, br, bt)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_parent(n, root)
	pos(ring(hr * 2, HEAD, n), 0, hy)
	-- the capsule: half a ring above, half below, the sides between them
	local top, bottom = ring(br * 2, BODY, n), ring(br * 2, BODY, n)
	pos(top, 0, bt)
	gui.set_fill_angle(top, 180)
	pos(bottom, 0, br)
	gui.set_fill_angle(bottom, -180)
	if bt > br then
		side(-br + LINE / 2, (br + bt) / 2, bt - br, n)
		side(br - LINE / 2, (br + bt) / 2, bt - br, n)
	end
	return n
end

-- o.roots: the nodes to put in the world
function M.new()
	local o = { roots = {}, shape = {}, key = {} }
	for i = 1, game.MAX_PLAYERS do
		-- the root at the centre of the feet, like the simulation's measures
		local root = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
		gui.set_adjust_mode(root, gui.ADJUST_FIT)
		gui.set_enabled(root, false)
		o.roots[i] = root
	end
	return o
end

-- on: the view is switched on; every living robot of g gets its shapes
function M.update(o, g, on)
	for i, root in ipairs(o.roots) do
		local rb = g.robots[i]
		local show = on and rb ~= nil and not rb.dead
		gui.set_enabled(root, show)
		if show then
			local hr, hy = rb.head_r or game.HEAD_R, rb.head_y or game.HEAD_Y
			local br, bt = rb.body_r or game.BODY_R, rb.body_top or game.BODY_TOP
			local key = hr + hy * 1e3 + br * 1e6 + bt * 1e9
			if o.key[i] ~= key then
				if o.shape[i] then gui.delete_node(o.shape[i]) end
				o.shape[i], o.key[i] = shapes(root, hr, hy, br, bt), key
			end
			pos(root, rb.x, rb.y)
		end
	end
end

return M
