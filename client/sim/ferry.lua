-- Caronte's ferry (the Limbo's keeper, Sergio 30 Nov 2026: «La barca si ribalta»,
-- docs/campagna_gironi.md): a robot that doesn't walk. It stands on its boat in the middle of the
-- river, nothing moves it from there, and every round the boat sinks one step. When the lever
-- turns the map upside down it falls off: until its next turn is over it lies ashore, dazed (it
-- skips that turn), takes double damage and can be pushed like anyone. At the turn after it
-- rights the world again (it pulls the lever from wherever it is) and is back on the boat.
--
-- Everything is on the robot, as plain numbers (the bot's copies of the match clone them):
--   rb.ferry      1 on the boat, 0 ashore (nil: not a ferryman)
--   rb.ferry_x, rb.ferry_y   where its feet are on the boat, with the map upright
--   rb.ferry_low, rb.ferry_step   how low the boat sinks and how much a round
--   rb.dazed      turns still to skip; rb.dazed_now: it is skipping this one
-- opts.ferry of game.new: { robot = 2, x = , y = , low = , step = }

local C = require "sim.config"

local M = {}

local function place(rb)
	rb.x, rb.y, rb.vx, rb.vy = rb.ferry_x, rb.ferry_y, 0, 0
	rb.grounded, rb.knocked, rb.rising, rb.fall_top = true, false, false, nil
	rb.whip, rb.recoil, rb.hooked, rb.hook_shot, rb.sprung, rb.trapped = nil, nil, nil, nil, nil, nil
end

function M.setup(g, o)
	local rb = g.robots[o.robot]
	-- the boss: hit where its drawing is, twice the apprentice (sim/body.lua; the walking
	-- capsule stays everyone's)
	g.own_hit(rb, "caronte")
	rb.ferry, rb.ferry_x, rb.ferry_y, rb.ferry_low, rb.ferry_step = 1, o.x, o.y, o.low or o.y, o.step or 0
	rb.dazed = 0
	place(rb)
end

-- game:update_robot, first thing: on the boat nothing moves it. true: nothing else to do
function M.hold(rb, input)
	if rb.ferry ~= 1 then return false end
	place(rb)
	local dir = (input.right and 1 or 0) - (input.left and 1 or 0)
	if dir ~= 0 then rb.facing = dir end
	return true
end

-- the map has just turned (sim/hazards.lua, flip): upside down, whoever is on a boat falls off
function M.flipped(g, hz)
	for _, rb in ipairs(g.robots) do
		if rb.ferry == 1 and hz.flip == 1 and not rb.dead then
			rb.ferry, rb.dazed = 0, C.FERRY.dazed
			rb.grounded = false
			g:emit({ type = "ferry_fall", robot = rb.id })
		elseif rb.ferry == 0 and hz.flip == 0 and rb.ferry_back and not rb.dead then
			rb.ferry, rb.ferry_back, rb.dazed = 1, nil, 0
			place(rb)
			g:emit({ type = "ferry_board", robot = rb.id, x = rb.x, y = rb.y })
		end
	end
end

-- game:start_turn: the dazed one skips its turn (a short one, nothing to do in it)
function M.turn(g, rb)
	rb.dazed_now = nil
	if rb.ferry ~= 0 or (rb.dazed or 0) <= 0 then return end
	rb.dazed, rb.dazed_now = rb.dazed - 1, true
	g.timer = C.FERRY.dazed_ticks
	g.used.primary, g.used.secondary, g.used.tool = true, true, true
	g:emit({ type = "ferry_dazed", robot = rb.id })
end

-- every tick (game:advance): ashore and no longer dazed, on its own turn it goes back. With the
-- map upside down it pulls the lever first, as soon as the lever can be pulled
function M.tick(g)
	local rb = g.robots[g.current]
	if not rb or rb.ferry ~= 0 or rb.dead or rb.dazed_now or g.phase ~= "aim" then return end
	local hz = g.hz
	if hz and hz.flip == 1 then
		if hz.probe then return end
		if hz.pull == 0 and hz.freeze == 0 and hz.cool == 0 then
			rb.ferry_back = true
			hz.pull = rb.id
		end
		return
	end
	rb.ferry, rb.dazed = 1, 0
	place(rb)
	g:emit({ type = "ferry_board", robot = rb.id, x = rb.x, y = rb.y })
end

-- game:end_turn, at the end of a round: the boat a step lower
function M.round_end(g)
	for _, rb in ipairs(g.robots) do
		if rb.ferry and rb.ferry_y > rb.ferry_low then
			rb.ferry_y = math.max(rb.ferry_low, rb.ferry_y - rb.ferry_step)
			g:emit({ type = "ferry_sink", robot = rb.id, y = rb.ferry_y })
		end
	end
end

-- game:respawn: with the map upright it comes back on the boat, else ashore where it respawned
function M.respawn(g, rb)
	if not rb.ferry then return end
	rb.dazed, rb.dazed_now, rb.ferry_back = 0, nil, nil
	if g.hz and g.hz.flip == 1 then
		rb.ferry = 0
	else
		rb.ferry = 1
		place(rb)
	end
end

return M
