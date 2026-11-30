-- The Limbo on the map of the circles (Sergio, 28-29 Nov 2026, WB-102): its slice
-- drawn by Codex in two pieces, the top face seen from above and the wall in
-- front. When the slice comes to the front (the map scrolls it there, menu/
-- campaign.lua) it tilts from almost flat, seen from the side, to almost from
-- above: the game squashes the face in height (sq, 0.3 .. 1) and lays the wall
-- along its curved front edge (drawn already curved, in tiles: in front, with
-- the slice straight, it is one round picture; squashed, each tile follows the edge). Its edge
-- lights up in the colour of the circle. On the face, seen from above: the
-- dotted line along the roads Codex drew, the levels as numbered dots with their
-- names (Caronte, the keeper, in gold), the shop (bonus) and the two shortcuts,
-- and the two board-game pawns, the apprentice and the Smith of the story.
-- Touching an open level the pawns go there hopping along the road, the Smith
-- one step behind; touching the level where they stand plays it.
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

local M = {}

local KC = kit.C
local F = PIECES.face
-- the units of the slice: pixels of the face's picture, from the centre of its ellipse, y down
local RX, RY = F.rx, F.ry
-- the wall: how tall (units), already curved for the slice in front (tools/grafica/tabellone.py)
local WALL = PIECES.wall.height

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
-- the shop of the Smith, off the castle (its level is still to come)
local SHOP = { key = "bottega" }
-- the shortcuts: the secret door from the lever to the stream (open once level 2's secret is
-- found, missions.secret: nothing says how), the ford from the stream to Caronte (still to come)
local SHORTS = {
	{ key = "segreta", a = 2, b = 4, lab = P(590, 313) },
	{ key = "guado", a = 4, b = 6, lab = P(900, 285) },
}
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
-- every place sits on the main road, where it is nearest to the layout; the shop at the end of its branch
for _, p in ipairs(PLACES) do
	p.on = nearest(ROADS.main, p.at)
	p.at = ROADS.main[p.on]
