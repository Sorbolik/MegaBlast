-- Impact effects (game feel), all made of particles in the "China e ombra" style
-- (Sergio, 30 Nov, https://claude.ai/artifact/WJ8UXBdfUH7eMWpFNqQQmd): like the
-- devil, every particle has an ink outline and a two-tone shade, the outlines of
-- particles close together melt into one cloud, and a particle goes away by
-- shrinking, never by fading. No drawn effects: discs, sparks, stones, paper.
--
-- Each particle is two nodes from battle.atlas (tools/grafica/particelle.py): under
-- it the full shape tinted with ink and a bit bigger, over it the shape with the
-- shade already inside (part_disco), tinted with the colour. All the ink nodes come
-- before all the colour nodes, so the outlines merge. Two pools (behind: smoke and
-- dust; in front: fire, sparks, stones; between them a small one for what keeps going,
-- the flames of whoever burns and of the pitch and the frost), created once and reused in rotation: during
-- the match nothing is created and nothing allocates per frame. Client only: it
-- reads events and never touches the simulation.
--
--   local s = impact.new()                       -- once, with the other nodes
--   impact.nodes(s)                              -- the nodes in drawing order
--   impact.explosion(s, x, y, r)                 -- a blast of radius r
--   impact.signature(s, name, x, y, a, b)        -- a weapon's own particles (SIG below)
--   impact.sparks(s, x, y, dx, dy, tier)         -- a hit, thrown toward (dx, dy)
--   impact.trail(s, dt, x, y, rate)              -- the embers a shot sheds (every frame)
--   impact.swap(s, x, y, c)                      -- Giano's swap, c = { r, g, b }
--   impact.ambient(s, dt, g, view)               -- burning robots, frost, pitch (every frame)
--   impact.update(s, dt)                         -- every frame
--   impact.mirror(s, w, h)                       -- the map turned half a turn
--   impact.tier(damage)                          -- 1 small, 2 medium, 3 big
--   impact.reset(s)                              -- new match
local M = {}

local rand, cos, sin, sqrt, exp, min, max, atan2, pi = math.random, math.cos, math.sin, math.sqrt, math.exp,
	math.min, math.max, math.atan2, math.pi
local DEG = 180 / pi
-- the style (IMPOSTAZIONI, Sergio 4 Dec: to try both in the game): "china" every particle
-- with its ink outline, "pennello" (flat brush) the same two-tone shapes without the ink
local flat = false
function M.set_style(name)
	flat = name == "pennello"
end

-- the world's gravity (the same as the robots'), in world units per second squared
local GRAVITY = 900
-- the pools: behind (smoke, dust) and in front (fire, sparks, stones), two nodes each
local BACK_N, FRONT_N = 40, 140
-- the steady effects (burning, frost, pitch on fire) have their own pool: a long fire
-- never steals the particles of a blast
local AMB_N = 64
-- the Voragine's ring (SIG.vortex) has its own pool too: the blast's own particles are many
local RING_N = 84
-- a robot's height as drawn: where the flame sits on the head
local ROBOT_H = require("sim.game").DISEGNO_H
-- the Voragine's pull: whoever is within its radius flies to the centre
local VORTEX_PULL = require("sim.config").VORTEX.blast.pull

local function rgb(r, g, b) return vmath.vector4(r / 255, g / 255, b / 255, 1) end
local INK = rgb(10, 8, 11)
-- the colours a particle goes through in its life (the shade is in the texture)
local FIRE = { rgb(255, 253, 244), rgb(255, 243, 176), rgb(255, 183, 3), rgb(242, 100, 25), rgb(184, 50, 14), rgb(90, 36, 22) }
local FLASH = { rgb(255, 253, 244), rgb(255, 243, 176) }
local GOLD = { rgb(255, 243, 176), rgb(255, 183, 3) }
local EMBER = { rgb(255, 243, 176), rgb(242, 100, 25) }
local SMOKE = { rgb(90, 83, 96), rgb(58, 52, 63) }
local STEAM = { rgb(217, 211, 204), rgb(164, 155, 149) }
local DUST = { rgb(185, 200, 191), rgb(138, 154, 146) }
local STONE = { rgb(159, 179, 168) }
local STEEL = { rgb(255, 253, 244), rgb(230, 242, 250) }
local FROST = { rgb(202, 240, 248), rgb(56, 182, 255) }
local ICE = { rgb(255, 253, 244), rgb(56, 182, 255) }
local SHELL = { rgb(58, 47, 69) }
local CLAY = { rgb(192, 100, 58) }
local TAR = { rgb(29, 23, 28), rgb(77, 63, 75) }
local MOLTEN = { rgb(255, 243, 176), rgb(255, 183, 3), rgb(242, 100, 25) }
local LOW_FLAME = { rgb(255, 183, 3), rgb(184, 50, 14) }
local VOID = { rgb(240, 230, 255), rgb(167, 124, 240), rgb(91, 53, 145), rgb(43, 24, 66) }
M.VOID = VOID
local VOID_PULL = { rgb(91, 53, 145), rgb(43, 24, 66) }
local VOID_SPARK = { rgb(240, 230, 255), rgb(167, 124, 240) }
local HEAL = { rgb(214, 255, 214), rgb(88, 214, 141), rgb(39, 140, 86) }
local HEAL_CROSS = { rgb(150, 240, 180), rgb(88, 214, 141), rgb(54, 170, 104) }
local WOOD = { rgb(147, 97, 58) }
local SNOW = { rgb(240, 250, 255), rgb(202, 240, 248), rgb(56, 182, 255) }
local GREY = { rgb(164, 155, 149), rgb(90, 83, 96) }
local WIND = { rgb(244, 236, 225), rgb(185, 176, 169) }
local PAPER = { { rgb(255, 183, 3) }, { rgb(242, 100, 25) }, { rgb(56, 182, 255) }, { rgb(244, 236, 225) }, { rgb(232, 71, 106) } }

-- the shapes: colour image, ink image, how much of the image is margin (the PNGs
-- have 2 px around the shape), and if it turns with its speed
local KIND = {
	disc = { fill = "part_disco", ink = "part_tondo", k = 100 / 96 },
	dot = { fill = "part_tondo", ink = "part_tondo", k = 100 / 96 },
	spark = { fill = "part_scintilla", ink = "part_scintilla", k = 1, along = true },
	chunk = { fill = "part_sasso", ink = "part_sasso_pieno", k = 68 / 64 },
	paper = { fill = "part_carta", ink = "part_carta_piena", k = 1 },
	cross = { fill = "part_croce", ink = "part_croce_piena", k = 68 / 64 },
}

-- damage tiers (points of life lost in one hit)
local TIER2, TIER3 = 14, 32
function M.tier(damage)
	return damage >= TIER3 and 3 or (damage >= TIER2 and 2 or 1)
end

local function node()
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(1, 1, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_size_mode(n, gui.SIZE_MODE_MANUAL)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, "part_tondo")
	gui.set_enabled(n, false)
	return n
end

