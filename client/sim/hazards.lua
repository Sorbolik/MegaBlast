-- Map hazards: what a map does by itself, besides the robots' weapons. A map
-- (sim/maps.lua) asks for them with plain data:
--   gravity = 0.55                   the gravity of the whole match, times the usual one
--   mud = { { x0, x1, y0, y1 } }     world rectangles: a robot standing on the ground inside one is slowed
--   blood = { { x0, x1, y0, y1 } }   the same, but it sets the robot alight (status burn)
--   hazard = "wind" | "hail" | "fire_rain" | "bridges" | "ice" | "boulders" | "water" | "tombs" | "lever"
--                                    a hazard of the rounds (KINDS below)
--   bridges = { { x0, x1, y0, y1 } } (hazard "bridges") the false bridges: the world rectangle of each
--   ice = true | { rects }           (hazard "ice") where it slides: everywhere, or in these rectangles
--   wings = true                     (hazard "ice") the end of the round pushes everyone away from the centre
--   rocks = { { x, dir } }           boulders: where one starts at the end of each round, and the way it rolls
--   water = { y }                    the starting level of the rising water (world y)
--   tombs = { { x0, x1, y0, y1 } }   the tombs, world rectangles; the ones that are open burn whoever is in
--   levers = { { x, y, dx, dy } }    (hazard "lever") the steel studs the lever can stand on, and the face
--                                    it sticks out of; respawns need y2 too, the top of the beam upside down
-- The state of a hazard of the rounds lives only in g.hz, a table of numbers and
-- lists: the server sends it as it is (state field "hz", server/net.lua) and the
-- client copies it back, so whoever draws it (battle/hazards.lua) reads g.hz and
-- the map, never the rules. Everything random uses the match generator, so
-- server and client draw the same.
--
-- To add a hazard of the rounds: a table in KINDS with
--   setup(g, hz)      the match starts (g.hz = {} is passed to fill)
--   round_end(g, hz)  the last turn of a round is over, the robots have settled and
--                     the next turn has not started yet
--   tick(g, hz)       every tick (also in the bot's tries, where hz is nil: it does not see it)
--   busy(g, hz)       true while something is still in the air: the turn does not end under it
--   hold(g, hz)       (optional) true: time stands still this tick (game:step does nothing else)
--   blast, line       (optional) an explosion or a straight shot happened (M.blast, M.line)
--   risk(g, hz)       (optional) returns f(rb): the hit points that robot would lose if it were left
--                     where it is until the next round end (M.DEATH or more: it dies there). It is
--                     how the bots (sim/bot.lua) see the hazard: they read nothing else of it
-- and name it in a map. Its numbers go in config.lua, its drawing in
-- battle/hazards.lua, its field in server/net.lua (hz needs nothing more).
-- Details and the three of the first circles: docs/pericoli_mappe.md.

local C = require "sim.config"
local ferry = require "sim.ferry"

local M = {}

-- Three x on solid ground, not too close to each other
local function pick_columns(g, count, margin, gap)
	local width, list = g.terrain.cell * (g.terrain.w - 2 * g.terrain.ox), {}
	for _ = 1, count do
		local x
		for _ = 1, 20 do
			x = math.floor(margin + g.rng:next() * (width - 2 * margin))
			local ok = g.terrain:ground_below(x, g.terrain.h * g.terrain.cell - 1) ~= nil
			for _, o in ipairs(list) do
				if math.abs(o - x) < gap then ok = false end
			end
			if ok then break end
		end
		list[#list + 1] = x
	end
	table.sort(list)
	return list
end


-- What a risk function answers for a place that surely kills
M.DEATH = 1000

-- Would a push of dist units that way (a gust, the wings, a slide) leave a robot standing at
-- x, y over the void? It stops at a wall, like g:shove
local function pushed_off(g, x, y, dir, dist)
	local t, cell = g.terrain, g.terrain.cell
	for _ = 1, math.floor(dist / cell) do
		if t:solid(x + dir * cell, y + 30) then break end
		x = x + dir * cell
	end
	local gb = t:ground_below(x, y + 12)
	return gb == nil or y - gb > 300
end

local function map_middle(g)
	return g.terrain.cell * (g.terrain.w - 2 * g.terrain.ox) / 2
end

local KINDS = {}

-- The storm (Lussuria, Sergio's "eccezione al niente vento"): hz.dir (1 right, -1
-- left) is the way the next gust blows, shown all round long; when the round ends
-- the gust moves every robot (not the shots) a step that way, stopping at walls
KINDS.wind = {
	setup = function(g, hz)
		hz.dir = g.rng:next() < 0.5 and -1 or 1
	end,
	round_end = function(g, hz)
		local dir, list = hz.dir, {}
		for _, rb in ipairs(g.robots) do
			if not rb.dead and not rb.gone and not rb.trapped then list[#list + 1] = rb end
		end
		-- the ones downwind first, so nobody is blocked by the one in front of them
		table.sort(list, function(a, b)
			if a.x ~= b.x then return a.x * dir > b.x * dir end
			return a.id < b.id
		end)
		for _, rb in ipairs(list) do
			for _ = 1, C.WIND.step / g.terrain.cell do
				if not g:shove(rb, dir * g.terrain.cell) then break end
			end
		end
		g:emit({ type = "gust", dir = dir })
		hz.dir = g.rng:next() < 0.5 and -1 or 1
	end,
	risk = function(g, hz)
		return function(rb)
			return pushed_off(g, rb.x, rb.y, hz.dir, C.WIND.step) and M.DEATH or 0
		end
	end,
}

-- The hail (Gola): hz.marks are the places where the stones will fall when the round
-- ends (a shadow shows them all round long); hz.stones the ones falling now, each
-- blows up on the first terrain or robot it meets. The fire rain (Violenza) is the same
-- with its own numbers (C.FIRE_RAIN) and the blast sets alight (weapon "fire_rain").
local function hail_kind(cfg, weapon, fire)
	local function new_marks(g)
		return pick_columns(g, cfg.count, cfg.margin, cfg.gap)
	end
	return {
		setup = function(g, hz)
			hz.marks, hz.stones = new_marks(g), {}
		end,
		round_end = function(g, hz)
			for _, x in ipairs(hz.marks) do
				hz.stones[#hz.stones + 1] = { x = x, y = g.terrain.h * g.terrain.cell + cfg.r * 2 }
			end
			hz.marks = new_marks(g)
			g:emit({ type = "hail", fire = fire })
		end,
		tick = function(g, hz)
			local stones, cell = hz.stones, g.terrain.cell
			local i = 1
			while i <= #stones do
				local s, hit = stones[i], false
				local dy = cfg.speed / 60
				for _ = 1, math.ceil(dy / cell) do
					s.y = s.y - dy / math.ceil(dy / cell)
					if g.terrain:solid(s.x, s.y - cfg.r) then hit = true end
					for _, rb in ipairs(g.robots) do
						if not rb.dead and g.hurt_at(rb, s.x, s.y, cfg.r) then hit = true end
					end
					if hit then break end
				end
				if hit then
					table.remove(stones, i)
					g:explode(s.x, s.y, nil, cfg.blast, weapon)
				else
					i = i + 1
				end
			end
		end,
		busy = function(g, hz)
			return #hz.stones > 0
		end,
		-- the stones that will fall (marks) and the ones falling (stones): each lands on the first
		-- terrain of its column, the damage falls off with the distance from there
		risk = function(g, hz)
			local t, top = g.terrain, g.terrain.h * g.terrain.cell - 1
			local impacts = {}
			for _, x in ipairs(hz.marks) do
				impacts[#impacts + 1] = { x = x, y = (t:ground_below(x, top) or 0) + cfg.r }
			end
			for _, s in ipairs(hz.stones) do
				impacts[#impacts + 1] = { x = s.x, y = (t:ground_below(s.x, s.y) or 0) + cfg.r }
			end
			local B = cfg.blast
			return function(rb)
				local hp = 0
				for _, m in ipairs(impacts) do
					local dx, dy = rb.x - m.x, rb.y + g.HURT_Y - m.y
					local d = math.sqrt(dx * dx + dy * dy)
					if d < B.damage_r then
						hp = hp + B.damage_min + (B.damage - B.damage_min) * (1 - d / B.damage_r)
						if fire then hp = hp + C.STATUS.burn.worth end
					end
				end
				return hp
			end
		end,
	}
end

KINDS.hail = hail_kind(C.HAIL, nil, false)
KINDS.fire_rain = hail_kind(C.FIRE_RAIN, "fire_rain", true)

-- The false bridges (Frode): hz.t[i] is the ticks left before bridge i falls (0 = quiet, -1 =
-- fallen), hz.solid[i] how many cells it had. It starts to crumble when a robot stands on it
-- or when something has taken cells off it (a shot); the fall carves its rectangle out,
-- in small circles ("carve" events: the client digs the same circles).
local function bridge_cells(g, b)
	local c, n = g.terrain.cell, 0
	for cy = math.floor(b[3] / c), math.floor((b[4] - 1) / c) do
		for cx = math.floor(b[1] / c), math.floor((b[2] - 1) / c) do
			if g.terrain:get(cx, cy) ~= 0 then n = n + 1 end
		end
	end
	return n
end

local function bridge_stood(g, b)
	for _, rb in ipairs(g.robots) do
		if rb.grounded and not rb.dead and rb.x >= b[1] and rb.x <= b[2] and rb.y >= b[4] - 2 and rb.y <= b[4] + 6 then return true end
	end
	return false
end

KINDS.bridges = {
	setup = function(g, hz)
		hz.t, hz.solid = {}, {}
		for i, b in ipairs(g.bridges) do
			hz.t[i], hz.solid[i] = 0, bridge_cells(g, b)
		end
	end,
	tick = function(g, hz)
		for i, b in ipairs(g.bridges) do
			local t = hz.t[i]
			if t == 0 then
				if bridge_stood(g, b) or bridge_cells(g, b) < hz.solid[i] then
					hz.t[i] = C.BRIDGE.delay
					g:emit({ type = "bridge_shaking", bridge = i })
				end
			elseif t > 0 then
				if t > 1 then
					hz.t[i] = t - 1
				else
					hz.t[i] = -1
					-- two rows of small circles, together a bit taller than the bridge (its underside is
					-- toothed): the client digs the same circles
					local r = 9
					for _, y in ipairs({ b[3] - 1, b[4] - 6 }) do
						local x = b[1] + r * 0.5
						while x < b[2] - r * 0.4 do
							local r0, r1 = g.terrain:carve(x, y, r)
							g:emit({ type = "carve", x = x, y = y, r = r, row_min = r0, row_max = r1 })
							x = x + r
						end
					end
					g:emit({ type = "collapse", bridge = i })
				end
			end
		end
	end,
	-- whoever ends the turn on a bridge that still stands falls with it
	risk = function(g, hz)
		return function(rb)
			for i, b in ipairs(g.bridges) do
				if hz.t[i] >= 0 and rb.x >= b[1] and rb.x <= b[2] and rb.y >= b[4] - 20 and rb.y <= b[4] + 20 then
					return M.DEATH
				end
			end
			return 0
		end
	end,
}

-- The ice (Tradimento): whoever is on the ground on it and stops walking keeps sliding
-- (hz.vel[robot], world units per tick, shrinking; hz.prev[robot] where it was last tick, to
-- tell walking from sliding). A wall or another robot stops the slide.
-- With g.wings (Lucifero's six wings) the end of every round also pushes everyone away from
-- the middle of the map, a step, stopping at walls: that is the wind of the storm but outward.
local function on_ice(g, rb)
	if g.ice == true then return true end
	for _, m in ipairs(g.ice) do
		if rb.x >= m[1] and rb.x <= m[2] and rb.y >= m[3] and rb.y <= m[4] then return true end
	end
	return false
end

KINDS.ice = {
	setup = function(g, hz)
		hz.vel, hz.prev = {}, {}
		for i, rb in ipairs(g.robots) do hz.vel[i], hz.prev[i] = 0, rb.x end
	end,
	tick = function(g, hz)
		local I = C.ICE
		for i, rb in ipairs(g.robots) do
			local v = 0
			if rb.grounded and not rb.dead and not rb.gone and not rb.trapped and on_ice(g, rb) then
				local dx = rb.x - hz.prev[i]
				if math.abs(dx) > I.max * 1.3 then
					v = 0   -- carried by something else (the Rampino, a blast, a teleport), not walking
				elseif math.abs(dx) > 0.01 then
					v = dx
				else
					v = hz.vel[i] * I.decay
				end
				if math.abs(v) < I.min then v = 0 end
				if v ~= 0 and not g:shove(rb, v) then v = 0 end
			end
			hz.vel[i], hz.prev[i] = v, rb.x
		end
	end,
	round_end = function(g, hz)
		if not g.wings then return end
		local mid, list = g.terrain.cell * (g.terrain.w - 2 * g.terrain.ox) / 2, {}
		for _, rb in ipairs(g.robots) do
			if not rb.dead and not rb.gone and not rb.trapped then list[#list + 1] = rb end
		end
		-- the outermost first, so nobody is blocked by the one in front of them
		table.sort(list, function(a, b)
			local da, db = math.abs(a.x - mid), math.abs(b.x - mid)
			if da ~= db then return da > db end
			return a.id < b.id
		end)
		for _, rb in ipairs(list) do
			local dir = rb.x < mid and -1 or 1
			for _ = 1, C.WIND.step / g.terrain.cell do
				if not g:shove(rb, dir * g.terrain.cell) then break end
			end
			hz.prev[rb.id] = rb.x
		end
		g:emit({ type = "wings" })
	end,
	-- the slide of a robot that stops (it keeps going the way it faces) and the wings' push
	risk = function(g, hz)
		local I = C.ICE
		local slide = I.max / (1 - I.decay)
		local mid = map_middle(g)
		return function(rb)
			if on_ice(g, rb) and pushed_off(g, rb.x, rb.y, rb.facing or 1, slide) then return M.DEATH end
			if g.wings and pushed_off(g, rb.x, rb.y, rb.x < mid and -1 or 1, C.WIND.step) then return M.DEATH end
			return 0
		end
	end,
}

-- The boulders (Avarizia): hz.rocks are the ones rolling now, each { x, y, dir, v, hit }
-- (hit: the robots it has already hurt). They start on the map's rocks at the end of a
-- round, follow the ground (faster downhill, slower uphill and on the flat) and crumble
-- when they stop, fall into a gap or meet a wall. Nothing is left on the terrain: the
-- server only sends the dug craters, so a hazard never adds ground.
-- One tick of the rock's way along the ground; true if it is over (a gap, a wall, too slow)
local function roll_on(g, b, r)
	local cell = g.terrain.cell
	local steps = math.max(1, math.ceil(r.v / 60 / cell))
	for _ = 1, steps do
		r.x = r.x + r.dir * r.v / 60 / steps
		local gy = g.terrain:ground_below(r.x, r.y + b.climb * 2)
		if not gy then return true end
		local rise = gy - r.y
		if rise > b.climb then return true end
		r.y = gy
		r.v = math.min(b.vmax, r.v - rise * b.accel / math.max(r.v, 40) - b.fric / 60 / steps)
		if r.v < b.stop then return true end
	end
	return false
end

local function roll(g, hz, b, i)
	local r, cell = hz.rocks[i], g.terrain.cell
	if roll_on(g, b, r) then return true end
	for _, rb in ipairs(g.robots) do
		if not rb.dead and not rb.gone and g.hurt_at(rb, r.x, r.y + b.r, b.r) then
			local seen = false
			for _, id in ipairs(r.hit) do seen = seen or id == rb.id end
			if not seen then
				r.hit[#r.hit + 1] = rb.id
				g:hurt(rb, b.damage, nil, "boulder")
				for _ = 1, b.shove / cell do
					if not g:shove(rb, r.dir * cell) then break end
				end
			end
		end
	end
	return false
end

KINDS.boulders = {
	setup = function(g, hz)
		hz.rocks = {}
	end,
	round_end = function(g, hz)
		for _, s in ipairs(g.rocks) do
			local y = g.terrain:ground_below(s.x, g.terrain.h * g.terrain.cell - 1) or 0
			hz.rocks[#hz.rocks + 1] = { x = s.x, y = y, dir = s.dir, v = C.BOULDER.v0, hit = {} }
		end
		g:emit({ type = "boulders" })
	end,
	tick = function(g, hz)
		local i = 1
		while i <= #hz.rocks do
			if roll(g, hz, C.BOULDER, i) then
				table.remove(hz.rocks, i)
			else
				i = i + 1
			end
		end
	end,
	busy = function(g, hz)
		return #hz.rocks > 0
	end,
	-- the way the rocks rolling and the ones that will start at the next round end would
	-- take, tried on their own (no robots): a sample of places every few ticks
	risk = function(g, hz)
		local B, path = C.BOULDER, {}
		local function follow(r)
			local n = 0
			while n < 1200 and not roll_on(g, B, r) do
				n = n + 1
				if n % 6 == 0 then path[#path + 1] = { r.x, r.y } end
			end
		end
		for _, r in ipairs(hz.rocks) do follow({ x = r.x, y = r.y, dir = r.dir, v = r.v }) end
		for _, s in ipairs(g.rocks) do
			local y = g.terrain:ground_below(s.x, g.terrain.h * g.terrain.cell - 1) or 0
			follow({ x = s.x, y = y, dir = s.dir, v = B.v0 })
		end
		local reach = B.r + g.BODY_R
		return function(rb)
			for _, p in ipairs(path) do
				if math.abs(rb.x - p[1]) < reach and math.abs(rb.y - p[2]) < B.r * 2 then return B.damage end
			end
			return 0
		end
	end,
}

-- The rising water (Ira): hz.level is the surface (world y); from the round C.WATER.from it
-- goes up by C.WATER.step at the end of every round, hz.rise says whether it will at the
-- next one (the surface to come is shown). Whoever is under it drowns.
KINDS.water = {
	setup = function(g, hz)
		hz.level = g.water.y
		hz.rise = g.round + 1 >= C.WATER.from
	end,
	round_end = function(g, hz)
		if g.round >= C.WATER.from then
			hz.level = hz.level + C.WATER.step
			g:emit({ type = "water", level = hz.level })
		end
		hz.rise = g.round + 1 >= C.WATER.from
	end,
	tick = function(g, hz)
		for _, rb in ipairs(g.robots) do
			if not rb.dead and not rb.gone and rb.y < hz.level then g:kill(rb, "fell") end
		end
	end,
	-- under the surface of the next rise a robot drowns; within one more step of it it will have to climb
	risk = function(g, hz)
		local level = hz.level + (hz.rise and C.WATER.step or 0)
		return function(rb)
			if rb.y < level then return M.DEATH end
			if rb.y < level + C.WATER.step then return 8 end
			return 0
		end
	end,
}

-- The tombs (Eresia): they open and close in turns, hz.phase 0 or 1 says which half is
-- open (tomb i is open when (i + phase) is even). Whoever is in an open one is set alight.
local function tomb_open(hz, i)
	return (i + hz.phase) % 2 == 0
end
M.tomb_open = tomb_open

KINDS.tombs = {
	setup = function(g, hz)
		hz.phase = 0
	end,
	round_end = function(g, hz)
		hz.phase = 1 - hz.phase
		g:emit({ type = "tombs" })
	end,
	tick = function(g, hz)
		for i, t in ipairs(g.tombs) do
			if tomb_open(hz, i) then
				for _, rb in ipairs(g.robots) do
					if not rb.dead and not rb.gone and not rb.status.burn
						and rb.x >= t[1] and rb.x <= t[2] and rb.y >= t[3] and rb.y <= t[4] then
						g:add_status(rb, "burn")
					end
				end
			end
		end
	end,
	-- a tomb burns whoever is in it: now if it is open, from the next round if it is closed
	risk = function(g, hz)
		return function(rb)
			for _, t in ipairs(g.tombs) do
				if rb.x >= t[1] and rb.x <= t[2] and rb.y >= t[3] and rb.y <= t[4] then return C.STATUS.burn.worth end
			end
			return 0
		end
	end,
}

-- The lever (Limbo): g.levers are the steel studs where it can stand, { x, y, dx, dy } in the
-- world with the map the right way up (dx, dy: the face it sticks out of). hz.at is the stud it is
-- on now, hz.flip 1 when the map is upside down (then the stud is at y = WORLD_H - y and dy flips).
-- A shot or a body that reaches its knob sets hz.pull (who pulled it); at the end of the tick the
-- whole map mirrors vertically, terrain and everything on it, hz.freeze stops time for a second
-- (game:step) showing in hz.lx, hz.ly where each robot will land (ly -1: nowhere, it falls off),
-- then everyone falls. hz.cool: ticks before it can be pulled again; hz.touch[i] 1 while robot i
-- is touching the knob (the body pulls it on entering, not standing there).
local function lever_spot(g, hz, i)
	local s = g.levers[i]
	if hz.flip == 1 then return g.WORLD_W - s.x, g.terrain.h * g.terrain.cell - s.y, -s.dx, -s.dy end
	return s.x, s.y, s.dx, s.dy
end

-- the middle of the knob, where shots and bodies pull it
local function lever_knob(g, hz)
	local x, y, dx, dy = lever_spot(g, hz, hz.at)
	local t = hz.n % 2 == 0 and C.LEVER.tilt or -C.LEVER.tilt
	local c, sn = math.cos(t), math.sin(t)
	return x + (dx * c - dy * sn) * C.LEVER.out, y + (dx * sn + dy * c) * C.LEVER.out
end
M.lever_spot, M.lever_knob = lever_spot, lever_knob

local function lever_ready(hz)
	return hz.pull == 0 and hz.freeze == 0 and hz.cool == 0
end

-- The world upside down: every row of cells swaps with its mirror and so does everything that is
-- in the world. Robots keep their feet at the bottom (a robot standing on the floor ends up just
-- under the same floor, now a ceiling, and falls); what lies on the ground drops to the ground
-- below it, what can't is gone.
local function mirror(g)
	-- half a turn around the middle of the map (Sergio, 27 Nov: the map turns, it isn't mirrored):
	-- the grid's cells swap with the one opposite (top and bottom, left and right; the side margins
	-- are the same on both sides, so the middle of the grid is the middle of the map)
	local t = g.terrain
	local w, h, data = t.w, t.h, t.data
	local H, W = h * t.cell, g.WORLD_W
	local n = w * h
	for i = 1, math.floor(n / 2) do
		local k = n + 1 - i
		data[i], data[k] = data[k], data[i]
	end
	local function point(o)
		o.x, o.y = W - o.x, H - o.y
		if o.vx then o.vx = -o.vx end
		if o.vy then o.vy = -o.vy end
	end
	for _, rb in ipairs(g.robots) do
		if not rb.dead then
			rb.x, rb.y = W - rb.x, H - rb.y - g.ROBOT_H
			rb.vx, rb.vy = -(rb.vx or 0), -(rb.vy or 0)
			if rb.recoil_vx then rb.recoil_vx = -rb.recoil_vx end
			if rb.recoil_vy then rb.recoil_vy = -rb.recoil_vy end
			if rb.facing then rb.facing = -rb.facing end
			rb.grounded, rb.fall_top = false, nil
			rb.hooked, rb.hook_shot = nil, nil
		end
	end
	if g.projectile then point(g.projectile) end
	for _, p in ipairs(g.flying) do point(p) end
	for _, o in ipairs(g.orbs) do point(o) end
	for i = 1, g.SHARD_COUNT do
		if g.shards[i] then point(g.shards[i]) end
	end
	if g.burst then g.burst.angle = g.burst.angle + math.pi end
	-- a crate resting on a block stays on that block (Sergio, 1 Dec 2026: on the clouds they got
	-- lost at every flip): it goes up through it to its other face, the top now, if there is room
	-- there; else it hangs under it and falls like the rest
	for _, c in ipairs(g.crates) do
		local landed = c.landed
		c.x, c.y, c.vy, c.landed = W - c.x, H - c.y - g.CRATE_H, 0, false
		if landed then
			local cx, cy = math.floor(c.x / t.cell), math.floor((c.y + g.CRATE_H) / t.cell)
			while cy < h and t:get(cx, cy) ~= 0 do cy = cy + 1 end
			if cy < h - math.ceil(g.CRATE_H / t.cell) and not g:object_collides(c.x, cy * t.cell, g.CRATE_HALF_W) then
				c.y = cy * t.cell
			end
		end
	end
	for _, o in ipairs(g.placed) do
		o.x, o.y = W - o.x, H - o.y - 2 * (o.r or g.GRENADE_R)
		if o.flying then o.vx, o.vy = -(o.vx or 0), -(o.vy or 0) else o.vy = 0 end
	end
	-- the pools of pitch lie on the ground: they drop to the one below
	for _, list in ipairs({ { g.pools, "pool_gone" } }) do
		local items = list[1]
		for i = #items, 1, -1 do
			local o = items[i]
			o.x = W - o.x
			local gy = t:ground_below(o.x, H - o.y - 1)
			if gy then
				o.y = gy
			else
				table.remove(items, i)
				g:emit({ type = list[2], id = o.id })
			end
		end
	end
	-- the respawns are on steel free on both faces: the other face is the top now
	for i, s in ipairs(g.spawn_spots) do
		g.spawn_spots[i] = { x = W - s.x, y = s.y2, y2 = s.y }
	end
end

-- The next stud: never the one it was on, far from where the puller lands and from their teammates
local function next_lever(g, hz, by)
	local L, cand, total = C.LEVER, {}, 0
	local px, py = hz.lx[by], hz.ly[by]
	for i = 1, #g.levers do
		if i ~= hz.at and not g.levers[i].sky then
			local x, y = lever_spot(g, hz, i)
			local wt = 1
			if px and py >= 0 then
				local dx, dy = x - px, y - py
				local d = math.sqrt(dx * dx + dy * dy)
				wt = math.min(d, L.far) / L.far
				if d < L.near then wt = wt * L.near_mul end
			end
			for _, o in ipairs(g.robots) do
				if o.id ~= by and not o.dead and by > 0 and o.team == g.robots[by].team then
					local dx, dy = x - o.x, y - o.y
					if dx * dx + dy * dy < L.mate * L.mate then wt = wt * L.mate_mul end
				end
			end
			cand[#cand + 1] = { i = i, w = wt }
			total = total + wt
		end
	end
	local r = g.rng:next() * total
	for _, c in ipairs(cand) do
		r = r - c.w
		if r < 0 then return c.i end
	end
	return cand[#cand].i
end

-- how high the river is (world units from the bottom): all of it, or rising from the bottom
-- after the map has turned back upright (hz.cool goes from C.LEVER.cool to 0 after the freeze)
function M.river_level(g, hz)
	return g.river * (C.LEVER.cool - hz.cool) / C.LEVER.cool
end

local function flip(g, hz)
	local by = hz.pull
	-- a bot's copy of the match (M.probe): it only counts the pull, the world doesn't turn
	if hz.probe then
		hz.flip, hz.n, hz.pull, hz.cool = 1 - hz.flip, hz.n + 1, 0, C.LEVER.cool
		return
	end
	mirror(g)
	-- whoever pulled the lever hit all their enemies (Sergio, 27 Nov): a fall from the flip is their kill
	local puller = g.robots[by]
	if puller then for _, rb in ipairs(g.robots) do if not rb.dead then g:credit(rb, puller) end end end
	hz.flip = 1 - hz.flip
	hz.n = hz.n + 1
	ferry.flipped(g, hz) -- Caronte falls off its boat, or is back on it (sim/ferry.lua)
	-- where each one will land: the ground under them in the world turned over
	for i, rb in ipairs(g.robots) do
		local gy = not rb.dead and g.terrain:ground_below(rb.x, rb.y) or nil
		hz.lx[i], hz.ly[i] = rb.x, gy or -1
	end
	local from = hz.at
	-- (a level's lever can stay on its stud, turning with the map: opts.lever_fixed)
	if hz.fixed ~= 1 then hz.at = next_lever(g, hz, by) end
	hz.pull, hz.by, hz.freeze, hz.cool = 0, by, C.LEVER.freeze, C.LEVER.cool
	g:emit({ type = "flip", robot = by, flip = hz.flip, from = from, at = hz.at })
end

-- is (x, y) within r of the steel stud the lever stands on (a square C.LEVER.stud from its middle)?
-- Sergio, 1 Dec 2026: the lever goes also touching its stud, or with a blast that reaches it from
-- any side, even from under the block
local function on_stud(g, hz, x, y, r)
	local sx, sy = lever_spot(g, hz, hz.at)
	local h = C.LEVER.stud
	local dx = math.max(math.abs(x - sx) - h, 0)
	local dy = math.max(math.abs(y - sy) - h, 0)
	return dx * dx + dy * dy <= r * r
end

-- a shot or a blast at (x, y) with reach r, by robot by: is the knob or its stud in it?
local function lever_hit(g, hz, x, y, r, by)
	if not lever_ready(hz) then return end
	local kx, ky = lever_knob(g, hz)
	local dx, dy, rr = x - kx, y - ky, r + (hz.wide == 1 and C.LEVER.wide or C.LEVER.r)
	if dx * dx + dy * dy <= rr * rr or on_stud(g, hz, x, y, r + C.LEVER.stud_pad) then hz.pull = by or g.current end
end

local MELEE = { "swing", "punch", "mallet", "lunge" }

-- a body touching the stud: the stud's corner nearest to it inside its hurt shape (game.hurt_at)
local function touches_stud(g, hz, rb)
	local sx, sy = lever_spot(g, hz, hz.at)
	local h = C.LEVER.stud
	local cy = rb.y + g.HURT_Y
	local px = math.max(sx - h, math.min(rb.x, sx + h))
	local py = math.max(sy - h, math.min(cy, sy + h))
	return g.hurt_at(rb, px, py, C.LEVER.stud_pad)
end

KINDS.lever = {
	setup = function(g, hz, opts)
		hz.flip, hz.n, hz.pull, hz.by, hz.freeze, hz.cool = 0, 0, 0, 0, 0, 0
		hz.lx, hz.ly, hz.touch = {}, {}, {}
		for i = 1, #g.robots do hz.lx[i], hz.ly[i], hz.touch[i] = 0, -1, 0 end
		-- the first stud: the level's (opts.lever), else a random one where nobody starts (Sergio,
		-- 29 Nov: standing on it at the start, the map turned before anyone played)
		local free = {}
		for i = 1, #g.levers do
			if not g.levers[i].sky then
				hz.at = i
				local kx, ky = lever_knob(g, hz)
				local near = false
				for _, rb in ipairs(g.robots) do
					local dx, dy = rb.x - kx, rb.y + g.HURT_Y - ky
					if dx * dx + dy * dy < C.LEVER.start * C.LEVER.start then near = true end
				end
				if not near then free[#free + 1] = i end
			end
		end
		-- studs in the clouds (sky) never hold the lever (Sergio, 1 Dec)
		if #free == 0 then
			for i = 1, #g.levers do
				if not g.levers[i].sky then free[#free + 1] = i end
			end
		end
		hz.at = free[math.floor(g.rng:next() * #free) + 1]
		if opts.lever then hz.at = opts.lever end
		hz.fixed = opts.lever_fixed and 1 or 0
		-- a bigger knob to hit, and the shot bursts on it (the Limbo's seven walls)
		hz.wide = opts.lever_wide and 1 or 0
		-- the respawns become copies: they swap face at every flip
		local spots = {}
		for i, s in ipairs(g.spawn_spots) do spots[i] = { x = s.x, y = s.y, y2 = s.y2 or s.y } end
		g.spawn_spots = spots
	end,
	tick = function(g, hz)
		if hz.cool > 0 and hz.freeze == 0 then hz.cool = hz.cool - 1 end
		-- the river (map.river, the Limbo's sea): whoever touches it drowns; not Caronte, the ferryman,
		-- nor whoever stands on its boat (sim/ferry.lua). The sea doesn't feel gravity (Sergio, 1 Dec): with the map upside down it
		-- has fallen away and there is none; turned back upright it rises from the bottom while the
		-- lever cools down (M.river_level, the same line battle/sea.lua draws)
		local river = g.river and hz.flip == 0 and hz.freeze == 0 and M.river_level(g, hz)
		if river then
			for _, rb in ipairs(g.robots) do
				if not rb.dead and not rb.gone and not rb.ferry and rb.y < river and not ferry.on_deck(g, rb) then
					g:kill(rb, "fell")
				end
			end
		end
		local kx, ky = lever_knob(g, hz)
		local L = C.LEVER
		-- bodies: whoever reaches the knob (its hit circle), on entering
		for i, rb in ipairs(g.robots) do
			local on = not rb.dead and not rb.gone and (g.hurt_at(rb, kx, ky, L.r * 0.5) or touches_stud(g, hz, rb))
			if on and hz.touch[i] == 0 and lever_ready(hz) then hz.pull = i end
			hz.touch[i] = on and 1 or 0
			-- a melee hit going on near it
			if not rb.dead and lever_ready(hz) then
				for _, f in ipairs(MELEE) do
					if rb[f] then
						local dx, dy = rb.x - kx, rb.y + g.HURT_Y - ky
						if dx * dx + dy * dy <= L.melee * L.melee or on_stud(g, hz, rb.x, rb.y + g.HURT_Y, L.melee) then hz.pull = i end
					end
				end
			end
		end
		-- shots in flight
		local p = g.projectile
		if p and p.kind ~= "janus" then
			lever_hit(g, hz, p.x, p.y, 0, p.owner)
			-- opts.lever_wide (the Limbo's seven walls): the shot that pulls it bursts on it
			if hz.wide == 1 and hz.pull ~= 0 and not hz.probe then
				local kx, ky = lever_knob(g, hz)
				g.projectile = nil
				g:explode(kx, ky, p.owner, nil, p.kind)
			end
		end
		for _, q in ipairs(g.flying) do
			if q.kind ~= "janus" then lever_hit(g, hz, q.x, q.y, 0, q.owner) end
		end
		for i = 1, g.SHARD_COUNT do
			local sh = g.shards[i]
			if sh then lever_hit(g, hz, sh.x, sh.y, 0, sh.owner) end
		end
		if hz.pull ~= 0 then flip(g, hz) end
	end,
	-- the freeze: time stops, nothing moves, the turn clock too
	hold = function(g, hz)
		if hz.freeze <= 0 then return false end
		hz.freeze = hz.freeze - 1
		if hz.freeze == 0 then
			for i = 1, #g.robots do hz.ly[i] = -1 end
		end
		return true
	end,
	blast = function(g, hz, x, y, r, by)
		lever_hit(g, hz, x, y, r, by)
	end,
	line = function(g, hz, x0, y0, x1, y1, by)
		if not lever_ready(hz) then return end
		local kx, ky = lever_knob(g, hz)
		local vx, vy = x1 - x0, y1 - y0
		local len2 = vx * vx + vy * vy
		local u = len2 > 0 and math.max(0, math.min(1, ((kx - x0) * vx + (ky - y0) * vy) / len2)) or 0
		lever_hit(g, hz, x0 + vx * u, y0 + vy * u, 0, by)
	end,
	busy = function(g, hz)
		return hz.freeze > 0 or hz.pull ~= 0
	end,
}

-- The lever in a bot's copy of the match w (sim/bot.lua, M.world): the copy sees when its shots and
-- bodies would pull it (w.hz.n grows, w.hz.flip changes) but nothing turns over (the copy shares
-- the terrain). into: the table to reuse
function M.probe(w, g, into)
	local hz = g.hz
	if g.hazard ~= "lever" or not hz then return end
	local p = into or { touch = {} }
	p.probe, p.flip, p.n, p.pull, p.by, p.freeze, p.cool, p.at = true, hz.flip, hz.n, 0, hz.by, 0, hz.cool, hz.at
	p.wide = hz.wide
	for i = #p.touch, #hz.touch + 1, -1 do p.touch[i] = nil end
	for i = 1, #hz.touch do p.touch[i] = hz.touch[i] end
	w.hazard, w.levers, w.hz = "lever", g.levers, p
	return p
end

-- In a bot's copy that only follows the shots (sim/bot.lua, in_flight): the lever sees them too
function M.probe_tick(w)
	local hz = w.hz
	if hz and hz.probe then KINDS.lever.tick(w, hz) end
end

function M.setup(g, map, opts)
	g.gravity = g.gravity * (map.gravity or 1)
	g.mud, g.blood = map.mud, map.blood
	g.bridges, g.ice, g.wings = map.bridges, map.ice, map.wings
	g.rocks, g.water, g.tombs = map.rocks, map.water, map.tombs
	g.levers, g.river = map.levers, map.river
	g.hazard = map.hazard
	if map.hazard then
		g.hz = {}
		KINDS[map.hazard].setup(g, g.hz, opts or {})
	end
end

-- Whoever stands in the mud is slowed, whoever stands in the blood is set alight (until the
-- end of their next turn, like any status): once on entering, the status is not given again
-- while they have it
local ZONES = { { "mud", "slow" }, { "blood", "burn" } }

local function zones(g)
	for _, rb in ipairs(g.robots) do
		if rb.grounded and not rb.dead then
			for _, z in ipairs(ZONES) do
				local list = g[z[1]]
				if list and not rb.status[z[2]] then
					for _, m in ipairs(list) do
						if rb.x >= m[1] and rb.x <= m[2] and rb.y >= m[3] and rb.y <= m[4] then
							g:add_status(rb, z[2])
							break
						end
					end
				end
			end
		end
	end
end

function M.tick(g)
	if g.mud or g.blood then zones(g) end
	local hz = g.hz
	if hz then
		local k = KINDS[g.hazard]
		if k.tick then k.tick(g, hz) end
	end
end

function M.round_end(g)
	local hz = g.hz
	if hz then
		local k = KINDS[g.hazard]
		if k.round_end then k.round_end(g, hz) end
	end
end

-- The risk function of the match's hazard (see KINDS), or nil if the map has none: for the bots
function M.risk(g)
	local hz = g.hz
	local k = hz and KINDS[g.hazard]
	return k and k.risk and k.risk(g, hz) or nil
end

-- The hazard stops time (the lever's freeze): game:step does nothing else this tick
function M.hold(g)
	local hz = g.hz
	local k = hz and KINDS[g.hazard]
	return k and k.hold and k.hold(g, hz) or false
end

-- An explosion at (x, y) of crater radius r by robot by (game:blast), a straight shot from
-- (x0, y0) to (x1, y1) (game:fire_eagle): what the hazard does with it
function M.blast(g, x, y, r, by)
	local hz = g.hz
	local k = hz and KINDS[g.hazard]
	if k and k.blast then k.blast(g, hz, x, y, r, by) end
end

function M.line(g, x0, y0, x1, y1, by)
	local hz = g.hz
	local k = hz and KINDS[g.hazard]
	if k and k.line then k.line(g, hz, x0, y0, x1, y1, by) end
end

function M.busy(g)
	local hz = g.hz
	local k = hz and KINDS[g.hazard]
	return k and k.busy and k.busy(g, hz) or false
end

return M
