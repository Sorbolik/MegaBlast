-- The lineup (character sheet, Sergio 31 Oct): before the weapon draft
-- everyone's tags (ui/tag_card.lua), the teams facing each other. It is the
-- moment when there is time to look, and it matters: weapons are picked face
-- down, so knowing the other one has the double jump makes you pick better. It
-- lasts SECONDI (config.LINEUP_SECONDS) or until ARMI. The tags are only to be
-- read (Sergio, 2 Dec: a card is never a button): yours is plain like the
-- others, TU says it. Behind them the flat split in the teams' colors with the
-- VS in the middle (ui/flat_backdrops.lua schieramento, proposal B); a keeper
-- of the campaign (Caronte) is a boss: no tag, his emblem.
-- During the draft the faces stay at the top in a strip, in the team's ring,
-- the name beside and the green tick under the head: a tap on one opens its
-- tag, another tap closes it.
--
--   local s = schieramento.new(vetrine, titolo)  -- vetrine: one per robot (menu/showcase.lua)
--   schieramento.update(s, dt) -> true when it is over (time or ARMI)
--   schieramento.on_input(s, action_id, action)
--   schieramento.destroy(s)
--   schieramento.backdrop(vetrine)               -- the flat backdrop's name for these teams
--
--   local st = schieramento.strip(vetrine)       -- the strip at the top during the draft
--   schieramento.strip_ready(st, ready)          -- the green tick on whoever has pressed PRONTO
--   schieramento.strip_touch(st, action_id, action) -> true if the tap was its own
--   schieramento.destroy(st)

local ui = require "ui.ui"
local screen = require "ui.screen"
local config = require "sim.config"
local tag = require "ui.tag_card"
local kit = require "ui.kit"
local score = require "battle.score"
local scoria = require "battle.scoria"
local T = require("lang.text").lineup
local common = require("lang.text").common

local M = {}

local C = ui.C
local W, H = 1280, 720
local TOUCH = hash("touch")
local KC = kit.C
local TAG_W, TAG_TOP = 250, 106   -- how wide a tag is, and where its top is

local function vec(x, y) return vmath.vector3(x, y, 0) end
local function with_alpha(c, a) return vmath.vector4(c.x, c.y, c.z, a) end

-- The tags' x: two teams on the sides of the center (in free-for-all in a
-- row). squads: each robot's team
function M.seats(squads)
	local n = #squads
	local teams = {}
	for _, t in ipairs(squads) do teams[t] = true end
	local how_many = 0
	for _ in pairs(teams) do how_many = how_many + 1 end
	local xs = {}
	if n == 2 then return { 640 - 175, 640 + 175 }, true end
	if n == 4 and how_many == 2 then
		-- first the first one's team, on the left; then the other, on the right
		local sx, dx = {}, {}
		for i, t in ipairs(squads) do
			if t == squads[1] then sx[#sx + 1] = i else dx[#dx + 1] = i end
		end
		local pos = { 163, 469, 811, 1117 }
		for k, i in ipairs(sx) do xs[i] = pos[k] end
		for k, i in ipairs(dx) do xs[i] = pos[2 + k] end
		return xs, true
	end
	local step = 306
	local x0 = 640 - (n - 1) * step / 2
	for i = 1, n do xs[i] = x0 + (i - 1) * step end
	return xs, false
end

-- Where the tags stand, in the same order as the strip's places: two and two
-- around the VS, or in a row. They are the tag of the match (ui/tag_card.lua),
-- narrower to stay four in a row, with the devil wearing his pieces and the
-- Sigilli on one line (Sergio, 16 Nov)
local PLACES = { [2] = { 393, 887 }, [4] = { 135, 393, 887, 1145 } }

-- each team's dark (the backdrop's bands), and the keeper's girone
local DARK = { "1C0E12", "0E1322", "0C1A12", "1D180A" }
local BOSS_DARK = "17141F"

-- whether a showcase is a keeper of the campaign: his emblem, no tag
local function boss(v)
	return v.boss ~= nil