end
SHOP.at = ROADS.shop[#ROADS.shop]
-- a piece of a line, from index a to b
local function piece(line, a, b)
	local out = {}
	for i = a, b do out[#out + 1] = line[i] end
	return out
end
-- the shortcuts on the grey road, split under the stream
do
	local mid = nearest(ROADS.grey, PLACES[4].at)
	SHORTS[1].line = piece(ROADS.grey, 1, mid)
	SHORTS[2].line = piece(ROADS.grey, mid, #ROADS.grey)
end
-- the dots of the roads: how far apart (units)
local GAP, GAP_SHORT = 21, 17
-- one hop of a pawn: its time, how high (units), how much it leans; the Smith
-- follows this many hops later, standing behind
local HOP, LIFT, LEAN = 0.19, 13, 10
local FOLLOW = 1.6
local ME_OFF, SMITH_OFF = { 18, -34 }, { -20, -42 }
-- how wide the face of the coins is on the screen (tools/grafica/tabellone.py)
local COIN = { dot = 42, here = 56, keeper = 52, keeper_here = 66 }
-- a coin under the mouse
local HOVER = vmath.vector3(1.15, 1.15, 1)
-- the stars of a level under its coin: how big on the screen, and the ones not taken yet
local STAR = 20
local STAR_OFF = vmath.vector4(0.2, 0.18, 0.22, 1)
-- the pawns' width (pixels of the screen, the slice in front)
local ME_W, SMITH_W = 31, 44
-- text sizes on the screen when the slice is in front
local NAME_SIZE, SHORT_SIZE = 19, 16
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
	local l = r.key == "segreta" and cap.missioni[r.a]
	return l and c.segreti and c.segreti[l.id] == true or false
end

-- the open shortcut that leaves from place a, or nil
local function short_from(c, cap, a)
	for _, r in ipairs(SHORTS) do
		if r.a == a and short_open(c, cap, r) then return r end
	end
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

-- a text on the face; a name has the dark outline, to be read over the drawing
local function label(parent, text, size, color, name)
	local g = { node = parent, ox = 0, oy = 0 }
	local n = kit.text(g, text, 0, 0, size / K, color, "middle", 1)
	if name then gui.set_outline(n, vmath.vector4(0.04, 0.03, 0.04, 1)) end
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

function M.new(c, parent, cap, accent, k)
	K = k
	local L = { c = c, cap = cap, items = {}, walls = {}, sq = 1, e = 1 }
	L.root = empty(parent)
	-- the light of the edge, behind everything, in the circle's colour
	L.light = node(L.root, "limbo_luce", PIECES.limbo_luce.w * 2, PIECES.limbo_luce.h * 2)
	gui.set_color(L.light, vmath.vector4(accent.x, accent.y, accent.z, 0))
	-- the wall, tile after tile along the front edge, twice (drawn for the slice in front and
	-- for the slice seen from the side), then the face over it
	for _, set in ipairs(PIECES.wall.sets) do
		local w = { sq = set.sq, tiles = {} }
		local x0 = -set.w / 2
		for k = 0, set.tiles - 1 do
			local name = ("%s%02d"):format(set.prefix, k)
			local m = PIECES[name]
			local x = x0 + k * PIECES.wall.tile
			-- (each tile has a margin taken from its neighbours on both sides: no seam)
			local s = node(L.root, name, m.w, m.h, gui.PIVOT_NW)
			w.tiles[#w.tiles + 1] = { n = s, x = x - PIECES.wall.margin, mid = x + PIECES.wall.tile / 2 }
		end
		-- (and whole: with the slice still at its squash, one picture, no seams)
		local m = PIECES[set.prefix .. "intera"]
		w.whole = node(L.root, set.prefix .. "intera", m.w, m.h, gui.PIVOT_NW)
		gui.set_position(w.whole, vmath.vector3(x0, 4, 0))
		L.walls[#L.walls + 1] = w
	end
	L.face = node(L.root, "limbo_faccia", PIECES.limbo_faccia.w, PIECES.limbo_faccia.h)
	-- (the picture's middle is above the ellipse's: the face squashes around the ellipse)
	L.face_dy = F.cy - PIECES.limbo_faccia.h / 2
	L.face_dx = PIECES.limbo_faccia.w / 2 - F.cx
	-- what goes on the face, from the back to the front
	L.top = empty(L.root)
	local function dots(pts, gap, piece, d, dim)
		for _, s in ipairs(spaced(pts, gap, 18)) do
			local m = node(L.top, piece, d, d)
			if dim then gui.set_color(m, vmath.vector4(0.6, 0.6, 0.62, 1)) end
			on_face(L, m, s)
		end
	end
	for i = 1, #PLACES - 1 do dots(segment(i), GAP, "puntino", 11, not opened(c, cap, i + 1)) end
	for _, r in ipairs(SHORTS) do
		dots(r.line, GAP_SHORT, "puntino_azzurro", 10, not short_open(c, cap, r))
	end
	dots(ROADS.shop, GAP_SHORT, "puntino_oro", 10, true)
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
		-- (the face of the coin, units: the stars under it, then the name)
		local r = (p.keeper and (state == "qui" and COIN.keeper_here or COIN.keeper) or state == "qui" and COIN.here or COIN.dot) / 2 / K
		local below = r + 18 / K
		-- the stars of the level, once opened (Sergio, 29 Nov): a small smile of stars hugging
		-- the bottom of the coin, lit the ones taken (no padlocks: a closed coin is grey)
		local l = cap.missioni[i]
		if open and l then
			local n = #missions.criteria(l)
			local got = c.stelle[l.id] or {}
			for k = 1, n do
				local t = n > 1 and (k - 1) / (n - 1) * 2 - 1 or 0
				local star = ui.star(0, 0, STAR / K, got[k] and KC.STAR or STAR_OFF, L.top)
				gui.set_inherit_alpha(star, true)
				gui.set_rotation(star, vmath.quat_rotation_z(math.rad(-t * 18)))
				on_face(L, star, { p.at[1] + t * r * 0.78, p.at[2] }, -(r * 0.86 + (1 - t * t) * 4 / K))
			end
			below = r + (STAR + 12) / K
		end
		on_face(L, label(L.top, T.board[p.key], NAME_SIZE, open and KC.SAND or KC.MUTE, true), p.at, -below, 0.55, 0.9)
		local z = kit.zone({ node = L.top, ox = 0, oy = 0 }, c.buttons, -44 / K, -44 / K, 88 / K, 88 / K, "luogo:" .. p.key)
		on_face(L, z.nodo, p.at)
		-- the mouse over it (and the controller's light): the coin grows a little; touched, it
		-- bounces with the sparks, like every plate of the kit
		z.piastra = { node = coin, on_light = function(on)
			gui.animate(coin, "scale", on and HOVER or vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.15)
		end }
	end
	local m = PIECES.pallino_bottega
	on_face(L, node(L.top, "pallino_bottega", m.w / 2 / K, m.h / 2 / K), SHOP.at)
	on_face(L, label(L.top, T.board.bottega, NAME_SIZE, KC.HOT, true), SHOP.at, -(COIN.dot / 2 + 18) / K, 0.55, 0.9)
	for _, r in ipairs(SHORTS) do
		on_face(L, label(L.top, T.board[r.key], SHORT_SIZE, KC.ICE, true), r.lab, 0, 0.55, 0.9)
	end
	-- the pawns, on the place where they stand
	c.scelta.tavola = at
	local spot = PLACES[index_of(at)].at
	L.smith = pawn(L, "pedina_fabbro", SMITH_W / K)
	L.me = pawn(L, "pedina_apprendista", ME_W / K)
	stand(L.smith, spot[1] + SMITH_OFF[1], spot[2] + SMITH_OFF[2])
	stand(L.me, spot[1] + ME_OFF[1], spot[2] + ME_OFF[2])
	look_at(L.smith, 1)
	c.board = L
	M.set(L, 1)
	return L
end

local function clamp01(v) return math.max(0, math.min(1, v)) end

-- the tilt: e 0 (far, from the side) .. 1 (in front, from above)
function M.set(L, e)
	local sq = 0.3 + 0.7 * e
	L.e, L.sq = e, sq
	gui.set_scale(L.face, vmath.vector3(1, sq, 1))
	gui.set_position(L.face, vmath.vector3(L.face_dx, L.face_dy * sq, 0))
	gui.set_scale(L.light, vmath.vector3(1, sq, 1))
	local col = gui.get_color(L.light)
	col.w = e * 0.95
	gui.set_color(L.light, col)
	-- the wall drawn nearest to this squash; each of its tiles moves only by the difference,
	-- as much as the front edge moves there
	local near = L.walls[1]
	for _, w in ipairs(L.walls) do
		if math.abs(w.sq - sq) < math.abs(near.sq - sq) then near = w end
	end
	for _, w in ipairs(L.walls) do
		local whole = w == near and math.abs(w.sq - sq) < 0.002
		gui.set_enabled(w.whole, whole)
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
		local a = clamp01((e - it.e0) / (it.e1 - it.e0))
		local cl = gui.get_color(it.n)
		if cl.w ~= a then
			cl.w = a
			gui.set_color(it.n, cl)
		end
	end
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
	return RY * sq, RY * sq + WALL
end

-- ---------------------------------------------------------------- walking

local function hop(p, x, y, time, lift, side, done)
	look_at(p, x - p.x)
	p.x, p.y = x, y
	gui.animate(p.root, "position", vmath.vector3(x, -y * p.L.sq, 0), gui.EASING_INOUTSINE, time, 0, function()
		gui.set_scale(p.body, vmath.vector3(1.12, 0.86, 1))
		gui.animate(p.body, "scale", vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, 0.2)
		done()
	end)
	gui.animate(p.body, "position.y", lift, gui.EASING_OUTSINE, time / 2, 0, function()
		gui.animate(p.body, "position.y", 0, gui.EASING_INSINE, time / 2)
	end)
	gui.animate(p.body, "euler.z", side * LEAN, gui.EASING_OUTSINE, time / 2, 0, function()
		gui.animate(p.body, "euler.z", 0, gui.EASING_INSINE, time / 2)
	end)
end

local function walk(p, pts, off, delay, done)
	local i = 0
	local function step()
		i = i + 1
		if i > #pts then return done() end
		local last = i == #pts
		local x, y = pts[i][1] + (last and off[1] or 0), pts[i][2] + (last and off[2] or 0)
		hop(p, x, y, last and HOP * 1.5 or HOP, last and LIFT * 1.7 or LIFT, i % 2 == 0 and 1 or -1, step)
	end
	if delay > 0 then
		gui.animate(p.body, "size.x", 0, gui.EASING_LINEAR, delay, 0, step)
	else
		step()
	end
end

-- a no: the apprentice shakes on the spot
local function nope(p)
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
	-- the road from here to there, as hops (an open shortcut on the way is taken)
	local pts = {}
	local dir = i > from and 1 or -1
	local k = from
	while k ~= i do
		local lo = math.min(k, k + dir)
		local sc = short_from(c, L.cap, dir > 0 and k or nil)
		if dir < 0 then
			for _, q in ipairs(SHORTS) do
				if q.b == k and q.a >= i and short_open(c, L.cap, q) then sc = q end
			end
		end
		local line, n = segment(lo), k + dir
		if sc and (dir > 0 and sc.b <= i or dir < 0) then
			line, n = sc.line, dir > 0 and sc.b or sc.a
		end
		local r = spaced(line, GAP * 1.6, 20)
		-- (walked from its far end: a line runs from its lower place up)
		local a = r[1]
		local to = PLACES[n].at
		local d1 = (a[1] - to[1]) * (a[1] - to[1]) + (a[2] - to[2]) * (a[2] - to[2])
		local b = r[#r]
		local d2 = (b[1] - to[1]) * (b[1] - to[1]) + (b[2] - to[2]) * (b[2] - to[2])
		if d1 < d2 then
			local rev = {}
			for j = #r, 1, -1 do rev[#rev + 1] = r[j] end
			r = rev
		end
		for _, s in ipairs(r) do pts[#pts + 1] = s end
		pts[#pts + 1] = to
		k = n
	end
	-- the coin touched lights up at once, the one left goes back to normal
	set_coin(L, c.scelta.tavola, "aperto")
	set_coin(L, key, "qui")
	L.walking = true
	local left = 2
	local function arrived()
		left = left - 1
		if left > 0 then return end
		L.walking = false
		c.scelta.tavola = key
		-- (GIOCA now plays this one: the screen is made again, but not from here, menu/campaign.lua)
		c.dirty = true
	end
	walk(L.me, pts, ME_OFF, 0, arrived)
	walk(L.smith, pts, SMITH_OFF, HOP * FOLLOW, arrived)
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
