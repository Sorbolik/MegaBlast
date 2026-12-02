-- Match-start draft (the rules are in sim/draft.lua; Sergio, 30 Oct): one
-- primary and one secondary. The others' picks are hidden and duplicates are
-- fine. Both lists are on one page (Sergio, 2 Dec, proposal B): the primaries
-- on the left, the secondaries on the right, a row per weapon with its picture,
-- its name and its effect; a tap picks it (the name lights up, like the
-- choices of the menus: a card is never a button) and another tap changes it,
-- until PRONTO. Under them what everyone always has: Lanciarune, Lama and
-- Rampino or Giano (one of the two per turn). Holding a weapon down opens its
-- card (battle/card.lua), the same as for crates; a tap closes it. With the
-- controller the d-pad moves the light over weapons and buttons, A picks, Y
-- opens the card and Start the wheel (ui.touch, ui/controller.lua).
-- PRONTO confirms the picks (Sergio, 16 Nov; sim/draft.lua): on the same phone
-- there is no time, each player picks and presses PRONTO in turn, and after
-- the last one the match starts (against the bots, after yours). Online only
-- whoever plays on this phone picks: picks and PRONTO go to the server
-- (docs/server.md), the others see who is ready, a different pick takes it
-- away, and the match starts when everyone is ready or the server's time runs
-- out. The campaign's first draft (guided) explains more and ends with GIOCA.
-- The wheel at the top left opens ESCI. The faces at the top are the
-- lineup's strip (menu/lineup.lua). The view is rebuilt at every pick (few
-- nodes, rare).
--
--   local scelta = require "menu.pick"
--   local s = scelta.new(icons, nomi, effects, commands) -- icons (weapons atlas), names and a line on each weapon's effect;
--                                                  -- commands(): "telefono", "computer" or "controller" (for the card)
--   scelta.show(s, d, player_names, colori, guidata) -- on the same phone: d = draft.new(...)
--   scelta.backdrop(s, name)                       -- the flat backdrop of these teams (menu/lineup.lua backdrop)
--   local players = scelta.update(s, dt)           -- the players for game.new, once everyone is ready (online nil)
--   scelta.ready(s)                                -- { [robot] = true } who has pressed PRONTO (nil: no draft)
--   scelta.on_input(s, action_id, action)          -- "esci" if ESCI is tapped
--   scelta.online(s, m, nomi, colori, send)        -- online, at every draft message from the server;
--                                                  -- send(msg) sends the picks
--   scelta.hide(s)
--   scelta.when_closing(s, fn)                     -- fn() when the draft closes
--   scelta.scene_back(s)                           -- the backdrop again, after a screen over the draft took it

local config = require "sim.config"
local draft = require "sim.draft"
local game = require "sim.game"
local ui = require "ui.ui"
local controller = require "ui.controller"
local screen = require "ui.screen"
local card = require "battle.card"
local kit = require "ui.kit"
local scoria = require "battle.scoria"
local T = require("lang.text").pick
local common = require("lang.text").common

local M = {}

local W, H = 1280, 720
local KC = kit.C
local NAME_STEP = T.step_names
local VEIL = vmath.vector4(KC.INK.x, KC.INK.y, KC.INK.z, 0.9)
local TOUCH = hash("touch")
-- how long to hold a card to open its card
local HOLD = 0.45
-- the two lists: where each starts, its width; a row per weapon
local COLS = { 300, 790 }
local COL_W, ROW_Y, ROW_H = 450, 146, 96
local ICON_D = 66
-- what everyone has, always: the base primary, the blade, and the grapple or
-- the Giano (one tool per turn: sim/game.lua use_tool)
local EVERYONE = { "missile", "sword" }
local TOOLS = { "hook", "janus" }
local ALWAYS_Y = 458

local function vec(x, y) return vmath.vector3(x, y, 0) end
local function with_alpha(c, a) return vmath.vector4(c.x, c.y, c.z, a) end

local function gui_node(x, y, w, h, color, parent)
	local n = gui.new_box_node(vec(x, y), vec(w, h))
	gui.set_color(n, color)
	if parent then gui.set_parent(n, parent) end
	return n
end

-- a weapon's picture, d wide, centered at (x, y) of the group
local function icon(s, g, w, x, y, d)
	local n = gui_node(x - g.ox, g.oy - y, d, d, vmath.vector4(1, 1, 1, 1), g.node)
	gui.set_texture(n, "armi")
	gui.play_flipbook(n, s.icons[w])
	return n
end

