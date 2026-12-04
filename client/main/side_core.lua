-- The bots think on another core (client/pensiero, sim/second_core.lua): a twin
-- of the match plays there, and in the bots' turns it sends their keys here.
-- For the matches against the bots played on the device (ALLENAMENTO: Sergio, 4 Dec
-- 2026, "lo voglio fare per i bot di oggi"); the campaign's missions (they touch the
-- match and the bots from outside) and the replays keep thinking here.
-- Without the extension (browser, simulator) nothing changes: the bots think here.
--
--   side_core.begin(r, bots, simulate)  -- a match against the bots starts: start, and in the builds with the log the measure
--   side_core.tick(g, bots)    -- before every step of that match (whose turn the frame belongs to, for the measure)
--   side_core.measured(g)      -- that match is over: its MISURA lines go to the log
--   side_core.finish(g)        -- that match is left (measured and stop)
--   side_core.start(r, bots)   -- after replay.match: true if the bots now think over there
--   side_core.ready(g)         -- false: the bot's keys for the next tick aren't here yet (don't step)
--   side_core.person(g, keys)  -- before g:step(keys) in a person's turn: the keys go over there too
--   side_core.played(g)        -- after g:step: checks now and then that it is the same match
--   side_core.aim(i)           -- where bot i aims while it thinks over there (to show it), or nil
--   side_core.stop()           -- the match is over or left

local replay = require "sim.replay"
local second = require "sim.second_core"
local frames = require "ui.frames"

local M = {}

-- Every module of client/sim (the twin needs them all; tests/bot_test.lua
-- checks this list against the folder): game.project's custom_resources has /sim
M.MODULES = { "awards", "body", "bot", "campaign", "config", "draft", "ferry", "forge", "game", "gear", "hazards", "judge",
	"levels", "loadout", "mapdata", "maps", "master", "melee", "milestones", "missions", "netkeys", "orders",
	"profile", "progress", "replay", "rete", "rng", "rules", "second_core", "skills", "tally", "terrain", "wallet" }

-- waiting more than this for a bot's keys means the other core is gone: the bots think here again
local GIVE_UP_MS = 3000

local started -- nil: not tried yet; false: no extension or it didn't start
local s       -- this match: { bots, keys and aims = {[tick] = ...}, theirs and mine = {[tick] = fingerprint}, waited,
              --   aim = { robot, angle }, frames = how many frames the match waited for the other core }

local function boot()
	if started ~= nil then return started end
	started = false
	if not pensiero then return false end
	local src = {}
	for _, n in ipairs(M.MODULES) do
		local text = sys.load_resource("/sim/" .. n .. ".lua")
		if not text then return false end
		src["sim." .. n] = text
	end
	started = pensiero.avvia(src, "sim.second_core") and true or false
	return started
end

-- the bots of this match think here again (the twin went wrong or quiet)
local function here()
	if not s then return end
	for _, b in pairs(s.bots) do b.script = nil end
	print("[pensiero] i bot tornano a pensare qui")
	s = nil
	pensiero.manda("X")
end

-- the fingerprints of tick t from both sides: different, the twin went wrong
local function compare(t)
	local a, b = s.theirs[t], s.mine[t]
	if a and b then
		s.theirs[t], s.mine[t] = nil, nil
		if a ~= b then
			print("[pensiero] la partita dell'altro core è diversa al tick " .. t)
			here()
		end
	end
end

-- reads what the other core has sent; wait (ms): how long to wait for one message
local function drain(wait)
	local m = wait and pensiero.attendi(wait) or pensiero.ricevi()
	while m do
		local kind = m:sub(1, 1)
		if kind == "B" then
			local t, k, a = m:match("^B(%d+) ([^;]*);?(.*)$")
			t = tonumber(t)
			s.keys[t] = second.decode(k)
			s.aims[t] = tonumber(a)
		elseif kind == "F" then
			local t, h = m:match("^F(%d+) (.*)$")
			t = tonumber(t)
			s.theirs[t] = h
			compare(t)
			if not s then return end
		end
		m = pensiero.ricevi()
	end
end

function M.start(r, bots)
	M.stop()
	if not next(bots) or not boot() then return false end
	s = { bots = bots, keys = {}, aims = {}, theirs = {}, mine = {}, frames = 0 }
	pensiero.manda("S" .. replay.encode(r))
	for i, b in pairs(bots) do
		b.script = function(g)
			local t = g.tick + 1
			if not s.keys[t] then
				-- only who steps without asking ready (a replay played at once) waits here
				drain(GIVE_UP_MS)
				if not s.keys[t] then
					here()
					return {}
				end
			end
			local k = s.keys[t]
			s.aim = s.aims[t] and { i, s.aims[t] } or nil
			s.keys[t], s.aims[t] = nil, nil
			return k
		end
	end
	return true
end

function M.ready(g)
	if not s or not s.bots[g.current] then return true end
	if s.keys[g.tick + 1] then return true end
	drain()
	if not s then return true end
	if s.keys[g.tick + 1] then
		s.waited = nil
		return true
	end
	-- not yet: this frame the match waits (it slows a moment, it doesn't stutter)
	s.frames = s.frames + 1
	s.waited = s.waited or socket.gettime()
	if socket.gettime() - s.waited > GIVE_UP_MS / 1000 then
		here()
		return true
	end
	return false
end

function M.person(g, keys)
	if s and not s.bots[g.current] then pensiero.manda("K" .. (g.tick + 1) .. " " .. second.encode(keys)) end
end

function M.played(g)
	if not s or g.tick % replay.EVERY ~= 0 then return end
	-- the same match over there? (the twin's fingerprint may come before or after)
	s.mine[g.tick] = tostring(g:fingerprint())
	compare(g.tick)
end

function M.aim(i)
	local a = s and s.aim
	return a and a[1] == i and a[2] or nil
end

-- In the builds with the log (APK "CON I LOG", the editor) one match yes and one no, each
-- measured (ui/frames.lua MISURA lines; tools/prestazioni/telefono.py reads them), to compare
-- the two on the same device in the same session (docs/prestazioni.md, "Bot su un altro core").
local measure -- nil: not asked yet
local turn = false
local m -- the measured match: { t, bot_ticks }

function M.begin(r, bots, simulate)
	if not next(bots) then return end
	if measure == nil then measure = not simulate and sys.get_engine_info and sys.get_engine_info().is_debug or false end
	local there = true
	if measure then
		turn = not turn
		there = turn
	end
	there = there and M.start(r, bots)
	if measure then
		frames.misura = true
		frames.match_start(there and "altro" or "qui")
		m = { t = socket.gettime(), bot_ticks = 0 }
	end
end

function M.tick(g, bots)
	if not m then return end
	local theirs = bots[g.current] ~= nil
	frames.turn = theirs and "bot" or "io"
	if theirs then m.bot_ticks = m.bot_ticks + 1 end
end

function M.measured(g)
	if not m then return end
	frames.match_end(string.format("tick=%d secondi=%.1f tick_bot=%d attese=%d",
		g and g.tick or 0, socket.gettime() - m.t, m.bot_ticks, s and s.frames or 0))
	m = nil
end

function M.finish(g)
	M.measured(g)
	M.stop()
end

function M.stop()
	if s then
		s = nil
		pensiero.manda("X")
	end
end

return M
