-- The private match (Sergio, 6 Nov: "una modalità partita privata [...] si
-- deve poter scegliere il livello dei bot, se contro o con, tutto quello che
-- serve per una lobby privata online"), from GIOCA ONLINE (menu/queue.lua):
-- its STANZA PRIVATA tab creates one or types a code, and this is the room
-- the server describes (server/private.go): its code, the mode, one card per
-- seat in its team's column, a person or a bot. Whoever created it (the
-- host) picks the mode, the bots' level (- +) and starts with VIA; everyone
-- can move to a bot's seat (QUI: so the team, with or against the bots).
-- The connection is game.gui_script's: this screen only draws and answers.
--
--   local p = private.new()
--   private.status(p, m)          -- the server's {"t":"privata",...}
--   local r = private.on_input(p, action_id, action)
--     -- "indietro", { invia = msg } (to send to the server), or nil
--   private.destroy(p)

local ui = require "ui.ui"
local kit = require "ui.kit"
local devil_side = require "menu.devil_side"
local T = require("lang.text").private
local common = require("lang.text").common
local TQ = require("lang.text").queue
local TM = require("lang.text").match
local bot = require "sim.bot"

local M = {}

M.GRADE_MAX = #bot.GRADES
local MODES = { "1v1", "2v2", "ffa" }
local KC = kit.C

-- One seat: a card in its team's colour, who sits there and, for a bot, its
-- level with - + (the host) and QUI (whoever wants that seat)
local function seat(c, i, s, x, y)
	local room = c.room
	local col = ui.C.SQUADRA[s.team] or KC.SAND
	local k = kit.card(c.kg, x, y, 380, 100, col)
	if s.bot then
		kit.text(k.g, T.bot, x + 28, y + 46, 30, KC.SAND)
		if room.host ~= room.you then
			kit.text(k.g, T.bot_level:format(s.bot, M.GRADE_MAX), x + 26, y + 76, 16, KC.MUTE, "start", 1)
		else
			kit.text(k.g, T.bot_level_short, x + 26, y + 76, 16, KC.MUTE, "start", 1)
			kit.stepper(k.g, c.buttons, x + 132, y + 22, "meno:" .. i, "piu:" .. i, s.bot <= 1, s.bot >= M.GRADE_MAX, s.bot)
		end
		kit.round(k.g, c.buttons, x + 340, y + 50, T.here, "posto:" .. i)
	else
		local v = type(s.vetrina) == "table" and s.vetrina or {}
		kit.text(k.g, i == room.you and common.you:upper() or T.player, x + 28, y + 46, 30, KC.SAND)
		-- back from the match but still on its results: VIA waits for them
		if s.podio then
			kit.text(k.g, T.on_podium, x + 26, y + 76, 16, KC.HOT_TOP, "start", 1)
		elseif tonumber(v.liv) then
			kit.text(k.g, T.level:format(v.liv), x + 26, y + 76, 16, KC.MUTE, "start", 1)
		end
		if i == room.host then kit.text(k.g, T.host, x + 200, y + 46, 16, KC.HOT_TOP, "start", 1) end
	end
end

