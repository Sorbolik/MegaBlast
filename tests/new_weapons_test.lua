-- Tests of the six new weapons (config.BOOMERANG, TAR, DRILL, VORTEX, CANNON, PETARD).
--   luajit tests/new_weapons_test.lua
package.path = "client/?.lua;" .. package.path

local game = require "sim.game"
local config = require "sim.config"

local failures = 0
local function check(cond, msg)
	if cond then print("ok   " .. msg) else print("FAIL " .. msg) failures = failures + 1 end
end
local function run(g, ticks, input) for _ = 1, ticks do g:step(input) end end
local function place(rb, x, y) rb.x, rb.y, rb.vx, rb.vy, rb.grounded, rb.knocked = x, y, 0, 0, false, false end

-- A flat floor with a lot of sky: a at x = ax, b at x = bx, ammo for the weapon
local function arena(weapon, ax, bx, setup)
	local opts = {}
	if game.SECONDARY[weapon] then opts.secondary = weapon end
	local q = game.new(42, "pavimento", opts)
	run(q, 60)
	local a, b = q.robots[q.current], q.robots[q.current == 1 and 2 or 1]
	q.terrain:rect(100, 100, 1400, 400, 0)
	q.terrain:rect(100, 80, 1400, 20, 1)
	if setup then setup(q) end
	place(a, ax, 100)
	place(b, bx, 100)
	if not game.SECONDARY[weapon] and not game.FREE_WEAPONS[weapon] then a.ammo[weapon] = 2 end
	run(q, 20)
	return q, a, b
end
local function fire(q, weapon, angle, power)
	q:step({ fire = { angle = angle, power = power or 1, weapon = weapon } })
end
local function settle(q, ticks)
	for _ = 1, ticks or 600 do
		q:step()
		if q.phase ~= "aim" and not q.projectile then break end
	end
end

-- Every new weapon is known, with ammo and a category
for _, w in ipairs({ "boomerang", "tar", "drill" }) do
	check(game.WEAPONS[w] and not game.SECONDARY[w] and config.CRATE_CONTENTS and true, w .. " is a primary")
end
for _, w in ipairs({ "vortex", "cannon", "petard" }) do
	check(game.WEAPONS[w] and game.SECONDARY[w], w .. " is a secondary")
	local q = game.new(1, "pavimento", { secondary = w })
	q.robots[1].ammo[w] = 1
	check(q:can_use(w) or q.current ~= 1, w .. " can be used with shots")
end

-- Falcetto: 18 on the way out, 18 and cracked armour on the way back
do
	-- the target stands beyond the turning point's reach but within the way back
	local q, a, b = arena("boomerang", 600, 600 + config.BOOMERANG.range - 20)
	local hp = b.hp
	fire(q, "boomerang", 0)
	local out, back = 0, 0
	for _ = 1, 400 do
		q:step()
		for _, e in ipairs(q:pop_events()) do
			if e.type == "boomerang_hit" then if e.back then back = back + 1 else out = out + 1 end end
		end
		if not q.projectile then break end
	end
	check(out == 1 and back == 1 and hp - b.hp == 2 * config.BOOMERANG.damage, "the Falcetto hits going out and coming back")
	check(b.status.cracked ~= nil, "the return hit cracks the armour")
	check(q.projectile == nil, "the Falcetto ends when it gets back")
end