end

-- The flat backdrop for these showcases (ui/flat_backdrops.lua): a band per
-- team, left to right as they stand (the keeper's in his girone's dark); all
-- against all one per player
function M.backdrop(showcases)
	local squads = {}
	for i, v in ipairs(showcases) do squads[i] = v.squadra end
	local xs, two_teams = M.seats(squads)
	local order = {}
	for i = 1, #showcases do order[i] = i end
	table.sort(order, function(a, b) return xs[a] < xs[b] or (xs[a] == xs[b] and a < b) end)
	local bands, seen = {}, {}
	for _, i in ipairs(order) do
		local v = showcases[i]
		local key = two_teams and v.squadra or i
		if not seen[key] then
			seen[key] = true
			bands[#bands + 1] = boss(v) and BOSS_DARK or DARK[v.squadra] or DARK[1]
		end
	end
	return "schieramento:" .. table.concat(bands, ",")
end

-- The VS between the teams: the V in fire, the S in ice, leaning with the
-- seam (until Codex's drawing, WB-118, the game's font with the ink round it)
local VS_SIZE = 104
-- The VS between the teams, slanted like the seam; y its middle (330 by default)
function M.versus(g, y)
	y = y or 330
	local root = gui.new_box_node(vec(640 - g.ox, g.oy - y), vec(0, 0))
	gui.set_visible(root, false)
	gui.set_parent(root, g.node)
	gui.set_rotation(root, vmath.vector3(0, 0, -8))
	local sub = { node = root, ox = 640, oy = y }
	local half = VS_SIZE * 0.3
	for _, l in ipairs({ { "V", -half, KC.HOT }, { "S", half, KC.ICE } }) do
		local n = kit.text(sub, l[1], 640 + l[2], y + VS_SIZE * 0.36, VS_SIZE, l[3], "middle")
		gui.set_outline(n, KC.INK)
		local sh = kit.text(sub, l[1], 640 + l[2] + 5, y + VS_SIZE * 0.36 + 6, VS_SIZE, KC.INK, "middle")
		gui.set_outline(sh, KC.INK)
		gui.move_below(sh, n)
	end
end

-- A keeper of the campaign in his place: his emblem big and his name, no stats
local function boss_place(g, v, x)
	kit.piece(g, "badge_" .. v.boss, x, 330, 300)
	local n = kit.text(g, kit.upper(v.nome or ""), x, 540, 40, KC.SAND, "middle")
	gui.set_outline(n, KC.INK)
end

-- orders: { p = profile, map, humans } in an online match (the Smith's orders in the band)
function M.new(showcases, title, orders)
	local s = { vetrine = showcases, card_list = {}, t = config.LINEUP_SECONDS }
	local squads = {}
	for i, v in ipairs(showcases) do squads[i] = v.squadra end
	local xs, vs = M.seats(squads)
	-- its own backdrop, whole: nothing of the draft under it shows (Sergio, 16 Nov)
	s.scene = kit.scene(640, 360, { bg = M.backdrop(showcases) })
	-- the match's name glowing, near the real left edge
	local top_left = kit.anchor(0, 0, gui.ANCHOR_LEFT, gui.ANCHOR_TOP)
	local on_plate = kit.caption(top_left, -20, 30, 330, 58, 22)
	local name = kit.text(on_plate.g, title, 40, 71, 32, kit.TAB_HOT)
	local wide = kit.width(name)
	if wide > 270 then
		local sc = gui.get_scale(name)
		gui.set_scale(name, vec(sc.x * 270 / wide, sc.y * 270 / wide))
	end
	local low = kit.anchor(0, 720, gui.ANCHOR_LEFT, gui.ANCHOR_BOTTOM)
	-- (under the thread, where every screen has its hint: on the painting it was hard to read);
	-- online the band holds your Smith's orders instead (Sergio, 23 Nov), up to the time's line
	local band = orders and require("menu.orders_ui").lineup(low, orders.p, orders.map, orders.humans, 24,
		math.min(720, screen.width() - 558))
	if not band then kit.foot_text(low, T.look_at_tags, 40, 674, 19, KC.MUTE, 660, 0.5) end
	local right = kit.anchor(1280, 720, gui.ANCHOR_RIGHT, gui.ANCHOR_BOTTOM)
	local go = kit.action(right, T.weapons, 930, 560, 270, 84, { icon = "az_mira", size = 54, sub = T.weapons_in:format(0, 0) })
	s.tally = go.sub
	-- only ARMI goes on (the tags are not buttons)
	s.buttons = {}
	kit.button(s.buttons, go, "armi", { main = true })
	s.angoli = { top_left.node, low.node, right.node }
	s.radice = gui.new_box_node(vec(0, 0), vec(0, 0))
	gui.set_visible(s.radice, false)
	local g = { node = s.radice, ox = 0, oy = 720 }

	-- the tags, side by side
	local order = {}
	for i = 1, #showcases do order[i] = i end
	table.sort(order, function(a, b) return xs[a] < xs[b] or (xs[a] == xs[b] and a < b) end)
	local places = vs and PLACES[#order]
	for rank, i in ipairs(order) do
		local v = showcases[i]
		if places then xs[i] = places[rank] else xs[i] = 640 + (rank - (#order + 1) / 2) * (TAG_W + 8) end
		v.verso = xs[i] < 640 and 1 or -1
		if boss(v) then
			boss_place(g, v, xs[i])
		else
			s.card_list[i] = tag.new(v, xs[i], 720 - TAG_TOP, { wide = TAG_W, portrait = 118, label = false, tree = "line" }, s.radice)
			kit.pop(s.card_list[i].root, 0.05 + rank * 0.07, 0.25)
		end
	end
	if vs then M.versus(g) end
	M.update(s, 0)
	return s
end

function M.update(s, dt)
	for _, c in pairs(s.card_list or {}) do tag.update(c, dt) end
	if not s.t then return false end
	s.t = s.t - dt
	local left = math.max(0, math.ceil(s.t))
	if s.tally then gui.set_text(s.tally, T.weapons_in:format(math.floor(left / 60), left % 60)) end
	return s.t <= 0 or s.touched
end

function M.on_input(s, action_id, action)
	if action_id ~= TOUCH and action_id ~= ui.PAD then return end
	-- with the controller A (or the light on ARMI) goes on
	if action_id == ui.PAD and action.pressed and (action.ui == "conferma" or action.ui == "menu") then
		s.touched = true
		return
	end
	if ui.touch(s.buttons, action_id, action) == "armi" then s.touched = true end
end

-- The strip at the top during the draft (Sergio, 2 Dec): each one's face in
-- the ring of the team's color (the faces of the battle's score, battle/score.lua),
-- the name beside it (yours in gold) and the green tick of PRONTO just under the
-- head, so a long name has all its room; the two teams apart, the VS between
local FACE_D, FACE_Y = 46, 48           -- the face, and its middle from the top
local NAME_W, STEP, GAP = 118, 186, 70  -- the room for the name, from a face to the next, between the teams
local TICK = 24
function M.strip(showcases)
	local st = { vetrine = showcases, mini = {}, ticks = {}, on = {} }
	st.radice = gui.new_box_node(vec(0, 0), vec(0, 0))
	gui.set_visible(st.radice, false)
	local g = { node = st.radice, ox = 0, oy = 720 }
	local squads = {}
	for i, v in ipairs(showcases) do squads[i] = v.squadra end
	local xs, vs = M.seats(squads)
	local order = {}
	for i = 1, #showcases do order[i] = i end
	table.sort(order, function(a, b) return xs[a] < xs[b] or (xs[a] == xs[b] and a < b) end)
	local n = #order
	local whole = n * STEP + (vs and GAP or 0)
	local x0 = 760 - whole / 2
	for rank, i in ipairs(order) do
		local v = showcases[i]
		local after = vs and rank > n / 2
		local x = x0 + (rank - 1) * STEP + (after and GAP or 0) + FACE_D / 2
		local col = C.SQUADRA[v.squadra] or C.LIGHT
		local look = v.boss or scoria.look_of(M.gear_of(v))
		score.face(st.radice, x - g.ox, g.oy - FACE_Y, FACE_D, col, look)
		local name = kit.text(g, kit.upper(v.nome or "?"), x + FACE_D / 2 + 10, FACE_Y + 7, 19, v.tu and kit.TAB_HOT or KC.SAND)
		local wide = kit.width(name)
		if wide > NAME_W then
			local sc = gui.get_scale(name)
			gui.set_scale(name, vec(sc.x * NAME_W / wide, sc.y * NAME_W / wide))
		end
		-- what a tap opens: the face and the name
		local hit = gui.new_box_node(vec(x - FACE_D / 2 + (STEP - 10) / 2 - g.ox, g.oy - FACE_Y), vec(STEP - 10, FACE_D + 12))
		gui.set_visible(hit, false)
		gui.set_parent(hit, st.radice)
		st.mini[i] = hit
		-- the green tick of whoever has pressed PRONTO, just under the head
		st.ticks[i] = kit.pic(g, "spunta_verde", x - TICK / 2, FACE_Y + FACE_D / 2 - 6, TICK, TICK)
		gui.set_enabled(st.ticks[i], false)
	end
	if vs then
		kit.text(g, T.versus, x0 + (n / 2) * STEP + GAP / 2, FACE_Y + 8, 22, KC.MUTE, "middle")
	end
	return st
end

-- the pieces a showcase wears, as scoria.look_of wants them
function M.gear_of(v)
	local gear, tiers = {}, {}
	for _, p in ipairs(v.pezzi or {}) do gear[p.slot], tiers[p.slot] = p.set, p.tier end
	return gear, tiers
end

-- Who is ready (menu/pick.lua, { [robot] = true } or nil): their tick shows
function M.strip_ready(st, ready)
	for i, n in ipairs(st.ticks) do
		local on = ready ~= nil and ready[i] == true
		if on ~= (st.on[i] or false) then
			st.on[i] = on
			gui.set_enabled(n, on)
		end
	end
end

-- A tap on the strip: opens the tag tapped; with the tag open any tap closes
-- it. true if the tap belonged to the strip
function M.strip_touch(st, action_id, action)
	if action_id ~= TOUCH or not st.radice then return false end
	if st.aperto then
		if action.pressed then
			tag.destroy(st.aperto)
			gui.delete_node(st.veil)
			st.aperto, st.veil = nil, nil
			st.eats = true
		end
		return true
	end
	if st.eats then
		-- the finger that closed the tag: its release is ours too
		if action.released then st.eats = nil end
		return true
	end
	if not action.pressed then return false end
	for i, n in pairs(st.mini) do
		if not st.vetrine[i].boss and gui.pick_node(n, action.x, action.y) then
			st.veil = gui.new_box_node(vec(W / 2, H / 2), vec(W * screen.FULL, H * screen.FULL))
			gui.set_color(st.veil, with_alpha(C.BOTTOM, 0.8))
			gui.set_parent(st.veil, st.radice)
			local v = st.vetrine[i]
			v.verso = 1
			st.aperto = tag.new(v, W / 2, tag.TOP({ portrait = true }), { portrait = true, tu = v.tu }, st.radice)
			st.eats = true
			return true
		end
	end
	return false
end

function M.update_strip(st, dt)
	if st.aperto then tag.update(st.aperto, dt) end
end

function M.destroy(s)
	for _, n in ipairs(s.angoli or {}) do gui.delete_node(n) end
	s.angoli = nil
	if s.radice then gui.delete_node(s.radice) end
	if s.scene then kit.scene_drop(s.scene) end
	s.scene = nil
	s.radice, s.aperto = nil, nil
end

return M