local function pool(count)
	local p = { n = count, i = 0, live = 0, list = {} }
	for k = 1, count do
		local ink = node()
		gui.set_color(ink, INK)
		p.list[k] = {
			ink = ink, fill = node(), kind = "dot", shown = "dot", on = false, shown_on = false,
			x = 0, y = 0, vx = 0, vy = 0, t = 0, life = 1, delay = 0, s0 = 1, s1 = 1, peak = 0.2,
			grav = 0, drag = 0, rot = 0, vr = 0, stops = FIRE, outline = true, len = 0,
			pull = false, px = 0, py = 0, pv = 0, pr = 1, swirl = 0, hold = 0,
			col = vmath.vector4(1, 1, 1, 1), size = vmath.vector3(1, 1, 0), isize = vmath.vector3(1, 1, 0),
			pos = vmath.vector3(0, 0, 0), euler = vmath.vector3(0, 0, 0),
		}
	end
	return p
end

function M.new()
	return { back = pool(BACK_N), amb = pool(AMB_N), ring = pool(RING_N), front = pool(FRONT_N), ember_t = 0,
		burn_t = {}, frost_t = {}, pool_t = {} }
end

-- all the ink first, then all the colour: behind, then in front
function M.nodes(s)
	local out = {}
	for _, p in ipairs({ s.back, s.amb, s.ring, s.front }) do
		for _, q in ipairs(p.list) do out[#out + 1] = q.ink end
		for _, q in ipairs(p.list) do out[#out + 1] = q.fill end
	end
	return out
end

local function hide(q)
	q.on, q.shown_on = false, false
	gui.set_enabled(q.ink, false)
	gui.set_enabled(q.fill, false)
end

function M.reset(s)
	for _, p in ipairs({ s.back, s.amb, s.ring, s.front }) do
		for _, q in ipairs(p.list) do hide(q) end
		p.live = 0
	end
end

-- the delay of the particles made now (a recipe sets it for a part that comes later)
local after = 0

-- A new particle from the pool (the oldest one if all are flying): kind, where,
-- speed, life in seconds, size (radius) at the start and at its biggest, the
-- colours it goes through, gravity (times the world's) and drag. The optional
-- fields keep their defaults until set on the returned particle.
local function emit(p, kind, x, y, vx, vy, life, s0, s1, stops, grav, drag)
	p.i = p.i % p.n + 1
	local q = p.list[p.i]
	if not q.on then p.live = p.live + 1 end
	q.on, q.kind, q.t, q.delay = true, kind, 0, after
	q.x, q.y, q.vx, q.vy, q.life, q.s0, q.s1 = x, y, vx, vy, life, s0, s1
	q.stops, q.grav, q.drag = stops, (grav or 0) * GRAVITY, drag or 0
	q.peak, q.rot, q.vr, q.outline, q.len, q.pull, q.hold = 0.2, 0, 0, true, 0, false, 0
	if q.shown ~= kind then
		q.shown = kind
		local k = KIND[kind]
		gui.play_flipbook(q.fill, k.fill)
		gui.play_flipbook(q.ink, k.ink)
	end
	q.shown_on = false
	return q
end

-- the size along the life, like a comic: it swells fast, then shrinks to nothing
local function radius(q, u)
	if u < q.peak then
		local a = u / q.peak
		return q.s0 + (q.s1 - q.s0) * (1 - (1 - a) * (1 - a))
	end
	local b = (u - q.peak) / (1 - q.peak)
	return q.s1 * (1 - b * b)
end

local function colour(q, u)
	local st = q.stops
	local n = #st - 1
	if n == 0 then
		local c = st[1]
		q.col.x, q.col.y, q.col.z = c.x, c.y, c.z
		return
	end
	local f = min(u, 0.999) * n
	local i = math.floor(f)
	local a, b, w = st[i + 1], st[i + 2], f - i
	q.col.x, q.col.y, q.col.z = a.x + (b.x - a.x) * w, a.y + (b.y - a.y) * w, a.z + (b.z - a.z) * w
end

local function advance(p, dt)
	if p.live == 0 then return end
	for k = 1, p.n do
		local q = p.list[k]
		if q.on then
			if q.delay > 0 then
				q.delay = q.delay - dt
			else
				q.t = q.t + dt
				local dead = q.t >= q.life
				if q.pull and not dead and q.t >= q.hold then
					-- pulled toward a point, faster near it, turning around it (after hold seconds still)
					local dx, dy = q.px - q.x, q.py - q.y
					local d = sqrt(dx * dx + dy * dy)
					if d < 5 then
						dead = true
					else
						local v = q.pv * (1 + 0.6 * q.pr / d) / d
						q.vx, q.vy = (dx - dy * q.swirl) * v, (dy + dx * q.swirl) * v
					end
				end
				if dead then
					q.on = false
					p.live = p.live - 1
					hide(q)
				else
					q.vy = q.vy - q.grav * dt
					if q.drag > 0 then
						local d = exp(-q.drag * dt)
						q.vx, q.vy = q.vx * d, q.vy * d
					end
					q.x, q.y, q.rot = q.x + q.vx * dt, q.y + q.vy * dt, q.rot + q.vr * dt
					local u = q.t / q.life
					local r = radius(q, u)
					local kind = KIND[q.kind]
					local ow = max(1.4, r * 0.16 + 1.1)
					if kind.along then
						-- a spark: as long as its speed (or its fixed length), turned along it
						local sp = sqrt(q.vx * q.vx + q.vy * q.vy)
						local l = q.len > 0 and q.len * (1 - 0.5 * u) or min(28, sp * 0.045)
						l = max(l, r * 4)
						q.size.x, q.size.y = l, r * 2
						q.isize.x, q.isize.y = l + ow * 2, r * 2 + ow * 2
						q.euler.z = atan2(q.vy, q.vx) * DEG
						-- the head leads: the image's head is on its right, at the position
						q.pos.x, q.pos.y = q.x - q.vx / (sp + 1e-6) * l * 0.5, q.y - q.vy / (sp + 1e-6) * l * 0.5
					else
						local d = r * 2 * kind.k
						q.size.x, q.size.y = d, (q.kind == "paper") and d * 0.55 or d
						q.isize.x, q.isize.y = q.size.x + ow * 2 * kind.k, q.size.y + ow * 2 * kind.k
						q.euler.z = q.rot
						q.pos.x, q.pos.y = q.x, q.y
					end
					colour(q, u)
					if not q.shown_on then
						q.shown_on = true
						gui.set_enabled(q.fill, true)
						gui.set_enabled(q.ink, q.outline and not flat)
					end
					gui.set_position(q.fill, q.pos)
					gui.set_size(q.fill, q.size)
					gui.set_color(q.fill, q.col)
					gui.set_euler(q.fill, q.euler)
					if q.outline and not flat then
						gui.set_position(q.ink, q.pos)
						gui.set_size(q.ink, q.isize)
						gui.set_euler(q.ink, q.euler)
					end
				end
			end
		end
	end
end

-- The steady effects, every frame (rates per second, the same at any frame rate):
-- flames licking up from the head of whoever burns, snowflakes at the feet of
-- whoever is slowed, flames dancing over the burning pitch. g is the match, view the
-- robots as drawn. Nothing allocates: the timers are numbers in three tables.
local function every(t, k, dt, rate)
	local a = (t[k] or rand()) + dt * rate
	local n = math.floor(a)
	t[k] = a - n
	return n
end

function M.ambient(s, dt, g, view)
	for i, rb in ipairs(g.robots) do
		local v = view[i]
		local st = v and rb and not rb.dead and rb.status
		if st and st.burn then
			-- the explosions' fire (fireball): puffs that start white and cool to red
			for _ = 1, every(s.burn_t, i, dt, 12) do
				local q = emit(s.amb, "disc", v.x + (rand() * 2 - 1) * 7, v.y + ROBOT_H * 0.85, (rand() * 2 - 1) * 12,
					50 + rand() * 35, 0.38 + rand() * 0.2, 2.2, 4.6 + rand() * 2, FIRE, -0.08, 1.4)
				q.peak = 0.22
			end
		end
		if st and st.slow then
			for _ = 1, every(s.frost_t, i, dt, 7) do
				local a = rand() * 2 * pi
				local q = emit(s.amb, "dot", v.x + cos(a) * 13, v.y + 1 + sin(a) * 3, cos(a) * 8, 14 + rand() * 18,
					0.6 + rand() * 0.3, 1, 1.8 + rand() * 0.8, SNOW, -0.02, 1)
				q.peak = 0.3
			end
		end
	end
	-- the burning pitch: the explosions' fire (fireball) rising from all over the pool,
	-- the puffs bigger in the middle, and a few embers flying up
	for i, pl in ipairs(g.pools) do
		for _ = 1, every(s.pool_t, i, dt, 6 + pl.r * 0.15) do
			local u = rand() * 2 - 1
			local big = 1 - 0.45 * u * u
			local q = emit(s.amb, "disc", pl.x + u * pl.r * 0.85, pl.y + 2, (rand() * 2 - 1) * 10, (45 + rand() * 40) * big,
				0.45 + rand() * 0.25, 3, (6 + rand() * 4) * big, FIRE, -0.08, 1.2)
			q.peak = 0.22
		end
		for _ = 1, every(s.pool_t, -i, dt, 3) do
			local q = emit(s.amb, "dot", pl.x + (rand() * 2 - 1) * pl.r * 0.7, pl.y + 6, (rand() * 2 - 1) * 30,
				60 + rand() * 60, 0.6 + rand() * 0.4, 1.2, 1.4 + rand() * 0.6, EMBER, -0.04, 1.5)
			q.peak, q.outline = 0.1, false
		end
	end
end

-- The map turned half a turn (the Limbo lever): what is flying turns with it, like the
-- craters, so a puff born just before stays where it was on the screen
function M.mirror(s, w, h)
	for _, p in ipairs({ s.back, s.amb, s.ring, s.front }) do
		for _, q in ipairs(p.list) do
			if q.on then
				q.x, q.y, q.vx, q.vy = w - q.x, h - q.y, -q.vx, -q.vy
				if q.pull then q.px, q.py = w - q.px, h - q.py end
			end
		end
	end
end

function M.update(s, dt)
	advance(s.back, dt)
	advance(s.amb, dt)
	advance(s.ring, dt)
	advance(s.front, dt)
end

-- ---------------------------------------------------------------- the recipes

-- a quick white flash where it hits
local function flash(s, x, y, r)
	for _ = 1, 3 do
		local q = emit(s.front, "disc", x + (rand() - 0.5) * 6, y + (rand() - 0.5) * 6, 0, 0, 0.14, r * 0.5, r * 0.62, FLASH)
		q.peak = 0.4
	end
end

-- the fireball: a cloud of puffs that start white and cool to red
local function fireball(s, x, y, r, n, stops)
	for _ = 1, n do
		local a = rand() * 2 * pi
		local v = (0.4 + rand() * 0.7) * r * 3.4
		local q = emit(s.front, "disc", x + cos(a) * r * 0.15, y + sin(a) * r * 0.15, cos(a) * v, sin(a) * v + r * 0.8,
			0.38 + rand() * 0.24, r * 0.3, r * (0.4 + rand() * 0.18), stops or FIRE, 0, 5.5)
		q.peak = 0.22
	end
end

-- smoke that rises slowly and goes away a moment after the fire
local function smoke(s, x, y, r, n, stops)
	for _ = 1, n do
		local a = pi * (0.1 + rand() * 0.8)
		local v = (0.2 + rand() * 0.4) * r * 2
		local q = emit(s.back, "disc", x + cos(a) * r * 0.3, y + sin(a) * r * 0.2, cos(a) * v, sin(a) * v,
			0.8 + rand() * 0.45, r * 0.2, r * (0.3 + rand() * 0.12), stops or SMOKE, -0.07, 2.2)
		q.peak, q.delay = 0.3, 0.06 + rand() * 0.1
	end
end

-- sparks: toward the angle a (all around if nil, upward if up), spread around it
local function sparks(s, x, y, n, speed, stops, w, a, spread, up, grav)
	for _ = 1, n do
		local b
		if a then b = a + (rand() * 2 - 1) * (spread or 0.4)
		elseif up then b = pi * (0.05 + rand() * 0.9)
		else b = rand() * 2 * pi end
		local v = speed * (0.6 + rand() * 0.55)
		local q = emit(s.front, "spark", x, y, cos(b) * v, sin(b) * v, 0.25 + rand() * 0.2, w or 1.8, w or 1.8,
			stops or GOLD, grav or 0.75, 2.5)
		q.peak = 0.05
	end
end

-- stones of the ground thrown up
local function stones(s, x, y, n, speed, stops, size)
	for _ = 1, n do
		local a = pi * (0.12 + rand() * 0.76)
		local v = speed * (0.5 + rand() * 0.6)
		local sz = size or (2.2 + rand() * 2.4)
		local q = emit(s.front, "chunk", x + (rand() - 0.5) * 8, y, cos(a) * v, sin(a) * v, 0.8 + rand() * 0.4, sz, sz,
			stops or STONE, 1)
		q.peak, q.rot, q.vr = 0.02, rand() * 360, (rand() * 2 - 1) * 700
	end
end

-- dust that runs along the ground on both sides
local function dust(s, x, y, n, speed, size)
	for k = 1, n do
		local side = k % 2 == 1 and 1 or -1
		local v = speed * (0.5 + rand() * 0.6)
		local q = emit(s.back, "disc", x + side * rand() * 6, y + 2 + rand() * 4, side * v, 8 + rand() * 38,
			0.45 + rand() * 0.3, 2.2, size or (5 + rand() * 3), DUST, -0.02, 4)
		q.peak = 0.25
	end
end

-- small embers that rise, without outline
local function embers(s, x, y, n, stops)
	for _ = 1, n do
		local q = emit(s.front, "dot", x + (rand() - 0.5) * 30, y + (rand() - 0.2) * 16, (rand() - 0.5) * 75,
			45 + rand() * 75, 0.6 + rand() * 0.5, 1.4, 1.4 + rand() * 0.6, stops or EMBER, -0.04, 1.5)
		q.peak, q.delay, q.outline = 0.1, 0.05 + rand() * 0.2, false
	end
end

-- speed lines: thin streaks along the angle a
local function streaks(s, x, y, n, a, speed, len, jx, jy, life, delay)
	for _ = 1, n do
		local b = a + (rand() * 2 - 1) * 0.08
		local v = speed * (0.8 + rand() * 0.3)
		local q = emit(s.front, "spark", x + (rand() * 2 - 1) * (jx or 0), y + (rand() * 2 - 1) * (jy or 0),
			cos(b) * v, sin(b) * v, life or (0.18 + rand() * 0.12), 1.3, 1.3, STEEL)
		q.peak, q.len, q.delay = 0.05, len or 45, (delay or 0) * rand()
	end
end

-- drops (molten metal, pitch) thrown up in a crown
local function drops(s, x, y, n, speed, stops, size, spread)
	for _ = 1, n do
		local a = pi / 2 + (rand() * 2 - 1) * (spread or 0.9)
		local v = speed * (0.55 + rand() * 0.55)
		local sz = size or (2.6 + rand() * 1.4)
		local q = emit(s.front, "disc", x, y, cos(a) * v, sin(a) * v, 0.5 + rand() * 0.3, sz, sz, stops, 1)
		q.peak = 0.1
	end
end

-- An explosion: flash, fireball, stones, smoke and embers. Bigger radius, more of
-- everything but with a ceiling, so a big one doesn't swallow the screen.
-- (fire: the colours of the fireball, M.VOID for the Voragine; embers only with real fire)
function M.explosion(s, x, y, r, fire)
	local big = min(1.6, max(0.5, r / 30))
	local rad = min(48, max(12, r * 1.2))
	flash(s, x, y, rad * 0.85)
	fireball(s, x, y, rad, math.floor(8 + 6 * big), fire)
	stones(s, x, y, math.floor(5 + 4 * big), 280 + r * 4)
	smoke(s, x, y, rad, math.floor(3 + 3 * big))
	if not fire then embers(s, x, y, math.floor(3 + 3 * big)) end
end

-- the weapons' own particles: impact.signature(s, name, x, y, a, b)
local SIG = {}
M.SIG = SIG

-- the Lanciarune's rune: six gold sparks straight out like a star
function SIG.rune(s, x, y, r)
	local v = 330 + (r or 20) * 3
	for k = 0, 5 do
		local q = emit(s.front, "spark", x, y, cos(pi / 2 + k * pi / 3) * v, sin(pi / 2 + k * pi / 3) * v, 0.34, 2.3, 2.3,
			GOLD, 0.1, 3.5)
		q.peak, q.len = 0.05, 34
	end
end

-- the Egg: shell shards and little flames left on the ground
function SIG.egg(s, x, y, r)
	stones(s, x, y, 6, 400, SHELL, 4.5)
	for _ = 1, 6 do
		local q = emit(s.front, "disc", x + (rand() * 2 - 1) * (r or 30), y, 0, 6 + rand() * 10, 1 + rand() * 0.5, 1.5,
			3.5 + rand() * 2.5, LOW_FLAME)
		q.peak, q.delay = 0.15, 0.2
	end
end

-- the Voragine's rings (Sergio, 2 Dec: you couldn't see how far it pulls): a ring of
-- dashes right on the pull's radius stands still for a moment, with arrows on it
-- pointing in, then all of it spirals into the centre with the pull and is
-- swallowed when it bursts. Its own pool: the blast's particles never steal it.
local RING_DASHES, RING_ARROWS, RING_HOLD, RING_IN = 40, 12, 0.22, 0.4
local RING = { rgb(196, 160, 255), rgb(150, 104, 232), rgb(98, 58, 170) }
local CRATER_DASHES = 28
local CRATER = { rgb(255, 236, 214), rgb(214, 196, 230), rgb(150, 120, 190) }
local function vortex_ring(s, x, y, r)
	local R = VORTEX_PULL.r
	-- inside, a second ring where it breaks the terrain (the blast's radius, r): it stays
	-- put until the burst, then it is gone with the hole (Sergio, 2 Dec)
	local c0 = rand() * 2 * pi
	for k = 1, CRATER_DASHES do
		local a = c0 + k * 2 * pi / CRATER_DASHES
		local q = emit(s.ring, "spark", x + cos(a) * r, y + sin(a) * r, -sin(a) * 4, cos(a) * 4, 0.66, 1.6, 2.6, CRATER)
		q.peak, q.len, q.delay = 0.08, 2 * pi * r / CRATER_DASHES * 0.5, 0.03 + (k % 2) * 0.02
	end
	-- the pull speed that brings the rim to the centre in RING_IN seconds (advance:
	-- going in at pv * (1 + 0.6 * R / d) takes 0.411 * R / pv)
	local pv = 0.411 * R / RING_IN
	local a0 = rand() * 2 * pi
	for k = 1, RING_DASHES do
		local a = a0 + k * 2 * pi / RING_DASHES
		local q = emit(s.ring, "spark", x + cos(a) * R, y + sin(a) * R, -sin(a) * 30, cos(a) * 30,
			RING_HOLD + RING_IN + 0.08, 2, 3.4, RING)
		q.peak, q.len, q.delay = 0.12, 2 * pi * R / RING_DASHES * 0.5, (k % 3) * 0.015
		q.pull, q.px, q.py, q.pv, q.pr, q.swirl, q.hold = true, x, y, pv, R, 2.2, RING_HOLD
	end
	for k = 1, RING_ARROWS do
		local a = a0 + (k + 0.5) * 2 * pi / RING_ARROWS
		local d = R * 0.9
		local q = emit(s.ring, "spark", x + cos(a) * d, y + sin(a) * d, -cos(a) * 25, -sin(a) * 25,
			RING_HOLD + RING_IN, 3, 4.2, VOID_SPARK)
		q.peak, q.len, q.delay = 0.15, 42, 0.04
		q.pull, q.px, q.py, q.pv, q.pr, q.swirl, q.hold = true, x, y, pv * 1.1, R, 0.3, RING_HOLD
	end
end

-- the Voragine: the ring of its pull, then for half a second everything around is
-- sucked in, spinning, then it bursts
function SIG.vortex(s, x, y, r)
	vortex_ring(s, x, y, r)
	local reach = r * 1.25
	for k = 1, 44 do
		local a, d = rand() * 2 * pi, reach * (0.65 + rand() * 0.35)
		local q = emit(s.back, "disc", x + cos(a) * d, y + sin(a) * d * 0.8, 0, 0, 1, 3.5 + rand() * 1.5, 5 + rand() * 3,
			VOID_PULL)
		q.peak, q.delay = 0.2, k * 0.013
		q.pull, q.px, q.py, q.pv, q.pr, q.swirl = true, x, y, 290, reach, 0.55
	end
	for k = 1, 14 do
		local a, d = rand() * 2 * pi, reach * (0.7 + rand() * 0.3)
		local q = emit(s.front, "spark", x + cos(a) * d, y + sin(a) * d * 0.8, -cos(a) * 520, -sin(a) * 420, 0.2, 1.2, 1.2,
			VOID_SPARK)
		q.peak, q.len, q.delay = 0.05, 38, k * 0.04
	end
	for _ = 1, 8 do
		local a = rand() * 2 * pi
		local q = emit(s.front, "chunk", x + cos(a) * reach * 0.8, y + sin(a) * reach * 0.6, 0, 0, 1.2, 3, 3.8, STONE)
		q.peak, q.vr, q.delay = 0.02, (rand() * 2 - 1) * 800, rand() * 0.3
		q.pull, q.px, q.py, q.pv, q.pr, q.swirl = true, x, y, 260, reach, 0.35
	end
	-- the burst, when it has swallowed everything
	after = 0.62
	fireball(s, x, y, 40, 12, VOID)
	sparks(s, x, y, 8, 340, VOID_SPARK, 1.7)
	after = 0
end

-- the shards: a flash of steel, white and blue sparks, a grain of frost (slows)
function SIG.shard(s, x, y)
	sparks(s, x, y, 4, 260, ICE, 1.4, nil, nil, true)
	dust(s, x, y, 2, 60, 4.5)
	local q = emit(s.front, "dot", x, y + 8, (rand() - 0.5) * 15, 22, 1, 1.8, 1.8, FROST, -0.03)
	q.peak = 0.1
end

-- the Cecchino's molten drop: a crown of yellow drops, sparks, a thread of steam
function SIG.molten(s, x, y)
	drops(s, x, y, 12, 320, MOLTEN, 2.6)
	sparks(s, x, y, 6, 320, nil, 1.6, nil, nil, true)
	flash(s, x, y, 12)
	smoke(s, x, y, 18, 4, STEAM)
end

-- the Petardo: flash, gold sparks, paper confetti fluttering, light smoke; no stones
function SIG.petard(s, x, y)
	flash(s, x, y, 24)
	sparks(s, x, y, 12, 390, nil, 1.8, nil, nil, true)
	for k = 1, 16 do
		local a = pi * (0.1 + rand() * 0.8)
		local v = 140 + rand() * 150
		local q = emit(s.front, "paper", x, y, cos(a) * v, sin(a) * v, 1 + rand() * 0.5, 3, 3.4, PAPER[k % #PAPER + 1],
			0.42, 3.2)
		q.peak, q.rot, q.vr = 0.05, rand() * 360, (rand() * 2 - 1) * 460
	end
	smoke(s, x, y, 22, 4, STEAM)
end

-- the Pece's flask: clay shards, black glossy drops, then bubbles and flames that stay
function SIG.tar(s, x, y)
	stones(s, x, y, 6, 320, CLAY, 3.4)
	drops(s, x, y, 14, 290, TAR, 3.4, 1.1)
	-- the ground catches fire: the explosions' fireball, low and wide
	flash(s, x, y, 18)
	fireball(s, x, y + 4, 22, 10)
	for _ = 1, 8 do
		local q = emit(s.front, "disc", x + (rand() * 2 - 1) * 46, y + 2, (rand() * 2 - 1) * 20, 50 + rand() * 50,
			0.45 + rand() * 0.25, 3, 6 + rand() * 4, FIRE, -0.08, 1.2)
		q.peak, q.delay = 0.22, rand() * 0.25
	end
end

-- a blade passing (Lama, Falcetto): an arc of steel sparks and a white flash;
-- a is the direction of the cut, hot for the Falcetto's way back (it cracks the armour)
function SIG.slash(s, x, y, a, hot)
	a = a or (rand() * 2 * pi)
	for k = 0, 7 do
		local b = a - 0.9 + k * 0.26
		local q = emit(s.front, "spark", x + cos(b) * 14, y + sin(b) * 14, -sin(b) * 380, cos(b) * 380, 0.22, 1.9, 1.9,
			hot and EMBER or STEEL, 0, 9)
		q.peak, q.len, q.delay = 0.05, 22, k * 0.014
	end
	sparks(s, x, y, 5, 280, hot and EMBER or STEEL, 1.5)
	flash(s, x, y, 10)
end

-- the Maglio on the ground: dust to both sides, stones, gold sparks, lines going up (you bounce)
function SIG.mallet(s, x, y)
	flash(s, x, y, 18)
	dust(s, x, y, 12, 240, 8)
	stones(s, x, y, 6, 340)
	sparks(s, x, y, 5, 280, GOLD, 2.2, nil, nil, true)
	streaks(s, x, y + 8, 4, pi / 2, 450, 38, 14, 0, nil, 0.05)
end

-- the Affondo's hit: an X of big sparks, small steel ones, a flash
function SIG.lunge(s, x, y)
	for k = 0, 3 do
		local a = pi / 4 + k * pi / 2
		local q = emit(s.front, "spark", x, y, cos(a) * 520, sin(a) * 520, 0.3, 3, 3, STEEL, 0, 6)
		q.peak, q.len = 0.05, 44
	end
	sparks(s, x, y, 6, 270, STEEL, 1.5)
	flash(s, x, y, 14)
end

-- the Pugno's uppercut: lines going up (it throws them high), dust, stones, orange cracks
function SIG.punch(s, x, y)
	flash(s, x, y, 16)
	streaks(s, x, y + 8, 7, pi / 2, 520, 52, 10)
	dust(s, x, y - 18, 10, 200)
	stones(s, x, y, 4, 280, { rgb(216, 203, 180) })
	sparks(s, x, y, 4, 230, EMBER, 2)
end

-- the Mantice's breath: pale puffs that slow and swell, embers of the forge carried in it, a toward
function SIG.bellows(s, x, y, a)
	for k = 1, 16 do
		local b = a + (rand() * 2 - 1) * 0.28
		local v = 390 + rand() * 180
		local q = emit(s.back, "disc", x, y, cos(b) * v, sin(b) * v, 0.45 + rand() * 0.2, 2.2, 6 + rand() * 4, WIND, 0, 3.2)
		q.peak, q.delay = 0.4, k * 0.025
	end
	for k = 1, 9 do
		local b = a + (rand() * 2 - 1) * 0.26
		local v = 380 + rand() * 220
		local q = emit(s.front, "dot", x, y, cos(b) * v, sin(b) * v, 0.5 + rand() * 0.3, 1.6, 1.6, EMBER, -0.04, 2.4)
		q.peak, q.delay, q.outline = 0.1, 0.05 + k * 0.03, false
	end
	streaks(s, x + cos(a) * 14, y + sin(a) * 14, 6, a, 680, 52, 0, 0, nil, 0.2)
end

-- the Cannonata's BOOM at the muzzle (a toward where the ball goes): a ring of smoke, flash, sparks
function SIG.cannon_fire(s, x, y, a)
	for k = 0, 11 do
		local b = k / 12 * 2 * pi
		local q = emit(s.back, "disc", x, y, cos(b) * 195, sin(b) * 150, 0.55, 2.2, 6.8, STEAM, 0, 5)
		q.peak = 0.3
	end
	flash(s, x, y, 16)
	sparks(s, x, y, 5, 270, nil, 1.8, a, 0.5)
end

-- the ball lands (or hits someone): dust, stones, sparks
function SIG.cannon_land(s, x, y)
	flash(s, x, y, 20)
	dust(s, x, y, 12, 230, 9)
	stones(s, x, y, 7, 360)
	sparks(s, x, y, 6, 320, nil, 1.8, nil, nil, true)
end

function SIG.cannon_hit(s, x, y)
	sparks(s, x, y, 6, 320, nil, 1.8)
	flash(s, x, y, 16)
end

-- one puff of smoke left behind (the cannon ball's trail, the fuse)
function SIG.puff(s, x, y, size)
	local q = emit(s.back, "disc", x, y, (rand() - 0.5) * 22, 8 + rand() * 18, 0.45 + rand() * 0.15, 2, size or 5, STEAM,
		0, 2)
	q.peak = 0.25
end

-- the fuse sizzling
function SIG.fuse(s, x, y)
	sparks(s, x, y, 2, 140, GOLD, 1.3, nil, nil, true, 0.4)
end

-- a seal of the Limbo broken: the rune's star, a big flash, gold embers
function SIG.seal(s, x, y)
	SIG.rune(s, x, y, 40)
	embers(s, x, y, 10, GOLD)
end

-- the Tonante: a row of blue-white sparks along the shot from (x, y) to (x1, y1),
-- a puff and speed lines behind the shooter (the recoil), a burst where it hits
function SIG.thunder(s, x, y, x1, y1)
	local dx, dy = x1 - x, y1 - y
	local l = sqrt(dx * dx + dy * dy)
	if l < 1 then return end
	local ux, uy = dx / l, dy / l
	local n = min(18, math.floor(l / 14) + 2)
	for k = 0, n - 1 do
		local u = k / (n - 1)
		local q = emit(s.front, "spark", x + dx * u, y + dy * u, ux * 900, uy * 900, 0.22, 1.9, 1.9, ICE, 0, 14)
		q.peak, q.len, q.delay = 0.05, 34, u * 0.06
	end
	for _ = 1, 7 do
		local v = 90 + rand() * 135
		local q = emit(s.back, "disc", x - ux * 6, y - uy * 6, -ux * v + (rand() - 0.5) * 80, -uy * v + (rand() - 0.5) * 80,
			0.35 + rand() * 0.2, 2.2, 5 + rand() * 2.5, STEAM, 0, 5)
		q.peak = 0.2
	end
	streaks(s, x - ux * 8, y - uy * 8, 6, atan2(-uy, -ux), 470, 45, 6, 12, 0.35, 0.1)
	after = 0.07
	sparks(s, x1, y1, 10, 390, ICE, 1.6)
	flash(s, x1, y1, 15)
	dust(s, x1, y1, 6, 150, 6)
	after = 0
end

-- how many particles a frame of dt makes at rate a second (the fraction by chance)
local function per_frame(rate, dt)
	local n = rate * (dt or 0)
	local f = math.floor(n)
	if rand() < n - f then f = f + 1 end
	return f
end

local BLOOD = { rgb(255, 160, 168), rgb(224, 56, 74), rgb(120, 20, 32) }
local IRON = { rgb(96, 84, 92), rgb(58, 50, 58) }

-- the Affondo's wind-up (every frame, x, y the spear tip, b = dt): air sucked
-- into the tip from all around, faster near it
function SIG.lunge_charge(s, x, y, a, dt)
	for _ = 1, per_frame(70, dt) do
		local b, d = rand() * 2 * pi, 34 + rand() * 26
		local q = emit(s.front, "spark", x + cos(b) * d, y + sin(b) * d, -cos(b) * 200, -sin(b) * 200, 0.35, 1.1, 1.1, STEEL)
		q.peak, q.len = 0.1, 14 + rand() * 10
		q.pull, q.px, q.py, q.pv, q.pr, q.swirl = true, x, y, 170, d, 0
	end
end

-- the Affondo goes (a: the dash direction): a ring of air that tears open around
-- the body, flattened along the dash, and lines left behind
function SIG.lunge_go(s, x, y, a)
	local ca, sa = cos(a), sin(a)
	for k = 0, 15 do
		local b = k / 16 * 2 * pi
		-- radial, squeezed along the dash: an ellipse seen edge on
		local u, w = cos(b) * 0.45, sin(b)
		local vx, vy = (u * ca - w * sa) * 300, (u * sa + w * ca) * 300
		local q = emit(s.back, "disc", x, y, vx, vy, 0.32, 1.8, 3.6 + rand(), WIND, 0, 6)
		q.peak = 0.3
	end
	streaks(s, x - ca * 10, y - sa * 10, 7, a + pi, 640, 48, 4, 14)
	flash(s, x, y, 10)
end

-- the dash (every frame, b = dt): speed lines left behind along the body
function SIG.lunge_trail(s, x, y, a, dt)
	local ca, sa = cos(a), sin(a)
	for _ = 1, per_frame(110, dt) do
		local j = (rand() * 2 - 1) * 24
		local q = emit(s.front, "spark", x - ca * 12 - sa * j, y - sa * 12 + ca * j, -ca * (300 + rand() * 220),
			-sa * (300 + rand() * 220), 0.16 + rand() * 0.08, 1.1, 1.1, rand() < 0.5 and STEEL or WIND)
		q.peak, q.len = 0.05, 30 + rand() * 24
	end
end

-- the dash ends: a puff of dust (on the ground it runs to both sides)
function SIG.lunge_end(s, x, y)
	dust(s, x, y, 8, 160, 5)
end

-- flung by the Voragine (every frame, a: where it flies, b = dt): violet dust
-- and lines of the void left behind
function SIG.whip_trail(s, x, y, a, dt)
	local ca, sa = cos(a), sin(a)
	for _ = 1, per_frame(55, dt) do
		local j = (rand() * 2 - 1) * 16
		local q = emit(s.back, "disc", x - sa * j, y + ca * j, -ca * 60, -sa * 60, 0.35, 2, 3.5 + rand(), VOID_PULL, 0, 4)
		q.peak = 0.3
	end
	for _ = 1, per_frame(40, dt) do
		local j = (rand() * 2 - 1) * 20
		local q = emit(s.front, "spark", x - sa * j, y + ca * j, -ca * 420, -sa * 420, 0.18, 1.1, 1.1, VOID_SPARK)
		q.peak, q.len = 0.05, 36
	end
end

-- the Voragine lets go: a little burst of the void toward where it flies on
function SIG.whip_end(s, x, y, a)
	sparks(s, x, y, 7, 300, VOID_SPARK, 1.4, a, 0.5, nil, 0)
end

-- the Catena del Patto bites: drops of blood and a flash
function SIG.chain_hit(s, x, y)
	flash(s, x, y, 12)
	drops(s, x, y, 7, 260, BLOOD, 2.2, 1.4)
end

-- the thrown chain's tip flying out (every frame, a its direction): hot sparks left behind
function SIG.chain_trail(s, x, y, a, dt)
	local ca, sa = cos(a), sin(a)
	for _ = 1, per_frame(90, dt) do
		local b = a + pi + (rand() * 2 - 1) * 0.5
		local v = 120 + rand() * 160
		local q = emit(s.front, "spark", x - ca * 6, y - sa * 6, cos(b) * v, sin(b) * v, 0.16 + rand() * 0.1, 1.2, 1.2, BLOOD)
		q.peak, q.len = 0.05, 12 + rand() * 10
	end
end

-- the chain breaks: links fly off, iron sparks
function SIG.chain_snap(s, x, y)
	stones(s, x, y, 6, 320, IRON, 2.6)
	sparks(s, x, y, 6, 260, STEEL, 1.3)
end

-- the chain drains: drops of blood leave the chained one (x, y) and run to the
-- shooter (a, b), one after the other, turning a little
function SIG.chain_drain(s, x, y, a, b)
	drops(s, x, y, 6, 200, BLOOD, 2.4, 1.2)
	for k = 1, 24 do
		local q = emit(s.front, "disc", x + (rand() - 0.5) * 16, y + (rand() - 0.5) * 16, 0, 0, 2.2, 2.2 + rand() * 0.8,
			2.6 + rand(), BLOOD)
		q.peak, q.delay = 0.1, k * 0.04
		q.pull, q.px, q.py, q.pv, q.pr, q.swirl = true, a, b, 230, 60, 0.2
	end
end

-- one second of the chain's drain (x, y the chained one, a, b the shooter): a few
-- drops of blood that leave the chained one and fly along the chain to the shooter
function SIG.chain_sip(s, x, y, a, b)
	for k = 1, 6 do
		local q = emit(s.front, "disc", x + (rand() - 0.5) * 12, y + (rand() - 0.5) * 12, 0, 0, 1.6, 1.8 + rand() * 0.6,
			2.2 + rand() * 0.6, BLOOD)
		q.peak, q.delay = 0.1, k * 0.06
		q.pull, q.px, q.py, q.pv, q.pr, q.swirl = true, a, b, 260, 60, 0.15
	end
end

-- the teleport, where you leave from: violet drops sucked into a point, then nothing
function SIG.tele_out(s, x, y)
	for k = 1, 12 do
		local a, d = rand() * 2 * pi, 26 + rand() * 14
		local q = emit(s.front, "disc", x + cos(a) * d, y + sin(a) * d, 0, 0, 0.32, 3, 4.5 + rand() * 2, VOID_PULL)
		q.peak, q.delay = 0.25, k * 0.008
		q.pull, q.px, q.py, q.pv, q.pr, q.swirl = true, x, y, 240, 40, 0.5
	end
	sparks(s, x, y, 5, 200, VOID_SPARK, 1.4, nil, nil, nil, 0)
end

-- the teleport, where you arrive: a white flash, a violet puff, sparks all around
function SIG.tele_in(s, x, y)
	flash(s, x, y, 15)
	fireball(s, x, y, 15, 7, VOID)
	sparks(s, x, y, 9, 260, VOID_SPARK, 1.6, nil, nil, nil, 0)
end

-- the Rampino bites: steel sparks back along the rope (angle a) and a pinch of dust
function SIG.hook_hit(s, x, y, a)
	sparks(s, x, y, 7, 240, STEEL, 1.5, a, 0.9)
	dust(s, x, y, 4, 120, 4)
end

-- the rope snaps: pale fibres flying off and two sparks
function SIG.hook_snap(s, x, y)
	for _ = 1, 7 do
		local a = rand() * 2 * pi
		local q = emit(s.front, "spark", x, y, cos(a) * 190, sin(a) * 190 + 60, 0.4 + rand() * 0.2, 1.5, 1.5, WIND, 0.9, 3)
		q.peak, q.len = 0.05, 16
	end
	sparks(s, x, y, 3, 200, GOLD, 1.3)
end

-- the parachute opens: a ring of pale puffs pushed up and out
function SIG.parachute(s, x, y)
	for k = 0, 5 do
		local a = pi * (0.05 + 0.9 * k / 5)
		local q = emit(s.back, "disc", x + cos(a) * 14, y + sin(a) * 4, cos(a) * 130, sin(a) * 50 - 10, 0.35, 1.5,
			3 + rand() * 1.2, STEAM, -0.05, 5)
		q.peak = 0.3
	end
end

-- a cure (a life crate taken, Sergio 1 Dec: «dei + verdi attorno a chi si cura»): green
-- crosses rise all around the devil, one after the other, turning a little, and a few
-- light drops between them; x, y is the middle of the body
function SIG.heal(s, x, y)
	for k = 1, 14 do
		local side = k % 2 == 1 and 1 or -1
		local q = emit(s.front, "cross", x + side * (9 + rand() * 9), y - 18 + rand() * 36, side * (4 + rand() * 8),
			28 + rand() * 26, 0.9 + rand() * 0.4, 0.6, 2.6 + rand() * 1.8, HEAL_CROSS, 0, 0.6)
		q.peak, q.delay, q.rot, q.vr = 0.15, 0.1 + k * 0.055, (rand() * 2 - 1) * 15, (rand() * 2 - 1) * 40
	end
	for k = 1, 6 do
		local q = emit(s.front, "dot", x + (rand() * 2 - 1) * 16, y - 10 + rand() * 24, 0, 40 + rand() * 30,
			0.6 + rand() * 0.3, 0.4, 1.2 + rand() * 0.6, HEAL, 0, 1)
		q.peak, q.delay, q.outline = 0.3, 0.2 + k * 0.09, false
	end
end

-- a life crate opens: it bursts into green crosses thrown up and out, with a puff of
-- green drops; x, y is the middle of the crate
function SIG.heal_crate(s, x, y)
	for k = 1, 10 do
		local a = pi * (0.1 + 0.8 * (k - 1) / 9) + (rand() * 2 - 1) * 0.12
		local v = 150 + rand() * 90
		local q = emit(s.front, "cross", x, y, cos(a) * v, sin(a) * v, 0.6 + rand() * 0.25, 1, 3 + rand() * 1.5,
			HEAL_CROSS, 0.55, 1.2)
		q.peak, q.rot, q.vr = 0.12, (rand() * 2 - 1) * 20, (rand() * 2 - 1) * 260
	end
	for _ = 1, 5 do
		local a = rand() * 2 * pi
		local v = 70 + rand() * 80
		local q = emit(s.front, "disc", x + cos(a) * 4, y + sin(a) * 4, cos(a) * v, sin(a) * v + 30, 0.4, 1.2,
			2 + rand(), HEAL, 0, 3)
		q.peak = 0.2
	end
	sparks(s, x, y, 6, 240, HEAL, 1.5, nil, nil, true)
end

-- a crate opened: planks flying, gold sparks, a puff of dust
function SIG.crate(s, x, y)
	stones(s, x, y, 7, 330, WOOD, 4.5)
	sparks(s, x, y, 8, 280, GOLD, 1.7, nil, nil, true)
	dust(s, x, y, 5, 150, 5)
end

-- knocked out: a cloud of dark smoke, embers going up, ash falling
function SIG.ko(s, x, y)
	fireball(s, x, y, 20, 8, SMOKE)
	embers(s, x, y, 7)
	stones(s, x, y, 5, 240, SHELL, 3)
end

-- back in the match: a flash and gold sparks rising, a pale puff at the feet
function SIG.respawn(s, x, y)
	flash(s, x, y, 13)
	sparks(s, x, y, 10, 250, GOLD, 1.6, nil, nil, true, 0.2)
	dust(s, x, y - 20, 5, 140, 5)
end

-- a trap or a springboard set down: a pinch of dust and two gold sparks
function SIG.place(s, x, y)
	dust(s, x, y, 4, 110, 2.8)
	sparks(s, x, y + 4, 3, 160, GOLD, 1.3, nil, nil, true)
end

-- a springboard launches: dust out to the sides, gold sparks and streaks of air up
function SIG.bounce(s, x, y)
	dust(s, x, y, 6, 160, 5)
	sparks(s, x, y + 6, 7, 300, GOLD, 1.5, pi / 2, 0.5)
	for _ = 1, 4 do
		local q = emit(s.front, "spark", x + (rand() * 2 - 1) * 12, y + 8, 0, 320 + rand() * 120, 0.3, 1.3, 1.3, WIND, 0.3, 3)
		q.peak, q.len = 0.05, 22
	end
end

-- the shield goes up: puffs in the team colour burst out to the edge of the bubble,
-- uneven like a gust, and a few white sparks (c: the team colour, a vector4)
-- the team colour lit up toward white, then the colour: over the bubble, which is
-- already that colour, the puffs must stand out
local function lit(c)
	return { vmath.vector4(0.55 + 0.45 * c.x, 0.55 + 0.45 * c.y, 0.55 + 0.45 * c.z, 1), c }
end

function SIG.shield_up(s, x, y, c)
	local team = lit(c)
	for k = 0, 9 do
		local a = (k + rand() * 0.8) / 10 * 2 * pi
		local v = 120 + rand() * 110
		local q = emit(s.front, "disc", x + cos(a) * 8, y + sin(a) * 8, cos(a) * v, sin(a) * v, 0.3 + rand() * 0.15,
			1.5 + rand(), 2.5 + rand() * 2.5, team, 0, 6)
		q.peak = 0.3
	end
	sparks(s, x, y, 6, 300, { vmath.vector4(1, 1, 1, 1), c }, 1.4)
	flash(s, x, y, 10)
end

-- the shield takes a hit: sparks in the team colour where it holds
function SIG.shield_hit(s, x, y, c)
	sparks(s, x, y, 7, 260, { vmath.vector4(1, 1, 1, 1), c }, 1.5)
	flash(s, x, y, 8)
end

-- the shield runs out: the bubble bursts into drops of its colour that fall
function SIG.shield_end(s, x, y, c)
	local team = lit(c)
	for k = 0, 9 do
		local a = k / 10 * 2 * pi + rand() * 0.3
		local d = 16 + rand() * 4
		local q = emit(s.front, "disc", x + cos(a) * d, y + sin(a) * d, cos(a) * 120, sin(a) * 120 + 60,
			0.5 + rand() * 0.2, 2.5, 3.5, team, 0.9, 1.5)
		q.peak = 0.15
	end
end

-- landing with the parachute: a small cloud of dust on both sides
function SIG.land(s, x, y)
	dust(s, x, y, 6, 130, 4.5)
end

-- the parachute closed in the air: a pale puff above the head
function SIG.parachute_close(s, x, y)
	for _ = 1, 4 do
		local a = pi * (0.15 + rand() * 0.7)
		local q = emit(s.back, "disc", x, y, cos(a) * 90, sin(a) * 60, 0.35, 2, 4 + rand() * 2, STEAM, -0.05, 4)
		q.peak = 0.3
	end
end

-- out of the trap: steel sparks and two bits of the broken jaws
function SIG.trap_free(s, x, y)
	sparks(s, x, y + 3, 6, 220, STEEL, 1.4, nil, nil, true)
	stones(s, x, y + 2, 3, 200, SHELL, 3)
end

-- Giano lands without swapping: a grey puff, nothing happens
function SIG.fizzle(s, x, y)
	for _ = 1, 5 do
		local a = rand() * 2 * pi
		local q = emit(s.back, "disc", x, y, cos(a) * 60, sin(a) * 50 + 30, 0.45, 2, 4 + rand() * 2, GREY, -0.05, 3)
		q.peak = 0.3
	end
	sparks(s, x, y, 3, 140, GREY, 1.2)
end

-- the jump in the air: two puffs of air pushed down and out under the feet
function SIG.air_jump(s, x, y)
	for k = 1, 4 do
		local side = k % 2 == 1 and 1 or -1
		local q = emit(s.back, "disc", x + side * 3, y, side * (60 + rand() * 50), -90 - rand() * 40, 0.3, 2, 3.5 + rand(),
			WIND, 0, 5)
		q.peak = 0.3
	end
end

-- a trap or springboard too many goes away: a puff of dust
function SIG.placed_gone(s, x, y)
	dust(s, x, y, 5, 120, 4.5)
end

-- the Drill enters the ground (or comes out of it): stones and dust, sparks coming out
function SIG.drill_in(s, x, y)
	stones(s, x, y, 5, 220, STONE, 3.5)
	dust(s, x, y, 4, 120, 4)
end

function SIG.drill_out(s, x, y)
	stones(s, x, y, 6, 260, STONE, 3.5)
	sparks(s, x, y, 4, 220, GOLD, 1.4)
end

-- the pitch catches fire: black drops thrown up and a first lick of flame
function SIG.pool(s, x, y, r)
	stones(s, x, y, 6, 220, TAR, 3)
	for _ = 1, 5 do
		local q = emit(s.front, "disc", x + (rand() * 2 - 1) * (r or 20) * 0.6, y + 3, 0, 60 + rand() * 40, 0.4, 2, 4,
			FIRE, -0.1, 2)
		q.peak = 0.25
	end
end

-- the pitch goes out: a column of dark smoke
function SIG.pool_gone(s, x, y, r)
	for _ = 1, 6 do
		local q = emit(s.back, "disc", x + (rand() * 2 - 1) * (r or 20) * 0.6, y + 4, (rand() * 2 - 1) * 15, 40 + rand() * 30,
			0.8, 2.5, 5 + rand() * 2, SMOKE, -0.05, 1.5)
		q.peak = 0.3
	end
end

-- just the dust of a blow on the ground
function SIG.dust(s, x, y)
	dust(s, x, y, 8, 180, 6)
end

function M.signature(s, name, x, y, a, b)
	local f = SIG[name]
	if f then f(s, x, y, a, b) end
end

-- Giano's swap, at each of the two spots: puffs in the colour of whoever arrives
-- (c = { r, g, b }) and gold sparks flying out
function M.swap(s, x, y, c)
	local team = { vmath.vector4(c[1], c[2], c[3], 1) }
	for k = 0, 7 do
		local a = k / 8 * 2 * pi
		local q = emit(s.front, "disc", x, y, cos(a) * 150, sin(a) * 150, 0.45, 2.5, 6, team, 0, 4)
		q.peak = 0.3
	end
	flash(s, x, y, 14)
	sparks(s, x, y, 8, 220, GOLD, 1.6, nil, nil, nil, 0)
end

-- Sparks on whoever is hit: they leave the point of impact along the push (dx, dy
-- need not be normalized). Tier 1 a handful, tier 3 a burst with a white flash.
function M.sparks(s, x, y, dx, dy, tier)
	local l = sqrt(dx * dx + dy * dy)
	if l < 1e-6 then dx, dy, l = 0, 1, 1 end
	sparks(s, x, y, 3 + tier * 2, 170 + tier * 50, tier == 3 and STEEL or GOLD, 1.4 + tier * 0.3, atan2(dy, dx), 0.9)
	if tier >= 2 then flash(s, x, y, 6 + tier * 4) end
end

-- The embers a shot sheds in flight (rate per second, the same at any frame
-- rate): small puffs of fire that fall behind and go out.
function M.trail(s, dt, x, y, rate)
	s.ember_t = min(3, s.ember_t + dt * rate)
	while s.ember_t >= 1 do
		s.ember_t = s.ember_t - 1
		local a = rand() * 2 * pi
		local q = emit(s.front, "disc", x + cos(a) * 2, y + sin(a) * 2, cos(a) * 18, sin(a) * 18 - 8,
			0.22 + rand() * 0.14, 2, 3 + rand(), EMBER, 0, 3)
		q.peak = 0.2
	end
end

return M