-- Pozza di Pece: pool, burn, lasts two turns, one per team
do
	local q, a, b = arena("tar", 600, 800)
	local before = #q.pools
	fire(q, "tar", 0.5, 0.5)
	settle(q, 300)
	check(#q.pools == before + 1, "the flask leaves a pool")
	local pool = q.pools[#q.pools]
	place(b, pool.x, pool.y)
	run(q, 5)
	check(b.status.burn ~= nil, "whoever stands in the pool burns")
	local n = pool.turns
	q:age_pools()
	check(pool.turns == n - 1, "the pool loses a turn")
	for _ = 2, config.TAR.turns do q:age_pools() end
	check(#q.pools == before, "after config.TAR.turns turns the pool is gone")
end

-- Pozza di Pece: the fire hits whoever it reaches with the whole hit, not only whoever
-- the flask touches; the flask never breaks by itself in the air
do
	local q, a, b = arena("tar", 600, 800)
	local hp = b.hp
	-- the flask breaks on the ground 40 px from b: b is in the fire, not touched
	q:break_tar({ x = b.x - 40, y = 101, owner = a.id })
	check(hp - b.hp == config.TAR.damage and b.status.burn, "the fire alone gives the whole hit and the burn")
	check(a.hp == a.max_hp, "the thrower isn't hurt by its own fire")
	-- a long lob straight up: it flies more than the old 4 s fuse and still breaks only on landing
	local q2, a2 = arena("tar", 600, 1200)
	q2.terrain:rect(100, 100, 1400, 2000, 0)
	q2:step({ fire = { angle = math.rad(89), power = 1, weapon = "tar" } })
	local broke, air
	for t = 1, 1200 do
		q2:step()
		for _, e in ipairs(q2:pop_events()) do
			if e.type == "tar_break" then broke = t; air = q2.terrain:ground_below(e.x, e.y + 1) and e.y - q2.terrain:ground_below(e.x, e.y + 1) end
		end
		if broke then break end
	end
	check(broke and broke > 4 * 60, "the flask flies on past four seconds")
	check(broke and air and air < 12, "and breaks only touching the ground")
end

-- Trapano: bores a tunnel through a wall and blows up on the other side
do
	local q, a, b = arena("drill", 400, 900, function(q2) q2.terrain:rect(600, 100, 60, 120, 1) end)
	place(b, 700, 100)
	local solid_before = q.terrain:solid(630, 115)
	fire(q, "drill", 0.02, 1)
	local carved = 0
	for _ = 1, 600 do
		q:step()
		for _, e in ipairs(q:pop_events()) do if e.type == "carve" then carved = carved + 1 end end
		if not q.projectile then break end
	end
	check(solid_before and carved > 5 and not q.terrain:solid(630, 115), "the Trapano digs a tunnel through the wall")
	check(q.projectile == nil, "the Trapano's shot ends")
end

-- Trapano: out of the wall it keeps flying and hits who is behind it, up to config.DRILL.after
do
	local function behind(dx)
		local q, a, b = arena("drill", 400, 900, function(q2) q2.terrain:rect(600, 100, 60, 120, 1) end)
		place(b, 660 + dx, 100)
		local hp, out = b.hp, false
		fire(q, "drill", 0.02, 1)
		for _ = 1, 600 do
			q:step()
			for _, e in ipairs(q:pop_events()) do if e.type == "drill_out" then out = true end end
			if not q.projectile then break end
		end
		return hp - b.hp, out
	end
	local dmg, out = behind(100)
	check(out and dmg > 0, "the Trapano out of the wall hits who is 100 px behind it")
	local far = behind(config.DRILL.after + 150)
	check(far == 0, "past config.DRILL.after pixels it hits nobody")
end

-- Voragine: flies like the Lanciarune, digs a big crater, pulls inwards, no status
do
	local q, a, b = arena("vortex", 600, 800)
	local hp = b.hp
	fire(q, "vortex", 0, 1)
	check(q.projectile and q.projectile.kind == "vortex", "the Voragine flies")
	settle(q)
	check(b.hp < hp and hp - b.hp <= config.VORTEX.blast.damage, "it hits the enemy, at most config.VORTEX.blast.damage")
	check(q.used.secondary and next(b.status) == nil, "secondary, no effects")
	-- the crater: much wider than the Lanciarune's
	local q2 = arena("vortex", 300, 1200)
	q2:explode(800, 90, nil, config.VORTEX.blast, "vortex")
	check(not q2.terrain:solid(800 + 90, 90) and not q2.terrain:solid(800 - 90, 90), "the crater is 90 px wide on each side")
	-- the pull: whoever is beside the burst moves towards it
	local q3, a3, b3 = arena("vortex", 300, 880)
	q3:explode(800, 90, a3.id, config.VORTEX.blast, "vortex")
	check(b3.whip and b3.whip.vx < 0, "the Voragine pulls towards the centre")
	-- the whip: from the rim, through the terrain, it flings you past the centre
	local pull = config.VORTEX.blast.pull
	local q4, a4, b4 = arena("vortex", 300, 600, function(q) q.terrain:rect(100, 20, 1400, 80, 1) end)
	q4:explode(800, 100, a4.id, config.VORTEX.blast, "vortex")
	check(b4.whip and math.abs(b4.whip.vx) > pull.min, "faster at the rim than in the middle")
	for _ = 1, 300 do
		q4:step()
		if b4.grounded and not b4.whip then break end
	end
	check(b4.x > 800 + 80, "the whip throws past the centre and the flight goes on (" .. math.floor(b4.x) .. ")")
	-- out of reach nothing moves
	local q5, a5, b5 = arena("vortex", 300, 800 - pull.r - 20)
	q5:explode(800, 100, a5.id, config.VORTEX.blast, "vortex")
	check(not b5.whip and b5.vx == 0, "past pull.r it doesn't pull")
end

-- Cannonata: flies, hits what it crosses, stops on terrain
do
	local q, a, b = arena("cannon", 500, 900)
	local hp = b.hp
	fire(q, "cannon", math.rad(45), 1)
	check(a.cannon ~= nil, "the user flies")
	for _ = 1, 400 do
		q:step()
		if not a.cannon then break end
	end
	check(not a.cannon and a.x > 700, "the flight ends on landing")
	check(hp - b.hp == config.CANNON.damage or b.hp == hp, "damage is the Cannonata's or none")
end
do
	local q, a, b = arena("cannon", 500, 700)
	local hp = b.hp
	fire(q, "cannon", math.rad(15), 0.8)
	for _ = 1, 400 do q:step() if not a.cannon then break end end
	check(hp - b.hp == config.CANNON.damage and b.vx > 0 or b.hp < hp, "the Cannonata hits who it crosses")
end
-- Cannonata: first the fuse (windup), standing still and with nothing else to use, then BOOM
do
	local q, a = arena("cannon", 500, 900)
	local x, y = a.x, a.y
	fire(q, "cannon", math.rad(45), 1)
	local wait = math.floor(config.CANNON.windup * 60 + 0.5)
	local fired
	for i = 1, wait - 1 do
		q:step({ right = true, jump = true })
		for _, e in ipairs(q:pop_events()) do if e.type == "cannon_fire" then fired = i end end
	end
	check(not fired and a.x == x and a.y == y and a.cannon.wait > 0, "during the fuse the user stays in the cannon")
	check(not q:can_use("teleport") and not q:can_use("hook"), "inside the cannon nothing else can be used")
	q:step()
	for _, e in ipairs(q:pop_events()) do if e.type == "cannon_fire" then fired = e end end
	check(fired and a.cannon.wait == 0, "after the windup the cannon fires")
end

-- Petardo: blows up on a robot, pushes, no crater
do
	local q, a, b = arena("petard", 600, 800)
	local carves = 0
	fire(q, "petard", 0.3, 0.45)
	local boom
	for _ = 1, 300 do
		q:step()
		for _, e in ipairs(q:pop_events()) do
			if e.type == "petard_blast" then boom = e end
			if e.type == "explosion" then carves = carves + 1 end
		end
		if not q.projectile then break end
	end
	check(boom ~= nil and carves == 0, "the Petardo blows up without a crater")
end
do
	local q, a, b = arena("petard", 600, 640)
	local hp = b.hp
	fire(q, "petard", 0, 0.1)
	for _ = 1, 200 do q:step() if not q.projectile then break end end
	check(b.hp == hp - config.PETARD.damage or b.hp == hp, "the Petardo does its damage or misses")
end

-- Petardo's push: always upwards, straight up and strongest right under the feet
do
	local pc = config.PETARD
	local vx, vy = game.petard_push(500, 300, 500, 298)
	check(vx == 0 and vy > pc.push, "under the feet: straight up, stronger than push")
	local lx, ly = game.petard_push(500, 300, 470, 300)
	local rx, ry = game.petard_push(500, 300, 530, 300)
	check(lx > 0 and rx < 0 and ly > 0 and ry > 0 and math.abs(lx + rx) < 1e-6, "to the side: up and away from the blast")
	check(ly < vy and ly > lx, "to the side: weaker and still more up than sideways")
	-- above the head it still pushes up, never down
	local hx, hy = game.petard_push(500, 300, 505, 300 + game.HURT_Y + 20)
	check(hx and hy > 0, "a blast above the head pushes up too")
	check(game.petard_push(500, 300, 500 + pc.radius + 1, 300) == nil, "out of reach: nothing")
	-- the further to the side, the more it leans
	local ax, ay = game.petard_push(500, 300, 480, 300)
	local bx, by = game.petard_push(500, 300, 450, 300)
	check(ax / ay < bx / by, "it leans more the further to the side")
end

-- Catena del Patto: bites and chains the enemy hit, then drains it a second at a
-- time in any turn until it has taken config.CHAIN.max, snaps
do
	local cc = config.CHAIN
	local q, a, b = arena("chain", 600, 800)
	local hp = b.hp
	a.hp = a.hp - 60
	local ahp = a.hp
	fire(q, "chain", 0, 1)
	check(hp - b.hp == cc.damage and b.pact and b.pact.by == a.id, "the Catena hits and chains the enemy")
	check(a.hp - ahp == cc.damage, "the bite heals the shooter by what it took")
	check(q.used.secondary and next(b.status) == nil, "secondary, no status effects")
	-- the rest of the shooter's turn: rate a second, given to the shooter
	ahp = a.hp
	local bhp = b.hp
	run(q, 3 * game.TICKS_PER_SECOND)
	check(bhp - b.hp == 3 * cc.rate and a.hp - ahp == 3 * cc.rate, "in the shooter's turn it drains config.CHAIN.rate a second")
	-- the turn passes: it goes on draining
	q.current = a.id
	q:end_turn()
	check(b.pact, "the turn passes, the chain holds")
	run(q, 2 * game.TICKS_PER_SECOND)
	check(bhp - b.hp == 5 * cc.rate, "in the next turn it goes on draining")
	-- until it has taken max, then it lets go
	run(q, math.ceil(cc.max / cc.rate) * game.TICKS_PER_SECOND)
	check(not b.pact and bhp - b.hp == cc.max and a.hp - ahp == cc.max, "it takes config.CHAIN.max at most, then lets go")
	-- too far apart: it snaps
	local q2, a2, b2 = arena("chain", 600, 800)
	fire(q2, "chain", 0, 1)
	b2.x = a2.x + cc.snap + 30
	run(q2, 1)
	check(not b2.pact, "running further than config.CHAIN.snap breaks it")
	-- the chained one hits the shooter: it snaps
	local q3, a3, b3 = arena("chain", 600, 800)
	fire(q3, "chain", 0, 1)
	q3:hurt(a3, 5, b3)
	check(not b3.pact, "hitting the shooter breaks it")
	-- out of range nobody is chained
	local q4, a4, b4 = arena("chain", 300, 300 + cc.range + 60)
	fire(q4, "chain", 0, 1)
	check(not b4.pact and b4.hp == b4.max_hp, "past config.CHAIN.range it hits nobody")
end

if failures > 0 then
	print(failures .. " failures")
	os.exit(1)
end
print("all tests passed")
