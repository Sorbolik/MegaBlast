-- The key of the Limbo's level 2 (sim/missions.lua, l.chiave; Codex's drawing, WB-099): it hangs
-- in the niche under the arch, swinging a little, and turns with the map at every flip (it sits
-- in the world, which game.gui_script spins). Taken, it pops and is gone. Nothing says what it is for.
--
--   local key = require "battle.key"
--   local k = key.new(world, under)          -- world: the world node; under: the node to stay behind
--   key.update(k, clock, x, y, turned)       -- every frame: x, y = missions.key(r, g) or nil once
--                                            -- taken; turned: the map upside down (hazards.turned)
--   key.hide(k)                              -- out of the match

local M = {}

-- as big as in the world (tools/grafica/leva.py prints it)
local W, H = 40, 16.9
-- the swing: how wide (degrees) and how fast; the pop when taken
local SWING, SWING_SPEED = 7, 1.6
local POP, POP_TIME = 1.7, 0.3
local V = vmath.vector3()

function M.new(world, under)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(W, H, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, "chiave")
	gui.set_parent(n, world)
	if under then gui.move_below(n, under) end
	gui.set_enabled(n, false)
	return { n = n }
end

function M.update(k, clock, x, y, turned)
	if not x then
		-- just taken: it pops and fades
		if k.shown and not k.gone then
			k.gone = true
			gui.animate(k.n, "scale", vmath.vector3(POP, POP, 1), gui.EASING_OUTQUAD, POP_TIME)
			gui.animate(k.n, "color.w", 0, gui.EASING_OUTQUAD, POP_TIME, 0, function() gui.set_enabled(k.n, false) end)
		end
		return
	end
	if k.gone then M.hide(k) end
	k.shown = true
	gui.set_enabled(k.n, true)
	V.x, V.y, V.z = x, y, 0
	gui.set_position(k.n, V)
	V.x, V.y, V.z = 0, 0, (turned and 180 or 0) + math.sin(clock * SWING_SPEED) * SWING
	gui.set_euler(k.n, V)
end

function M.hide(k)
	gui.cancel_animations(k.n, "scale")
	gui.cancel_animations(k.n, "color.w")
	gui.set_scale(k.n, vmath.vector3(1, 1, 1))
	gui.set_color(k.n, vmath.vector4(1, 1, 1, 1))
	gui.set_enabled(k.n, false)
	k.shown, k.gone = nil, nil
end

return M
