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
-- the capsule's straight sides (nothing when the body is as tall as it is wide)
local SIDE = game.BODY_TOP - game.BODY_R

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

local function side(x, parent)
	local n = gui.new_box_node(vmath.vector3(x, (game.BODY_R + game.BODY_TOP) / 2, 0), vmath.vector3(LINE, SIDE, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_color(n, BODY)
	gui.set_parent(n, parent)
	return n
end

-- o.roots: the nodes to put in the world
function M.new()
	local o = { roots = {} }
	for i = 1, game.MAX_PLAYERS do
		-- the root at the centre of the feet, like the simulation's measures
		local root = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
		gui.set_adjust_mode(root, gui.ADJUST_FIT)
		pos(ring(game.HEAD_R * 2, HEAD, root), 0, game.HEAD_Y)
		-- the capsule: half a ring above, half below, the sides between them
		local top, bottom = ring(game.BODY_R * 2, BODY, root), ring(game.BODY_R * 2, BODY, root)
		pos(top, 0, game.BODY_TOP)
		gui.set_fill_angle(top, 180)
		pos(bottom, 0, game.BODY_R)
		gui.set_fill_angle(bottom, -180)
		if SIDE > 0 then
			side(-game.BODY_R + LINE / 2, root)
			side(game.BODY_R - LINE / 2, root)
		end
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
		if show then pos(root, rb.x, rb.y) end
	end
end

return M
