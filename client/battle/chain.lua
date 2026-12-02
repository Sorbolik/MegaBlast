-- The Catena del Patto as drawn (sim/game.lua fire_chain, rb.pact): iron links
-- in the "China e ombra" style of battle/impact.lua (an ink node under a colour
-- node with the shade inside: part_anello), stretched with a little sag from the shooter to
-- the chained one. The tighter it is (the closer to config.CHAIN.snap), the less
-- it sags, the more it shakes and the redder it glows. Graphics only.
--
--   local c = chain.new()
--   chain.nodes(c)                              -- the nodes, inks first
--   chain.start(c)                              -- every frame, before the draws
--   chain.draw(c, x0, y0, x1, y1, tension, n, head) -- one chain (tension 0..1, n links,
--                                               -- head: the last link big and hot, the thrown tip)
--   chain.finish(c)                             -- every frame, hides what wasn't drawn
local M = {}

local cos, sin, sqrt, atan2, min, max, rand = math.cos, math.sin, math.sqrt, math.atan2, math.min, math.max, math.random
local DEG = 180 / math.pi

-- at most this many chains at once (one per chained robot), links each; the thrown
-- one (head) is thicker and denser, up to THROWN links
local CHAINS, LINKS, THROWN = 3, 14, 28
M.THROWN = THROWN
local function rgb(r, g, b) return vmath.vector4(r / 255, g / 255, b / 255, 1) end
local INK = rgb(10, 8, 11)
local IRON = rgb(96, 84, 92)
local HOT = rgb(224, 56, 74)

local function node(img)
	local n = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(1, 1, 0))
	gui.set_adjust_mode(n, gui.ADJUST_FIT)
	gui.set_size_mode(n, gui.SIZE_MODE_MANUAL)
	gui.set_texture(n, "battaglia")
	gui.play_flipbook(n, img)
	gui.set_enabled(n, false)
	return n
end

function M.new()
	local c = { links = {}, used = 0, shown = 0, col = vmath.vector4(IRON), pos = vmath.vector3(), size = vmath.vector3(),
		isize = vmath.vector3(), euler = vmath.vector3() }
	for i = 1, CHAINS * LINKS + THROWN do
		local ink = node("part_anello_pieno")
		gui.set_color(ink, INK)
		c.links[i] = { ink = ink, fill = node("part_anello") }
	end
	return c
end

function M.nodes(c)
	local out = {}
	for _, l in ipairs(c.links) do out[#out + 1] = l.ink end
	for _, l in ipairs(c.links) do out[#out + 1] = l.fill end
	return out
end

function M.start(c)
	c.used = 0
end

function M.draw(c, x0, y0, x1, y1, tension, n, head)
	n = n or LINKS
	if c.used + n > #c.links then return end
	tension = max(0, min(1, tension))
	local dx, dy = x1 - x0, y1 - y0
	local d = sqrt(dx * dx + dy * dy)
	local sag = min(22, d * 0.08) * (1 - tension * tension)
	local shake = tension > 0.75 and (tension - 0.75) * 10 or 0
	local glow = tension * tension
	c.col.x = IRON.x + (HOT.x - IRON.x) * glow
	c.col.y = IRON.y + (HOT.y - IRON.y) * glow
	c.col.z = IRON.z + (HOT.z - IRON.z) * glow
	local ang = atan2(dy, dx)
	for k = 1, n do
		local u = (k - 0.5) / n
		local l = c.links[c.used + k]
		-- the curve: a sag in the middle, the links turned along it
		local s = 4 * u * (1 - u)
		local px = x0 + dx * u + (rand() * 2 - 1) * shake
		local py = y0 + dy * u - sag * s + (rand() * 2 - 1) * shake
		local slope = atan2(dy - sag * 4 * (1 - 2 * u), dx)
		-- one link flat, the next edge on (the ring's image is upright: turned a quarter)
		local w, h = k % 2 == 1 and 7.5 or 3.2, 11
		if head then w, h = w * 1.3, h * 1.3 end
		local tip = head and k == n
		if tip then
			-- the thrown tip: a big link, flat, glowing, right at the end
			w, h, px, py = 13, 19, x1, y1
		end
		c.pos.x, c.pos.y = px, py
		c.size.x, c.size.y = w, h
		c.isize.x, c.isize.y = w + 2.6, h + 2.6
		c.euler.z = slope * DEG + 90
		gui.set_position(l.ink, c.pos)
		gui.set_size(l.ink, c.isize)
		gui.set_euler(l.ink, c.euler)
		gui.set_position(l.fill, c.pos)
		gui.set_size(l.fill, c.size)
		gui.set_euler(l.fill, c.euler)
		gui.set_color(l.fill, tip and HOT or c.col)
		gui.set_enabled(l.ink, true)
		gui.set_enabled(l.fill, true)
	end
	c.used = c.used + n
end

function M.finish(c)
	for i = c.used + 1, c.shown do
		local l = c.links[i]
		gui.set_enabled(l.ink, false)
		gui.set_enabled(l.fill, false)
	end
	c.shown = c.used
end

return M
