-- GIOCA ONLINE (Sergio, 2 Dec, proposal A: "le card non sono pulsanti", "o tutti o
-- nessuno"): the modes are the page's tabs under the title, like ALLENAMENTO's, in
-- Sergio's order: 2 CONTRO 2, TUTTI CONTRO TUTTI, 1 CONTRO 1, STANZA PRIVATA. A tab
-- only chooses; the screen's one action starts it: GIOCA for a queue, CREA (ENTRA
-- with a whole code) for the private room. In a mode's tab: what it is, the events
-- of that mode with their own queue as a CODA choice (a tab with one says so under
-- it, in ice), the running events a match counts for too, and the next one. The
-- private room's tab is CREA UNA STANZA and the keypad for a code; the room itself
-- is menu/private.lua. Events from main/events.lua.
--
--   local coda = require "menu.queue"
--   local c = coda.new(tab)            -- tab: "2v2" (nil), "ffa", "1v1" or "privata"
--   local fine = coda.on_input(c, action_id, action)
--     -- "indietro", { coda = "2v2" | "ffa" | "1v1" | event id },
--     -- { privata = "nuova" | "4821" } (to connect), or nil
--   coda.busy(c)                       -- connecting to a room: the keypad waits
--   coda.error(c, text)                -- the room didn't open: the reason
--   coda.destroy(c)

local ui = require "ui.ui"
local kit = require "ui.kit"
local screen = require "ui.screen"
local events = require "main.events"
local devil_side = require "menu.devil_side"
local scoria = require "battle.scoria"
local T = require("lang.text").queue
local TP = require("lang.text").private
local common = require("lang.text").common

local M = {}

local KC = kit.C
local TABS = { "2v2", "ffa", "1v1", "privata" }
M.DIGITS = 4
-- where the page's content starts, right of the devil
local CX = 440
local TABS_X, TABS_Y = 30, 92
-- each kind's icon (the modifiers, like the Maglio's, have the hammer)
local ICON = { mod = "ic_maglio", torneo = "ic_torneo" }
local MODE_ICON = { ["2v2"] = "ic_2contro2" }

-- a text no wider than w: it shrinks (never deforms)
local function fit(n, w)
	local wide = kit.width(n)
	if wide > w then gui.set_scale(n, gui.get_scale(n) * (w / wide)) end
	return n
end

