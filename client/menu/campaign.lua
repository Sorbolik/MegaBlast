-- Campaign (the home's CAMPAGNA button): the chapters of sim/campaign.lua in
-- tabs, the Training (the lessons) first. Each chapter is the board of the
-- Forge: its missions pinned as postcards with the miniature of their map
-- (ui/illustrations.lua) and the label of their kind (ui/level_types.lua),
-- the title and the stars taken, the final as the wide strip at the bottom. A chapter opens with everyone's stars
-- (chapter.serve): closed, it says how many are missing. Style in ui/ui.lua.
--
--   local campagna = require "menu.campaign"
--   local c = campagna.new(scelta, stelle, storia, records, segreti, regali, revealed, on_reveal)  -- regali = girone -> "open" while its BOTTEGA's gift waits (sim/wallet.lua, board_gift); revealed = girone -> true once its secret road has drawn itself (the phone's p.svelati, menu/limbo_board.lua), on_reveal() then; records = id -> most points made; segreti = id -> true (missions.secret); scelta = { chapter } (the last one opened); stelle = id -> { true, false, true };
--     storia: some of the story was seen (ui/story.lua): LA STORIA, top right, reads it again
--   local fine = campagna.on_input(c, action_id, action)
--     -- "indietro", { missione = id, da } to play it (da: where its picture is), { bottega = girone } (its gift), "storia", or nil
--   campagna.destroy(c)

local ui = require "ui.ui"
local kit = require "ui.kit"
local screen = require "ui.screen"
local payload = require "sim.campaign"
local missions = require "sim.missions"
local ill = require "ui.illustrations"
local types = require "ui.level_types"
local T = require("lang.text").campaign
local TS = require("lang.text").story
local common = require("lang.text").common
local TV = require("lang.text").vignette
local board = require "menu.limbo_board"

local M = {}

local KC = kit.C

-- a text no wider than w: it shrinks (never deforms)
local function fit(n, w)
	local width = kit.width(n)
	if width > w then gui.set_scale(n, gui.get_scale(n) * (w / width)) end
	return n
end

local function total(stars)
	local n = 0
	for _, v in pairs(stars) do n = n + missions.count(v) end
	return n
end

local function chapter_completed(c, cap)
	if not cap then return false end
	for _, l in ipairs(cap.missioni) do
		if not (c.stelle[l.id] or {})[1] then return false end
	end
	return true
end

local function is_opened(c, cap)
	if cap == payload.CAPITOLI[1] then return true end
	local prev
	for _, cp in ipairs(payload.CAPITOLI) do
		if cp == cap then break end
		prev = cp
	end
	if prev and not chapter_completed(c, prev) then return false end
	return total(c.stelle) >= (cap.serve or 0)
end

local function is_mission_unlocked(c, list, i)
	if i == 1 then return true end
	local prev = list[i - 1]
	return (c.stelle[prev.id] or {})[1] ~= nil
end

-- each star lit for its own criterion: also the first and third yes and the
-- second no. The cortile: «Fatta» and Favilla's medal (or «Fatta» alone).
-- The first at the Figma point (x, y)
local function little_stars(g, picked, count, medal, x, y, d)
	for i = 1, count do
		local draw = medal and i == 2 and ui.medal or ui.star
		local lit = medal and i == 2 and ui.MEDAL or KC.HOT
		draw(x + (i - 1) * d * 1.2 - g.ox, g.oy - y, d, picked[i] and lit or KC.LINE, g.node)
	end
end