-- a text that never gets wider than `wide`
local function fit(n, wide)
	local w = kit.width(n)
	if w > wide then
		local sc = gui.get_scale(n)
		gui.set_scale(n, vec(sc.x * wide / w, sc.y * wide / w))
	end
	return n
end

-- a text that wraps within `wide`, from its top left corner
local function wrapped(g, t, x, y, size, color, wide)
	local n = kit.text(g, t, x, y, size, color)
	gui.set_pivot(n, gui.PIVOT_NW)
	gui.set_line_break(n, true)
	gui.set_size(n, vmath.vector3(wide / gui.get_scale(n).x, 200, 0))
	return n
end

function M.new(icons, name_list, effects, commands)
	local s = { icons = icons, nomi = name_list, effects = effects, commands = commands, card_list = {} }
	-- what the controller light goes on: cards, picks made and buttons
	s.luce = {}
	-- a dark sheet, the backdrop on it (while the draft is open) and then the rest
	s.veil = gui_node(W / 2, H / 2, W * screen.FULL, H * screen.FULL, VEIL)
	s.root = gui_node(W / 2, H / 2, 0, 0, VEIL)
	gui.set_visible(s.root, false)
	gui.set_adjust_mode(s.root, gui.ADJUST_FIT)
	s.g = { node = s.root, ox = W / 2, oy = H / 2 }
	-- what sticks to the real edges: the name, the plate that says what to do, PRONTO
	s.tl = kit.anchor(0, 0, gui.ANCHOR_LEFT, gui.ANCHOR_TOP)
	s.low = kit.anchor(0, 720, gui.ANCHOR_LEFT, gui.ANCHOR_BOTTOM)
	s.right = kit.anchor(1280, 720, gui.ANCHOR_RIGHT, gui.ANCHOR_BOTTOM)
	kit.title(s.tl, T.title, KC.HOT, 112, 76)
	-- the wheel: a tap opens ESCI next to it, another closes it again
	s.fixed = {}
	s.rotellina = ui.settings_button(s.fixed, "rotellina")
	s.esci = kit.button_at(s.fixed, 32 + 12 + 70 + 90, 0, 180, 62, common.quit, "esci", "az_esci", s.rotellina)
	s.buttons = {}
	s.tops = { s.veil, s.root, s.tl.node, s.low.node, s.right.node, s.rotellina }
	for _, n in ipairs(s.tops) do gui.set_enabled(n, false) end
	return s
end

-- The fan and the picks of the step (1 primaries, 2 secondaries)
local function lane(d, step)
	if step == 1 then return d.offer, d.picks end
	return d.offer2, d.picks2
end

-- The first step missing for chi (3: done); empty fans are skipped
local function missing(d, who)
	for step = 1, 2 do
		local offer, picks = lane(d, step)
		if #offer > 0 and not picks[who] then return step end
	end
	return 3
end

-- The next one who has to pick and confirm on the same phone, or nil
local function next_one(s)
	for _, i in ipairs(s.humans) do
		if not s.d.ready[i] then return i end
	end
end

local function shots_text(n) return (n == 1 and T.shot or T.shots):format(n) end