-- the events of a mode with their own queue
local function own_queues(mode, now)
	local out = {}
	for _, o in ipairs(events.with_queue(now)) do
		if o.modo == mode then out[#out + 1] = o end
	end
	return out
end

-- the tabs, under the title; where the screen is narrow (4:3) the row shrinks to fit
local function tabs(c, now)
	local list, on = {}, 1
	for i, t in ipairs(TABS) do
		list[i] = { T.tabs[t], "tab:" .. t }
		if c.tab == t then on = i end
	end
	local grp = kit.group(c.head.top_left, TABS_X, TABS_Y)
	local right = kit.tabs(grp, c.buttons, TABS_X, TABS_Y, list, on)
	local room = screen.width() - TABS_X - 24
	if right - TABS_X > room then
		local k = room / (right - TABS_X)
		gui.set_scale(grp.node, vmath.vector3(k, k, 1))
	end
	-- a mode with an event in its own queue says so under its tab, in ice
	local cx = TABS_X
	for _, t in ipairs(TABS) do
		local slot = #T.tabs[t] * 14 + 64
		if t ~= "privata" and #own_queues(t, now) > 0 then
			kit.text(grp, T.event_on, cx + slot / 2, TABS_Y + 62, 16, KC.ICE, "middle", 1.5)
		end
		cx = cx + slot + 8
	end
end

-- one event on a line: its icon, its name and when it ends (or starts)
local function event_line(g, o, x, y, now)
	kit.piece(g, ICON[o.tipo] or "ic_notte", x + 24, y - 8, 44)
	fit(kit.text(g, kit.upper(o.nome), x + 62, y, 24, KC.SAND), 1250 - x - 62)
	fit(kit.text(g, events.when(o, now), x + 63, y + 26, 16, KC.MUTE), 1250 - x - 62)
end

-- a mode's tab: what it is, its queues, the events
local function build_mode(c, g, now)
	local mode = c.tab
	local y = 196
	local tx = CX
	if MODE_ICON[mode] then
		kit.piece(g, MODE_ICON[mode], CX + 60, y + 34, 120)
		tx = CX + 150
	end
	local line = T.modes[mode]
	fit(kit.text(g, line[1], tx, y + 24, 34, KC.SAND), 1250 - tx)
	for i, l in ipairs(kit.wrap(g, line[2], 18, 1250 - tx)) do
		kit.text(g, l, tx + 1, y + 58 + (i - 1) * 24, 18, KC.MUTE)
	end
	y = y + 130

	-- its events with their own queue: the CODA to choose
	local own = own_queues(mode, now)
	local names = { [mode] = T.tabs[mode] }
	if #own > 0 then
		local opts, on = { { T.usual, "coda:" .. mode } }, 1
		for i, o in ipairs(own) do
			if i > 2 then break end
			opts[#opts + 1] = { kit.upper(o.nome), "coda:" .. o.coda }
			names[o.coda] = kit.upper(o.nome)
			if c.sel == o.coda then on = #opts end
		end
		kit.choice(g, c.buttons, CX - 6, y + 22, T.queue_label, opts, on, 260)
		local chosen = own[on - 1]
		if chosen then
			fit(kit.text(g, T.name_when:format(chosen.riga or "", events.when(chosen, now)), CX, y + 92, 16, KC.ICE, "start", 0.5), 1250 - CX)
		end
		y = y + 140
	end
	if not names[c.sel] then c.sel = mode end

	-- the running events that a match in this queue counts for too
	-- (an event with its own queue is that queue: it is not listed again)
	local also = {}
	for _, o in ipairs(events.on_queue(c.sel, now)) do
		if o.coda == o.modo then also[#also + 1] = o end
	end
	if #also > 0 then
		kit.heading(g, T.also_counts, CX, y)
		for i, o in ipairs(also) do
			if i > 2 then break end
			event_line(g, o, CX, y + 46 + (i - 1) * 64, now)
		end
		y = y + 46 + math.min(#also, 2) * 64
	end
	-- the next one coming, where there is room
	local after = events.upcoming(now)[1]
	if y < 520 then
		kit.heading(g, T.next_event, CX, y)
		local t = after and T.name_when:format(kit.upper(after.nome), events.when(after, now)) or T.no_event
		fit(kit.text(g, t, CX, y + 34, 20, KC.MUTE), 1250 - CX)
	end

	c.action = kit.action(c.right, common.play, 948, 628, 308, 80, { icon = "az_gioca", size = 44, sub = names[c.sel] })
	kit.button(c.buttons, c.action, "cerca", { main = true })
end

-- the private room's tab: CREA UNA STANZA on the left, a code on the right
local function build_private(c, g)
	kit.heading(g, TP.new_room_over, CX, 196)
	kit.text(g, TP.new_room, CX, 246, 40, KC.SAND)
	for i, line in ipairs(TP.new_room_lines) do
		kit.text(g, line, CX, 292 + (i - 1) * 30, 18, KC.MUTE)
	end
	if c.msg then fit(kit.text(g, kit.upper(c.msg), CX, 440, 16, c.busy and KC.MUTE or KC.HOT_TOP, "start", 0.5), 380) end

	-- the code: four boxes, then the keypad
	local kx = 880
	kit.heading(g, TP.have_code, kx, 196)
	for i = 1, M.DIGITS do
		local x = kx + (i - 1) * 92
		local d = c.code:sub(i, i)
		local now = i == #c.code + 1 and not c.busy
		kit.text(g, d ~= "" and d or "_", x + 40, 262, 60, d ~= "" and KC.SAND or (now and KC.HOT_TOP or KC.MUTE), "middle")
	end
	local keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "canc", "0" }
	for i, k in ipairs(keys) do
		local col, row = (i - 1) % 3, math.floor((i - 1) / 3)
		local x, y = kx + col * 124 - row * 6, 290 + row * 72
		local off = c.busy or (k == "canc" and #c.code == 0) or (#k == 1 and #c.code >= M.DIGITS)
		-- the keys: the secondary slab, the digit in the middle (Sergio, 23 Nov: no plates)
		local pl = kit.secondary(g, k == "canc" and TP.delete or k, x, y + 2, 114, 60,
			{ off = off, size = k == "canc" and 18 or 30 })
		kit.button(c.buttons, pl, k == "canc" and "canc" or "n:" .. k, { spento = off })
	end

	-- the one action: CREA with no code, ENTRA once one is being typed
	local missing = M.DIGITS - #c.code
	local label, sub, off
	if #c.code == 0 then
		label, sub = TP.create, T.create_sub
	else
		label, off = TP.join, missing > 0
		sub = missing > 0 and (missing == 1 and TP.missing_one or TP.missing:format(missing)) or nil
	end
	off = off or c.busy
	c.action = kit.action(c.right, label, 948, 628, 308, 80, { icon = "az_via", size = 44, off = off, sub = sub })
	kit.button(c.buttons, c.action, #c.code == 0 and "crea" or "entra", { main = true, spento = off })
end

local function build(c)
	if c.head then kit.header_delete(c.head) end
	for _, k in ipairs({ "right", "low" }) do
		if c[k] then gui.delete_node(c[k].node); c[k] = nil end
	end
	if c.radice then gui.delete_node(c.radice) end
	c.buttons, c.figure = {}, nil
	local now = events.now()
	c.head = kit.header(c.buttons, T.title, KC.HOT, "indietro", common.home)
	c.right = kit.anchor(1280, 720, gui.ANCHOR_RIGHT, gui.ANCHOR_BOTTOM)
	c.low = kit.anchor(0, 720, gui.ANCHOR_LEFT, gui.ANCHOR_BOTTOM)
	c.radice = ui.root()
	c.kg = { node = c.radice, ox = 0, oy = 720 }
	devil_side.devil(c)
	tabs(c, now)
	if c.tab == "privata" then build_private(c, c.kg) else build_mode(c, c.kg, now) end
end

function M.new(tab)
	local c = { tab = tab or "2v2", code = "", colore = ui.C.SQUADRA[1] }
	c.sel = c.tab
	c.scene = kit.scene(devil_side.x(), devil_side.Y, { bg = "arena" })
	build(c)
	return c
end

-- again, with the events that just arrived from the server
function M.rebuild(c)
	build(c)
end

function M.busy(c)
	c.busy, c.msg = true, TP.connecting
	build(c)
end

function M.error(c, text)
	c.tab, c.busy, c.msg = "privata", nil, text
	build(c)
end

function M.update(c, dt)
	if c.figure then scoria.update(c.figure, dt, c.st) end
end

function M.on_input(c, action_id, action)
	local a = ui.touch(c.buttons, action_id, action)
	if not a then return nil end
	if a == "indietro" then return a end
	if c.busy then return nil end
	if a == "cerca" then return { coda = c.sel } end
	if a == "crea" then return { privata = "nuova" } end
	if a == "entra" and #c.code == M.DIGITS then return { privata = c.code } end
	local tab = a:match("^tab:(.*)$")
	local queue = a:match("^coda:(.*)$")
	local digit = a:match("^n:(%d)$")
	if tab and tab ~= c.tab then
		c.tab, c.sel, c.msg = tab, tab, nil
	elseif queue and queue ~= c.sel then
		c.sel = queue
	elseif digit and #c.code < M.DIGITS then
		c.code, c.msg = c.code .. digit, nil
	elseif a == "canc" then
		c.code, c.msg = c.code:sub(1, -2), nil
	else
		return nil
	end
	build(c)
	return nil
end

function M.destroy(c)
	kit.header_delete(c.head)
	gui.delete_node(c.right.node)
	gui.delete_node(c.low.node)
	gui.delete_node(c.radice)
	kit.scene_drop(c.scene)
end

return M