-- The room (Figma 20): the code, glowing, and the mode on the left,
-- the teams in columns, VIA as the screen's action
local function build_room(c)
	local g, room = c.kg, c.room
	local host = room.host == room.you
	kit.text(g, T.code, 66, 124, 16, KC.MUTE, "start", 2)
	local on_plate = kit.caption(g, 60, 134, 330, 110, 30)
	kit.text(on_plate.g, room.code or "", 100, 220, 72, kit.TAB_HOT)
	local opts, on = {}, 1
	for i, m in ipairs(MODES) do
		opts[i] = { T.modes_short[m], "modo:" .. m }
		if room.mode == m then on = i end
	end
	if host then
		kit.choice(g, c.buttons, 60, 306, T.mode, opts, on, 106)
	else
		kit.text(g, T.mode, 66, 290, 16, KC.MUTE, "start", 1.5)
		kit.text(g, common.modes[room.mode] or "", 66, 332, 28, KC.SAND)
	end
	kit.text(g, T.new_room_lines[3], 66, 420, 17, KC.MUTE)
	kit.text(g, T.new_room_lines[4], 64, 448, 17, KC.MUTE)

	-- the teams in team order, two columns; the seats of a team one under the other
	local seats = type(room.posti) == "table" and room.posti or {}
	local teams, by_team, bots, podium = {}, {}, 0, false
	for i, s in ipairs(seats) do
		if not by_team[s.team] then
			by_team[s.team] = {}
			teams[#teams + 1] = s.team
		end
		local list = by_team[s.team]
		list[#list + 1] = i
		if s.bot then bots = bots + 1 end
		podium = podium or s.podio == true
	end
	table.sort(teams)
	local row_y = 146
	for k, team in ipairs(teams) do
		local col = (k - 1) % 2
		local x0 = 440 + col * 410
		local list = by_team[team]
		kit.text(g, kit.upper(TM.team_names[team] or ""), x0 + 8, row_y, 24, ui.C.SQUADRA[team] or KC.SAND, "start", 1)
		for j, i in ipairs(list) do
			seat(c, i, seats[i], x0 - (j - 1) * 10, row_y + 14 + (j - 1) * 114)
		end
		if col == 1 or k == #teams then row_y = row_y + 30 + #list * 114 end
	end
	if #teams == 2 then kit.text(g, T.versus, 835, 148, 20, KC.MUTE, "middle", 1) end

	local sub = not host and T.wait_host or podium and T.wait_podium or T.go_sub:format(common.modes[room.mode] or "", bots)
	local off = not host or podium
	c.action = kit.action(c.right, T.go, 930, 560, 270, 84, { icon = "az_via", size = 60, off = off, sub = kit.upper(sub) })
	kit.button(c.buttons, c.action, "via", { main = true, spento = off })
end

local function build(c)
	if c.radice then gui.delete_node(c.radice) end
	if c.head then kit.header_delete(c.head) end
	if c.right then gui.delete_node(c.right.node) end
	if c.low then gui.delete_node(c.low.node) end
	c.buttons = {}
	c.head = kit.header(c.buttons, T.title, KC.HOT, "indietro", TQ.title)
	c.right = kit.anchor(1280, 720, gui.ANCHOR_RIGHT, gui.ANCHOR_BOTTOM)
	c.low = kit.anchor(0, 720, gui.ANCHOR_LEFT, gui.ANCHOR_BOTTOM)
	c.radice = ui.root()
	c.kg = { node = c.radice, ox = 0, oy = 720 }
	if c.room then build_room(c) end
end

function M.new()
	local c = { colore = ui.C.SQUADRA[1], accent = KC.HOT }
	-- the backdrop (ui/kit.lua)
	c.scene = kit.scene(devil_side.x(), devil_side.Y, { bg = "arena" })
	build(c)
	return c
end

function M.status(c, m)
	c.room = m
	build(c)
end

function M.update(c, dt)
end

function M.on_input(c, action_id, action)
	local a = ui.touch(c.buttons, action_id, action)
	if not a then return nil end
	if a == "indietro" then return "indietro" end
	local cmd, i = a:match("^(%a+):(%d+)$")
	i = tonumber(i)
	local s = i and c.room and c.room.posti and c.room.posti[i]
	if a == "via" then
		return { invia = { t = "via" } }
	elseif a:match("^modo:") then
		return { invia = { t = "modo", mode = a:sub(6) } }
	elseif cmd == "posto" then
		return { invia = { t = "posto", i = i } }
	elseif s and s.bot and (cmd == "meno" or cmd == "piu") then
		local g = math.max(1, math.min(M.GRADE_MAX, s.bot + (cmd == "piu" and 1 or -1)))
		return { invia = { t = "bot", i = i, g = g } }
	end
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