-- a mission's card (ui/kit.lua): the frame in its kind's colour, the miniature
-- of its map cut to the card's corner, the kind's label, the name; closed, it
-- is dark, a padlock in its corner. ih: how tall the picture is
local function card(c, l, x, y, w, h, ih, kind, state)
	local g = c.kg
	local locked = state == "locked"
	local col = state == "new" and KC.HOT or locked and KC.LINE or types.color(l.tipo) or KC.ROSE
	local k = kit.card(g, x, y, w, h, col, { sel = state == "new" })
	local tex, size = ill.texture(l.id, kind)
	if tex then
		c.textures[#c.textures + 1] = { l.id, kind }
		kit.card_picture(k, tex, ih, size and size.w / size.h, locked and 0.45 or 1)
	end
	local kd = types.KINDS[l.tipo]
	local kind_w = 0
	if kd then
		kit.label(k.g, x + 16, y + 12, kd.name, locked and KC.MUTE or kd.color, true)
		kind_w = kit.label_width(kd.name)
	end
	-- the level's record of points, top right on the picture
	local best = not locked and c.records and c.records[l.id]
	if best then
		-- beside the kind's label: "RECORD 312" where both fit, the points alone on a narrow card
		local t = T.record:format(best)
		if kind_w + kit.label_width(t) > w - 24 then t = tostring(best) end
		kit.label(k.g, x + w - kit.label_width(t) - 4, y + 12, t, KC.STAR, true)
	end
	if locked then
		-- the padlock in the top right corner: the kind's label stays free (Sergio, 17 Nov)
		kit.piece({ node = k.node, ox = 0, oy = 0 }, "lucchetto", w / 2 - 24, -(h / 2 - 28), 36)
	else
		kit.zone(g, c.buttons, x, y, w, h, "missione:" .. l.id)
	end
	-- where the picture is on the screen: the postcard zooms from here (ui/postcard.lua)
	c.from[l.id] = { x = x + w / 2, y = 720 - (y + 4 + ih / 2) + gui.get_position(c.radice).y, w = w - 8, h = ih }
	return k
end

-- A card's name on one line `short` wide, or on two: the first `wide`, the
-- second `short` (the stars are beside it). Returns the lines
local function title_lines(g, t, size, wide, short)
	local function width(txt)
		local n = kit.text(g, txt, 0, 0, size)
		local w = kit.width(n)
		gui.delete_node(n)
		return w
	end
	if width(t) <= short then return { t } end
	local first, rest = nil, {}
	for word in t:gmatch("%S+") do
		local try = first and (first .. " " .. word) or word
		if #rest == 0 and (not first or width(try) <= wide) then first = try else rest[#rest + 1] = word end
	end
	if #rest == 0 then
		-- it fits the wide line but not beside the stars: the last word goes down
		local head, last = t:match("^(.*)%s(%S+)$")
		if not head then return { t } end
		return { head, last }
	end
	return { first, table.concat(rest, " ") }
end

-- where the cards' grid starts
local GRID_X = 440

local function card_list(c, cap)
	local g = c.kg
	local list = cap.missioni
	-- the final: the chapter's last mission; the others as cards, staggered
	local final = #list > 1 and list[#list] or nil
	local pinned = #list - (final and 1 or 0)
	local cols = pinned > 6 and 4 or 3
	local w, h = cols == 3 and 246 or 184, cols == 3 and 150 or 140
	-- the next one to do: the first without «Fatta»
	local next_id
	for _, l in ipairs(list) do
		if not (c.stelle[l.id] or {})[1] then next_id = l.id; break end
	end
	c.next_id = next_id
	for i = 1, pinned do
		local l = list[i]
		local unlocked = is_mission_unlocked(c, list, i)
		local col, row = (i - 1) % cols, math.floor((i - 1) / cols)
		-- (one grid for every row: Sergio, 17 Nov)
		local x, y = GRID_X + col * (w + 20), 180 + row * (h + 20)
		local is_new = l.id == next_id
		local k = card(c, l, x, y, w, h, h - 50, "carta", not unlocked and "locked" or is_new and "new" or "open")
		local count = #missions.criteria(l)
		local d = cols == 3 and 16 or 13
		-- the name: on one line beside the stars (or NUOVA), or, too long for
		-- that, on two lines, the stars beside the second: never shrunk to stay in
		local size = cols == 3 and 19 or 16
		local color = unlocked and KC.SAND or KC.MUTE
		local right = is_new and 62 or unlocked and count * d * 1.2 + 6 or 0
		local lines = title_lines(k.g, kit.upper(l.titolo), size, w - 30, w - 30 - right)
		local base = y + h - (#lines > 1 and 12 or 21)
		if #lines > 1 then kit.text(k.g, lines[1], x + 18, base - size - 2, size, color) end
		fit(kit.text(k.g, lines[#lines], x + 18, base, size, color), w - 30 - right)
		if is_new and unlocked then
			kit.text(k.g, T.new, x + w - 10, base, 16, KC.HOT_TOP, "end", 1)
		elseif unlocked then
			little_stars(k.g, c.stelle[l.id] or {}, count, l.medaglia ~= nil, x + w - 4 - count * d * 1.2, base - 5, d)
		end
	end
	if final then
		local unlocked = is_mission_unlocked(c, list, #list)
		local rows = math.ceil(pinned / cols)
		local fy, fw = 180 + rows * (h + 20), cols == 3 and 520 or 480
		local is_new = final.id == next_id
		local k = kit.card(g, GRID_X, fy, fw, 56, is_new and unlocked and KC.HOT or unlocked and KC.STAR or KC.LINE, { sel = is_new and unlocked })
		fit(kit.text(k.g, T.final:format(kit.upper(final.titolo)), GRID_X + 26, fy + 35, 17, unlocked and KC.SAND or KC.MUTE), fw - 130)
		if not unlocked then
			kit.piece({ node = k.node, ox = 0, oy = 0 }, "lucchetto", fw / 2 - 40, 0, 34)
		elseif is_new then
			kit.text(k.g, T.new, GRID_X + fw - 24, fy + 34, 16, KC.HOT_TOP, "end", 1)
		else
			local count = #missions.criteria(final)
			little_stars(k.g, c.stelle[final.id] or {}, count, final.medaglia ~= nil, GRID_X + fw - 30 - count * 20, fy + 28, 17)
		end
		if unlocked then kit.zone(g, c.buttons, GRID_X, fy, fw, 56, "missione:" .. final.id) end
		c.from[final.id] = { x = GRID_X + fw / 2, y = 720 - (fy + 28) + gui.get_position(c.radice).y, w = fw, h = 56 }
	end
end

-- the light panel (f2eadf) times this is the portraits' ground (f5e3c5)
local PORTRAIT_GROUND = vmath.vector4(1, 0.97, 0.883, 1)

-- who guides the chapter, on the left: the portrait on a light plate in the
-- cream of the drawing's own ground, so the two read as one piece (Sergio,
-- 19 Nov), and under it how far you are
local function guide(c, cap)
	local g = c.kg
	local who = cap == payload.CAPITOLI[1] and "favilla" or "fabbro"
	local p = kit.plate(g, 60, 180, 330, 400, KC.HOT, { sk = 20, fill = KC.SAND })
	kit.tint(p.parts, PORTRAIT_GROUND)
	local pic = gui.new_box_node(vmath.vector3(4, 35, 0), vmath.vector3(306, 306, 0))
	gui.set_texture(pic, "ritratti")
	gui.play_flipbook(pic, who .. (who == "favilla" and "_spiega" or "_calma"))
	gui.set_parent(pic, p.face_node)
	kit.text(g, TV[who], 90, 558, 28, KC.INK)
	local done, got = 0, 0
	for _, l in ipairs(cap.missioni) do
		local st = c.stelle[l.id] or {}
		if st[1] then done = done + 1 end
		got = got + missions.count(st)
	end
	local on_plate = kit.caption(c.low, kit.PLATE_X, kit.PLATE_Y, 340, 62, 22)
	kit.text(on_plate.g, T.progress:format(done, #cap.missioni, got), kit.PLATE_X + 170, kit.PLATE_Y + 38, 19, kit.TAB_HOT, "middle", 0.5)
end

-- ---------------------------------------------------------------- the map

-- After the Forge (the chapters of the top floor done) the campaign is the way
-- down through hell (Sergio, 10-12 Nov): the nine circles as nine slices drawn
-- by Codex (WB-026, ui/slices.lua), stacked from the Limbo down to Favilla in
-- the ice. All nine are always there and whole: only the circles reached are
-- lit (Sergio, 11 Nov), the next one has its padlock and says what opens it,
-- the ones under it are dark but still themselves. Dragging up and down the
-- stack follows the finger and settles on the nearest circle (Sergio, 28 Nov):
-- the one coming to the front grows and tilts from seen from the side to seen
-- almost from above, with its edge lit; the others stay flat, seen from the
-- side. The Limbo is its own board (menu/limbo_board.lua, WB-102): its levels
-- are on its face, walked by the two pawns, and GIOCA plays the one they are on.
local SLICES = require "ui.slices"
-- the circle you are on, and which chapter of the campaign each open circle is
local RING_AT = 1
local RING_CHAPTER = { "girone_2" }
local LAST = #SLICES
-- where the circle in front has its middle (Figma), how far the next ones are
-- under and over it (one step of the scroll)
local MAP_X, MAP_Y, BELOW, ABOVE = 640, 352, 235, 265
-- how wide a slice is (its face, pixels of the screen): far, and in front
local FAR_W, NEAR_W = 620, 1040
-- the face of the slices' pictures (WB-026): 1291 of their 1340 pixels wide, its
-- middle at 0.39 of their height
local PIC_FACE_W, PIC_FACE_Y = 1291, 0.39
-- how dark a closed circle is: the next one, and the ones under it
local NEXT_DIM, OFF_DIM = 0.78, 0.56
-- a drag this long (pixels of the 720 high screen) is one circle; a shorter
-- move than STILL is a touch
local DRAG, STILL = 300, 10
-- the plates of the two chapters done, under the thread
local CHAPTER_W = 250
-- the plate of the story shown at the bottom of it all
local PRISON = "s_ghiaccio"
-- the accent of each circle: its name on the rail and on the slice, its edge lit
local RING_ACCENT = {
	kit.hex("d9cfa8"), kit.hex("ff5fa8"), kit.hex("a9a08c"), kit.hex("d4a94a"), kit.hex("5fb8a8"),
	kit.hex("e0763a"), kit.hex("e04a4a"), kit.hex("b8b04a"), kit.hex("8fd0f0"),
}

local function ring_chapter(i)
	local id = RING_CHAPTER[i]
	for _, cap in ipairs(payload.CAPITOLI) do
		if cap.id == id then return cap end
	end
end

-- the chapters on the tabs of the top floor (the circles are on the map)
local function tab_chapters()
	local out = {}
	for _, cap in ipairs(payload.CAPITOLI) do
		local ring = false
		for _, id in ipairs(RING_CHAPTER) do ring = ring or id == cap.id end
		if not ring then out[#out + 1] = cap end
	end
	return out
end

local function funnel_on(c)
	for _, cap in ipairs(tab_chapters()) do
		if not chapter_completed(c, cap) then return false end
	end
	return true
end

local function chapter_stars(c, cap)
	local got, all = 0, 0
	for _, l in ipairs(cap.missioni) do
		local n = #missions.criteria(l)
		for k = 1, n do
			if (c.stelle[l.id] or {})[k] then got = got + 1 end
		end
		all = all + n
	end
	return got, all
end

local function smooth(t)
	t = math.max(0, math.min(1, t))
	return t * t * (3 - 2 * t)
end

-- where slice i is when the scroll is at p: its middle (Figma), its scale, how
-- much it is in front (e: 0 .. 1), how much it is seen
local function spot(i, p)
	local d = i - p
	local e = smooth(1 - math.abs(d))
	local y = d >= 0 and MAP_Y + BELOW * d or MAP_Y + ABOVE * d
	local w = FAR_W + (NEAR_W - FAR_W) * e
	return y, w, e, d >= 0 and 1 or math.max(0, 1 + d * 0.45)
end

-- a slice drawn as one picture (WB-026): its name on the front, the padlock if
-- closed. Everything is its child: it slides and grows with it
local function slice(c, i)
	local g = c.stack
	local h = SLICES[i].h
	local holder = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
	gui.set_visible(holder, false)
	gui.set_parent(holder, g.node)
	local n = gui.new_box_node(vmath.vector3(0, (PIC_FACE_Y - 0.5) * h, 0), vmath.vector3(SLICES[i].w, h, 0))
	gui.set_texture(n, "fette")
	gui.play_flipbook(n, SLICES[i].image)
	gui.set_parent(n, holder)
	local closed = i > RING_AT
	local dim = not closed and 1 or i == RING_AT + 1 and NEXT_DIM or OFF_DIM
	gui.set_color(n, vmath.vector4(dim, dim, dim, 1))
	local sg = { node = n, ox = 0, oy = 0 }
	local opens
	local r = T.rings[i]
	local W = SLICES[i].w
	-- (texts at least the smallest size when the slice is far)
	local function size(s) return math.max(s, kit.MIN_TEXT * W / FAR_W) end
	-- (all of it fades with the slice, when it is far above)
	gui.set_inherit_alpha(n, true)
	gui.set_inherit_alpha(kit.text(sg, T.ring_name:format(r[1], r[2]), 0, h * 0.36, size(22), closed and KC.MUTE or RING_ACCENT[i], "middle", 1.5), true)
	if closed then
		-- the padlock inside, on the right; the next one says what opens it
		local lock = kit.piece(sg, "lucchetto", W * 0.36, h * 0.12, i == RING_AT + 1 and 70 or 58)
		gui.set_inherit_alpha(lock, true)
		if i > RING_AT + 1 then gui.set_color(lock, vmath.vector4(0.6, 0.6, 0.66, 1)) end
		if i == RING_AT + 1 then
			opens = kit.text(sg, T.ring_opens:format(T.rings[RING_AT][3]), 0, -h * 0.1, size(17), KC.SAND, "middle", 1)
			gui.set_inherit_alpha(opens, true)
		end
	end
	kit.zone(sg, c.buttons, -W * 0.46, -h / 2, W * 0.92, h, "girone:" .. i)
	return { node = holder, scale = 1 / PIC_FACE_W, opens = opens }
end

-- the Limbo: its own board (menu/limbo_board.lua)
local function ring_board(c, i)
	local holder = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
	gui.set_visible(holder, false)
	gui.set_parent(holder, c.stack.node)
	local L = board.new(c, holder, ring_chapter(i), RING_ACCENT[i], NEAR_W / (2 * require("menu.board_pieces").face.rx))
	-- its name on the wall, like the others
	local r = T.rings[i]
	local _, low = board.size(1)
	local name = kit.text({ node = holder, ox = 0, oy = 0 }, T.ring_name:format(r[1], r[2]), 0, 0, 30, RING_ACCENT[i], "middle", 1.5)
	gui.set_inherit_alpha(name, true)
	gui.set_outline(name, vmath.vector4(0.04, 0.03, 0.04, 1))
	return { node = holder, scale = 1 / (2 * require("menu.board_pieces").face.rx), board = L, name = name, low = low }
end

-- every slice where the scroll puts it, the nearest one over the others
local function place(c)
	local order = {}
	for i, s in ipairs(c.slices) do
		local y, w, e, a = spot(i, c.p)
		local k = w * s.scale
		gui.set_position(s.node, vmath.vector3(MAP_X - c.stack.ox, c.stack.oy - y, 0))
		gui.set_scale(s.node, vmath.vector3(k, k, 1))
		gui.set_color(s.node, vmath.vector4(1, 1, 1, a))
		gui.set_enabled(s.node, a > 0.01 and y < 900)
		-- (what opens it: only near the front, not peeking under the one in front)
		if s.opens then gui.set_color(s.opens, vmath.vector4(KC.SAND.x, KC.SAND.y, KC.SAND.z, smooth((e - 0.3) / 0.4))) end
		if s.board then
			board.set(s.board, e)
			-- (in the middle of the wall, at the front)
			local top, low = board.size(0.3 + 0.7 * e)
			gui.set_position(s.name, vmath.vector3(0, -(top + low) / 2 + 4, 0))
		end
		order[#order + 1] = { s = s, d = math.abs(i - c.p), i = i }
	end
	table.sort(order, function(a, b)
		if a.d ~= b.d then return a.d > b.d end
		return a.i < b.i
	end)
	for k = 2, #order do gui.move_above(order[k].s.node, order[k - 1].s.node) end
end

-- a small block of the left column: a small label in its color and its lines
local function note(g, y, color, label, lines)
	kit.text(g, label, 34, y, 16, color, "start", 1.5)
	for i, line in ipairs(lines) do
		fit(kit.text(g, line, 34, y + i * 26 + 2, i == 1 and 22 or 16, i == 1 and KC.SAND or KC.MUTE, "start", 0.5), 250)
	end
end

local function build_map(c)
	local g = c.kg
	local look = math.max(1, math.min(LAST, c.scelta.look or RING_AT))
	c.scelta.look = look
	c.p = c.p or look
	c.target = c.target or look
	local r = T.rings[look]
	-- the circle looked at gives the screen its name and its color
	c.head = kit.header(c.buttons, r[2], RING_ACCENT[look], "indietro", common.home)
	-- the stack never goes under the thread (Sergio, 15 Nov): its slices are
	-- cut there, the lower ones go on out of sight
	local top = -720
	local clip = gui.new_box_node(vmath.vector3(640, 720 - (kit.THREAD + top) / 2, 0), vmath.vector3(1280 * screen.FULL, kit.THREAD - top, 0))
	gui.set_clipping_mode(clip, gui.CLIPPING_MODE_STENCIL)
	gui.set_clipping_visible(clip, false)
	gui.set_parent(clip, g.node)
	c.stack = { node = clip, ox = 640, oy = (kit.THREAD + top) / 2 }
	c.slices = {}
	for i = 1, LAST do
		c.slices[i] = (RING_CHAPTER[i] and i <= RING_AT) and ring_board(c, i) or slice(c, i)
	end
	place(c)
	-- under the last one: Favilla in the ice, the plate of the kidnapping (Sergio, 11 Nov)
	if look == LAST then
		local tex, size = ill.story(PRISON)
		local k = kit.card(g, MAP_X - 150, 426, 300, 176, KC.STEEL, {})
		if tex then
			c.prison = true
			kit.card_picture(k, tex, 168, size.w / size.h, 1)
		end
		kit.pop(k.node, 0.15)
	end
	-- on the left, under the name: where it is, its hazard, its keeper
	local tl = c.head.top_left
	local state = look == RING_AT and T.ring_here or look == RING_AT + 1 and T.ring_opens:format(T.rings[RING_AT][3]) or T.ring_closed
	kit.text(tl, T.ring_title:format(r[1], state), 34, 108, 16, KC.MUTE, "start", 1.5)
	note(tl, 170, KC.ICE, T.hazard, { r[4], r[5] })
	note(tl, 280, KC.HOT, T.keeper, { r[3] })
	-- the top floor, at the bottom left under the thread: the two chapters done,
	-- each on a small plate with its name and its stars at the smallest size or
	-- more (Sergio, 17 Nov); side by side, or, in the queue, one over the other
	-- before the pill
	local stacked = kit.in_queue
	for i, cap in ipairs(tab_chapters()) do
		local name = cap == payload.CAPITOLI[1] and T.cortile or kit.upper(cap.titolo)
		local x = stacked and 168 or 168 + (i - 1) * (CHAPTER_W + 12)
		local y, tall = stacked and 620 + (i - 1) * 46 or 640, stacked and 42 or 52
		local p = kit.plate(c.low, x, y, CHAPTER_W, tall, KC.ROSE, { sk = 0 })
		local b = p.box
		local mid = y + tall / 2
		local label = kit.text(p.g, name, b.x0 + 4, mid + 6, 17, KC.SAND, "start", 0.5)
		local got, all = chapter_stars(c, cap)
		local count = kit.text(p.g, T.ring_stars:format(got, all), b.x1 - 4, mid + 6, 16, KC.MUTE, "end", 0.5)
		ui.star(b.x1 - 4 - kit.width(count) - 14 - p.g.ox, p.g.oy - mid, 18, KC.STAR, p.g.node)
		fit(label, b.x1 - b.x0 - 8 - kit.width(count) - 34)
		kit.button(c.buttons, p, "capitolo:" .. cap.id)
	end
	-- (over the stack: the lower slices pass behind them)
	gui.move_above(c.low.node, c.radice)
	-- the rail, on the right: the nine circles at a glance, each one a way there
	local tr = c.head.top_right
	local rail, step = 128, 54
	for i = 1, LAST do
		local y = rail + (i - 1) * step
		local closed = i > RING_AT
		kit.text(tr, T.rings[i][1], 1186, y + 7, i == look and 22 or 17, i == look and KC.SAND or closed and KC.MUTE or RING_ACCENT[i], "end", 1)
		local mark = kit.piece(tr, closed and "lucchetto" or "brace", 1224, y, i == look and 46 or 34)
		if closed and i ~= look then gui.set_color(mark, vmath.vector4(0.6, 0.6, 0.68, 1)) end
		kit.zone(tr, c.buttons, 1120, y - step / 2, 160, step, "girone:" .. i)
	end
	-- GIOCA: on the Limbo the level where the pawns stand
	c.play = nil
	local sub, off = T.coming_sub:format(T.rings[RING_AT][2]), true
	local l, place_name = nil, nil
	if look == RING_AT and c.board then l, place_name = board.play(c) end
	if l then
		c.play, sub, off = l.id, kit.upper(l.titolo), false
		local x, y = board.screen_of(c.scelta.tavola, MAP_X, MAP_Y, NEAR_W)
		c.from[l.id] = { x = x, y = 720 - y + gui.get_position(c.radice).y, w = 120, h = 68 }
	elseif place_name then
		sub = ("%s · %s"):format(place_name, T.board_coming)
	end
	c.action = kit.action(c.right, common.play, 930, 572, 270, 84, { icon = "az_gioca", size = 54, sub = sub, off = off })
	kit.button(c.buttons, c.action, "gioca", { main = true, spento = off })
end

-- the card miniatures of the chapter shown, given back to the GPU
local function release_textures(c)
	for _, t in ipairs(c.textures or {}) do ill.release(t[1], t[2]) end
	c.textures = {}
	if c.prison then ill.story_release(PRISON) end
	c.prison = nil
end

local function build(c)
	if c.radice then gui.delete_node(c.radice) end
	if c.head then kit.header_delete(c.head) end
	if c.right then gui.delete_node(c.right.node) end
	if c.low then gui.delete_node(c.low.node) end
	release_textures(c)
	c.buttons = {}
	c.from = {}
	c.next_id = nil
	c.board = nil
	c.dirty = nil
	c.right = kit.anchor(1280, 720, gui.ANCHOR_RIGHT, gui.ANCHOR_BOTTOM)
	c.low = kit.anchor(0, 720, gui.ANCHOR_LEFT, gui.ANCHOR_BOTTOM)
	c.radice = ui.root()
	c.kg = { node = c.radice, ox = 0, oy = 720 }
	c.stack = nil
	local g = c.kg
	-- after the kidnapping: the map of the circles, or (from the top floor) the
	-- board of a chapter, which goes back to the map
	local map = funnel_on(c)
	local on_map = map and c.scelta.view ~= "board"
	-- the backdrop
	kit.scene_focus(c.scene, on_map and 540 or 225, 360)
	-- the colonnade behind the boards, the chasm behind the map of the circles
	-- (Sergio, 18 Nov: flat backdrops, ui/flat_backdrops.lua)
	kit.scene_bg(c.scene, on_map and "voragine" or "colonnato")
	c.on_map = on_map
	if on_map then return build_map(c) end
	-- the frame (ui/kit.lua): CAMPAGNA written as the logo, the way back at the
	-- bottom left, the chapters as tabs on their rail
	c.head = kit.header(c.buttons, common.campaign, KC.HOT, map and "mappa" or "indietro", map and T.rings_back or common.home)
	local chosen, active = nil, 1
	local chapters = tab_chapters()
	for i, cap in ipairs(chapters) do
		if c.scelta.chapter == cap.id then chosen, active = cap, i end
	end
	chosen = chosen or chapters[1]
	local tabs = {}
	for i, cap in ipairs(chapters) do
		tabs[i] = { kit.upper(cap.titolo), "capitolo:" .. cap.id }
	end
	local tabs_end = kit.tabs(g, c.buttons, 440, 104, tabs, active, KC.HOT)
	-- the story seen so far, to read again: a small plate after the tabs
	if c.storia then
		local p = kit.secondary(g, TS.read_again, tabs_end + 40, 102, 210, 52, { icon = "az_rileggi" })
		kit.button(c.buttons, p, "storia")
	end
	local act = { off = true }
	if is_opened(c, chosen) then
		guide(c, chosen)
		card_list(c, chosen)
		-- the one action: the next mission to do (all done: the final again)
		local list = chosen.missioni
		local id = c.next_id or list[#list].id
		local name = ""
		for _, l in ipairs(list) do if l.id == id then name = kit.upper(l.titolo) end end
		act = { id = id, sub = c.next_id and { T.play_new:format(name), name } or T.replay_final }
	else
		guide(c, chosen)
		local prev
		for _, cp in ipairs(payload.CAPITOLI) do
			if cp == chosen then break end
			prev = cp
		end
		local done, tot = 0, prev and #prev.missioni or 0
		if prev then
			for _, l in ipairs(prev.missioni) do
				if (c.stelle[l.id] or {})[1] then done = done + 1 end
			end
		end
		kit.piece(g, "lucchetto", 820, 310, 96)
		kit.text(g, kit.upper(T.locked:format(prev and prev.titolo or payload.CAPITOLI[1].titolo)), 820, 404, 22, KC.SAND, "middle", 0.5)
		kit.text(g, kit.upper(T.done_count:format(done, tot)), 820, 436, 16, KC.MUTE, "middle", 1)
		act.sub = kit.upper(T.done_count:format(done, tot))
	end
	c.play = act.id
	c.action = kit.action(c.right, common.play, 930, 560, 270, 84, { icon = "az_gioca", size = 54, sub = act.sub, off = act.off })
	kit.button(c.buttons, c.action, "gioca", { main = true, spento = act.off })
end

function M.new(choice, stars, story, records, secrets, gifts, revealed, on_reveal)
	local c = { scelta = choice, stelle = stars or {}, storia = story, records = records or {}, segreti = secrets or {}, regali = gifts or {},
		revealed = revealed, on_reveal = on_reveal }
	-- the first time, the last chapter opened
	if not choice.chapter then
		for _, cap in ipairs(tab_chapters()) do
			if is_opened(c, cap) then choice.chapter = cap.id end
		end
	end
	-- the backdrop (ui/kit.lua)
	c.scene = kit.scene(funnel_on(c) and choice.view ~= "board" and 540 or 225, 360, { bg = funnel_on(c) and choice.view ~= "board" and "voragine" or "colonnato" })
	build(c)
	return c
end

-- The screen is made again (the pawns arrived, the stack settled on another circle)
-- only here, and only while it stays: not while it is leaving (back, the story, a
-- mission's postcard over it: made again, it would pop up over the home sliding in or
-- over the postcard), and not under a finger (the button it is pressing would go, and
-- with it the tap: Sergio, 30 Nov, back pressed as the pawns arrive did nothing)
local function can_build(c)
	return not c.leaving and not c.drag and not c.buttons.held_down
end

-- on the map the stack follows the finger up and down and, let go, settles on
-- the nearest circle; once there, that circle is the one looked at
function M.update(c, dt)
	if c.dirty and can_build(c) then return build(c) end
	if not c.on_map or c.drag or not c.target then return end
	local d = c.target - c.p
	if math.abs(d) < 0.002 then
		if c.p ~= c.target then
			c.p = c.target
			place(c)
		end
		if c.target ~= c.scelta.look and can_build(c) then
			c.scelta.look = c.target
			build(c)
		end
		return
	end
	c.p = c.p + d * math.min(1, dt * 10)
	place(c)
end

-- still moving on the map: the pawns walking, the stack going to another circle
local function moving(c)
	return c.on_map and ((c.board and c.board.walking) or (c.target and c.target ~= c.scelta.look))
end

local function handle(c, action_id, action)
	if action_id == ui.TOUCH and c.on_map then
		if action.pressed then
			c.drag = { y0 = action.y, p0 = c.p, moved = false }
		elseif c.drag and not action.released then
			local dy = action.y - c.drag.y0
			if c.drag.moved or math.abs(dy) > STILL then
				c.drag.moved = true
				c.p = math.max(1, math.min(LAST, c.drag.p0 + dy / DRAG))
				place(c)
			end
		elseif action.released and c.drag then
			local moved = c.drag.moved
			c.drag = nil
			if moved then
				c.target = math.max(1, math.min(LAST, math.floor(c.p + 0.5)))
				-- (the button under the finger goes back up, and is not pressed)
				ui.touch(c.buttons, action_id, action)
				return nil
			end
		end
	end
	local ui_action = ui.touch(c.buttons, action_id, action)
	if not ui_action then return nil end
	if ui_action == "indietro" or ui_action == "storia" then return ui_action end
	local kind, value = ui_action:match("^(%a+):(.*)$")
	-- (GIOCA while moving would play the level being left)
	if ui_action == "gioca" then return c.play and not moving(c) and { missione = c.play, da = c.from[c.play] } or nil end
	if kind == "missione" then return { missione = value, da = c.from[value] } end
	if kind == "luogo" then return board.touch(c, value) end
	if kind == "bottega" then return board.shop(c, value) end
	if kind == "girone" then
		-- another circle calls the stack there
		c.target = tonumber(value)
		return nil
	end
	if ui_action == "mappa" then
		c.scelta.view = nil
	else
		c.scelta.chapter = value
		if funnel_on(c) then c.scelta.view = "board" end
	end
	build(c)
	return nil
end

-- what the screen answers (back, the story, a mission) makes it leave; reached
-- again by a touch (INDIETRO on the postcard), it stays
function M.on_input(c, action_id, action)
	c.leaving = nil
	local out = handle(c, action_id, action)
	c.leaving = out ~= nil
	return out
end

function M.destroy(c)
	c.board = nil
	kit.header_delete(c.head)
	gui.delete_node(c.right.node)
	gui.delete_node(c.low.node)
	gui.delete_node(c.radice)
	release_textures(c)
	kit.scene_drop(c.scene)
end

return M
