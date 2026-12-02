-- The Limbo on the map of the circles (Sergio, 28-29 Nov 2026, WB-102): its slice
-- drawn by Codex in two pieces, the top face seen from above and the wall in
-- front. When the slice comes to the front (the map scrolls it there, menu/
-- campaign.lua) it tilts from almost flat, seen from the side, to almost from
-- above: the game squashes the face in height (sq, 0.3 .. 1) and lays the wall
-- along its curved front edge (drawn already curved, in tiles: in front, with
-- the slice straight, it is one round picture; squashed, each tile follows the edge),
-- tall from the side and lower in front, where only its top shows. Its edge
-- lights up in the colour of the circle. On the face, seen from above: the
-- dotted line along the roads Codex drew, the levels as numbered dots with their
-- names (Caronte, the keeper, in gold), the one secret road with the shop of the gift on it,
-- and the two pawns, the heads of the apprentice and of the Smith of the story.
-- Touching an open level the pawns hop straight from level to level along the road
-- (the secret road taken once open, over the shop), the Smith just after; touching the level where they
-- stand plays it.
--
--   local board = require "menu.limbo_board"
--   local L = board.new(c, parent, cap, accent)   -- the slice under parent (its centre at the parent's origin)
--   board.set(L, e)                    -- e: 0 seen from the side .. 1 from above, in front
--   board.size(sq)                     -- its height in its units, from the top of the face to the bottom of the wall
--   board.touch(c, key)                -- a place touched: { missione = id, da } to play, or nil
--   board.play(c)                      -- the level where the pawns stand: id, its title

local ui = require "ui.ui"
local kit = require "ui.kit"
local missions = require "sim.missions"
local PIECES = require "menu.board_pieces"
local T = require("lang.text").campaign
local audio = require "ui.audio"

local M = {}

local KC = kit.C
local F = PIECES.face
-- the units of the slice: pixels of the face's picture, from the centre of its ellipse, y down
local RX, RY = F.rx, F.ry
-- the wall (tools/grafica/tabellone.py): how much of it shows (units), from the side and in front
local WALL, FRONT = PIECES.wall.height, PIECES.wall.front
local INK = vmath.vector4(0.04, 0.03, 0.04, 1)
-- how much of the wall shows at squash sq (0.3 from the side .. 1 in front)
local function wall_height(sq)
	return WALL - (WALL - FRONT) * (sq - 0.3) / 0.7
end

-- a point of the approved layout (the prototype: x 20..1320, centre 670, 215, ry 190)
local function P(x, y) return { (x - 670) * RX / 650, (y - 215) * RY / 190 } end
-- the levels in order along the road, then the keeper
local PLACES = {
	{ key = "porta", at = P(300, 323) },
	{ key = "leva", at = P(150, 198) },
	{ key = "muri", at = P(370, 110) },
	{ key = "ruscello", at = P(770, 233) },
	{ key = "spiriti", at = P(1010, 119) },
	{ key = "caronte", at = P(1150, 224), keeper = true },
}
-- the shortcut (Sergio, 2 Dec: one secret per girone, and it leads to the Smith's gift): the
-- secret road from the lever to the stream, open once the secret of the level it leaves from is
-- found (missions.secret: nothing says how). On it, by the anvil drawn on the face, the shop of
-- the Smith: the girone's gift (menu/gift.lua), the prize for finding the road
local SHORTS = {
	{ key = "segreta", a = 2, b = 4 },
}
local SHOP = { key = "bottega" }
-- where the shop sits on the secret road: under the anvil of the face
local ANVIL = { -170, 85 }
-- the middle lines of the roads Codex drew (tools/grafica/strade.py)
local ROADS = PIECES.roads
-- the nearest point of a line to p: its index
local function nearest(line, p)
	local best, k = math.huge, 1
	for i, q in ipairs(line) do
		local dx, dy = q[1] - p[1], q[2] - p[2]
		local d = dx * dx + dy * dy
		if d < best then best, k = d, i end
	end
	return k
end
-- every place sits on the main road, where it is nearest to the layout
for _, p in ipairs(PLACES) do
	p.on = nearest(ROADS.main, p.at)
	p.at = ROADS.main[p.on]
end
-- a piece of a line, from index a to b
local function piece(line, a, b)
	local out = {}
	for i = a, b do out[#out + 1] = line[i] end
	return out
end
-- the secret road on the grey road Codex drew, from the lever to the stream, through the shop
do
	local a, mid = nearest(ROADS.grey, PLACES[2].at), nearest(ROADS.grey, PLACES[4].at)
	SHORTS[1].line = piece(ROADS.grey, a, mid)
	SHOP.on = nearest(ROADS.grey, ANVIL)
	SHOP.at = ROADS.grey[SHOP.on]
end
-- the clouds over the secret road (WB-115): where along it (0..1), how wide and how high above
-- it (screen pixels, the slice in front)
local CLOUDS = {
	{ name = "nuvola_tabellone_1", t = 0.1, w = 70, up = 44 },
	{ name = "nuvola_tabellone_2", t = 0.27, w = 62, up = 40 },
	{ name = "nuvola_tabellone_3", t = 0.48, w = 60, up = 38 },
	{ name = "nuvola_tabellone_1", t = 0.88, w = 58, up = 44 },
}
-- the dots of the roads: how far apart (units)
local GAP, GAP_SHORT = 21, 17
-- the pawns go to a place straight, in one hop: its time (seconds: at least min, more
-- per unit of the way, at most max), how high (units), and how much later the Smith leaves
local DASH = { min = 0.16, per = 0.00035, max = 0.38, lift = 14, lift_per = 0.05, lift_max = 46, follow = 0.07 }
local ME_OFF, SMITH_OFF = { 18, 16 }, { -24, 4 }
-- a coin under the mouse
local HOVER = vmath.vector3(1.15, 1.15, 1)
-- the stars of a level not taken yet
local STAR_OFF = vmath.vector4(0.2, 0.18, 0.22, 1)
-- the pawns' width (pixels of the screen, the slice in front)
local ME_W, SMITH_W = 58, 66
-- the tags of the levels (screen pixels, the slice in front): text and star size, height with
-- and without stars, padding, the gap between two; their rows (how high their middle is over
-- the top of the face), and where they may go (from the middle of the slice: the
-- columns of the screen are outside); the colour of the thread, open and closed
local TAG = {
	text = 16, star = 14, h = 42, h_name = 30, pad = 6, gap = 10,
	rows = { 126, 172 }, left = -440, right = 500,
	thread = vmath.vector4(0.93, 0.85, 0.66, 1), thread_off = vmath.vector4(0.55, 0.55, 0.57, 1),
}
-- (pixels of the screen per unit, with the slice in front: M.new)
local K = 1

-- ---------------------------------------------------------------- the roads

-- the main road from place i to place i + 1
local function segment(i)
	return piece(ROADS.main, PLACES[i].on, PLACES[i + 1].on)
end

-- points every gap along a polyline, leaving pad free at both ends
local function spaced(pts, gap, pad)
	local acc, len = { 0 }, 0
	for k = 2, #pts do
		local dx, dy = pts[k][1] - pts[k - 1][1], pts[k][2] - pts[k - 1][2]
		len = len + math.sqrt(dx * dx + dy * dy)
		acc[k] = len
	end
	local n = math.max(1, math.floor((len - 2 * pad) / gap + 0.5))
	local out, j = {}, 2
	for k = 0, n do
		local s = pad + (len - 2 * pad) * k / n
		while j < #acc and acc[j] < s do j = j + 1 end
		local u = (s - acc[j - 1]) / math.max(1e-6, acc[j] - acc[j - 1])
		out[#out + 1] = { pts[j - 1][1] + (pts[j][1] - pts[j - 1][1]) * u, pts[j - 1][2] + (pts[j][2] - pts[j - 1][2]) * u }
	end
	return out
end

-- ---------------------------------------------------------------- the levels

local function won(c, l) return l and (c.stelle[l.id] or {})[1] ~= nil end

-- a shortcut is open: the secret of the level it starts from was found
local function short_open(c, cap, r)
	local l = cap.missioni[r.a]
	return l and c.segreti and c.segreti[l.id] == true or false
end

local function index_of(key)
	for i, p in ipairs(PLACES) do if p.key == key then return i end end
end

-- open: the first, and every one after a won level
local function opened(c, cap, i)
	if i == 1 then return true end
	for _, r in ipairs(SHORTS) do
		if r.b == i and short_open(c, cap, r) then return true end
	end
	return won(c, cap.missioni[i - 1])
end

-- where the pawns stand: the place chosen last, or the level to play now
local function here(c, cap)
	local at = c.scelta.tavola
	if at and index_of(at) and opened(c, cap, index_of(at)) then return at end
	at = PLACES[1].key
	for i, p in ipairs(PLACES) do
		if opened(c, cap, i) then at = p.key end
		local l = cap.missioni[i]
		if not l or not won(c, l) then break end
	end
	return at
end

-- ---------------------------------------------------------------- the nodes

local function node(parent, name, w, h, pivot)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(w, h, 0))
	gui.set_texture(n, "tabellone")
	gui.play_flipbook(n, name)
	if pivot then gui.set_pivot(n, pivot) end
	gui.set_parent(n, parent)
	-- (everything fades with the slice, when it is far above)
	gui.set_inherit_alpha(n, true)
	return n
end

-- a node of its own drawing nothing: only its children are seen
local function empty(parent)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
	gui.set_visible(n, false)
	gui.set_parent(n, parent)
	gui.set_inherit_alpha(n, true)
	return n
end

-- something on the face at a (units), shown from e0 to e1 of the tilt
local function on_face(L, n, a, dy, e0, e1)
	L.items[#L.items + 1] = { n = n, x = a[1], y = a[2], dy = dy or 0, e0 = e0 or 0.2, e1 = e1 or 0.6 }
	return n
end

local function pawn(L, name, w)
	local root = empty(L.top)
	local body = empty(root)
	local m = PIECES[name]
	local pic = node(body, name, w, w * m.h / m.w, gui.PIVOT_S)
	gui.set_inherit_alpha(pic, false)
	return { root = root, body = body, pic = pic, x = 0, y = 0, L = L }
end

local function look_at(p, dx)
	if math.abs(dx) < 0.5 then return end
	local s = gui.get_scale(p.pic)
	gui.set_scale(p.pic, vmath.vector3(dx < 0 and -math.abs(s.x) or math.abs(s.x), s.y, 1))
end

-- a pawn at (x, y) of the face: where it is on the screen depends on the tilt
local function stand(p, x, y)
	p.x, p.y = x, y
	gui.set_position(p.root, vmath.vector3(x, -y * p.L.sq, 0))
end

-- the coin of a place in a state (aperto, qui, chiuso: tools/grafica/tabellone.py)
local function coin_name(p, i, state)
	if p.keeper then return state == "aperto" and "pallino_custode" or "pallino_custode_" .. state end
	return ("pallino_%s_%d"):format(state, i)
end

local function set_coin(L, key, state)
	local o = L.coins[key]
	local name = coin_name(o.p, o.i, state)
	local m = PIECES[name]
	gui.play_flipbook(o.n, name)
	gui.set_size(o.n, vmath.vector3(m.w / 2 / K, m.h / 2 / K, 0))
	o.state = state
end

local function clamp01(v) return math.max(0, math.min(1, v)) end

-- the tag of a level (Sergio, 30 Nov): number and name above the slice, hung on a straight
-- thread down to its coin, with the stars the level gives under them (lit the ones taken);
-- gold where the pawns stand, grey while closed; touching it is touching the level. M.set
-- lays them out
local function tag(L, p, i, state, l)
	local name = p.keeper and T.board[p.key] or ("%d · %s"):format(i, T.board[p.key])
	local n = l and #missions.criteria(l) or 0
	local w = math.max(kit.label_width(name) - 40, n * (TAG.star + 4)) + 2 * TAG.pad
	local h = n > 0 and TAG.h or TAG.h_name
	local t = { p = p, w = w, h = h, open = state ~= "chiuso" }
	-- (the thread first, behind the coins)
	t.thread = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
	gui.set_parent(t.thread, L.threads)
	gui.set_pivot(t.thread, gui.PIVOT_S)
	gui.set_inherit_alpha(t.thread, true)
	gui.set_color(t.thread, state == "qui" and KC.HOT or t.open and TAG.thread or TAG.thread_off)
	t.n = empty(L.tags)
	local g = { node = t.n, ox = 0, oy = 0 }
	-- the words free, with the dark outline (Sergio, 30 Nov: no box), gold where you are
	local color = state == "chiuso" and KC.MUTE or state == "qui" and KC.HOT or KC.SAND
	local y = n > 0 and -h / 2 + TAG.pad - 2 + TAG.text / 2 or 0
	local txt = kit.text(g, name, 0, (y + TAG.text * 0.42) / K, TAG.text / K, color, "middle", 1)
	gui.set_outline(txt, INK)
	gui.set_inherit_alpha(txt, true)
	-- the stars the level gives, always: lit the ones taken, empty the others
	if n > 0 then
		local got = L.c.stelle[l.id] or {}
		for k = 1, n do
			local x = ((k - 1) - (n - 1) / 2) * (TAG.star + 4)
			local star = ui.star(x / K, -(h / 2 - TAG.pad - TAG.star / 2 + 1) / K, TAG.star / K, got[k] and KC.STAR or STAR_OFF, t.n)
			gui.set_inherit_alpha(star, true)
		end
	end
	-- touched, the tag is the level (like its coin)
	kit.zone(g, L.c.buttons, -w / 2 / K, -h / 2 / K, w / K, h / K, "luogo:" .. p.key)
	L.tag_list[#L.tag_list + 1] = t
end

-- the tags above the slice (Sergio, 30 Nov: «gestisci le loro altezze in base agli spazi»), from
-- left to right in the order of their coins: each straight above its coin (kept between the
-- columns of the screen), on the lowest row where it touches no other tag, no thread crosses
-- it and its own thread crosses no tag; where none is free there, moved aside as little as it can
-- (screen pixels from the centre of the slice, rows: how high their middle is over the face)
local function lay_tags(L)
	local list = {}
	for _, t in ipairs(L.tag_list) do list[#list + 1] = t end
	-- (the coins further back first: they take the low rows, the threads of the coins in front,
	-- longer, go up past them; Sergio, 2 Dec: «il 3 più basso dell'1»)
	table.sort(list, function(a, b)
		if a.p.at[2] ~= b.p.at[2] then return a.p.at[2] < b.p.at[2] end
		return a.p.key < b.p.key
	end)
	local placed = {}
	-- (in screen pixels from the centre, y up, the slice in front: a tag at x on the row rise is
	-- the box x0..x1, y0..y1; its thread goes from the bottom of the box down to its coin)
	local top = RY * K
	local function box(t, x, rise)
		local half = t.w / 2 - 12
		local b = { x0 = x - t.w / 2 - TAG.gap, x1 = x + t.w / 2 + TAG.gap, y0 = top + rise - t.h / 2, y1 = top + rise + t.h / 2,
			tx0 = x - t.w / 2, tx1 = x + t.w / 2 }
		b.ax, b.ay = math.max(x - half, math.min(x + half, t.p.at[1] * K)), b.y0
		b.cx, b.cy = t.p.at[1] * K, -t.p.at[2] * K
		return b
	end
	-- does the thread of a cross the box of b
	local function crosses(a, b)
		local lo, hi = math.max(a.cy, b.y0), math.min(a.ay, b.y1)
		if lo > hi then return false end
		for _, y in ipairs({ lo, hi }) do
			local x = a.cx + (a.ax - a.cx) * (y - a.cy) / math.max(1, a.ay - a.cy)
			if x > b.tx0 and x < b.tx1 then return true end
		end
		local x_lo = a.cx + (a.ax - a.cx) * (lo - a.cy) / math.max(1, a.ay - a.cy)
		local x_hi = a.cx + (a.ax - a.cx) * (hi - a.cy) / math.max(1, a.ay - a.cy)
		return (x_lo - b.tx0) * (x_hi - b.tx0) < 0 or (x_lo - b.tx1) * (x_hi - b.tx1) < 0
	end
	local function free(t, x, rise)
		local b = box(t, x, rise)
		for _, q in ipairs(placed) do
			if b.x0 < q.x1 and q.x0 < b.x1 and b.y0 < q.y1 and q.y0 < b.y1 then return false end
			if crosses(q, b) or crosses(b, q) then return false end
		end
		return b
	end
	-- (Sergio, 2 Dec: the threads always go straight up: each tag over its coin, on the lowest
	-- row where it touches no other tag and no thread crosses it, slid sideways if needed but
	-- never so far that the coin is not under it; inside the screen's edges)
	for _, t in ipairs(list) do
		local cx, half = t.p.at[1] * K, t.w / 2 - 12
		local lo = math.max(cx - half, TAG.left + t.w / 2)
		local hi = math.min(cx + half, TAG.right - t.w / 2)
		local x0 = math.max(lo, math.min(hi, cx))
		local x, rise = x0, TAG.rows[#TAG.rows]
		local found
		for _, r in ipairs(TAG.rows) do
			for d = 0, hi - lo, 6 do
				for _, side in ipairs({ 1, -1 }) do
					local px = x0 + side * d
					if px >= lo and px <= hi and free(t, px, r) then x, rise, found = px, r, true break end
				end
				if found then break end
			end
			if found then break end
		end
		placed[#placed + 1] = box(t, x, rise)
		t.x, t.rise = x / K, rise
	end
end

function M.new(c, parent, cap, accent, k)
	K = k
	local L = { c = c, cap = cap, items = {}, walls = {}, sq = 1, e = 1 }
	L.root = empty(parent)
	-- the light of the edge, behind everything, in the circle's colour
	L.light = node(L.root, "limbo_luce", PIECES.limbo_luce.w * 2, PIECES.limbo_luce.h * 2)
	gui.set_color(L.light, vmath.vector4(accent.x, accent.y, accent.z, 0))
	-- the wall, tile after tile along the front edge, three times (drawn for the slice in
	-- front, half way and seen from the side), then the face over it. Only its top shows: WALL
	-- tall from the side, FRONT in front (the scroll prototype, Sergio 30 Nov), cut along the
	-- edge by two clippers, the band under the centre line and the ellipse of the bottom edge,
	-- each with its own copy of the tiles; behind them the ink of the outline
	local function shape(pie, parent, clip, inverted)
		local n = pie and gui.new_pie_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
			or gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(0, 0, 0))
		gui.set_parent(n, parent)
		gui.set_inherit_alpha(n, true)
		gui.set_color(n, INK)
		if pie then
			gui.set_perimeter_vertices(n, 160)
		else
			-- (a band hangs from the centre line, its pivot at the top)
			gui.set_pivot(n, gui.PIVOT_N)
		end
		if clip then
			gui.set_clipping_mode(n, gui.CLIPPING_MODE_STENCIL)
			gui.set_clipping_visible(n, false)
			gui.set_clipping_inverted(n, inverted or false)
		end
		return n
	end
	-- (the two never overlap: while the slice fades, what is drawn twice would show. The
	-- ellipse sits at the bottom edge, and what is under it is kept back to the origin)
	L.ink_band = shape(false, L.root)
	L.ink_cut = shape(false, L.root, true, true)
	L.ink_round = shape(true, L.ink_cut)
	L.clip_band = shape(false, L.root, true)
	L.clip_round = shape(true, L.root, true)
	L.clip_cut = shape(false, L.clip_round, true, true)
	local cuts = PIECES.wall.cuts
	for _, set in ipairs(PIECES.wall.sets) do
		local w = { sq = set.sq, tiles = {}, wholes = {} }
		local x0 = -set.w / 2
		for _, clip in ipairs({ L.clip_band, L.clip_cut }) do
			for k = 1, #cuts - 1 do
				local name = ("%s%03d"):format(set.prefix, k - 1)
				local m = PIECES[name]
				-- (each tile has a margin taken from its neighbours on both sides: no seam)
				local s = node(clip, name, m.w, m.h, gui.PIVOT_NW)
				w.tiles[#w.tiles + 1] = { n = s, x = x0 + cuts[k] - PIECES.wall.margin, mid = x0 + (cuts[k] + cuts[k + 1]) / 2 }
			end
			-- (and whole: with the slice still at its squash, one picture, no seams)
			if set.whole then
				local m = PIECES[set.prefix .. "intera"]
				local n = node(clip, set.prefix .. "intera", m.w, m.h, gui.PIVOT_NW)
				gui.set_position(n, vmath.vector3(x0, 4, 0))
				w.wholes[#w.wholes + 1] = n
			end
		end
		L.walls[#L.walls + 1] = w
	end
	L.face = node(L.root, "limbo_faccia", PIECES.limbo_faccia.w, PIECES.limbo_faccia.h)
	-- (the picture's middle is above the ellipse's: the face squashes around the ellipse)
	L.face_dy = F.cy - PIECES.limbo_faccia.h / 2
	L.face_dx = PIECES.limbo_faccia.w / 2 - F.cx
	-- what goes on the face, from the back to the front (the threads of the tags first)
	L.threads = empty(L.root)
	L.top = empty(L.root)
	L.tags = empty(L.root)
	L.tag_list, L.tag_alpha = {}, 1
	-- the clouds over the secret road (Sergio, 2 Dec, proposal A): they say, to whoever thinks
	-- about it, that this road is walked upside down. Always there, open or not
	for _, c0 in ipairs(CLOUDS) do
		local line = SHORTS[1].line
		local q = line[math.max(1, math.floor(#line * c0.t + 0.5))]
		local m = PIECES[c0.name]
		local n = node(L.top, c0.name, c0.w / K, c0.w * m.h / m.w / K)
		on_face(L, n, q, c0.up / K)
	end
	local function dots(pts, gap, piece, d, dim)
		local out = {}
		for _, s in ipairs(spaced(pts, gap, 18)) do
			local m = node(L.top, piece, d, d)
			if dim then gui.set_color(m, vmath.vector4(0.6, 0.6, 0.62, 1)) end
			on_face(L, m, s)
			out[#out + 1] = L.items[#L.items]
		end
		return out
	end
	for i = 1, #PLACES - 1 do dots(segment(i), GAP, "puntino", 11, not opened(c, cap, i + 1)) end
	-- the secret road (Sergio, 2 Dec, proposal A): not there until its secret is found; then,
	-- the first time the slice comes in front, it draws itself from the lever, lights the gift
	-- and reaches the stream (M.set, reveal); after that it is just there
	local seen = c.revealed and c.revealed.limbo
	for _, r in ipairs(SHORTS) do
		local road = dots(r.line, GAP_SHORT, "puntino_azzurro", 10, false)
		local open = short_open(c, cap, r)
		if not open or not seen then
			for _, it in ipairs(road) do it.a = 0 end
		end
		if open and not seen then L.reveal = road end
	end
	-- the levels: a brass coin each with its number (tools/grafica/pallini.py), grey while
	-- closed, bigger and glowing where the pawns stand; the keeper in gold with its crown
	local at = here(c, cap)
	L.coins = {}
	for i, p in ipairs(PLACES) do
		local open = opened(c, cap, i)
		local state = p.key == at and "qui" or open and "aperto" or "chiuso"
		local coin = on_face(L, node(L.top, coin_name(p, i, state), 1, 1), p.at)
		L.coins[p.key] = { n = coin, p = p, i = i, open = open }
		set_coin(L, p.key, state)
		tag(L, p, i, state, cap.missioni[i])
		local z = kit.zone({ node = L.top, ox = 0, oy = 0 }, c.buttons, -44 / K, -44 / K, 88 / K, 88 / K, "luogo:" .. p.key)
		on_face(L, z.nodo, p.at)
		-- the mouse over it (and the controller's light): the coin grows a little; touched, it
		-- bounces with the sparks, like every plate of the kit
		z.piastra = { node = coin, on_light = function(on)
			gui.animate(coin, "scale", on and HOVER or vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.15)
		end }
	end
	-- the BOTTEGA: the girone's gift (menu/gift.lua). Lit only while the gift waits (the
	-- secret found, nothing taken yet: c.regali, sim/wallet.lua board_gift)
	-- (gold with the anvil, WB-117, while it waits; grey before and after)
	local open = c.regali.limbo == "open" and not L.reveal
	local name = open and "pallino_bottega" or "pallino_bottega_chiuso"
	local m = PIECES[name]
	local shop = on_face(L, node(L.top, name, m.w / 2 / K, m.h / 2 / K), SHOP.at)
	L.shop = shop
	if open then
		gui.animate(shop, "scale", vmath.vector3(1.1, 1.1, 1), gui.EASING_INOUTSINE, 0.9, 0, nil, gui.PLAYBACK_LOOP_PINGPONG)
	end
	local sz = kit.zone({ node = L.top, ox = 0, oy = 0 }, c.buttons, -44 / K, -44 / K, 88 / K, 88 / K, "bottega:limbo")
	on_face(L, sz.nodo, SHOP.at)
	sz.piastra = { node = shop, on_light = function(on)
		gui.animate(shop, "scale", on and HOVER or vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.15)
	end }
	-- the pawns, on the place where they stand
	c.scelta.tavola = at
	local spot = PLACES[index_of(at)].at
	L.smith = pawn(L, "pedina_fabbro", SMITH_W / K)
	L.me = pawn(L, "pedina_apprendista", ME_W / K)
	stand(L.smith, spot[1] + SMITH_OFF[1], spot[2] + SMITH_OFF[2])
	stand(L.me, spot[1] + ME_OFF[1], spot[2] + ME_OFF[2])
	look_at(L.smith, 1)
	lay_tags(L)
	c.board = L
	M.set(L, 1)
	return L
end


-- the tilt: e 0 (far, from the side) .. 1 (in front, from above)
-- the secret road draws itself, dot after dot from the lever (REVEAL.step apart, after
-- REVEAL.wait); where it passes the shop the gift lights up with its sparks; at the end it is
-- remembered (c.revealed, the phone's profile: p.svelati) so it happens once
local REVEAL = { wait = 0.35, step = 0.045 }
local function reveal(L)
	local road, c = L.reveal, L.c
	L.revealing = true
	audio.play("segreto")
	-- the dot nearest to the shop: there the gift lights
	local best, at = math.huge, 1
	for i, it in ipairs(road) do
		local dx, dy = it.x - SHOP.at[1], it.y - SHOP.at[2]
		if dx * dx + dy * dy < best then best, at = dx * dx + dy * dy, i end
	end
	for i, it in ipairs(road) do
		timer.delay(REVEAL.wait + i * REVEAL.step, false, function()
			-- (the board was built again or closed meanwhile: its nodes are gone)
			if c.board ~= L then return end
			it.a = 1
			gui.set_scale(it.n, vmath.vector3(1.8, 1.8, 1))
			gui.animate(it.n, "scale", vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.25)
			M.set(L, L.e)
			if i == at and c.regali.limbo == "open" then
				local m = PIECES.pallino_bottega
				gui.play_flipbook(L.shop, "pallino_bottega")
				gui.set_size(L.shop, vmath.vector3(m.w / 2 / K, m.h / 2 / K, 0))
				gui.set_scale(L.shop, vmath.vector3(1.6, 1.6, 1))
				gui.animate(L.shop, "scale", vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.35, 0, function()
					gui.animate(L.shop, "scale", vmath.vector3(1.1, 1.1, 1), gui.EASING_INOUTSINE, 0.9, 0, nil, gui.PLAYBACK_LOOP_PINGPONG)
				end)
				kit.burst_at(L.shop)
				audio.play("moneta")
			end
			if i == #road then
				L.reveal = nil
				if c.revealed then c.revealed.limbo = true end
				if c.on_reveal then c.on_reveal() end
			end
		end)
	end
end

function M.set(L, e)
	local sq = 0.3 + 0.7 * e
	L.e, L.sq = e, sq
	gui.set_scale(L.face, vmath.vector3(1, sq, 1))
	gui.set_position(L.face, vmath.vector3(L.face_dx, L.face_dy * sq, 0))
	gui.set_scale(L.light, vmath.vector3(1, sq, 1))
	local col = gui.get_color(L.light)
	col.w = e * 0.95
	gui.set_color(L.light, col)
	-- the wall shown: its top band (WALL tall from the side, FRONT in front) and the ellipse of
	-- its bottom edge, with the ink of the outline around
	local h, ry = wall_height(sq), RY * sq
	local ink = PIECES.wall.ink
	local wide = 2 * RX + 2 * ink
	gui.set_size(L.clip_band, vmath.vector3(2 * RX + 2, h, 0))
	gui.set_size(L.ink_band, vmath.vector3(wide, h, 0))
	gui.set_size(L.ink_cut, vmath.vector3(wide + 2, h, 0))
	gui.set_size(L.clip_cut, vmath.vector3(wide + 2, h, 0))
	gui.set_position(L.clip_round, vmath.vector3(0, -h, 0))
	gui.set_position(L.clip_cut, vmath.vector3(0, h, 0))
	gui.set_size(L.clip_round, vmath.vector3(2 * RX, 2 * ry, 0))
	gui.set_position(L.ink_round, vmath.vector3(0, -h, 0))
	gui.set_size(L.ink_round, vmath.vector3(wide, 2 * ry + 2 * ink, 0))
	-- the wall drawn nearest to this squash; each of its tiles moves only by the difference,
	-- as much as the front edge moves there
	local near = L.walls[1]
	for _, w in ipairs(L.walls) do
		if math.abs(w.sq - sq) < math.abs(near.sq - sq) then near = w end
	end
	for _, w in ipairs(L.walls) do
		local whole = w == near and #w.wholes > 0 and math.abs(w.sq - sq) < 0.002
		for _, n in ipairs(w.wholes) do gui.set_enabled(n, whole) end
		for _, s in ipairs(w.tiles) do
			gui.set_enabled(s.n, w == near and not whole)
			if w == near and not whole then
				local u = s.mid / RX
				local y = RY * (w.sq - sq) * math.sqrt(math.max(0, 1 - u * u))
				gui.set_position(s.n, vmath.vector3(s.x, y + 4, 0))
			end
		end
	end
	for _, it in ipairs(L.items) do
		gui.set_position(it.n, vmath.vector3(it.x, -it.y * sq + it.dy, 0))
		local a = clamp01((e - it.e0) / (it.e1 - it.e0)) * (it.a or 1)
		local cl = gui.get_color(it.n)
		if cl.w ~= a then
			cl.w = a
			gui.set_color(it.n, cl)
		end
	end
	-- the tags over the top of the face, each on its thread down to its coin; they fade
	-- as soon as the slice tilts (and while the pawns fly: M.touch)
	local ta = clamp01((e - 0.8) / 0.15) * L.tag_alpha
	for _, t in ipairs(L.tag_list) do
		local ty = RY * sq + t.rise / K
		gui.set_position(t.n, vmath.vector3(t.x, ty, 0))
		local cx, cy = t.p.at[1], -t.p.at[2] * sq
		local half = (t.w / 2 - 12) / K
		local ax, ay = math.max(t.x - half, math.min(t.x + half, cx)), ty - t.h / 2 / K
		local dx, dy = ax - cx, ay - cy
		gui.set_position(t.thread, vmath.vector3(cx, cy, 0))
		gui.set_size(t.thread, vmath.vector3(2.5 / K, math.sqrt(dx * dx + dy * dy), 0))
		gui.set_rotation(t.thread, vmath.quat_rotation_z(math.atan2(-dx, dy)))
		for _, n in ipairs({ t.n, t.thread }) do
			local cl = gui.get_color(n)
			if cl.w ~= ta then
				cl.w = ta
				gui.set_color(n, cl)
			end
		end
	end
	if L.reveal and not L.revealing and e > 0.97 then reveal(L) end
	if not L.walking then
		for _, p in ipairs({ L.me, L.smith }) do
			stand(p, p.x, p.y)
			for _, n in ipairs({ p.pic }) do
				local cl = gui.get_color(n)
				cl.w = clamp01((e - 0.2) / 0.4)
				gui.set_color(n, cl)
			end
		end
	end
end

-- how far the slice reaches above and below its centre (units) at squash sq: the
-- top of the face (the things sticking out behind not counted) and the bottom of the wall
function M.size(sq)
	return RY * sq, RY * sq + wall_height(sq)
end

-- ---------------------------------------------------------------- walking

-- a pawn flies straight to (x, y) in one hop, quicker the shorter the way; it
-- squashes on landing
local function dash(p, x, y, delay, done)
	local dx, dy = x - p.x, y - p.y
	local d = math.sqrt(dx * dx + dy * dy)
	local time = math.min(DASH.max, DASH.min + d * DASH.per)
	local lift = math.min(DASH.lift_max, DASH.lift + d * DASH.lift_per)
	look_at(p, dx)
	p.x, p.y = x, y
	gui.animate(p.root, "position", vmath.vector3(x, -y * p.L.sq, 0), gui.EASING_INOUTSINE, time, delay, function()
		gui.set_scale(p.body, vmath.vector3(1.15, 0.85, 1))
		audio.play("pedina", { gain = p == p.L.me and 1 or 0.6, speed = p == p.L.me and 1 or 0.8 })
		gui.animate(p.body, "scale", vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.16)
		done()
	end)
	gui.animate(p.body, "position.y", lift, gui.EASING_OUTSINE, time / 2, delay, function()
		gui.animate(p.body, "position.y", 0, gui.EASING_INSINE, time / 2)
	end)
end

-- a no: the apprentice shakes on the spot
local function nope(p)
	audio.play("rifiuto")
	local n = 0
	local function swing()
		n = n + 1
		if n > 4 then return gui.animate(p.body, "euler.z", 0, gui.EASING_OUTSINE, 0.08) end
		gui.animate(p.body, "euler.z", (n % 2 == 0 and -1 or 1) * 10 * (1 - n / 6), gui.EASING_INOUTSINE, 0.08, 0, swing)
	end
	swing()
end

-- the level where the pawns stand: its mission (or nil, still to come) and its name
function M.play(c)
	local L = c.board
	if not L then return nil end
	local i = index_of(c.scelta.tavola)
	return L.cap.missioni[i], T.board[c.scelta.tavola]
end

-- a place touched: walk there, play it, or say no
function M.touch(c, key)
	local L = c.board
	if not L or L.walking or L.e < 0.98 then return nil end
	local i, from = index_of(key), index_of(c.scelta.tavola)
	if not i then return nil end
	if not opened(c, L.cap, i) then
		nope(L.me)
		-- (and the grey coin shakes)
		local coin = L.coins[key].n
		gui.animate(coin, "euler.z", 14, gui.EASING_INOUTSINE, 0.1, 0, function()
			gui.animate(coin, "euler.z", 0, gui.EASING_OUTELASTIC, 0.4)
		end)
		return nil
	end
	if i == from then
		local l = L.cap.missioni[i]
		if l then return { missione = l.id, da = c.from[l.id] } end
		nope(L.me)
		return nil
	end
	-- the coin touched lights up at once, the one left goes back to normal
	set_coin(L, c.scelta.tavola, "aperto")
	set_coin(L, key, "qui")
	L.walking = true
	-- (the tags fade while the pawns fly; the board is built again when they land)
	for _, t in ipairs(L.tag_list) do
		for _, n in ipairs({ t.n, t.thread }) do
			gui.animate(n, "color.w", 0, gui.EASING_OUTSINE, 0.15)
		end
	end
	L.tag_alpha = 0
	local left = 2
	local function arrived()
		left = left - 1
		if left > 0 then return end
		L.walking = false
		c.scelta.tavola = key
		-- (GIOCA now plays this one: the screen is made again, but not from here, menu/campaign.lua)
		c.dirty = true
	end
	-- (the levels on the way, in the order of the road, Sergio 30 Nov: from 3 to 1 they pass
	-- on 2; an open shortcut on the way is taken)
	local stops, k = {}, from
	while k ~= i do
		local n = k + (i > from and 1 or -1)
		local secret = false
		for _, q in ipairs(SHORTS) do
			if short_open(c, L.cap, q) then
				if i > from and q.a == k and q.b <= i then n, secret = q.b, true end
				if i < from and q.b == k and q.a >= i then n, secret = q.a, true end
			end
		end
		-- (the secret road passes over the Smith's shop)
		if secret then stops[#stops + 1] = SHOP.at end
		stops[#stops + 1] = PLACES[n].at
		k = n
	end
	local function hops(p, off, delay)
		local j = 0
		local function next_stop()
			j = j + 1
			if j > #stops then return arrived() end
			dash(p, stops[j][1] + off[1], stops[j][2] + off[2], j == 1 and delay or 0, next_stop)
		end
		next_stop()
	end
	hops(L.me, ME_OFF, 0)
	hops(L.smith, SMITH_OFF, DASH.follow)
	return nil
end

-- the BOTTEGA touched: its gift, if it waits; if not the coin shakes
function M.shop(c, id)
	local L = c.board
	if not L or L.walking or L.e < 0.98 then return nil end
	if c.regali[id] == "open" then return { bottega = id } end
	audio.play("rifiuto")
	gui.animate(L.shop, "euler.z", 14, gui.EASING_INOUTSINE, 0.1, 0, function()
		gui.animate(L.shop, "euler.z", 0, gui.EASING_OUTELASTIC, 0.4)
	end)
	return nil
end

-- where a place is on the map (Figma, y down) when the slice is in front, its
-- centre at (mx, my) and its face w wide (for the picture that grows into the mission)
function M.screen_of(key, mx, my, w)
	local p = PLACES[index_of(key)].at
	local k = w / (2 * RX)
	return mx + p[1] * k, my + p[2] * k
end

return M
