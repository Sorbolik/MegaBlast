-- Caronte's ferry (the Limbo's keeper, Sergio 1 Dec 2026: «deve essere capace di navigare
-- veramente a destra e sinistra», docs/campagna_gironi.md). On its boat it sails the river between
-- the two banks and fights with the oar: it stretches it up to C.FERRY.oar.reach and strikes four
-- times (sim/ferry.lua swing), at you if it reaches you; a strike that hits nobody slaps the water
-- and throws a splash on along the aim (the wave, Sergio 1 Dec: you aren't safe far away).
-- The boat is a floor anyone can stand on, carried along as it sails; but whoever is on it when
-- Caronte's turn starts meets its fury (four full strikes and a shove into the water).
-- The lever turns the map upside down: the sea falls away with the boat and Caronte is ashore, a
-- normal bot with only the oar, shorter (C.FERRY.oar.ashore), and the orbs. At its second
-- turn ashore, if nobody has turned the map back, it pulls the lever itself with the oar, first or
-- after its attack, and is back on the boat.
--
-- Everything is on the robot, as plain numbers (the bot's copies of the match clone them):
--   rb.ferry      1 on the boat, 0 ashore (nil: not a ferryman); g.ferry is its id
--   rb.ferry_x, rb.ferry_y   where its feet are on the boat, with the map upright
--   rb.ferry_min, rb.ferry_max   how far the boat sails (its feet), between the banks
--   rb.oar        the swing going on: { a = angle, t = ticks, reach, fury }
--   rb.splash     the splashes in flight: { { x, y, vx, vy, t }, ... }
--   rb.ashore     its own turns started ashore; rb.lever_when "first" or "after" its attack;
--                 rb.reach the ticks its oar has been going out to the lever
-- opts.ferry of game.new: { robot = 2, x = , y = }

local C = require "sim.config"

local M = {}

local IDLE = {}

-- the boat (client/battle/ferry.lua draws it): its middle is BACK behind the feet, the deck is
-- the feet's height, DECK wide; the hull HULL high from the feet (for the banks)
-- where whoever climbs on it stands: DECK_UP over Caronte's feet (Sergio, 1 Dec: «fai il fondo della
-- barca leggermente più alto, quando ci entro dentro sparisco quasi»)
local BACK, DECK, HULL, HULL_W, DECK_UP = 40, 210, 55, 240, 32

local function place(rb)
	rb.x, rb.y, rb.vx, rb.vy = rb.ferry_x, rb.ferry_y, 0, 0
	rb.grounded, rb.knocked, rb.rising, rb.fall_top = true, false, false, nil
	rb.whip, rb.recoil, rb.hooked, rb.hook_shot, rb.sprung, rb.trapped = nil, nil, nil, nil, nil, nil
end

-- is the boat on the water? (the map upside down: the sea has fallen away, the boat with it)
local function afloat(g, rb)
	return rb.ferry ~= nil and not rb.dead and not (g.hz and g.hz.flip == 1)
end

function M.setup(g, o)
	local rb = g.robots[o.robot]
	-- the boss: hit where its drawing is, twice the apprentice (sim/body.lua; the walking
	-- capsule stays everyone's)
	g.own_hit(rb, "caronte")
	rb.ferry, rb.ferry_x, rb.ferry_y, rb.ashore = 1, o.x, o.y, 0
	g.ferry = rb.id
	-- how far it sails: until the hull would touch a bank
	local t, y = g.terrain, o.y + HULL / 2
	local x = o.x
	while x > 0 and not t:solid(x - BACK - HULL_W / 2, y) do x = x - 3 end
	rb.ferry_min = x
	x = o.x
	while x < g.WORLD_W and not t:solid(x - BACK + HULL_W / 2, y) do x = x + 3 end
	rb.ferry_max = x
	place(rb)
end

-- the deck: from x0 to x1, a little above Caronte's feet (nil: no boat on the water)
local function deck(g)
	local rb = g.ferry and g.robots[g.ferry]
	if not rb or not afloat(g, rb) then return nil end
	local cx = rb.ferry_x - BACK
	return cx - DECK / 2, cx + DECK / 2, rb.ferry_y + DECK_UP, rb
end

-- The hull, solid as steel (game:solid; Sergio, 1 Dec): from the boat's bottom (BOTTOM under
-- Caronte's feet) up to the deck, HULL_SOLID either side of its middle, its bottom rising towards
-- prow and stern (client/assets/fx/caronte_barca.png). slot: the shots' version, open where
-- Caronte stands in it (they hit him there, his feet are under the deck)
local BOTTOM, HULL_SOLID, KEEL, RISE, SLOT = 6, 110, 85, 0.8, 23
function M.hull(g, x, y, slot)
	local x0, x1, top, rb = deck(g)
	if not x0 or y >= top then return false end
	local h = y - (rb.ferry_y - BOTTOM)
	local u = math.abs(x - (x0 + x1) / 2)
	if h <= 0 or u >= HULL_SOLID then return false end
	if slot and rb.ferry == 1 and math.abs(x - rb.x) < SLOT then return false end
	return u <= KEEL or h > (u - KEEL) * RISE
end

-- game:robot_collides: the hull is solid for everyone but Caronte, its deck a floor (a robot's
-- feet at (x, y))
function M.deck_hits(g, x, y, me)
	if not g.ferry then return false end
	local x0, _, _, rb = deck(g)
	if not x0 or me == rb then return false end
	return M.hull(g, x, y)
end

-- a ball of radius r falling from y0 to y1 at x lands on the deck: where its middle stops (the
-- teleport's orbs, game:update_orb; nil: it misses the deck)
function M.deck_under(g, x, y0, y1, r)
	local x0, x1, top = deck(g)
	if not x0 or x <= x0 or x >= x1 then return nil end
	if y0 - r >= top - 1 and y1 - r < top then return top + r end
	return nil
end

-- Caronte aboard its boat on the water (the Giano doesn't swap him: game:update_janus)
function M.on_board(g, rb)
	return rb.ferry == 1 and afloat(g, rb)
end

-- an orb resting on the deck
local function orb_on_deck(g, o)
	local x0, x1, top = deck(g)
	return x0 ~= nil and o.x > x0 and o.x < x1 and math.abs(o.y - g.ORB_R - top) < 2
end

-- standing on the deck (the river doesn't drown it: sim/hazards.lua)
function M.on_deck(g, o)
	if not g.ferry then return false end
	local x0, x1, top, rb = deck(g)
	return x0 ~= nil and o ~= rb and o.x > x0 and o.x < x1 and o.y >= top - 2 and o.y < top + 30
end

-- game:update_robot, first thing: on the boat Caronte sails, with whoever stands on the deck.
-- true: nothing else to do
function M.hold(g, rb, input)
	if rb.ferry ~= 1 then return false end
	local dir = (input.right and 1 or 0) - (input.left and 1 or 0)
	if dir ~= 0 and not rb.oar then
		rb.facing = dir
		local nx = math.max(rb.ferry_min, math.min(rb.ferry_max, rb.ferry_x + dir * C.FERRY.speed * g.DT))
		local dx = nx - rb.ferry_x
		if dx ~= 0 then
			for _, o in ipairs(g.robots) do
				if o.grounded and M.on_deck(g, o) and not g:terrain_collides(o.x + dx, o.y) then o.x = o.x + dx end
			end
			for _, o in ipairs(g.orbs) do
				if orb_on_deck(g, o) then o.x = o.x + dx end
			end
			rb.ferry_x = nx
		end
	end
	place(rb)
	return true
end

-- where the oar starts: Caronte's shoulder
local function shoulder(g, rb)
	return rb.x, rb.y + (rb.body_top or g.BODY_TOP) * 1.1
end

-- where the splash leaves the water (Sergio, 1 Dec: «deve partire effettivamente dall'acqua»): where
-- the oar slaps it, SPLASH_OUT beside the boat towards the aim a (feet at x), on the surface
local SPLASH_OUT = 150
local function splash_from(g, rb, x, a)
	return x + (math.cos(a) < 0 and -SPLASH_OUT or SPLASH_OUT), g.river or rb.ferry_y + 22
end

-- the oar's swing (game:fire_bellows for Caronte): four strikes, at you or in the air; the oar
-- stretches up to its reach through anything (Sergio, 1 Dec: «ti deve colpire attraverso qualsiasi
-- cosa», like every weapon up close)
function M.swing(g, rb, angle, fury, power)
	rb.facing = math.cos(angle) < 0 and -1 or 1
	local o = C.FERRY.oar
	local reach = rb.ferry == 1 and o.reach or o.ashore
	local cx, cy = shoulder(g, rb)
	rb.oar = { a = angle, t = 0, reach = reach, len = reach, fury = fury and 1 or 0,
		power = math.max(0.1, math.min(1, power or 1)) }
	-- nobody in the oar's way: it will slap the water (the splashes), where battle/ferry.lua
	-- brings it down
	local water
	if not fury and rb.ferry == 1 then
		local x1, y1 = cx + math.cos(angle) * rb.oar.len, cy + math.sin(angle) * rb.oar.len
		local free = true
		for _, e in ipairs(g.robots) do
			if e.team ~= rb.team and not e.dead and not e.gone and g.seg_hits(e, cx, cy, x1, y1, o.pad) then free = false end
		end
		if free then
			local sx, sy = splash_from(g, rb, rb.x, angle)
			water = math.atan2(sy - cy, sx - cx)
		end
	end
	g:emit({ type = "oar", robot = rb.id, angle = angle, reach = rb.oar.len, fury = fury or nil, water = water })
end

local function strike(g, rb, last)
	local s, f = C.FERRY.oar, rb.oar
	local fury = f.fury == 1
	local cx, cy = shoulder(g, rb)
	local ux, uy = math.cos(f.a), math.sin(f.a)
	local x1, y1 = cx + ux * f.len, cy + uy * f.len
	local hit = false
	g:emit({ type = "oar_strike", robot = rb.id, n = f.n, x = x1, y = y1 })
	for _, o in ipairs(g.robots) do
		if o ~= rb and not o.dead and not o.gone and o.team ~= rb.team and g.seg_hits(o, cx, cy, x1, y1, s.pad) then
			if last then
				-- the last one shoves: off the deck into the water, if it's the fury
				local push, lift = s.push, s.lift
				local px, py = ux, uy
				if fury then
					push, lift = C.FERRY.fury.push, C.FERRY.fury.lift
					px, py = o.x < rb.ferry_x - BACK and -1 or 1, 0
				end
				local k = g:knock_mul(o, rb)
				o.vx, o.vy = px * push * k, (py * push + lift) * k
				o.hooked = nil
				o.grounded, o.knocked, o.fall_top = false, true, nil
				g:credit(o, rb)
			end
			g:emit({ type = "oar_hit", robot = rb.id, target = o.id, x = o.x, y = o.y + g.HURT_Y })
			g:hurt(o, fury and C.FERRY.fury.damage or s.damage, rb)
			hit = true
		end
	end
	-- nobody there: the oar slaps the water beside the boat and throws a splash along the aim
	-- (Sergio, 1 Dec), as fast as the swing's power; it flies like the Lanciarune's missile
	if not hit and not fury and rb.ferry == 1 then
		rb.splash = rb.splash or {}
		local v = g.MISSILE_SPEED * f.power
		local sx, sy = splash_from(g, rb, rb.x, f.a)
		rb.splash[#rb.splash + 1] = { x = sx, y = sy, vx = ux * v, vy = uy * v, t = 0 }
		g:emit({ type = "oar_splash", robot = rb.id, x = sx, y = sy })
	end
end

-- the splashes in flight: they hurt the first enemy they touch, the terrain stops them
local function update_splash(g, rb)
	local w, list = C.FERRY.splash, rb.splash
	local i = 1
	while i <= #list do
		local p = list[i]
		p.t = p.t + 1
		p.vy = p.vy - g.gravity * g.MISSILE_GRAVITY * g.DT
		local x0, y0 = p.x, p.y
		p.x, p.y = p.x + p.vx * g.DT, p.y + p.vy * g.DT
		local over = p.t > w.life or g:terrain_between(x0, y0, p.x, p.y) or p.y < -50 or p.x < -300
			or p.x > g.WORLD_W + 300
		if not over then
			for _, o in ipairs(g.robots) do
				if o ~= rb and not o.dead and not o.gone and o.team ~= rb.team and g.seg_hits(o, x0, y0, p.x, p.y, w.pad) then
					local k = g:knock_mul(o, rb)
					local d = p.vx < 0 and -1 or 1
					o.vx, o.vy = o.vx + d * w.push * k, o.vy + w.lift * k
					o.grounded, o.knocked, o.fall_top = false, true, nil
					g:credit(o, rb)
					g:emit({ type = "oar_hit", robot = rb.id, target = o.id, x = p.x, y = p.y, splash = true })
					g:hurt(o, w.damage, rb)
					over = true
					break
				end
			end
		end
		if over then
			g:emit({ type = "splash_end", robot = rb.id, x = p.x, y = p.y })
			table.remove(list, i)
		else
			i = i + 1
		end
	end
	if #list == 0 then rb.splash = nil end
end

-- every tick, for every robot swinging the oar: the strikes at their ticks, then it's over
function M.update_oar(g, rb)
	local f, s = rb.oar, C.FERRY.oar
	f.t = f.t + 1
	local k = f.t - s.first
	if k >= 0 and k % s.every == 0 and k / s.every < s.strikes then
		f.n = k / s.every + 1
		strike(g, rb, f.n == s.strikes)
	end
	-- over when the last splash has landed too (the turn waits for it)
	if f.t >= s.first + s.every * (s.strikes - 1) + s.after and not rb.splash then rb.oar = nil end
end

-- the enemies standing on the deck
local function boarders(g, rb)
	local list
	for _, o in ipairs(g.robots) do
		if o.team ~= rb.team and not o.dead and not o.gone and M.on_deck(g, o) then
			list = list or {}
			list[#list + 1] = o
		end
	end
	return list
end

-- is an enemy within d of Caronte?
local function near(g, rb, d)
	for _, o in ipairs(g.robots) do
		if o.team ~= rb.team and not o.dead and not o.gone then
			local dx, dy = o.x - rb.x, o.y - rb.y
			if dx * dx + dy * dy <= d * d then return true end
		end
	end
	return false
end

-- the map has just turned (sim/hazards.lua, flip): upside down, Caronte is ashore (the boat went
-- with the sea); upright again it is on the boat
function M.flipped(g, hz)
	for _, rb in ipairs(g.robots) do
		if rb.ferry == 1 and hz.flip == 1 and not rb.dead then
			rb.ferry, rb.ashore, rb.oar, rb.splash, rb.reach = 0, 0, nil, nil, nil
			rb.grounded = false
			g:emit({ type = "ferry_fall", robot = rb.id })
		elseif rb.ferry == 0 and hz.flip == 0 and not rb.dead then
			rb.ferry, rb.ashore, rb.lever_when, rb.oar, rb.splash, rb.reach = 1, 0, nil, nil, nil, nil
			place(rb)
			g:emit({ type = "ferry_board", robot = rb.id, x = rb.x, y = rb.y })
		end
	end
end

-- game:start_turn, at Caronte's turn: on the boat, the fury at whoever stands on it; ashore, its
-- second turn decides when to pull the lever (first, or after hitting someone already near)
function M.turn(g, rb)
	rb.lever_when = nil
	if rb.ferry == 1 then
		local on = boarders(g, rb)
		if on then
			local o = on[1]
			local cx, cy = shoulder(g, rb)
			M.swing(g, rb, math.atan2(o.y + g.HURT_Y - cy, o.x - cx), true)
		end
		return
	end
	rb.ashore = (rb.ashore or 0) + 1
	if rb.ashore >= 2 then
		rb.lever_when = near(g, rb, C.FERRY.oar.ashore + C.FERRY.near) and "after" or "first"
	end
end

-- every tick (game:advance): the swings, and ashore, on its turn, the lever when it has decided to
function M.tick(g)
	local hz = g.hz
	for _, rb in ipairs(g.robots) do
		if rb.splash then update_splash(g, rb) end
		if rb.oar then M.update_oar(g, rb) end
		-- the oar going out to the lever (Sergio, 1 Dec: «deve esserci un momento dedicato
		-- all'allungo»): it pulls it when it gets there, if it is still there to pull
		if rb.reach then
			rb.reach = rb.reach + 1
			if rb.dead or not hz or hz.flip ~= 1 then
				rb.reach = nil
			elseif rb.reach >= C.FERRY.reach then
				rb.reach = nil
				if hz.pull == 0 and hz.freeze == 0 and hz.cool == 0 and not hz.probe then hz.pull = rb.id end
			end
		end
	end
	local rb = g.robots[g.current]
	if not rb or rb.ferry ~= 0 or rb.dead or g.phase ~= "aim" or rb.reach or not rb.lever_when then return end
	if not hz or hz.flip ~= 1 or hz.probe then return end
	local now = rb.lever_when == "first" or (g.used.secondary and not rb.oar) or g.timer < C.FERRY.late + C.FERRY.reach
	if now and hz.pull == 0 and hz.freeze == 0 and hz.cool == 0 then
		rb.lever_when, rb.reach = nil, 0
		-- it stretches the oar to the lever's knob, from wherever it is (battle/ferry.lua)
		-- sim.hazards requires this module: taken from the loaded ones (bob refuses a circular require)
		local kx, ky = package.loaded["sim.hazards"].lever_knob(g, hz)
		rb.facing = kx < rb.x and -1 or 1
		g:emit({ type = "oar_lever", robot = rb.id, x = kx, y = ky })
	end
end

-- game:respawn: with the map upright it comes back on the boat, else ashore where it respawned
function M.respawn(g, rb)
	if not rb.ferry then return end
	rb.ashore, rb.lever_when, rb.oar, rb.splash, rb.reach = 0, nil, nil, nil, nil
	if g.hz and g.hz.flip == 1 then
		rb.ferry = 0
	else
		rb.ferry = 1
		place(rb)
	end
end

-- Caronte on its boat, its own brain (sim/bot.lua asks it while it is on the boat): it sails to
-- where the oar reaches the nearest enemy and strikes; if it can't get there, it strikes as far
-- as it reaches, towards them. b: the bot's table (its own fields ferry_*)
local function aim_from(g, rb, x, o)
	local cx, cy = x, rb.ferry_y + (rb.body_top or g.BODY_TOP) * 1.1
	local tx, ty = o.x, o.y + g.HURT_Y
	local dx, dy = tx - cx, ty - cy
	return math.sqrt(dx * dx + dy * dy), math.atan2(dy, dx), cx, cy, tx, ty
end

-- the oar's angle and power for a splash from x that lands on o (nil: none clear), as a player
-- aims the Lanciarune: the splash leaves the water beside the boat and flies like the missile; for
-- each power from the strongest, the low arc first, then the high one
local POWERS = { 1, 0.9, 0.8, 0.7, 0.6, 0.5, 0.4 }
local function lob(g, rb, x, o)
	local w = C.FERRY.splash
	local gr = g.gravity * g.MISSILE_GRAVITY
	local tx, ty = o.x, o.y + g.HURT_Y
	local sx, sy = splash_from(g, rb, x, tx < x and math.pi or 0)
	local dx, dy = math.abs(tx - sx), ty - sy
	if dx < 1 then return nil end
	for _, power in ipairs(POWERS) do
		local v = g.MISSILE_SPEED * power
		local disc = v * v * v * v - gr * (gr * dx * dx + 2 * dy * v * v)
		if disc >= 0 then
			for arc = -1, 1, 2 do
				local a = math.atan((v * v + arc * math.sqrt(disc)) / (gr * dx))
				if tx < sx then a = math.pi - a end
				-- fly it as the match does (update_splash): does it touch o before anything else?
				local px, py = sx, sy
				local vx, vy = math.cos(a) * v, math.sin(a) * v
				for _ = 1, w.life do
					vy = vy - gr * g.DT
					local nx, ny = px + vx * g.DT, py + vy * g.DT
					if g.seg_hits(o, px, py, nx, ny, w.pad) then return a, power end
					if g:terrain_between(px, py, nx, ny) or ny < -50 then break end
					px, py = nx, ny
				end
			end
		end
	end
	return nil
end

-- where to strike from: the nearest place where the oar reaches, else where a splash lands, else
-- where it gets closest
local function plan(g, rb)
	local reach = C.FERRY.oar.reach - C.FERRY.margin
	local best, bx, bd
	for _, o in ipairs(g.robots) do
		if o.team ~= rb.team and not o.dead and not o.gone then
			local x = rb.ferry_min
			while x <= rb.ferry_max do
				local d = aim_from(g, rb, x, o)
				local far = math.abs(x - rb.ferry_x)
				local cost
				if d <= reach then
					cost = far
				elseif (x - rb.ferry_min) % 24 == 0 and (not bd or C.FERRY.lob + far < bd) and lob(g, rb, x, o) then
					cost = C.FERRY.lob + far
				else
					cost = 100000 + 3 * d + far
				end
				if not bd or cost < bd then best, bx, bd = o, x, cost end
				x = x + 6
			end
		end
	end
	return best, bx
end

-- is the world still settling? Time frozen by the lever, or an enemy still in the air (after a
-- flip everyone hangs where they were, then falls: Sergio, 2 Dec 2026, it aimed where you had
-- been). Caronte looks where they are once they land, as a player would wait for them
local function settling(g, rb)
	local hz = g.hz
	if hz and (hz.freeze > 0 or hz.pull ~= 0) then return true end
	for _, o in ipairs(g.robots) do
		if o.team ~= rb.team and not o.dead and not o.gone and not o.grounded then return true end
	end
	return false
end

function M.keys(g, rb, b)
	if g.current ~= rb.id or g.phase ~= "aim" or rb.dead or rb.oar or g.used.secondary then return IDLE end
	if b.ferry_turn ~= g.turn_no then b.ferry_turn, b.ferry_t, b.ferry_to, b.ferry_wait = g.turn_no, 0, nil, 0 end
	-- while they fall it doesn't look yet (at most C.FERRY.wait ticks, and never past the late moment)
	if b.ferry_wait < C.FERRY.wait and g.timer >= C.FERRY.late and settling(g, rb) then
		b.ferry_wait, b.ferry_t, b.ferry_to = b.ferry_wait + 1, 0, nil
		return IDLE
	end
	b.ferry_t = b.ferry_t + 1
	-- a moment to look around
	if b.ferry_t < C.FERRY.look then return IDLE end
	-- where to go: thought again every so often (the enemy moves only on its own turn, the
	-- deck's passengers with the boat)
	if not b.ferry_to or b.ferry_t % C.FERRY.rethink == 0 then
		local o, x = plan(g, rb)
		b.ferry_to, b.ferry_x = o and o.id, x
	end
	local o, x = b.ferry_to and g.robots[b.ferry_to], b.ferry_x
	if not o or o.dead then
		b.ferry_to = nil
		return IDLE
	end
	if math.abs(x - rb.ferry_x) < 3 or b.ferry_t > C.FERRY.sail_max or g.timer < C.FERRY.late then
		local d, a = aim_from(g, rb, rb.ferry_x, o)
		local power = 1
		-- out of reach: the splash's shot, if there is one
		if d > C.FERRY.oar.reach - C.FERRY.margin then
			local la, lp = lob(g, rb, rb.ferry_x, o)
			if la then a, power = la, lp end
		end
		return { fire = { weapon = rb.secondary, angle = a, power = power } }
	end
	return x < rb.ferry_x and { left = true } or { right = true }
end

return M
