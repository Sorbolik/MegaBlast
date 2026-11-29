-- The seals of the Limbo's level 3, the seven walls (sim/missions.lua, l.bersagli; Codex's drawing,
-- WB-103, cut by tools/grafica/sigilli.py). They sit in the world, which game.gui_script spins at
-- every flip, and turn with the map. Broken, the seal splits: its two halves fly apart spinning,
-- fall and fade (the burst around it is game.gui_script's RM.seal).
--
--   local targets = require "battle.targets"
--   local t = targets.new(world, under)          -- world: the world node; under: the node to stay behind
--   targets.update(t, clock, list, turned)       -- every frame: list = missions.targets(r, g)
--                                                -- (false once broken); turned: hazards.turned
--   targets.hide(t)                              -- out of the match

local M = {}

-- as big as in the world (tools/grafica/sigilli.py prints it): the seal and its halves
local W, H = 44, 47.4
local HALF_L, HALF_R = { 29.6, 47.3 }, { 27.2, 47.3 }
-- how it breathes (a little, it's alive)
local BREATH, BREATH_SPEED = 0.03, 2.2
-- the split: how far the halves fly, how far they fall, how much they spin, in how long
local FLY_X, FALL_Y, SPIN, SPLIT_TIME = 46, 70, 55, 0.7
local V = vmath.vector3()
local ONE = vmath.vector3(1, 1, 1)
local WHITE = vmath.vector4(1, 1, 1, 1)

local function box(image, w, h, parent)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(w, h, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, image)
	if parent then gui.set_parent(n, parent) end
	return n
end

function M.new(world, under)
	return { world = world, under = under, seals = {} }
end

-- where a half rests on the whole seal (its outer edge on the seal's)
local function rest(s, side)
	local w = side < 0 and HALF_L[1] or HALF_R[1]
	V.x, V.y, V.z = side * (W - w) / 2, 0, 0
	gui.set_position(side < 0 and s.left or s.right, V)
	V.x, V.y, V.z = 0, 0, 0
	gui.set_euler(side < 0 and s.left or s.right, V)
end

local function seal(t, i)
	local s = t.seals[i]
	if s then return s end
	local root = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(1, 1, 0))
	gui.set_adjust_mode(root, gui.ADJUST_FIT)
	gui.set_visible(root, false)
	gui.set_parent(root, t.world)
	if t.under then gui.move_below(root, t.under) end
	s = { root = root, whole = box("sigillo", W, H, root),
		left = box("sigillo_sx", HALF_L[1], HALF_L[2], root), right = box("sigillo_dx", HALF_R[1], HALF_R[2], root) }
	gui.set_enabled(s.left, false)
	gui.set_enabled(s.right, false)
	gui.set_enabled(root, false)
	t.seals[i] = s
	return s
end

-- the halves fly apart, spinning, fall and fade; turned: the root is upside down, so "down" is +y
local function split(s, turned)
	gui.set_enabled(s.whole, false)
	local down = turned and 1 or -1
	for _, side in ipairs({ -1, 1 }) do
		local n = side < 0 and s.left or s.right
		rest(s, side)
		gui.set_color(n, WHITE)
		gui.set_enabled(n, true)
		local p = gui.get_position(n)
		gui.animate(n, "position.x", p.x + side * FLY_X, gui.EASING_OUTQUAD, SPLIT_TIME)
		gui.animate(n, "position.y", down * FALL_Y, gui.EASING_INQUAD, SPLIT_TIME)
		gui.animate(n, "euler.z", side * SPIN * (turned and -1 or 1), gui.EASING_OUTQUAD, SPLIT_TIME)
		gui.animate(n, "color.w", 0, gui.EASING_INQUAD, SPLIT_TIME)
	end
	gui.animate(s.root, "color.w", 1, gui.EASING_LINEAR, SPLIT_TIME, 0, function() gui.set_enabled(s.root, false) end)
end

function M.update(t, clock, list, turned)
	for i, o in ipairs(list) do
		local s = seal(t, i)
		if not o then
			if s.shown and not s.gone then
				s.gone = true
				split(s, turned)
			end
		else
			if s.gone then M.hide_one(s) end
			s.shown = true
			gui.set_enabled(s.root, true)
			V.x, V.y, V.z = o.x, o.y, 0
			gui.set_position(s.root, V)
			local b = 1 + math.sin(clock * BREATH_SPEED + i) * BREATH
			V.x, V.y, V.z = b, b, 1
			gui.set_scale(s.whole, V)
			V.x, V.y, V.z = 0, 0, turned and 180 or 0
			gui.set_euler(s.root, V)
		end
	end
end

function M.hide_one(s)
	for _, n in ipairs({ s.left, s.right }) do
		gui.cancel_animations(n)
		gui.set_color(n, WHITE)
		gui.set_enabled(n, false)
	end
	gui.cancel_animations(s.root)
	gui.set_scale(s.whole, ONE)
	gui.set_enabled(s.whole, true)
	gui.set_enabled(s.root, false)
	s.shown, s.gone = nil, nil
end

function M.hide(t)
	for _, s in ipairs(t.seals) do M.hide_one(s) end
end

return M
