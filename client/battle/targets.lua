-- The seals of the Limbo's level 3, the seven walls (sim/missions.lua, l.bersagli): for now the
-- rune of the Lanciarune over a glow (placeholder: Codex draws the real seals, WB-103). They sit
-- in the world, which game.gui_script spins at every flip, and turn with the map; broken, each
-- one pops and is gone.
--
--   local targets = require "battle.targets"
--   local t = targets.new(world, under)          -- world: the world node; under: the node to stay behind
--   targets.update(t, clock, list, turned)       -- every frame: list = missions.targets(r, g)
--                                                -- (false once broken); turned: hazards.turned
--   targets.hide(t)                              -- out of the match

local M = {}

-- as big as the circle that breaks them (sim/missions.lua TARGET_R), the glow around it
local SIZE, GLOW = 40, 74
local TINT = vmath.vector4(1, 0.85, 0.55, 1)
local GLOW_TINT = vmath.vector4(1, 0.6, 0.25, 0.9)
-- how it breathes, and the pop when broken
local BREATH, BREATH_SPEED = 0.06, 2.2
local POP, POP_TIME = 1.8, 0.3
local V = vmath.vector3()
local ONE = vmath.vector3(1, 1, 1)

local function box(texture, image, size, tint, parent)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(size, size, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_texture(n, texture)
	gui.play_flipbook(n, image)
	gui.set_color(n, tint)
	if parent then gui.set_parent(n, parent) end
	return n
end

function M.new(world, under)
	return { world = world, under = under, seals = {} }
end

local function seal(t, i)
	local s = t.seals[i]
	if s then return s end
	local root = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(1, 1, 0))
	gui.set_adjust_mode(root, gui.ADJUST_FIT)
	gui.set_visible(root, false)
	gui.set_parent(root, t.world)
	if t.under then gui.move_below(root, t.under) end
	s = { root = root, glow = box("battaglia", "bagliore", GLOW, GLOW_TINT, root), rune = box("battaglia", "fx_runa", SIZE, TINT, root) }
	gui.set_enabled(root, false)
	t.seals[i] = s
	return s
end

function M.update(t, clock, list, turned)
	for i, o in ipairs(list) do
		local s = seal(t, i)
		if not o then
			-- just broken: it pops and fades
			if s.shown and not s.gone then
				s.gone = true
				gui.animate(s.root, "scale", vmath.vector3(POP, POP, 1), gui.EASING_OUTQUAD, POP_TIME)
				gui.animate(s.rune, "color.w", 0, gui.EASING_OUTQUAD, POP_TIME)
				gui.animate(s.glow, "color.w", 0, gui.EASING_OUTQUAD, POP_TIME, 0, function() gui.set_enabled(s.root, false) end)
			end
		else
			if s.gone then M.hide_one(s) end
			s.shown = true
			gui.set_enabled(s.root, true)
			V.x, V.y, V.z = o.x, o.y, 0
			gui.set_position(s.root, V)
			local b = 1 + math.sin(clock * BREATH_SPEED + i) * BREATH
			V.x, V.y, V.z = b, b, 1
			gui.set_scale(s.glow, V)
			V.x, V.y, V.z = 0, 0, turned and 180 or 0
			gui.set_euler(s.root, V)
		end
	end
end

function M.hide_one(s)
	gui.cancel_animations(s.root, "scale")
	gui.cancel_animations(s.rune, "color.w")
	gui.cancel_animations(s.glow, "color.w")
	gui.set_scale(s.root, ONE)
	gui.set_color(s.rune, TINT)
	gui.set_color(s.glow, GLOW_TINT)
	gui.set_enabled(s.root, false)
	s.shown, s.gone = nil, nil
end

function M.hide(t)
	for _, s in ipairs(t.seals) do M.hide_one(s) end
end

return M