-- Title and lines below, by whether something is missing and whether the draft is guided
local function texts(s)
	local p, guide = s.passo, s.guidata
	local who = s.online and "" or (#s.giocatori > 1 and not s.guidata and s.giocatori[s.chi] .. ", " or "")
	local title, under
	if p <= 2 then
		title = who .. T.pick_weapons
		under = (guide and T.explain_guided or T.explain):format(shots_text(config.DRAFT_SHOTS), shots_text(config.SECONDARY_SHOTS.draft))
	elseif s.d.ready[s.chi] then
		title = T.waiting
		under = T.ready_text
	else
		title = who .. (guide and T.press_play or T.press_ready)
		under = guide and T.ready_guided or T.ready_text
	end
	-- with the controller the card opens with Y
	if s.commands and s.commands() == "controller" then
		under = under:gsub(T.hold_card, T.press_on_card:format(controller.name_of("scheda")))
	end
	return kit.upper(title), under
end

-- the timer's bar, f from 0 to 1: its lit part shrinks toward the left
local function bar_value(s, f)
	local b = s.bar
	if not b then return end
	f = math.max(0, math.min(1, f))
	kit.bar_fill(b, f)
	local left = math.max(0, math.ceil(s.tempo))
	gui.set_text(s.clock, string.format("%d:%02d", math.floor(left / 60), left % 60))
end

-- Rebuilds what is seen: the picks on the left, the cards, the time, PRONTO
local function refresh(s)
	local d, who = s.d, s.chi
	local lit = ui.lit_up(s.luce)
	lit = lit and lit.ui_action
	for _, n in ipairs(s.view or {}) do gui.delete_node(n) end
	s.view, s.luce, s.card_list, s.buttons, s.bar = {}, {}, {}, {}, nil
	local function sub(group)
		local n = gui_node(0, 0, 0, 0, KC.INK, group.node)
		gui.set_visible(n, false)
		s.view[#s.view + 1] = n
		return { node = n, ox = group.ox, oy = group.oy }
	end
	local g, low, right = sub(s.g), sub(s.low), sub(s.right)
	local title, under = texts(s)
	local color = s.colori[who] or ui.C.SQUADRA[1]

	-- your devil, on the left
	local pose = gui_node(150 - g.ox, 104 - (720 - g.oy), 0, 0, KC.INK, g.node)
	gui.set_visible(pose, false)
	s.figure = scoria.new(color, scoria.player)
	s.st = { x = 0, y = 0, facing = 1, grounded = true, moving = 0, fermo = true }
	scoria.update(s.figure, 0, s.st)
	local k = 265 / game.DISEGNO_H
	gui.set_scale(pose, vmath.vector3(k, k, 1))
	gui.set_parent(s.figure.root, pose)
	scoria.set_enabled(s.figure, true)

	wrapped(g, under, COLS[1], 96, 16, KC.MUTE, 940)
	-- the two lists, side by side: a row per weapon, the picked one lit
	local missing_n, first_missing = 0, nil
	for step = 1, 2 do
		local offer, picks = lane(d, step)
		if #offer > 0 then
			local mine = picks[who]
			if not mine then missing_n, first_missing = missing_n + 1, first_missing or step end
			local x = COLS[step]
			kit.text(g, NAME_STEP[step], x, ROW_Y - 14, 17, KC.MUTE, "start", 2)
			for i, w in ipairs(offer) do
				local y = ROW_Y + (i - 1) * ROW_H
				local on = mine == w
				-- the row: what a tap picks and the controller's light grows
				local row = gui_node(x + COL_W / 2 - g.ox, g.oy - (y + ROW_H / 2), COL_W, ROW_H - 6, KC.INK, g.node)
				gui.set_visible(row, false)
				local rg = { node = row, ox = x + COL_W / 2, oy = y + ROW_H / 2 }
				local ic = icon(s, rg, w, x + 38, y + ROW_H / 2, on and ICON_D + 6 or ICON_D)
				if not on then gui.set_color(ic, vmath.vector4(0.62, 0.62, 0.66, 0.6)) end
				fit(kit.hot_text(rg, kit.upper(s.nomi[w]), x + 90, y + 30, on, 26, 24), COL_W - 100)
				wrapped(rg, s.effects[w] or "", x + 91, y + 44, 16, on and KC.SAND or KC.MUTE, COL_W - 100)
				if i < #offer then kit.rect(rg, x + 90, y + ROW_H - 3, COL_W - 110, 2, KC.TRACK) end
				kit.button(s.luce, { node = row }, "arma:" .. step .. ":" .. i)
				s.card_list[#s.card_list + 1] = { node = row, w = w }
			end
		end
	end
	-- what everyone always has
	kit.text(g, T.always, COLS[1], ALWAYS_Y, 17, KC.MUTE, "start", 2)
	local ax = COLS[1] + 30
	for _, w in ipairs(EVERYONE) do
		icon(s, g, w, ax, ALWAYS_Y + 44, 46)
		kit.text(g, T.always_names[w], ax, ALWAYS_Y + 88, 16, KC.MUTE, "middle", 1)
		ax = ax + 130
	end
	icon(s, g, TOOLS[1], ax, ALWAYS_Y + 44, 46)
	kit.text(g, T.always_names[TOOLS[1]], ax, ALWAYS_Y + 88, 16, KC.MUTE, "middle", 1)
	kit.text(g, T.or_word, ax + 60, ALWAYS_Y + 52, 22, KC.SAND, "middle")
	icon(s, g, TOOLS[2], ax + 120, ALWAYS_Y + 44, 46)
	kit.text(g, T.always_names[TOOLS[2]], ax + 120, ALWAYS_Y + 88, 16, KC.MUTE, "middle", 1)
	kit.text(g, T.one_per_turn, ax + 60, ALWAYS_Y + 110, 16, KC.MUTE, "middle", 1.2)
	local on_plate = kit.caption(low, 80, 630, 340, 62, 22)
	fit(kit.text(on_plate.g, title, 250, 668, 22, kit.TAB_HOT, "middle", 0.5), 290)
	s.shown = 1

	-- the time that is left: only online, it is the server's
	if s.online then
		kit.text(g, T.time, COLS[2], ALWAYS_Y + 52, 16, KC.MUTE, "start", 1.5)
		s.bar = kit.bar(g, COLS[2] + 70, ALWAYS_Y + 38, 300, 14, 1, KC.HOT)
		s.clock = kit.text(g, "", COLS[2] + 386, ALWAYS_Y + 54, 22, KC.SAND)
		bar_value(s, s.tempo / config.DRAFT_SECONDS)
	end

	-- PRONTO: dark while a weapon is missing and, online, once pressed (the
	-- others are awaited; a different pick lights it again)
	local opt = { size = 54, icon = s.guidata and "az_gioca" or "az_pronto" }
	if missing_n > 0 then
		opt.off = true
		opt.sub = missing_n > 1 and T.missing_two or T.missing_one:format(NAME_STEP[first_missing])
	elseif d.ready[who] then
		opt.off = true
		opt.sub = T.waiting
	elseif s.online then
		opt.sub = T.starts_all_ready
	end
	local go = kit.action(right, s.guidata and common.play or T.ready_action, 930, 560, 270, 84, opt)
	if not opt.off then kit.button(s.buttons, go, "pronto", { main = true }) end
	s.can_confirm = not opt.off
	for _, b in ipairs(s.fixed) do s.buttons[#s.buttons + 1] = b end
	for _, b in ipairs(s.buttons) do s.luce[#s.luce + 1] = b end
	if lit then
		for _, b in ipairs(s.luce) do
			if b.ui_action == lit then ui.light(s.luce, b) end
		end
	end
end

-- The card opened with the long press, if any, closes
local function close_sheet(s)
	if s.carta then s.carta:close_view() end
	s.carta, s.pressed_f = nil, nil
end

-- the backdrop, just above the dark sheet and under everything else
local function scene_on(s, on)
	if s.scene then
		kit.scene_drop(s.scene)
		s.scene = nil
	end
	if not on then return end
	s.scene = kit.scene(250, 360, { bg = s.bg_name or true })
	kit.scene_place(s.scene, "above", s.veil)
end

local function show_all(s, on)
	for _, n in ipairs(s.tops) do gui.set_enabled(n, on) end
	scene_on(s, on)
end

local function open_view(s)
	show_all(s, true)
	gui.set_enabled(s.esci, false)
	s.fatto = nil
	refresh(s)
end

function M.show(s, d, giocatori, palette, guided)
	s.d, s.giocatori, s.colori, s.guidata = d, giocatori, palette, guided
	s.online = nil
	-- whoever hasn't picked yet plays here: the bots already have, and are ready
	s.humans = {}
	for i = 1, #d.players do
		if not draft.done(d, i) then s.humans[#s.humans + 1] = i end
	end
	s.chi = next_one(s)
	s.passo = s.chi and missing(d, s.chi) or 3
	open_view(s)
end

local function empty(v) return v ~= "" and v or nil end

-- Online: m is the server's draft message (fans, our picks, who is ready, ticks left). It
-- makes a copy of sim/draft.lua's state for whoever plays here.
function M.online(s, m, giocatori, palette, send)
	local d = { offer = m.offer, offer2 = m.offer2, players = m.players, picks = {}, picks2 = {}, ready = {} }
	d.picks[m.you], d.picks2[m.you] = empty(m.p), empty(m.p2)
	for i, on in ipairs(m.rd or {}) do d.ready[i] = on == 1 or nil end
	local first = not s.online
	s.d, s.giocatori, s.colori, s.guidata = d, giocatori, palette, nil
	s.online, s.send, s.chi = true, send, m.you
	s.tempo = (m.left or 0) * game.DT
	if first then
		s.passo = missing(d, s.chi)
		open_view(s)
	else
		refresh(s)
	end
end

-- The flat backdrop of these teams (menu/lineup.lua backdrop), the same as the lineup's
function M.backdrop(s, name)
	s.bg_name = name
end

-- The backdrop back under the draft (the lineup had it: menu/lineup.lua)
function M.scene_back(s)
	if s.scene then scene_on(s, true) end
end

-- fn() when the draft closes (finished, hidden, leaving): the lineup and its
-- strip go away with it
function M.when_closing(s, fn)
	s.closing = fn
end

local function closed(s)
	if s.closing then s.closing() end
end

function M.hide(s)
	closed(s)
	close_sheet(s)
	show_all(s, false)
	s.d, s.online = nil, nil
end

-- With the controller, the light goes on the button of that action
local function light_on(s, ui_action)
	for _, b in ipairs(s.luce) do
		if b.ui_action == ui_action then ui.light(s.luce, b) end
	end
end

local function choose(s, w)
	if not (s.chi and draft.pick(s.d, s.chi, w)) then return end
	if s.online then s.send({ t = "pick", w = w }) end
	s.passo = missing(s.d, s.chi)
	local pad = ui.lit_up(s.luce)
	refresh(s)
	-- both picked: with the controller the light goes on PRONTO
	if pad and s.passo == 3 and s.can_confirm then light_on(s, "pronto") end
end

-- PRONTO: the picks are confirmed. Online the server tells the others; on the
-- same phone it's the next one's turn, and after the last one the match starts
local function confirm(s)
	if not (s.chi and draft.confirm(s.d, s.chi)) then return end
	if s.online then
		s.send({ t = "ready" })
	else
		local after = next_one(s)
		if not after then
			s.fatto = true
			return
		end
		s.chi, s.passo = after, missing(s.d, after)
	end
	local pad = ui.lit_up(s.luce)
	refresh(s)
	-- PRONTO has gone dark: the light goes back on the first weapon
	if pad then light_on(s, "arma:1:1") end
end

-- Who has pressed PRONTO, by robot (for the strip of names at the top)
function M.ready(s)
	return s.d and s.d.ready
end

local function wrap_up(s)
	closed(s)
	close_sheet(s)
	show_all(s, false)
	local players = draft.finish(s.d)
	s.d = nil
	return players
end

function M.update(s, dt)
	if not s.d then return nil end
	if s.figure then scoria.update(s.figure, dt, s.st) end
	if s.fatto then return wrap_up(s) end
	-- held long enough: the weapon's card, and the card isn't picked
	if s.pressed_f then
		s.pressed_f.t = s.pressed_f.t + dt
		if s.pressed_f.t >= HOLD then
			s.carta = card.open_view(s.pressed_f.w, s.commands and s.commands())
			s.pressed_f = nil
		end
	end
	-- only online there is a time: when it runs out the server decides
	if s.online then
		s.tempo = s.tempo - dt
		bar_value(s, s.tempo / config.DRAFT_SECONDS)
	end
	return nil
end

-- With the controller (action_id ui.PAD): the light, A, Y for the card, Start the wheel
local function controller(s, action)
	if not action.pressed then return end
	if s.carta then
		close_sheet(s)
		return
	end
	local u = action.ui
	if u == "menu" or (u == "indietro" and gui.is_enabled(s.esci)) then
		gui.set_enabled(s.esci, u == "menu" and not gui.is_enabled(s.esci))
		if gui.is_enabled(s.esci) then ui.light(s.luce, s.fixed[#s.fixed]) end
		return
	end
	local lit = ui.lit_up(s.luce)
	local ui_action
	if u == "scheda" then
		ui_action = lit and lit.ui_action
	else
		ui_action = ui.touch(s.luce, ui.PAD, action)
	end
	if not ui_action then return end
	local step, i = ui_action:match("^arma:(%d):(%d+)$")
	local w = step and lane(s.d, tonumber(step))[tonumber(i)]
	if ui_action == "esci" then
		return "esci"
	elseif ui_action == "rotellina" then
		gui.set_enabled(s.esci, not gui.is_enabled(s.esci))
	elseif ui_action == "pronto" then
		confirm(s)
	elseif w and u == "scheda" then
		s.carta = card.open_view(w, s.commands and s.commands())
	elseif w then
		choose(s, w)
	end
end

function M.on_input(s, action_id, action)
	if not s.d or s.fatto then return end
	if action_id == ui.PAD then return controller(s, action) end
	if action_id ~= TOUCH then return end
	-- the card is open: any tap closes it
	if s.carta then
		if action.pressed then close_sheet(s) end
		return
	end
	local ui_action = ui.touch(s.buttons, action_id, action)
	if ui_action == "rotellina" then
		gui.set_enabled(s.esci, not gui.is_enabled(s.esci))
		return
	elseif ui_action == "esci" then
		return "esci"
	elseif ui_action == "pronto" then
		confirm(s)
		return
	end
	-- the weapon is picked on release, if it wasn't held for its card
	if action.released then
		local p = s.pressed_f
		s.pressed_f = nil
		if p then choose(s, p.w) end
		return
	end
	if not action.pressed or s.buttons.held_down then return end
	gui.set_enabled(s.esci, false)
	-- a weapon is picked on release; held, its card opens
	for _, c in ipairs(s.card_list) do
		if gui.pick_node(c.node, action.x, action.y) then
			s.pressed_f = { w = c.w, t = 0 }
			return
		end
	end
end

return M
