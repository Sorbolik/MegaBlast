-- The key of the Limbo's level 2 (sim/missions.lua, l.chiave; Codex's drawing, WB-099): it hangs
-- in the niche under the arch, swinging a little, and turns with the map at every flip (it sits
-- in the world, which game.gui_script spins). Taken, it pops, then flies in an arc up to the HUD
-- and stays under the level's goal until the end (Sergio, 2 Dec, proposal 3B): you know you have
-- it. Nothing says what it is for.
--
--   local key = require "battle.key"
--   local k = key.new(world, under, goal)    -- world: the world node; under: the node to stay behind;
--                                            -- goal: the HUD's goal node (battle/score.lua), where it lands
--   key.update(k, clock, x, y, turned)       -- every frame: x, y = missions.key(r, g) or nil once
--                                            -- taken; turned: the map upside down (hazards.turned)
--   key.hide(k)                              -- out of the match

local M = {}

-- as big as in the world (tools/grafica/chiave.py prints it)
local W, H = 40, 16.9
-- the swing: how wide (degrees) and how fast; the pop when taken
local SWING, SWING_SPEED = 7, 1.6
local POP, POP_TIME = 1.7, 0.3
-- the flight to the HUD: after the pop, how long, how high the arc goes (pixels over the
-- straight line), and where it lands under the goal's text (its left end), how big
local FLY_TIME, ARC = 0.55, 140
local LAND = vmath.vector3(28, -34, 0)
local HUD_W = 46
local V = vmath.vector3()

local function key_node(w, parent)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(w, w * H / W, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, "chiave")
	gui.set_parent(n, parent)
	gui.set_enabled(n, false)
	return n
end

function M.new(world, under, goal)
	local n = key_node(W, world)
	if under then gui.move_below(n, under) end
	-- its copy in the HUD, under the goal
	local hud = goal and key_node(HUD_W, goal)
	return { n = n, hud = hud }
end

-- taken: from where the key is on the screen, an arc up to its place under the goal; it lands
-- with a bounce
local function fly(k)
	local h = k.hud
	if not h then return end
	gui.set_enabled(h, true)
	gui.set_screen_position(h, gui.get_screen_position(k.n))
	local from = gui.get_position(h)
	gui.set_scale(h, vmath.vector3(1.4, 1.4, 1))
	gui.set_color(h, vmath.vector4(1, 1, 1, 0))
	gui.animate(h, "color.w", 1, gui.EASING_OUTQUAD, 0.12, POP_TIME * 0.5)
	-- (x straight, y over an arc: two halves)
	gui.animate(h, "position.x", LAND.x, gui.EASING_INOUTSINE, FLY_TIME, POP_TIME * 0.5)
	local top = math.max(from.y, LAND.y) + ARC
	gui.animate(h, "position.y", top, gui.EASING_OUTSINE, FLY_TIME / 2, POP_TIME * 0.5, function()
		gui.animate(h, "position.y", LAND.y, gui.EASING_INSINE, FLY_TIME / 2, 0, function()
			gui.set_scale(h, vmath.vector3(1.3, 0.8, 1))
			gui.animate(h, "scale", vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.25)
		end)
	end)
	gui.animate(h, "scale", vmath.vector3(1, 1, 1), gui.EASING_INOUTSINE, FLY_TIME, POP_TIME * 0.5)
	gui.animate(h, "euler.z", 360, gui.EASING_OUTSINE, FLY_TIME, POP_TIME * 0.5)
end

function M.update(k, clock, x, y, turned)
	if not x then
		-- just taken: it pops and fades
		if k.shown and not k.gone then
			k.gone = true
			fly(k)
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
	if k.hud then
		for _, prop in ipairs({ "position.x", "position.y", "scale", "color.w", "euler.z" }) do gui.cancel_animations(k.hud, prop) end
		gui.set_euler(k.hud, vmath.vector3(0, 0, 0))
		gui.set_enabled(k.hud, false)
	end
	gui.cancel_animations(k.n, "scale")
	gui.cancel_animations(k.n, "color.w")
	gui.set_scale(k.n, vmath.vector3(1, 1, 1))
	gui.set_color(k.n, vmath.vector4(1, 1, 1, 1))
	gui.set_enabled(k.n, false)
	k.shown, k.gone = nil, nil
end

return M
