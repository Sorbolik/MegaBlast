-- The SIGILLI tab of the ZAINO: the block between the apprentice and the stats, and the
-- lines at the bottom. "Lo specchio" (Sergio, 2 Dec, proposal
-- https://claude.ai/artifact/R19vRkB9GhoUmgnNZM4HYC): one path at a time, its name among
-- the three as words up top (a tap, or a swipe across the page, opens another); under
-- them − the points + with the thin bar of the path; then the spine of its five steps,
-- each step's number in the middle and its two powers left and right, as words: the
-- chosen one incandescent, the other cold, the closed ones faint. His rules for the
-- page: no card in a card, no card as a button, no roads, no orange rounds, touch first
-- but working everywhere (mouse, controller), as minimal as it gets. Holding − or +
-- moves the points by itself, faster and faster.

local kit = require "ui.kit"
local audio = require "ui.audio"
local skills = require "sim.skills"
local T = require("lang.text").backpack

local M = {}

local KC = kit.C
-- the paths' colors (Figma: movement ice, defense mint, arsenal ember)
local PATH_COLOR = { wings = KC.STEEL, armor = KC.MINT, forge = KC.HOT_BOTTOM }
-- holding − or +: the first repeat after HOLD_WAIT seconds, then every HOLD_STEP, each
-- one HOLD_FASTER times the one before, never under HOLD_MIN (about 20 points a second)
local HOLD_WAIT, HOLD_STEP, HOLD_FASTER, HOLD_MIN = 0.4, 0.16, 0.82, 0.05
-- a swipe: across at least this part of the window's width, and mostly sideways
local SWIPE = 0.07
local TOUCH = hash("touch")

-- "+4.8%": what n points of a path give (the end of its description)
local function gain(path, n)
	local tail = path.per_point_desc:match("(%S*%%s%S*)$") or "+%s"
	local v = string.format("%.1f", n * path.shown):gsub("%.0$", "")
	return tail:format(v)
end

-- the stats a path's points give, without the number: "salto e corsa"
local function stat_words(path)
	return (path.per_point_desc:gsub("%s*%S*%%s%S*$", ""))
end

-- a text never wider than max (a long one shrinks)
local function fit(n, max)
	local nw = kit.width(n)
	if nw > max then gui.set_scale(n, gui.get_scale(n) * (max / nw)) end
	return n
end

-- the − or + (segno_meno / segno_piu: the iron of the X that closes, no round around
-- it), d tall, its zone a thumb wide; pressed it goes down onto its shadow, off it fades
local function plus_minus(s, g, which, path, cx, cy, d, on)
	local name = which == "piu" and "segno_piu" or "segno_meno"
	local n = kit.piece(g, name, cx, cy, d)
	if not on then gui.set_color(n, vmath.vector4(1, 1, 1, 0.25)) end
	local z = kit.zone(g, s.buttons, cx - 36, cy - 36, 72, 72, which .. ":" .. path.id)
	z.spento = not on or nil
	z.on_press = function(down) gui.play_flipbook(n, down and name .. "_premuto" or name) end
end

-- a power's name as a word at the baseline base, x by anchor ("start", "middle", "end"):
-- state "on" incandescent (the open tab's gold over its ember), "cold", "ask" (a step to
-- choose: both bright), "dim" (closed)
local function word(g, t, x, base, size, anchor, state, max)
	local n = kit.text(g, t, 0, base, size, KC.SAND, "middle", 1)
	local w = math.min(kit.width(n), max)
	gui.delete_node(n)
	local mid = anchor == "end" and x - w / 2 or anchor == "start" and x + w / 2 or x
	if state == "on" then
		n = kit.hot_word(g, t, mid, base, true, size, size)
	else
		local c = state == "cold" and kit.TAB_COLD or state == "ask" and KC.SAND or kit.with_alpha(KC.MUTE, 0.55)
		n = kit.text(g, t, mid, base, size, c, "middle", 1)
	end
	fit(n, max)
end

-- the state of a power of a step
local function power_state(got, pick, which)
	if not got then return "dim" end
	if not pick then return "ask" end
	return pick == which and "on" or "cold"
end

-- the free points at (x, base): the label, a flame each (none left: the grey flame), how many used
local function free_points(g, x, base, free, spent, pts)
	local title = kit.text(g, T.free, x, base, 22, KC.HOT, "start", 1)
	local fx = x + kit.width(title) + 12
	for i = 1, math.min(free, 8) do kit.piece(g, "punto_libero", fx + (i - 1) * 26 + 11, base - 9, 28) end
	if free > 8 then kit.text(g, "+" .. (free - 8), fx + 8 * 26 + 4, base, 20, KC.HOT, "start") end
	if free == 0 then kit.piece(g, "punto_speso", fx + 11, base - 9, 28) end
	kit.text(g, T.used:format(spent, pts), fx + math.max(1, math.min(free, 8)) * 26 + (free > 8 and 40 or 10), base - 1, 18, KC.MUTE, "start")
end

-- the path open now
local function open_path(s, t)
	return s.path or skills.to_choose(t) or skills.PATHS[1].id
end

-- The block: x0 its left, bw its width, in g (the left edge's coordinates); t the
-- Sigilli being changed, pts the player's points
function M.draw(s, g, x0, bw, t, pts)
	local open = open_path(s, t)
	local path = skills.BY_ID[open]
	local v = skills.spent(t, open)
	local color = PATH_COLOR[open]
	local cx = x0 + bw / 2
	free_points(g, x0 + 20, 120, pts - skills.spent(t), skills.spent(t), pts)
	-- the paths as words; under each its points (red: a step of it to choose)
	local col = bw / 3
	local ask = skills.to_choose(t)
	for i, p in ipairs(skills.PATHS) do
		local mid = x0 + (i - 0.5) * col
		local on = p.id == open
		kit.hot_word(g, p.name, mid, 176, on, 30, 22)
		kit.text(g, T.of:format(skills.spent(t, p.id), skills.PATH_MAX), mid, 202, 17, ask == p.id and KC.RED or on and KC.SAND or KC.MUTE, "middle")
		kit.zone(g, s.buttons, mid - col / 2, 140, col, 72, "via:" .. p.id)
	end
	-- − the points +, the bar between them
	plus_minus(s, g, "meno", path, x0 + 44, 262, 52, skills.can_remove(t, open))
	plus_minus(s, g, "piu", path, x0 + bw - 44, 262, 52, skills.can_add(t, open, pts))
	local bx, bxe = x0 + 96, x0 + bw - 96
	kit.text(g, tostring(v), cx, 262, 40, KC.SAND, "middle")
	kit.bar(g, bx, 276, bxe - bx, 12, v / skills.PATH_MAX, color)
	fit(kit.text(g, kit.upper(stat_words(path) .. " · " .. T.each_point:format(gain(path, 1)) .. " · " .. T.now:format(gain(path, v))),
		cx, 318, 17, KC.MUTE, "middle", 0.5), bxe - bx)
	-- the spine: each step's number in the middle (red: to choose), its two powers left
	-- and right; a tap on a power of a reached step picks it
	local half = bw / 2 - 52
	for k = 1, skills.STEPS do
		local y = 352 + (k - 1) * 48
		local got = v >= k * skills.STEP
		local pick = skills.pick(t, open, k)
		kit.text(g, tostring(k * skills.STEP), cx, y + 30, 20, got and (pick and KC.HOT_TOP or KC.RED) or kit.with_alpha(KC.MUTE, 0.6), "middle")
		if k < skills.STEPS then kit.line(g, cx, y + 38, cx, y + 54, 2, kit.with_alpha(got and color or KC.LINE, 0.7)) end
		for which = 1, 2 do
			local st = power_state(got, pick, which)
			local x = which == 1 and cx - 36 or cx + 36
			word(g, kit.upper(path.steps[k][which].name), x, y + 30, st == "on" and 21 or 19, which == 1 and "end" or "start", st, half - 20)
			if got then
				kit.zone(g, s.buttons, which == 1 and x0 or cx + 18, y + 2, half + 34, 46, "potere:" .. open .. ":" .. k .. ":" .. which)
			end
		end
	end
end

-- The lines at the bottom (g: the bottom left): the power you touched (or the first to
-- choose) and the other one
function M.foot(s, g, t)
	local fp, fk, fw = s.focus and s.focus[1], s.focus and s.focus[2], s.focus and s.focus[3]
	if not fp then fp, fk = skills.to_choose(t) end
	local fpath = fp and skills.BY_ID[fp]
	local room = 800
	if not fpath then
		kit.foot_text(g, kit.upper(T.pick_hint), 140, 674, 19, KC.MUTE, room, 0.5)
		return
	end
	local pick = fw or skills.pick(t, fp, fk)
	local two = fpath.steps[fk]
	local step = kit.upper(T.step:format(fpath.name, fk * skills.STEP))
	if pick then
		local other = two[3 - pick]
		-- (in the queue the lines go on two, left of the pill: all a little higher)
		local q = kit.in_queue and -10 or 0
		kit.text(g, kit.upper(two[pick].name), 140, 648 + q, 26, KC.SAND)
		local lines = kit.foot_text(g, step .. " · " .. kit.upper(two[pick].desc), 140, 676 + q, 18, KC.HOT_TOP, room, 0.5)
		kit.foot_text(g, kit.upper(T.other:format(other.name, other.desc)), 140, (#lines > 1 and 712 or 700) + q, 17, KC.MUTE, room, 0.5)
	else
		kit.foot_text(g, step .. " · " .. kit.upper(T.to_choose), 140, 650, 22, KC.HOT_TOP, room)
		kit.foot_text(g, kit.upper(two[1].name .. " · " .. two[1].desc), 140, 678, 17, KC.MUTE, room, 0.5)
		kit.foot_text(g, kit.upper(two[2].name .. " · " .. two[2].desc), 140, 702, 17, KC.MUTE, room, 0.5)
	end
end

-- The finger (or the mouse) before the buttons see it: a swipe sideways opens the path
-- next to the open one (returns its "via:" command); a − or + held long enough to repeat
-- adds nothing more when let go. Returns a command, true (eaten), or nil
function M.input(s, t, action_id, action)
	if action_id ~= TOUCH then return nil end
	local held = s.buttons.held_down
	if action.pressed then
		s.swipe = { x = action.x, y = action.y }
		s.hold = nil
	elseif action.released then
		local sw, hold = s.swipe, s.hold
		s.swipe, s.hold = nil, nil
		if hold and hold.fired then
			-- (the points already moved while held: the release adds nothing)
			s.buttons.held_down = nil
			if held and held.on_press then held.on_press(false) end
			return true
		end
		local w = window.get_size()
		local dx, dy = sw and action.x - sw.x or 0, sw and action.y - sw.y or 0
		if math.abs(dx) > w * SWIPE and math.abs(dx) > 2 * math.abs(dy) then
			s.buttons.held_down = nil
			local open = open_path(s, t)
			for i, p in ipairs(skills.PATHS) do
				local to = skills.PATHS[i + (dx < 0 and 1 or -1)]
				if p.id == open then return to and "via:" .. to.id or true end
			end
		end
	end
	return nil
end

-- Every frame: a − or + held repeats its command (run(cmd) does it and makes the screen
-- again), faster and faster; the new button under the finger stays held
function M.update(s, dt, run)
	local held = s.buttons and s.buttons.held_down
	local cmd = held and held.ui_action
	if not (cmd and (cmd:find("^piu:") or cmd:find("^meno:"))) then
		s.hold = nil
		return
	end
	local h = s.hold
	if not h or h.cmd ~= cmd then
		h = { cmd = cmd, t = 0, at = HOLD_WAIT, step = HOLD_STEP }
		s.hold = h
	end
	h.t = h.t + dt
	if h.t < h.at then return end
	h.fired = true
	h.at = h.at + h.step
	h.step = math.max(HOLD_MIN, h.step * HOLD_FASTER)
	run(cmd)
	-- a tick at each repeat: higher for +, lower for −
	audio.play("sigilli_tic", { speed = cmd:find("^piu:") and 1.15 or 0.85 })
	-- the screen was made again: hold the same button
	for _, b in ipairs(s.buttons) do
		if b.ui_action == cmd then
			s.buttons.held_down = b
			if b.on_press then b.on_press(true) end
			break
		end
	end
end

return M
