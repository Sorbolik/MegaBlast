-- The devil: the character of the battle, the home and the podium. It is made
-- of vector-drawn pieces (tools/grafica/diavoletto.py ->
-- battle/devil.lua) animated here in code: no frames, so motion is
-- smooth at any frame rate and the atlas stays light. From the feet to the top
-- of the head it is as tall as the simulation's body (DISEGNO_H); horns and
-- tail stick out.
--
-- Used by the battle (game.gui_script), the home (menu/home.lua) and the podium:
--   local s = scoria.new(color, look)  -- look: the skins worn (battle/skins.lua)
--   local s = scoria.new(color, look, "missile")  -- only that weapon, for portraits
--                                  -- (tags, profile): about thirty fewer nodes
--   scoria.update(s, dt, stato)    -- every frame, no allocation
--   scoria.set_weapon(s, nome) / hit(s, dx) / fire(s, kind) / lunge(s) / die(s)
--   scoria.set_color(s, color)     -- the team changes from one match to the next
-- stato: x, y, facing, grounded, moving, aim (nil if not aiming), turno (it is their turn),
-- paracadute (hanging from the open parachute), vittoria (celebrates on the podium),
-- posa (a clip of battle/characters/<name>/animations.lua played from the start, hands free: Favilla showing a move),
-- the Cannonata (battle/cannon.lua): rannicchia (0..1, curled up to jump into the cannon), scala (the
-- whole devil smaller, into the muzzle), nascosto (inside the cannon), palla (flying: only the head,
-- behind the iron ball, with the ball's centre at x, y + DISEGNO_H / 2; palla_giro: its tilt)
--
-- Pieces: head (with goggles and horns, in four faces), torso, two legs, two
-- arms (a single piece per arm, with the fist), the wing, the tail in segments,
-- the detached little hands and the parachute. Whoever's turn it is (or who
-- aims) holds the weapon: it turns around its pivot (aiming, it points where
-- you aim and the head looks there) and whoever grips it follows it. Aiming
-- (or hitting) the aim wins over everything except defeat: also in the air,
-- running or hit.
--
-- Motion is made of springs (squash and stretch, tilt, hit push, recoil, head,
-- tail) and of poses per state, which are keyframe clips
-- (battle/characters/<name>/animations.lua, made with the editor
-- tools/animazioni/editor.html; sampled by battle/pose.lua) giving the
-- targets to the springs and limbs. The states, in order: defeat (falls
-- backward and fades), hit (white flash, hit face, arms up), parachute
-- (hanging from the straps, legs together swinging), air (the wing flaps, legs
-- tucked going up and forward going down: the sale and scende clips weighted by
-- speed), run (driven by the distance covered, fades into idle), victory (jumps
-- with arms up), idle (breathes; whoever's turn it isn't plays a random skit
-- now and then: naso, sbadiglio, guarda_coda). Every state blinks now and then
-- (the eyelids of battle/eyelids.lua over the open eyes). What depends on the game stays
-- in code: tilt and tail with speed, the parachute swing, the aim. Pushed or
-- dragged without input it doesn't run: it stays idle.
-- The skins (battle/skins.lua, drawn on the stencil: tools/stampino)
-- replace pieces or go on top of them, in the same joints: they move with the
-- same animations. A new head without its own faces makes all of them; a new
-- tail has separate border and color like the base one; the parts with the
-- team color have their own layer.
-- The pivots of all pieces (body, head, arms, little hands, legs, wing, tail)
-- are moved from the animation editor (battle/characters/<name>/pivots.lua): it changes the
-- point the piece turns around, not where it sits at rest.
-- The clips also say which pieces are shown (head, torso, arms, legs, wing,
-- tail, weapon and the detached little hands, free pieces the clips move and
-- turn). With the weapon in hand the clips are the _arma ones (fermo_arma,
-- corsa_arma, aria_arma, sale_arma, scende_arma) and aiming while still the
-- mira clip; a weapon can have its own (fermo_arma_mallet, mira_mallet); if
-- one is missing the _arma one is used, then the one without a weapon. Grip,
-- pivot and shoulder of each weapon come from battle/characters/<name>/grips.lua (also
-- from the editor). The clip with the biggest weight picks who grips the
-- weapon (held_by: an arm, which turns toward the grip, or a little hand,
-- which sits on it; by default the front arm) and the order of the pieces,
-- what is in front of what (layers). Whoever's turn it isn't randomly
-- alternates idle (with the skits) and idle with the weapon in hand.

local game = require "sim.game"
local audio = require "ui.audio"
local D = require "battle.devil"
local FROM = require("battle.weapons").weapons
local FROM_PIECES = require("battle.weapons").pieces
-- the ball sits this much of the head lower than the head's drawing (horns on top): on the face
local BALL_DOWN = 0.23
-- curled up to jump into the cannon (the pose, in the editor's channels)
local CURLED = { schiaccia = 0.7, corpo = -0.5, braccio_a = 1.2, braccio_d = 1.2, gamba_a = 1.0, gamba_d = 0.8,
	alza_a = 15, alza_d = 15, testa = -0.3, coda = 1.2 }
-- where the hook sits on the grapple launcher (HOOK_TIP of tools/grafica/armi.py)
local HOOK_TIP = 15.2
local pose = require "battle.pose"
local CHARACTERS = require "battle.characters"
local SKINS = require "battle.skins"
local FLAME = require "battle.flame"
local CLOTH = require "battle.cloth"
local LIGHTS = require "battle.lights"
local EYELIDS = require "battle.eyelids"
local OUTLINES = require "battle.outlines"
-- the cape drawings loaded (the battle gui lives as long as the game)
local made_capes = {}

local M = {}

-- everyone's character (the skins worn), until the armory picks it
M.PERSONAGGIO = { "apprendista_nuovo", "corna_apprendista" }

-- The skins of each family's pieces, by slot (sim/gear.lua): only the families
-- already drawn, the others leave everyone's character as it is. From
-- FORGED_TIER (gold, level 20: Sergio, 14 Nov) a piece shows its forged form.
M.FAMILY_SKINS = {
	vuoto = { mask = "cappuccio_vuoto", chest = "corazza_vuoto", legs = "stivali_vuoto", cloak = "mantello_vuoto", gloves = "guanti_vuoto" },
	fabbro = { mask = "cuffia_fabbro", chest = "grembiule_fabbro", legs = "stivali_fabbro", cloak = "mantello_fabbro", gloves = "guanti_fabbro" },
	corvo = { mask = "maschera_corvo", chest = "corazza_corvo", legs = "stivali_corvo", cloak = "mantello_corvo", gloves = "guanti_corvo" },
	fornace = { mask = "elmo_fornace", chest = "corazza_fornace", legs = "stivali_fornace", cloak = "mantello_fornace", gloves = "guanti_fornace" },
	leviatano = { mask = "elmo_leviatano", chest = "corazza_leviatano", legs = "stivali_leviatano", cloak = "mantello_leviatano", gloves = "guanti_leviatano" },
}
M.FORGED_TIER = 3
local WEAR_ORDER = { "mask", "chest", "gloves", "legs", "cloak" }

-- The look of whoever wears gear ({ mask = family id, ... }) with those tiers
-- ({ mask = 1..4, ... }, sim/wallet.lua)
function M.look_of(gear, tiers)
	local look = { M.PERSONAGGIO[1], M.PERSONAGGIO[2] }
	for _, slot in ipairs(WEAR_ORDER) do
		local skins = gear and M.FAMILY_SKINS[gear[slot] or ""]
		local name = skins and skins[slot]
		if name then
			if ((tiers or {})[slot] or 1) >= M.FORGED_TIER then name = name .. "_forgiato" end
			look[#look + 1] = name
		end
	end
	return look
end

-- The look of the one playing on this phone (the active loadout's pieces): the
-- menus' figures and their devils in the offline battles. main/game sets it.
M.player = M.PERSONAGGIO
function M.set_player(look)
	local changed = table.concat(look, ",") ~= table.concat(M.player, ",")
	M.player = look
	return changed
end

local P, PT = D.pieces, D.points

local IDLE = { 0, 0 }
-- the tail: the root moves with the pivot, the segments the opposite way
-- (turned like the first segment at rest, so with the tail at rest they stay put)
local function tail_pivot(s, r1)
	local d = s.rig.shift("coda")
	local c, sn = math.cos(r1), math.sin(r1)
	return d, { -(d[1] * c + d[2] * sn), -(-d[1] * sn + d[2] * c) }
end

local sin, cos, min, max, abs, pi, sqrt = math.sin, math.cos, math.min, math.max, math.abs, math.pi, math.sqrt
local atan2 = math.atan2 or math.atan
local DEG = 180 / pi

local SHADOW = vmath.vector4(0, 0, 0, 0.35)
local WHITE = vmath.vector4(1, 1, 1, 1)
-- how white the hit flash is at most (1 all white)
local FLASH = 0.85

-- The cape (WB-119): one whole drawing bent along a simulated chain
-- (battle/cloth.lua, battle/cape.fp). The chain's points (the shader takes ten).
-- The numbers come from battle/cape_tuning.lua (the editor's Mantello panel),
-- one line per set family: the cloth's physics, how long and how wide the cape
-- is (the drawing is stretched to it), where it is attached; and the body it
-- doesn't go into (circles x, y, r in drawing units, on the devil standing still)
local CAPE_POINTS = 10
local CT = require "battle.cape_tuning"
-- how fast the hem flies (drawing units/s) when the cape is open the most
local CAPE_OPEN_SPEED = 300
-- where in the drawing (0 top, 1 bottom) taglia.py measured its top and hem widths
local CAPE_TOP_V, CAPE_HEM_V = 0.05, 0.85

-- springs: position, velocity, stiffness, damping
local SQ, LEAN, SHOVE, KICK, HEAD, TAIL = 1, 2, 3, 4, 5, 6
local SPRING_W = { 16, 10, 12, 18, 11, 7 }
local SPRING_Z = { 0.3, 0.45, 0.5, 0.45, 0.28, 0.25 }

-- the devil's height from the feet to the top of the head, to put the plate above
local HEAD_TOP = (PT.collo[2] + PT.cima[2]) * game.DISEGNO_H / D.height
function M.height()
	return HEAD_TOP
end

-- the top of the head image, horns and flame included (they stick out above
-- altezza): the plate goes above this, so up close it never covers them
function M.top(s)
	return s.cima
end

-- a step: the distance the body covers while a leg makes a full swing, in
-- character heights
local STEP = 0.9
-- the head looks where you aim, up to this angle (radians) up and down
local HEAD_UP, HEAD_DOWN = 0.45, 0.3
-- defeat: after the fall (the clip) it fades in this time
local FADES = 0.6
-- idle, whoever's turn it isn't plays a random skit now and then: between one
-- and the next from PAUSE_FROM to PAUSE_FROM + PAUSE_TO seconds (math.random:
-- graphics only, the simulation has its own generator)
local PAUSE_FROM, PAUSE_TO = 3, 6
-- whoever's turn it isn't randomly takes and puts down the weapon: holds it
-- (or not) from WEAPON_FROM to WEAPON_FROM + WEAPON_TO seconds
local WEAPON_FROM, WEAPON_TO = 4, 8
-- the speed at which it leaves the ground when jumping
local JUMP_V = sqrt(2 * game.GRAVITY * game.base_stats().jump_height)

local V = vmath.vector3(0, 0, 0)
local C = vmath.vector4(0, 0, 0, 1)
-- a node of a devil followed by a silhouette devil (M.mirror) -> { its node
-- there, the twin of that node or false }: every place, turn, scale and size set
-- here is set there too, at once. Copying them every frame with gui.get_* made
-- some hundred vectors of garbage a frame in the ZAINO and the SHOP, and the
-- collector's stops were stutters (Sergio, 19 Nov)
local FOLLOW = setmetatable({}, { __mode = "k" })
local function pos(node, x, y)
	V.x, V.y, V.z = x, y, 0
	gui.set_position(node, V)
	local f = FOLLOW[node]
	if f then
		gui.set_position(f[1], V)
		if f[2] then gui.set_position(f[2], V) end
	end
end
local function rot(node, rad)
	V.x, V.y, V.z = 0, 0, rad * DEG
	gui.set_euler(node, V)
	local f = FOLLOW[node]
	if f then gui.set_euler(f[1], V) end
end
local function scale(node, x, y)
	V.x, V.y, V.z = x, y, 1
	gui.set_scale(node, V)
	local f = FOLLOW[node]
	if f then gui.set_scale(f[1], V) end
end
local function size(node, w, h)
	V.x, V.y, V.z = w, h, 0
	gui.set_size(node, V)
	local f = FOLLOW[node]
	if f then
		gui.set_size(f[1], V)
		if f[2] then gui.set_size(f[2], V) end
	end
end

-- the nodes of the devil being made, in the order they are made (M.mirror)
local track
local function setup(n, parent, color)
	if track then track[#track + 1] = n end
	if gui.set_inherit_alpha then gui.set_inherit_alpha(n, true) end
	if parent then gui.set_parent(n, parent) end
	if color then gui.set_color(n, color) end
	return n
end
local function box(parent, x, y, w, h, color)
	return setup(gui.new_box_node(vmath.vector3(x, y, 0), vmath.vector3(w, h, 0)), parent, color)
end
local function circle_shape(parent, x, y, d, color)
	local n = setup(gui.new_pie_node(vmath.vector3(x, y, 0), vmath.vector3(d, d, 0)), parent, color)
	-- enough sides to stay round even when big, in the home; the soft disc
	-- of the ui atlas draws the edge (ui.disco: a bare polygon shows steps)
	gui.set_perimeter_vertices(n, 32)
	gui.set_texture(n, "ui")
	gui.play_flipbook(n, "disco")
	return n
end
-- a joint: an empty node at (x, y) that the child pieces turn around
local function joint(parent, x, y)
	local n = box(parent, 0, 0, 0, 0)
	pos(n, x, y)
	gui.set_visible(n, false)
	return n
end
-- a drawn piece (p of devil.lua), k world units per drawing unit, in the
-- parent joint moved opposite to pivot d; with the hit flash if it isn't
-- tinted (or if flash_fx)
-- a live flame piece (battle/flame.lua): its own texture, bent by the fiamma
-- material; the update gives it time and flash through its color. False if
-- the image isn't a live one
local function live(s, n, p, x, y, k)
	local key = FLAME.texture(p.img)
	if not key then return false end
	local ox, oy, w, h = FLAME.frame(p.img, p)
	gui.set_texture(n, key)
	gui.set_material(n, s.shadow and "sagoma_0" or "fiamma")
	pos(n, x + ox * k, y + oy * k)
	size(n, w * k, h * k)
	if not s.fire[n] then s.fire_nodes[#s.fire_nodes + 1] = n end
	s.fire[n] = p.img
	return true
end
-- The silhouette devil of the menus (M.new with shadow, menu/outline.lua): never
-- seen, drawn apart with the sagoma materials. A piece of a place of the gear
-- writes its place, the rest of the body only covers. A piece drawn with the skin
-- (a boot with its leg) or with a hole has its silhouette image on top
-- (battle/outlines.lua): then the drawing itself covers, or is of the place.
local PLACE = { elmo = 1, corna = 1, corazza = 2, stivali = 3, guanti = 4 }
local OUTLINE_HASH = {}
for name in pairs(OUTLINES) do OUTLINE_HASH[hash(name)] = true end
local function silhouette(s, parent, n, p)
	local place = PLACE[p.cat or ""]
	if not place then return end
	local own = OUTLINES[p.img]
	-- a replace piece only covers: the bare torso under the armour, or a boot's
	-- leg (whose own silhouette image is the place)
	gui.set_material(n, p.mode == "replace" and "sagoma_0" or "sagoma_" .. place)
	-- the twin follows its piece (M.mirror); made now, it is drawn right above it
	local t = gui.new_box_node(gui.get_position(n), gui.get_size(n))
	gui.set_parent(t, parent)
	gui.set_texture(t, "sagome")
	gui.set_material(t, "sagoma_" .. place)
	if own then gui.play_flipbook(t, p.img) end
	gui.set_enabled(t, own ~= nil)
	s.twins[n] = t
end
local function piece(s, parent, p, k, flash_fx, d)
	d = d or IDLE
	local x, y = (p.x - d[1]) * k, (p.y - d[2]) * k
	local n = box(parent, x, y, p.w * k, p.h * k)
	if live(s, n, p, x, y, k) then return n end
	gui.set_texture(n, "diavoletto")
	gui.play_flipbook(n, p.img)
	if p.tint then
		local t = box(parent, x, y, p.w * k, p.h * k)
		gui.set_texture(t, "diavoletto")
		gui.set_material(t, s.mat_tint)
		gui.play_flipbook(t, p.tint)
		s.tinte[#s.tinte + 1] = t
	end
	if flash_fx or not p.tint then
		gui.set_material(n, s.mat_flash)
		s.flashes[#s.flashes + 1] = n
	else
		gui.set_material(n, s.mat_tint)
	end
	if s.shadow then silhouette(s, parent, n, p) end
	return n
end

-- the faces: a new head without its own faces makes those too. The base devil
-- doesn't have the last five (WB-009): it uses the normal head
local FACES = { "testa", "testa_colpita", "testa_felice", "testa_ko",
	"testa_mira", "testa_arrabbiata", "testa_sconfitta", "testa_paura", "testa_provocazione" }

-- The pieces of each spot wearing the skins of look (names from
-- battle/skins.lua, one per category): per spot, the pieces from the bottom.
-- The first is the base one or the one replacing it, then those on top, in
-- category order. Also returns the tail: segment lengths and rest angles, base
-- or from the skin that changed it.
local function dress(look)
	local per = {}
	for i = 1, #(look or {}) do
		local skin = SKINS.skins[look[i]]
		assert(skin, "pelle sconosciuta: " .. tostring(look[i]))
		per[skin.category] = skin
	end
	local V = {}
	local function layers(spot)
		V[spot] = V[spot] or { P[spot] or (spot:sub(1, 6) == "testa_" and P.testa) or false }
		return V[spot]
	end
	local function put(spot, p)
		local l = layers(spot)
		if p.mode == "replace" then l[1] = p else l[#l + 1] = p end
	end
	-- the tail: lengths, rest angles and where the root sits relative to the
	-- drawing's one (the skin may have moved it)
	local coda = { l = D.tail, riposo = D.tail_rest, radice = IDLE }
	local cape
	for _, categories in ipairs({ SKINS.replace, SKINS.over }) do
		for _, c in ipairs(categories) do
			local pz = per[c] and per[c].pieces
			if per[c] and per[c].tail then
				coda = { l = per[c].tail, riposo = per[c].tail_rest, radice = per[c].tail_root or IDLE }
			end
			if per[c] and per[c].cape then cape = per[c].cape end
			if pz then
				for spot, p in pairs(pz) do p.cat = c; put(spot, p) end
				for i = 2, #FACES do
					if pz.testa and not pz[FACES[i]] then put(FACES[i], pz.testa) end
				end
			end
		end
	end
	return layers, coda, cape
end

-- The pieces of the head of whoever wears look, from the bottom (the head, then
-- the helmet): the turn-order faces draw them (battle/score.lua)
function M.head_pieces(look)
	local out = {}
	for _, p in ipairs(dress(look)("testa")) do
		if p then out[#out + 1] = p end
	end
	return out
end

-- the pieces of a spot (dress) in the parent joint; pivot_spot: whose moved
-- pivot they follow (busto_sopra sits in the torso's joint)
local function dresses(s, parent, spot, k, pivot_spot)
	for _, p in ipairs(s.strati(spot)) do
		if p then piece(s, parent, p, k, true, s.rig.shift(pivot_spot or spot)) end
	end
end


-- The detached little hands (the fist): free pieces on the shape; at rest they
-- sit where the hanging arms end (drawing units), the clips turn and move them
local function steady_hand(spot, x)
	local b, pu = P[spot], P.pugno
	return { x + b.x, PT.spalle[2] + b.y - b.h / 2 + pu.h * 0.4 }
end
local HAND_FRONT, HAND_BACK = steady_hand("braccio", PT.spalle[1]), steady_hand("braccio_dietro", -PT.spalle[1])

-- Each character's rig, from its own pivots (battle/characters/<name>/pivots.lua):
-- where each spot turns in the idle body, the skeleton point plus the moved
-- pivot (the spot's pieces move the opposite way)
local function make_rig(pivots)
	local function shift(spot) return pivots[spot] or IDLE end
	local function pivot(spot, x, y)
		local d = shift(spot)
		return { x + d[1], y + d[2] }
	end
	local J = {
		testa = pivot("testa", PT.collo[1], PT.collo[2]),
		braccio = pivot("braccio", PT.spalle[1], PT.spalle[2]),
		braccio_dietro = pivot("braccio_dietro", -PT.spalle[1], PT.spalle[2]),
		gamba = pivot("gamba", PT.anche[1], PT.anche[2]),
		gamba_dietro = pivot("gamba_dietro", -PT.anche[1], PT.anche[2]),
		ala = pivot("ala", PT.ala[1], PT.ala[2]),
		busto = pivot("busto", PT.bacino[1], PT.bacino[2]),
	}
	return {
		shift = shift, J = J,
		-- the little hands' pivot: at rest they turn there (the pieces move the opposite way)
		hand = shift("pugno"),
		-- the hand of the hanging arm seen from the shoulder, to turn it toward the grip
		toward_a = atan2(HAND_FRONT[2] - J.braccio[2], HAND_FRONT[1] - J.braccio[1]),
		toward_d = atan2(HAND_BACK[2] - J.braccio_dietro[2], HAND_BACK[1] - J.braccio_dietro[1]),
	}
end

-- The layers: the pieces from the back, what is in front of what. A clip can
-- have its own order (layers), otherwise this one. busto_sopra is the armour
-- (Sergio, 2 Dec: it goes over the front leg, which comes out from under it):
-- the torso's joint, right above both the torso and the front leg unless the
-- clip names it (docs/decisioni/personaggi.md)
local LEVELS = { "coda", "ala", "mantello", "braccio_d", "manina_d", "gamba_d", "gamba_a", "busto", "busto_sopra", "testa", "arma",
	"braccio_a", "manina_a" }
-- The cape's node: the drawing (loaded on its own, like the live flames: the
-- shader reads it from 0 to 1) in a square around where it is attached, big
-- enough for the drawing turned any way; and the chain, hanging
local function make_cape(s, k)
	-- the skin's cape, at its family's tuning (s.cape is this rig's copy): the
	-- drawing scaled to the tuned length, then stretched across to the tuned
	-- widths (spread: at the top, at the hem hanging and flying)
	local c = s.cape
	local T = CT.families[c.img:match("^mantello_(%a+)") or ""] or CT.families.fabbro
	local z = T.length / ((c.h / 2 - c.y) * 0.96)
	local cp = { img = c.img, x = c.x * z, y = c.y * z, w = c.w * z, h = c.h * z, at = { c.at[1] + T.at[1], c.at[2] + T.at[2] }, tune = T }
	cp.spread = { T.top / ((c.top or c.w) * z), T.hem / ((c.hem or c.w) * z), T.hem_fly / ((c.hem or c.w) * z) }
	s.cape = cp
	local key = "mantello_" .. cp.img
	if not made_capes[key] then
		local data = sys and sys.load_resource and sys.load_resource("/assets/capes/" .. cp.img .. ".png")
		local pic = data and image and image.load(data, { premultiply_alpha = true })
		if not pic then return end
		local ok, code = gui.new_texture(key, pic.width, pic.height, pic.type, pic.buffer)
		if not ok and code ~= gui.RESULT_TEXTURE_ALREADY_EXISTS then return end
		made_capes[key] = true
	end
	-- the drawing: its center from where it is attached (drawing units), its size
	local W, H = cp.w, cp.h
	local left, top = W / 2 - cp.x, H / 2 + cp.y
	local reach, wide = 0, max(cp.spread[1], cp.spread[2], cp.spread[3])
	for _, e in ipairs({ { -left, top }, { W - left, top }, { -left, top - H }, { W - left, top - H } }) do
		reach = max(reach, sqrt(e[1] * e[1] * wide * wide + e[2] * e[2]))
	end
	local side = 2 * (reach + 4)
	s.cape_side = side * k
	local n = box(s.forma, cp.at[1] * k, cp.at[2] * k, side * k, side * k)
	gui.set_texture(n, key)
	gui.set_material(n, s.shadow and "sagoma_0" or "mantello")
	if s.lit then gui.set(n, "ambient", LIGHTS.AMBIENT) end
	if not s.shadow then gui.set(n, "frame", vmath.vector4(left / W, top / H, W / side, H / side)) end
	s.mantello = n
	-- the chain: as long as the drawing below where it is attached
	local length = (H - top) * 0.96 * k
	s.cloth = CLOTH.new(CAPE_POINTS, length / (CAPE_POINTS - 1))
	s.cape_body = {}
	s.cape_opts = { gravity = T.gravity * k, drag = T.drag, follow = T.follow, top_speed = T.top_speed * k, bend = T.bend,
		circles = s.cape_body }
	s.cape_face, s.cape_open, s.cape_t = nil, 0, 0
end

local function little_hand(s, point, k)
	local g = joint(s.forma, (point[1] + s.rig.hand[1]) * k, (point[2] + s.rig.hand[2]) * k)
	dresses(s, g, "pugno", k)
	return g
end

-- shows or hides a node, only when it changes; on is taken as a boolean (a nil
-- from an `a and b` would match the unset s.vis[n] and leave the node as it was:
-- the weapon floating at the feet in the menus, 24 Nov and 1 Dec)
local function visible(s, n, on)
	on = on and true or false
	if s.vis[n] ~= on then
		s.vis[n] = on
		gui.set_enabled(n, on)
	end
end

-- The weapons in hand: rest angle (radians) around the pivot, 0 facing
-- forward. Images and sizes are in battle/weapons.lua
-- (tools/grafica/armi.py), grip, pivot and shoulder in battle/characters/<name>/grips.lua
local ARMI = {
	missile = -0.35, sniper = -0.3, sword = -1.9, teleport = -0.5, grenade = -0.5, shards = -0.3,
	punch = -0.9, eagle = -0.6, hook = -0.4, chain = -0.4, bellows = -0.3,
	boomerang = -0.5, tar = -0.5, drill = -0.3, vortex = -0.4, cannon = -0.3, petard = -0.5,
	mestolo = 2.5,  -- the Forge's ladle (menu/forge_ui.lua): back over the shoulder, held like the sword
	mallet = 2,  -- on the shoulder: as long as it is, pointing down it would go into the terrain
	lunge = 1.3,  -- straight up: pointing down it would go into the terrain
	remo = 1.45,  -- Caronte's oar (WB-106): upright like a staff, the blade up
}
-- the recoil at most (world units per 200)
local GRIP = 20

-- an image from the weapons atlas, sizes in world units
-- the weapon: in the hand of whoever's turn it is or who aims (and of whoever
-- waits, now and then), with the pivot on the weapon's shoulder
-- (battle/characters/<name>/grips.lua, plus the clip) and turned by s.weapon_a; the
-- recoil pushes it back along its axis. Returns where the grip is in the
-- shape (drawing units), for whoever grips it
local WEAPON0 = { grip = IDLE, pivot = IDLE, shoulder = PT.spalle }
local function weapon_in_hand(s, po, in_hand, lx, q)
	if not in_hand then return 0, 0 end
	local g = s.grips[s.chosen_weapon] or WEAPON0
	local ax, ay = g.shoulder[1] + po.arma_x, g.shoulder[2] + po.arma_y
	pos(s.presa, ax * s.k, ay * s.k)
	local ws = s.size
	scale(s.presa, ws / lx, ws / q)
	rot(s.giro, s.weapon_a)
	local ox = -min(s.x[KICK] * s.w * 0.6, GRIP * s.h / 200 / game.CORPO * 0.8)
	-- the weapon can be enlarged (scale, from the editor): grip and pivot stay in
	-- units of the image as it is, and the image grows around the pivot
	-- arma_lunga stretches it along its length around the weapon's origin (Caronte's oar)
	local sc, L = g.scale or 1, po.arma_lunga
	local node = s.armi[s.chosen_weapon]
	if L ~= s.weapon_l then
		s.weapon_l = L
		scale(node, sc * L, sc)
	end
	pos(node, ox - g.pivot[1] * sc * L, -g.pivot[2] * sc)
	local dx, dy = (g.grip[1] - g.pivot[1]) * sc * L + ox, (g.grip[2] - g.pivot[2]) * sc
	local c, sn = cos(s.weapon_a), sin(s.weapon_a)
	return ax + (dx * c - dy * sn) * ws / s.k / lx, ay + (dx * sn + dy * c) * ws / s.k / q
end

-- puts the pieces in the clip's order (from the back), only when it changes;
-- those the clip doesn't name go on top, in the usual order. Each piece goes
-- above the previous one, among siblings (children of forma): with
-- move_above(n, nil) Defold detaches it from the parent and the character vanishes
local function levels(s, l)
	if s.z_order == l then return end
	s.z_order = l
	local steps_count, first_one = {}, nil
	local named_over = false
	for i = 1, #l do if l[i] == "busto_sopra" then named_over = true end end
	local function above(nome)
		local nodes = s.level_nodes[nome]
		if steps_count[nome] or not nodes then return end
		steps_count[nome] = true
		for i = 1, #nodes do
			if first_one then gui.move_above(nodes[i], first_one) end
			first_one = nodes[i]
		end
		-- the armour right above the torso and the front leg, whichever comes last
		if not named_over and (nome == "busto" or nome == "gamba_a") and steps_count.busto and steps_count.gamba_a then
			above("busto_sopra")
		end
	end
	for i = 1, #l do
		above(l[i])
		-- the cape always right above the wing (the clips' orders don't name it)
		if l[i] == "ala" then above("mantello") end
	end
	for i = 1, #LEVELS do above(LEVELS[i]) end
end

-- The silhouette devil takes the pose of the real one: every node, made in the
-- same order, copies place, turn, size, image and whether it shows; the layers too.
-- Place, turn, scale and size are copied once, then they follow (FOLLOW)
local EMPTY = hash("")
function M.mirror(shadow, s)
	levels(shadow, s.z_order)
	local seen = shadow.seen or {}
	shadow.seen = seen
	local first = not shadow.following
	shadow.following = true
	for i = 1, #s.nodes do
		local a, b = s.nodes[i], shadow.nodes[i]
		if first then
			gui.set_position(b, gui.get_position(a))
			gui.set_rotation(b, gui.get_rotation(a))
			gui.set_scale(b, gui.get_scale(a))
			gui.set_size(b, gui.get_size(a))
			local t = shadow.twins[b]
			if t then
				gui.set_position(t, gui.get_position(a))
				gui.set_size(t, gui.get_size(a))
			end
			FOLLOW[a] = { b, t or false }
		end
		gui.set_enabled(b, gui.is_enabled(a))
		local f = gui.get_flipbook(a)
		local t = shadow.twins[b]
		if f ~= EMPTY and f ~= seen[i] then
			seen[i] = f
			gui.play_flipbook(b, f)
			if t then
				gui.set_enabled(t, OUTLINE_HASH[f] == true)
				if OUTLINE_HASH[f] then gui.play_flipbook(t, f) end
			end
		end
	end
end

local function weapon_figure(s, parent, img, x, y, w, h)
	local n = box(parent, x, y, w, h)
	gui.set_texture(n, "armi")
	gui.set_material(n, s.mat_tint)
	gui.play_flipbook(n, img)
	return n
end

-- the weapons are world-sized, not body-sized (game.CORPO): the image, above
-- the parts with the team color. The front arm's hand holds it.
local function weapon_name(s, name, color)
	local a = FROM[name]
	local g = joint(s.giro, 0, 0)
	local img = weapon_figure(s, g, a.img, a.x, a.y, a.w, a.h)
	local tint
	if a.tint then
		tint = setup(weapon_figure(s, g, a.tint, a.x, a.y, a.w, a.h), nil, color)
		s.weapon_tints[#s.weapon_tints + 1] = tint
	end
	-- where its two ends and its edge are (M.weapon_ends: battle/ferry.lua draws Caronte's oar
	-- again in front of its boat)
	s.weapon_figs[name] = { img = img, tint = tint, joint(g, a.x - a.w / 2, a.y), joint(g, a.x + a.w / 2, a.y),
		joint(g, a.x, a.y + a.h / 2) }
	-- the Grapple's hook in the barrel: a piece of its own, it vanishes when it flies off
	if name == "hook" then
		local u = require("battle.weapons").pieces.uncino
		s.uncino = weapon_figure(s, g, u.img, HOOK_TIP + u.x, u.y, u.w, u.h)
	end
	gui.set_enabled(g, false)
	s.armi[name] = g
end

-- The weapon in hand drawn somewhere else (Caronte's oar in front of its boat, battle/ferry.lua):
-- its two ends and a point on its edge on the screen, its image and tint nodes; nil when it isn't
-- in hand. hide: its own drawing hidden (the nodes stay, so do the ends)
function M.weapon_ends(s, name, hide)
	local f = s.weapon_figs[name]
	if not f then return nil end
	if f.hidden ~= hide then
		f.hidden = hide
		gui.set_visible(f.img, not hide)
		if f.tint then gui.set_visible(f.tint, not hide) end
	end
	if s.chosen_weapon ~= name or not s.vis[s.presa] then return nil end
	return gui.get_screen_position(f[1]), gui.get_screen_position(f[2]), gui.get_screen_position(f[3]), f.img, f.tint
end

-- The hook is in the barrel (on) or has left with the wire
function M.hook(s, on)
	if s.hook_on ~= on then
		s.hook_on = on
		gui.set_enabled(s.uncino, on)
	end
end

-- the clips with the weapon in hand, for each weapon: first the one just for
-- it (fermo_arma_mallet, mira_mallet), then the _arma one, then the one without a weapon.
-- Computed per character since each character has their own animation set.
local function make_armed(anim)
	local armed = {}
	for name in pairs(FROM) do
		local function with_weapon(nome)
			return anim[nome .. "_arma_" .. name] or anim[nome .. "_arma"] or anim[nome]
		end
		armed[name] = {
			fermo = with_weapon("fermo"),
			corsa = with_weapon("corsa"),
			aria = with_weapon("aria"),
			sale = with_weapon("sale"),
			scende = with_weapon("scende"),
			mira = anim["mira_" .. name] or anim.mira,
			-- the throw of a weapon swung by the arm (the Forge's ladle: lancio_mestolo)
			lancio = anim["lancio_" .. name] or anim.lancio,
			-- Caronte's oar (st.clip): rowing on the boat, the attack
			rema = anim["rema_" .. name] or anim.rema,
			colpo = anim["colpo_" .. name] or anim.colpo,
		}
	end
	return armed
end

-- each character's own data (battle/characters.lua): clips, clips with the
-- weapon, rig and grips, made once
local made_characters = {}
local function character(name)
	local c = made_characters[name]
	if not c then
		local data = CHARACTERS[name]
		c = { A = data.animations, armed = make_armed(data.animations), rig = make_rig(data.pivots), grips = data.grips }
		made_characters[name] = c
	end
	return c
end

-- lit: a devil of the battle, that takes its lights (battle/lights.lua: the
-- lit materials and the cape's ambient); the figures of the menus and cards don't
function M.new(color, look, weapon_only, lit, shadow)
	-- the character worn (its animations, pivots and grips), else everyone's
	local char_name = M.PERSONAGGIO[1]
	for _, name in ipairs(look or {}) do
		if CHARACTERS[name] then
			char_name = name
			break
		end
	end
	local anim_data = character(char_name)
	-- a big character (Caronte, the boss: scale in battle/characters.lua) is drawn bigger,
	-- the weapon in hand with it
	local size = CHARACTERS[char_name].scale or 1
	local H = game.DISEGNO_H * size
	-- three quarters of the height wide, like the starting capsule (sim/body.lua)
	local Wd = H * 0.75
	local k = H / D.height
	local s = { color = color, h = H, w = Wd, k = k, size = size, armi = {}, weapon_figs = {}, tinte = {}, weapon_tints = {}, flashes = {},
		fire = {}, fire_nodes = {}, fire_col = vmath.vector4(1, 1, 1, 1), white = 0,
		personaggio = char_name, A = anim_data.A, armed = anim_data.armed, rig = anim_data.rig, grips = anim_data.grips,
		teste = {}, heads_t = {}, facce = {}, vis = {},
		x = {}, v = {}, goal = {}, coda = {}, coda_a = {},
		-- this frame's pose from the clips and the angles (radians) of the hanging
		-- arms and legs, which chase it
		posa = pose.new(), braccia = { 0, 0 }, gambe = { 0, 0 },
		shadow = shadow, nodes = {}, twins = {},
		lit = lit, mat_tint = shadow and "sagoma_0" or lit and "pezzi_luce" or "pezzi",
		mat_flash = shadow and "sagoma_0" or lit and "lampo_luce" or "lampo" }
	track = s.nodes
	s.strati, s.tail_shape, s.cape = dress(look)
	s.root = joint(nil, 0, 0)
	gui.set_adjust_mode(s.root, gui.ADJUST_FIT)
	s.alpha = vmath.vector4(1, 1, 1, 1)
	s.flash_col = vmath.vector4(1, 1, 1, 1)

	-- the round shadow at the feet only in battle, never in the menus (Sergio, 15 Nov)
	if lit then
		s.ombra = circle_shape(s.root, 0, 0, Wd * 1.3, SHADOW)
		scale(s.ombra, 1, 0.22)
	end
	-- the parachute, behind everything: swings around the point where the lines meet
	s.para = joint(s.root, 0, D.chute_y * k)
	piece(s, s.para, P.paracadute, k)
	gui.set_enabled(s.para, false)
	-- corpo: tilt and push; forma: squash and stretch. The weapon sits on corpo
	-- and not on forma, so squashing doesn't skew the aim
	s.corpo = joint(s.root, 0, 0)
	s.forma = joint(s.corpo, 0, 0)

	-- from the back: the tail (all the borders first, then all the colors: so the
	-- segments merge into a single tail), the wing, the back arm, the legs, the
	-- torso, the head, the weapon, the front arm
	s.tail_pivot, s.coda_dentro = tail_pivot(s, s.tail_shape.riposo[1])
	-- the tail's root: the drawing's one, moved by the skin and the pivot
	local rc = s.tail_shape.radice
	s.tail_base = { PT.coda[1] + rc[1] + s.tail_pivot[1], PT.coda[2] + rc[2] + s.tail_pivot[2] }
	for layer = 1, 2 do
		local parent_node, x, y = s.forma, s.tail_base[1] * k, s.tail_base[2] * k
		for i = 1, #s.tail_shape.l do
			parent_node = joint(parent_node, x, y)
			s.coda[i] = s.coda[i] or {}
			s.coda[i][layer] = parent_node
			if i == 1 then parent_node = joint(parent_node, s.coda_dentro[1] * k, s.coda_dentro[2] * k) end
			dresses(s, parent_node, "coda_" .. i .. (layer == 1 and "_bordo" or ""), k)
			x, y = s.tail_shape.l[i] * k, 0
		end
	end
	local J = s.rig.J
	s.ala = joint(s.forma, J.ala[1] * k, J.ala[2] * k)
	dresses(s, s.ala, "ala", k)
	-- the cape, right above the wing
	if s.cape then make_cape(s, k) end
	s.braccio_d = joint(s.forma, J.braccio_dietro[1] * k, J.braccio_dietro[2] * k)
	dresses(s, s.braccio_d, "braccio_dietro", k)
	s.manina_d = little_hand(s, HAND_BACK, k)
	s.gamba_d = joint(s.forma, J.gamba_dietro[1] * k, J.gamba_dietro[2] * k)
	dresses(s, s.gamba_d, "gamba_dietro", k)
	s.gamba_a = joint(s.forma, J.gamba[1] * k, J.gamba[2] * k)
	dresses(s, s.gamba_a, "gamba", k)
	s.busto = joint(s.forma, J.busto[1] * k, J.busto[2] * k)
	dresses(s, s.busto, "busto", k)
	-- the armour: in the torso's joint, drawn over the front leg (LEVELS)
	s.busto_sopra = joint(s.forma, J.busto[1] * k, J.busto[2] * k)
	dresses(s, s.busto_sopra, "busto_sopra", k, "busto")
	s.collo = joint(s.forma, J.testa[1] * k, J.testa[2] * k)
	-- the head in its own joint (the clips remove it)
	s.testa = joint(s.collo, 0, 0)
	-- the head: as many pieces as the face with the most layers, each with its own
	-- team-color layer; faccia() changes them
	local layers = 0
	for _, f in ipairs(FACES) do
		s.facce[f] = s.strati(f)
		layers = max(layers, #s.facce[f])
	end
	local head = s.facce.testa[1]
	s.cima = (PT.collo[2] + head.y + head.h / 2) * k
	for i = 1, layers do
		s.teste[i] = piece(s, s.testa, s.facce.testa[i] or s.facce.testa[1], k, true, s.rig.shift("testa"))
		s.heads_t[i] = box(s.testa, 0, 0, 0, 0)
		gui.set_texture(s.heads_t[i], "diavoletto")
		gui.set_material(s.heads_t[i], s.mat_tint)
		s.tinte[#s.tinte + 1] = s.heads_t[i]
		if i == 1 then
			-- the eyelids of the blink: over the head, under the helmet
			s.palpebre = box(s.testa, 0, 0, 0, 0)
			gui.set_texture(s.palpebre, "diavoletto")
			gui.set_material(s.palpebre, s.mat_flash)
			s.flashes[#s.flashes + 1] = s.palpebre
		end
	end
	s.fiamma = joint(s.collo, PT.cima[1] * k, PT.cima[2] * k)
	dresses(s, s.fiamma, "fiamma", k)
	-- the plate goes above the flame too (it breathes up to 9% taller, battle/flame.fp)
	for _, p in ipairs(s.strati("fiamma")) do
		if p then s.cima = max(s.cima, (PT.collo[2] + PT.cima[2] + p.y + p.h * 0.59) * k) end
	end
	-- the Cannonata's ball (battle/cannon.lua): over the face, the horns and the flame stick
	-- out above and the eyes look out of the slit; only in battle
	if lit and not weapon_only then
		local b = FROM_PIECES.palla_cannonata
		local hd = s.rig.shift("testa")
		s.palla_c = { (head.x - hd[1]) * k, (head.y - hd[2] - head.h * BALL_DOWN) * k }
		s.palla = joint(s.collo, s.palla_c[1], s.palla_c[2])
		local img = box(s.palla, b.x, b.y, b.w, b.h)
		gui.set_texture(img, "armi")
		gui.play_flipbook(img, b.img)
		local t = box(s.palla, b.x, b.y, b.w, b.h)
		gui.set_texture(t, "armi")
		gui.play_flipbook(t, b.tint)
		s.weapon_tints[#s.weapon_tints + 1] = t
		gui.set_enabled(s.palla, false)
	end
	-- and above where the idle clip holds the head (each character lifts it its own way)
	local lift = s.A.fermo and s.A.fermo.tracks.testa_y
	if lift then s.cima = s.cima + lift[2] * k end
	-- the weapon: above the body and the head, below the front arm. The grip sits
	-- on the weapon's shoulder and undoes the shape's squash, the inner turn turns
	-- the weapon around the pivot (turned and then squashed it would skew)
	s.presa = joint(s.forma, 0, 0)
	s.giro = joint(s.presa, 0, 0)
	if weapon_only then
		weapon_name(s, weapon_only, color)
	else
		for name in pairs(ARMI) do weapon_name(s, name, color) end
	end
	s.braccio_a = joint(s.forma, J.braccio[1] * k, J.braccio[2] * k)
	dresses(s, s.braccio_a, "braccio", k)
	s.manina_a = little_hand(s, HAND_FRONT, k)
	-- the nodes of each layer, in the order they were made (LEVELS)
	s.level_nodes = { coda = { s.coda[1][1], s.coda[1][2] }, ala = { s.ala }, braccio_d = { s.braccio_d },
		mantello = s.mantello and { s.mantello },
		manina_d = { s.manina_d }, gamba_d = { s.gamba_d }, gamba_a = { s.gamba_a }, busto = { s.busto }, busto_sopra = { s.busto_sopra },
		testa = { s.collo }, arma = { s.presa }, braccio_a = { s.braccio_a }, manina_a = { s.manina_a } }
	s.z_order = LEVELS
	M.set_weapon(s, weapon_only or "missile")

	track = nil
	M.set_color(s, color, true)
	M.reset(s)
	return s
end

-- Repaints parachute and weapons with another team's color
function M.set_color(s, color, force)
	if s.color == color and not force then return end
	s.color = color
	C.x, C.y, C.z, C.w = color.x, color.y, color.z, 1
	for _, n in ipairs(s.tinte) do gui.set_color(n, C) end
	for _, n in ipairs(s.weapon_tints) do gui.set_color(n, C) end
end

-- the hit flash: the pieces turn white, fading. The lampo material does it
-- (battle/flash.fp): the color's green says how white
local function flash_fx(s, q)
	s.white = FLASH * q
	local c = s.flash_col
	c.y = 1 - FLASH * q
	for i = 1, #s.flashes do gui.set_color(s.flashes[i], c) end
end

-- The blink (WB-040): now and then the eyelids come down over the open eyes,
-- half shut, shut, half shut, at natural random intervals (sometimes twice).
-- Only the heads with eyelids (battle/eyelids.lua, per head image) blink;
-- the others (hit, happy, ko faces, the base devil) don't.
local BLINK = { { 0.035, "half" }, { 0.07, "shut" }, { 0.05, "half" } }
local BLINK_FROM, BLINK_TO = 1.8, 4.5   -- seconds between blinks: from + to * random
local BLINK_TWICE = 0.18                -- the chance of a second blink right after

local function eyelid(s, stage)
	local p = stage and s.facce[s.faccia][1]
	local e = p and EYELIDS[p.img]
	e = e and e[stage]
	if s.blink_shown == e then return end
	s.blink_shown = e
	gui.set_enabled(s.palpebre, e ~= nil)
	if not e then return end
	local k, d = s.k, s.rig.shift("testa")
	gui.play_flipbook(s.palpebre, e.img)
	-- the eyelid's center and size are fractions of the head image (y from the top)
	pos(s.palpebre, (p.x - d[1] + (e.x - 0.5) * p.w) * k, (p.y - d[2] + (0.5 - e.y) * p.h) * k)
	size(s.palpebre, e.w * p.w * k, e.h * p.h * k)
end

-- only in the simulator's scenarios (imposta prova_battito half or shut, the
-- keys of battle/eyelids.lua): the eyelids stay in that stage, for the photos
-- (scenarios battito.txt, battito_socchiusi.txt)
local HOLD_BLINK = sys and sys.get_config_string("megablast.prova_battito", "") or ""
if HOLD_BLINK == "" then HOLD_BLINK = nil end

local function blink(s, dt)
	if HOLD_BLINK then return eyelid(s, HOLD_BLINK) end
	s.blink_t = s.blink_t - dt
	local stage
	if s.blink_t < 0 then
		local t = -s.blink_t
		for i = 1, #BLINK do
			if t < BLINK[i][1] then stage = BLINK[i][2] break end
			t = t - BLINK[i][1]
		end
		if not stage then
			s.blink_t = math.random() < BLINK_TWICE and 0.12 or BLINK_FROM + BLINK_TO * math.random()
		end
	end
	eyelid(s, stage)
end

local function face_img(s, nome)
	if s.faccia ~= nome then
		s.faccia = nome
		-- a new face: the blink starts again from it
		gui.set_enabled(s.palpebre, false)
		s.blink_shown = nil
		local f, k, d = s.facce[nome], s.k, s.rig.shift("testa")
		for i = 1, #s.teste do
			local n, t, p = s.teste[i], s.heads_t[i], f[i]
			gui.set_enabled(n, p ~= nil)
			gui.set_enabled(t, p ~= nil and p.tint ~= nil)
			if p and s.fire[n] then
				live(s, n, p, (p.x - d[1]) * k, (p.y - d[2]) * k, k)
			elseif p then
				gui.play_flipbook(n, p.img)
				pos(n, (p.x - d[1]) * k, (p.y - d[2]) * k)
				size(n, p.w * k, p.h * k)
				if p.tint then
					gui.play_flipbook(t, p.tint)
					pos(t, (p.x - d[1]) * k, (p.y - d[2]) * k)
					size(t, p.w * k, p.h * k)
				end
			end
		end
	end
end

function M.reset(s)
	for i = 1, #SPRING_W do s.x[i], s.v[i], s.goal[i] = 0, 0, 0 end
	s.x[SQ] = 1
	s.t = math.random() * 10
	s.ui_action, s.action_t = nil, 0
	s.vy, s.vx, s.last_x, s.last_y, s.ground = 0, 0, nil, nil, true
	s.passo, s.cammina, s.swing = 0, 0, 0
	for i = 1, 2 do s.braccia[i], s.gambe[i] = 0, 0 end
	local rest = s.tail_shape.riposo
	for i = 1, #rest do s.coda_a[i] = rest[i] - (i > 1 and rest[i - 1] or 0) end
	if s.cloth then s.cloth.ax = nil end
	s.flash = 0
	s.morte, s.morto = nil, nil
	s.skit, s.skit_t, s.n_skits = nil, 0, 0
	s.paused = PAUSE_FROM + PAUSE_TO * math.random()
	s.alpha.w = 1
	gui.set_color(s.root, s.alpha)
	rot(s.corpo, 0)
	scale(s.forma, 1, 1)
	flash_fx(s, 0)
	face_img(s, "testa")
	s.blink_t = BLINK_FROM + BLINK_TO * math.random()
	eyelid(s, nil)
	if s.chosen_weapon then gui.set_enabled(s.armi[s.chosen_weapon], not s.vuote) end
	s.holding_weapon, s.weapon_t = false, WEAPON_FROM + WEAPON_TO * math.random()
	s.weapon_a = 0
	s.face = 1
end

function M.set_enabled(s, on)
	if on and s.morte then M.reset(s) end
	gui.set_enabled(s.root, on)
end

local function springs(s, dt)
	local x, v, goal = s.x, s.v, s.goal
	local n = max(1, math.ceil(dt * 120))
	local h = dt / n
	for _ = 1, n do
		for i = 1, #SPRING_W do
			local w, z = SPRING_W[i], SPRING_Z[i]
			v[i] = v[i] + (w * w * (goal[i] - x[i]) - 2 * z * w * v[i]) * h
			x[i] = x[i] + v[i] * h
		end
	end
end

-- The waiting skits: non-looping clips, a random one now and then
local SKITS = { "naso", "sbadiglio", "guarda_coda" }

-- whoever's turn it isn't randomly takes and puts down the weapon (never in
-- the middle of a skit); with the weapon in hand no skits
local function waiting(s, dt)
	s.weapon_t = s.weapon_t - dt
	if s.weapon_t <= 0 and not s.skit then
		s.holding_weapon, s.weapon_t = not s.holding_weapon, WEAPON_FROM + WEAPON_TO * math.random()
	end
	if s.holding_weapon then return pose.add(s.posa, s.armed[s.chosen_weapon].fermo, s.t, 1) end
	if s.skit then
		local sc = s.A[s.skit]
		s.skit_t = s.skit_t + dt
		if s.skit_t < sc.duration then return pose.add(s.posa, sc, s.skit_t, 1) end
		s.skit, s.paused = nil, PAUSE_FROM + PAUSE_TO * math.random()
	end
	s.paused = s.paused - dt
	if s.paused <= 0 then
		s.skit, s.skit_t = SKITS[math.random(#SKITS)], 0
		s.n_skits = s.n_skits + 1
	end
	pose.add(s.posa, s.A.fermo, s.t, 1)
end

-- the tail: a wave starting at the back and reaching the tip, plus the TAIL
-- spring (it lags behind running, whips when jumping and when a hit lands).
-- Each segment chases its angle a bit more slowly than the previous one: so
-- the motion reaches the tip late
-- turn_around: the whole tail turns by this much around its root (the coda_gira channel)
local function coda(s, dt, turn_around)
	local base, r = s.x[TAIL], s.tail_shape.riposo
	local first_one = 0
	for i = 1, #s.coda_a do
		local rest = r[i] - first_one
		first_one = r[i]
		local a = rest + (base + sin(s.t * 2.6 - i * 0.8) * 0.05) * (0.5 + 0.1 * i)
		s.coda_a[i] = s.coda_a[i] + (a - s.coda_a[i]) * min(1, dt * (18 - 2.5 * i))
		local g = i == 1 and turn_around or 0
		rot(s.coda[i][1], s.coda_a[i] + g)
		rot(s.coda[i][2], s.coda_a[i] + g)
	end
end

-- The cape: the chain hangs from the shoulders (moved with the torso), in the
-- world, so whatever moves the devil moves it: running, jumping, falling, the
-- pushes, turning around. It doesn't go into the body or the terrain
-- (st.solid, in battle). Then the chain goes to the shader in the node's
-- coordinates (-0.5 .. 0.5 on the side, y up), which bends the drawing on it.
-- The node is in the shape like the other pieces: the chain's points are
-- brought back through the shape's squash, the body's tilt and the facing.
local CAPE_V = { vmath.vector4(), vmath.vector4(), vmath.vector4(), vmath.vector4(), vmath.vector4() }
local CAPE_NAMES = { "chain_a", "chain_b", "chain_c", "chain_d", "chain_e" }
local CAPE_SHAPE = vmath.vector4(1, 1, CAPE_TOP_V, CAPE_HEM_V)
local CAPE_X, CAPE_Y = {}, {}
local CAPE_C = vmath.vector4(1, 1, 1, 1)
-- the shape's transform this frame: squash, the body's tilt and position, the facing, the feet
local T = { lx = 1, q = 1, cr = 1, sr = 0, cx = 0, cy = 0, face = 1, x = 0, y = 0 }
-- from the shape (world units) to the world, and back
local function out(x, y)
	x, y = x * T.lx, y * T.q
	x, y = T.cx + x * T.cr - y * T.sr, T.cy + x * T.sr + y * T.cr
	return T.x + T.face * x, T.y + y
end
local function back(x, y)
	x, y = (x - T.x) * T.face - T.cx, y - T.y - T.cy
	x, y = x * T.cr + y * T.sr, -x * T.sr + y * T.cr
	return x / T.lx, y / T.q
end
local function cape(s, dt, st, po, lx, q)
	local J = s.rig.J
	local k = s.k
	local r = s.x[LEAN] + po.corpo
	T.lx, T.q, T.cr, T.sr = lx, q, cos(r), sin(r)
	T.cx, T.cy = -s.x[SHOVE] * s.w + po.corpo_x * k, po.salto * k
	T.face, T.x, T.y = s.face, st.x, st.y
	-- where it is attached: the torso's point, turned with the torso
	local c, sn = cos(po.busto), sin(po.busto)
	local bx, by = J.busto[1] + po.busto_x, J.busto[2] + po.busto_y
	local dx, dy = s.cape.at[1] - J.busto[1], s.cape.at[2] - J.busto[2]
	local ax, ay = (bx + dx * c - dy * sn) * k, (by + dx * sn + dy * c) * k
	pos(s.mantello, ax, ay)
	local wx, wy = out(ax, ay)
	local list = s.cape_body
	local body = CT.body
	for i = 1, #body, 3 do
		list[i], list[i + 1] = out(body[i] * k, body[i + 1] * k)
		list[i + 2] = body[i + 2] * k
	end
	local o, tune, cl = s.cape_opts, s.cape.tune, s.cloth
	o.solid, o.dir = st.solid, -s.face
	-- back and front swap softly when it turns (face goes from -1 to 1 in 1/turn s)
	local cf = s.cape_face or s.face
	cf = cf + (s.face - cf) * min(1, dt * tune.turn)
	s.cape_face = cf
	-- the first segment's angles, in the world: down is -pi/2, back is -face
	local m = (cf + 1) / 2
	o.from = -pi / 2 - (tune.forward + (tune.back - tune.forward) * m)
	o.to = -pi / 2 + (tune.back + (tune.forward - tune.back) * m)
	-- the lean back and the breath standing still
	s.cape_t = s.cape_t + dt
	local ct = s.cape_t
	o.push_x = -cf * tune.lean * o.gravity + tune.breath * k * (0.6 * sin(ct * 1.3) + 0.4 * sin(ct * 2.9))
	local n = CAPE_POINTS
	local hx, hy = cl.x[n], cl.y[n]
	CLOTH.step(cl, dt, wx, wy, o)
	-- how open the hem is: the faster it flies the wider (opens fast, closes slowly)
	if dt > 0 then
		local fly = min(1, sqrt((cl.x[n] - hx) ^ 2 + (cl.y[n] - hy) ^ 2) / dt / k / CAPE_OPEN_SPEED)
		s.cape_open = s.cape_open + (fly - s.cape_open) * min(1, dt * (fly > s.cape_open and 6 or 2.5))
	end
	-- to the shader, with the ripple toward the hem (across the chain)
	local side = s.cape_side
	for i = 1, n do
		local x, y = back(cl.x[i], cl.y[i])
		CAPE_X[i], CAPE_Y[i] = (x - ax) / side, (y - ay) / side
	end
	local wave = tune.wave * k / side
	for i = 1, n do
		local v = (i - 1) / (n - 1)
		local w = wave * sin(ct * 4 - v * 7) * v * v
		local a, b = max(1, i - 1), min(n, i + 1)
		local tx, ty = CAPE_X[b] - CAPE_X[a], CAPE_Y[b] - CAPE_Y[a]
		local l = sqrt(tx * tx + ty * ty)
		local x, y = CAPE_X[i], CAPE_Y[i]
		if l > 1e-9 then x, y = x + ty / l * w, y - tx / l * w end
		local vec = CAPE_V[math.floor((i + 1) / 2)]
		if i % 2 == 1 then vec.x, vec.y = x, y else vec.z, vec.w = x, y end
	end
	for i = 1, #CAPE_V do gui.set(s.mantello, CAPE_NAMES[i], CAPE_V[i]) end
	local sp = s.cape.spread
	CAPE_SHAPE.x, CAPE_SHAPE.y = sp[1], sp[2] + (sp[3] - sp[2]) * s.cape_open
	gui.set(s.mantello, "shape", CAPE_SHAPE)
	CAPE_C.z = 1 - s.white
	gui.set_color(s.mantello, CAPE_C)
end

-- Defeat: the weapon drops, it falls backward with X eyes (the sconfitta
-- clip), then fades. The terrain below may be gone (the crater), so nothing
-- stays resting: everything fades
local function death(s, dt)
	local t = s.morte + dt
	s.morte = t
	pose.add(s.posa, s.A.sconfitta, t, 1)
	s.alpha.w = max(0, 1 - max(0, t - s.A.sconfitta.duration - 0.3) / FADES)
	gui.set_color(s.root, s.alpha)
	if s.alpha.w == 0 then
		s.morto = true
		gui.set_enabled(s.root, false)
	end
end

-- The Cannonata over the pose (battle/cannon.lua): smaller (into the muzzle),
-- hidden (inside the cannon) or flying as the ball: only the head behind it, the
-- ball's centre at x, y + DISEGNO_H / 2, tilted by palla_giro
local CANNON_HIDE = { "braccio_a", "manina_a", "braccio_d", "manina_d", "ala", "busto", "gamba_a", "gamba_d", "presa" }
local function cannonball(s, st)
	local ball = st.palla and not s.morte
	visible(s, s.palla, ball)
	if s.ombra then visible(s, s.ombra, not ball and not st.nascosto) end
	visible(s, s.corpo, not st.nascosto)
	if st.scala then scale(s.root, s.face * st.scala, st.scala) end
	if not ball then return end
	for _, n in ipairs(CANNON_HIDE) do visible(s, s[n], false) end
	visible(s, s.coda[1][1], false)
	visible(s, s.coda[1][2], false)
	if s.mantello then visible(s, s.mantello, false) end
	visible(s, s.testa, true)
	local J = s.rig.J
	local cx, cy = J.testa[1] * s.k + s.palla_c[1], J.testa[2] * s.k + s.palla_c[2]
	pos(s.root, st.x - s.face * cx, st.y + game.DISEGNO_H / 2 - cy)
	pos(s.corpo, 0, 0)
	rot(s.corpo, 0)
	scale(s.forma, 1, 1)
	pos(s.collo, J.testa[1] * s.k, J.testa[2] * s.k)
	scale(s.collo, 1, 1)
	-- it turns around the ball's centre, not around the neck
	local a = st.palla_giro or 0
	local c, sn = cos(a), sin(a)
	local px, py = s.palla_c[1], s.palla_c[2]
	pos(s.collo, J.testa[1] * s.k + px - (px * c - py * sn), J.testa[2] * s.k + py - (px * sn + py * c))
	rot(s.collo, a)
end

function M.update(s, dt, st)
	local J = s.rig.J
	if s.morto then return end
	dt = min(dt, 1 / 20)
	s.t = s.t + dt
	local face = st.facing
	s.face = face
	scale(s.root, face, 1)
	pos(s.root, st.x, st.y)

	if s.last_y then
		local vy = (st.y - s.last_y) / max(dt, 1e-4)
		s.vy = s.vy + (vy - s.vy) * min(1, dt * 14)
		local vx = (st.x - s.last_x) / max(dt, 1e-4) * face
		if abs(vx) < 20 * s.h then s.vx = s.vx + (vx - s.vx) * min(1, dt * 8) end
	end
	local dx = s.last_x and abs(st.x - s.last_x) or 0
	s.last_x, s.last_y = st.x, st.y
	local ground = st.grounded

	-- steps: count the distance covered on the ground (not teleports)
	local runs = ground and st.moving ~= 0 and dx < s.h and not s.morte
	if runs then
		local half = math.floor(s.passo / pi)
		s.passo = (s.passo + dx / (STEP * s.h) * 2 * pi) % (2 * pi)
		-- a foot lands twice a cycle (st.sounds: only on the battlefield)
		if st.sounds and math.floor(s.passo / pi) ~= half then audio.play("passo") end
	end
	s.cammina = s.cammina + ((runs and 1 or 0) - s.cammina) * min(1, dt * 10)

	-- landing and takeoff: squash and stretch, the head nods, the tail whips
	if ground and not s.ground and s.vy < -40 then
		s.v[SQ] = s.v[SQ] - min(7, -s.vy / 40)
		s.v[HEAD] = s.v[HEAD] - min(4, -s.vy / 80)
		s.v[TAIL] = s.v[TAIL] - min(3, -s.vy / 100)
		if st.sounds then audio.play("atterra", { gain = min(1, 0.45 + -s.vy / 900) }) end
	elseif not ground and s.ground and s.vy > 20 then
		s.v[SQ] = s.v[SQ] + 4
		s.v[TAIL] = s.v[TAIL] + 2
		if st.sounds then audio.play("salto") end
	end
	s.ground = ground
	if s.ui_action then s.action_t = s.action_t + dt end

	-- the aim, toward where it faces
	local a = 0
	if st.aim then a = face > 0 and st.aim or pi - st.aim end
	if a > pi then a = a - 2 * pi end
	local para = st.paracadute and not ground and not s.morte
	-- whoever's turn it is (or who aims) holds the weapon, whoever waits now and
	-- then; dead, on the podium and hanging from the parachute (hands on the
	-- straps) no
	-- st.fermo: only idle, without weapon and without skits (the home)
	if st.turno or st.aim ~= nil or st.fermo then s.holding_weapon = false end
	-- st.posa: a clip played once from the start (Favilla showing a move,
	-- sim/missions.lua dimostra), hands free
	local posing = st.posa and s.A[st.posa]
	if st.posa ~= s.posa_name then s.posa_name, s.posa_t = st.posa, 0 end
	if posing then s.posa_t = s.posa_t + dt end
	-- st.lancio: the weapon's throw clip (lancio_mestolo, the Forge), played once from
	-- the start with the weapon in hand; a new value starts it again
	local throwing = st.lancio and s.armed[s.chosen_weapon] and s.armed[s.chosen_weapon].lancio
	if st.lancio ~= s.lancio_name then s.lancio_name, s.lancio_t = st.lancio, 0 end
	if throwing then s.lancio_t = s.lancio_t + dt end
	-- st.clip: a clip of the character's own in place of idle (Caronte, battle/ferry.lua: rema
	-- and colpo with the weapon in hand, caduto without), from the start whenever st.clip or
	-- st.clip_n changes; a clip that doesn't loop stays on its last frame
	local own = st.clip and not s.morte and ((s.armed[s.chosen_weapon] or {})[st.clip] or s.A[st.clip]) or nil
	if st.clip ~= s.clip_name or st.clip_n ~= s.clip_n then s.clip_name, s.clip_n, s.clip_t = st.clip, st.clip_n, 0 end
	if own then s.clip_t = s.clip_t + dt end
	local own_armed = own and (s.armed[s.chosen_weapon] or {})[st.clip] == own
	local in_hand = (st.turno or st.aim ~= nil or s.holding_weapon or throwing or own_armed) and not s.morte and not st.vittoria
		and not para and not posing and not (own and not own_armed)
	local aim_name = st.aim ~= nil and not s.morte and not para
	-- the clips: with the weapon in hand the _arma ones, aiming while still mira
	-- (the weapon's own if any)
	local armed = s.armed[s.chosen_weapon]
	local clip = in_hand and armed or s.A
	local frozen = aim_name and armed.mira or clip.fermo

	-- the state's pose, from the clips; on top, what depends on the game: tilt
	-- and tail with speed, the aim
	local po = s.posa
	pose.reset(po)
	local forward = st.moving * face
	local lean = -0.22 * max(-1, min(1, forward / 70)) * s.cammina
	local sq = 0
	-- running the tail moves away from the body, backward, and comes back when
	-- stopping; in the air it follows the velocity
	local cd = 0.2 * max(-1, min(1, forward / 70)) * s.cammina
	if not ground then cd = cd + max(-0.2, min(0.2, s.vy / 900)) end
	gui.set_enabled(s.para, para)

	if s.morte then
		death(s, dt)
	elseif s.ui_action == "colpito" and s.action_t < s.A.colpito.duration then
		-- hit: hit face, arms up (if they don't hold the weapon)
		pose.add(po, s.A.colpito, s.action_t, 1)
	elseif para then
		-- hanging from the straps; parachute and body swing against the velocity
		s.swing = s.swing + (-max(-0.35, min(0.35, s.vx / 400)) - s.swing) * min(1, dt * 4)
		pose.add(po, s.A.paracadute, s.t, 1)
		rot(s.para, s.swing * 0.6)
		lean = s.swing * 0.5
	elseif not ground then
		-- in the air: going up the sale pose, going down the scende one, and it
		-- stretches with speed
		local above = max(-1, min(1, s.vy / JUMP_V))
		pose.add(po, clip.aria, s.t, 1)
		pose.add(po, clip.sale, 0, above)
		pose.add(po, clip.scende, 0, -above)
		sq = min(0.2, abs(s.vy) / 900)
	elseif runs or s.cammina > 0.05 then
		-- the run: one loop of the clip per step, fading into idle
		local c = s.cammina
		pose.add(po, frozen, s.t, 1 - c)
		pose.add(po, clip.corsa, s.passo / (2 * pi) * clip.corsa.duration, c)
	elseif st.vittoria then
		pose.add(po, s.A.vittoria, s.t, 1)
	elseif posing then
		pose.add(po, posing, s.posa_t, 1)
	elseif throwing then
		pose.add(po, throwing, s.lancio_t, 1)
	elseif own then
		pose.add(po, own, s.clip_t, 1)
	elseif not st.turno and not aim_name and not st.fermo then
		-- idle, not their turn: a skit now and then
		waiting(s, dt)
	else
		pose.add(po, frozen, s.t, 1)
	end
	-- the Cannonata: curled up to jump into the cannon
	local curl = st.rannicchia
	if curl and curl > 0 then
		for name, v in pairs(CURLED) do po[name] = po[name] + (v - po[name]) * curl end
	end
	-- aiming, the head looks where you aim
	local head = po.testa
	if aim_name then head = max(-HEAD_DOWN, min(HEAD_UP, a * 0.5)) end
	if not s.morte then
		s.goal[SQ], s.goal[LEAN], s.goal[HEAD], s.goal[TAIL] = po.schiaccia + sq, lean, head, cd + po.coda
	else
		s.goal[SQ], s.goal[LEAN], s.goal[HEAD], s.goal[TAIL] = 1, 0, head, 0
	end
	face_img(s, po.face_name or "testa")
	blink(s, dt)
	springs(s, dt)

	local q = max(0.4, s.x[SQ])
	local lx = 1 + (1 - q) * 0.8
	-- the head doesn't squash (the drawing's details would look skewed): it goes
	-- down and up with the torso
	scale(s.forma, lx, q)
	rot(s.corpo, s.x[LEAN] + po.corpo)
	pos(s.corpo, -s.x[SHOVE] * s.w + po.corpo_x * s.k, po.salto * s.k)
	if s.ombra then scale(s.ombra, 1 + (1 - q) * 0.5, 0.22) end

	-- arms and legs chase the pose (so states blend gently); the legs lift in the steps
	local follow = min(1, dt * 16)
	s.braccia[1] = s.braccia[1] + (po.braccio_a - s.braccia[1]) * follow
	s.braccia[2] = s.braccia[2] + (po.braccio_d - s.braccia[2]) * follow
	-- the weapon turns around its pivot: aiming toward the aim, otherwise at rest
	-- plus the clip
	if in_hand and aim_name and not own then
		s.weapon_a = a - s.x[LEAN] - po.corpo
	elseif throwing or own_armed then
		-- the throw's whip: the clip's angle at once, no chasing; st.weapon_turn turns the clip's
		-- weapon (Caronte's strikes go where it aims, battle/ferry.lua)
		s.weapon_a = ARMI[s.chosen_weapon] + po.arma + (st.weapon_turn or 0)
	else
		s.weapon_a = s.weapon_a + (ARMI[s.chosen_weapon] + po.arma - s.weapon_a) * follow
	end
	local who_hit = in_hand and po.mostra_arma > 0.5 and (po.clip and po.clip.held_by or "braccio_a")
	local hx, hy = weapon_in_hand(s, po, in_hand, lx, q)
	-- whoever grips it follows it: the arm turns toward the grip, the little hand sits on it
	if who_hit == "braccio_a" then
		s.braccia[1] = atan2(hy - J.braccio[2] - po.braccio_a_y, hx - J.braccio[1] - po.braccio_a_x) - s.rig.toward_a
	elseif who_hit == "braccio_d" then
		s.braccia[2] = atan2(hy - J.braccio_dietro[2] - po.braccio_d_y, hx - J.braccio_dietro[1] - po.braccio_d_x) - s.rig.toward_d
	end
	s.gambe[1] = s.gambe[1] + (po.gamba_a - s.gambe[1]) * follow
	s.gambe[2] = s.gambe[2] + (po.gamba_d - s.gambe[2]) * follow
	rot(s.braccio_a, s.braccia[1])
	rot(s.braccio_d, s.braccia[2])
	rot(s.gamba_a, s.gambe[1])
	rot(s.gamba_d, s.gambe[2])
	pos(s.gamba_a, (J.gamba[1] + po.gamba_a_x) * s.k, (J.gamba[2] + po.alza_a) * s.k)
	pos(s.gamba_d, (J.gamba_dietro[1] + po.gamba_d_x) * s.k, (J.gamba_dietro[2] + po.alza_d) * s.k)
	pos(s.braccio_a, (J.braccio[1] + po.braccio_a_x) * s.k, (J.braccio[2] + po.braccio_a_y) * s.k)
	pos(s.braccio_d, (J.braccio_dietro[1] + po.braccio_d_x) * s.k, (J.braccio_dietro[2] + po.braccio_d_y) * s.k)
	pos(s.ala, (J.ala[1] + po.ala_x) * s.k, (J.ala[2] + po.ala_y) * s.k)
	if who_hit == "manina_a" then
		pos(s.manina_a, hx * s.k, hy * s.k)
		rot(s.manina_a, s.weapon_a + po.manina_a)
	else
		pos(s.manina_a, (HAND_FRONT[1] + s.rig.hand[1] + po.manina_a_x) * s.k, (HAND_FRONT[2] + s.rig.hand[2] + po.manina_a_y) * s.k)
		rot(s.manina_a, po.manina_a)
	end
	if who_hit == "manina_d" then
		pos(s.manina_d, hx * s.k, hy * s.k)
		rot(s.manina_d, s.weapon_a + po.manina_d)
	else
		pos(s.manina_d, (HAND_BACK[1] + s.rig.hand[1] + po.manina_d_x) * s.k, (HAND_BACK[2] + s.rig.hand[2] + po.manina_d_y) * s.k)
		rot(s.manina_d, po.manina_d)
	end
	rot(s.ala, po.ala)
	pos(s.busto, (J.busto[1] + po.busto_x) * s.k, (J.busto[2] + po.busto_y) * s.k)
	rot(s.busto, po.busto)
	pos(s.busto_sopra, (J.busto[1] + po.busto_x) * s.k, (J.busto[2] + po.busto_y) * s.k)
	rot(s.busto_sopra, po.busto)
	local rc = s.tail_base
	pos(s.coda[1][1], (rc[1] + po.coda_x) * s.k, (rc[2] + po.coda_y) * s.k)
	pos(s.coda[1][2], (rc[1] + po.coda_x) * s.k, (rc[2] + po.coda_y) * s.k)
	coda(s, dt, po.coda_gira)
	if s.mantello then cape(s, dt, st, po, lx, q) end
	pos(s.collo, (J.testa[1] + po.testa_x) * s.k, (J.testa[2] + po.testa_y) * s.k)
	rot(s.collo, s.x[HEAD])
	scale(s.collo, 1 / lx, 1 / q)
	pos(s.fiamma, (PT.cima[1] + (po.fiamma_x or 0)) * s.k, (PT.cima[2] + (po.fiamma_y or 0)) * s.k)
	rot(s.fiamma, po.fiamma or 0)
	local sqf = po.fiamma_schiaccia or 1
	local fx = (po.fiamma_scala_x or 1) / sqf
	local fy = (po.fiamma_scala_y or 1) * sqf
	scale(s.fiamma, fx, fy)

	-- white hit flash
	if s.flash > 0 then
		s.flash = max(0, s.flash - dt * 6)
		flash_fx(s, min(1, s.flash * 1.5))
	end
	-- the live flames: their time and the flash
	for i = 1, #s.fire_nodes do
		local n = s.fire_nodes[i]
		gui.set_color(n, FLAME.color(s.fire_col, s.t, s.fire[n], s.white))
	end

	visible(s, s.presa, in_hand and po.mostra_arma > 0.5)
	levels(s, po.clip and po.clip.layers or LEVELS)
	-- the pieces the clip shows or removes: the arms, the little hands, the head,
	-- the torso, the legs, the wing, the tail
	visible(s, s.braccio_a, po.mostra_braccio_a > 0.5)
	visible(s, s.manina_a, po.mostra_manina_a > 0.5)
	visible(s, s.braccio_d, po.mostra_braccio_d > 0.5)
	visible(s, s.manina_d, po.mostra_manina_d > 0.5)
	visible(s, s.ala, po.mostra_ala > 0.5)
	visible(s, s.testa, po.mostra_testa > 0.5)
	visible(s, s.fiamma, (po.mostra_fiamma or 1) > 0.5)
	visible(s, s.busto, po.mostra_busto > 0.5)
	visible(s, s.busto_sopra, po.mostra_busto > 0.5)
	visible(s, s.gamba_a, po.mostra_gamba_a > 0.5)
	visible(s, s.gamba_d, po.mostra_gamba_d > 0.5)
	visible(s, s.coda[1][1], po.mostra_coda > 0.5)
	visible(s, s.coda[1][2], po.mostra_coda > 0.5)
	if s.mantello then visible(s, s.mantello, po.mostra_busto > 0.5) end
	if s.palla then cannonball(s, st) end
end

function M.set_weapon(s, name)
	if s.chosen_weapon == name or not s.armi[name] then return end
	if s.chosen_weapon then gui.set_enabled(s.armi[s.chosen_weapon], false) end
	s.chosen_weapon = name
	local sc = s.grips[name] and s.grips[name].scale or 1
	scale(s.armi[name], sc, sc)
	s.weapon_l = 1
	-- dead, the weapon is gone
	gui.set_enabled(s.armi[name], not s.morte and not s.vuote)
end

-- Empty-handed (at the start of the first lesson it has no weapons): the weapon isn't shown
function M.empty_hands(s, si)
	if s.vuote == si then return end
	s.vuote = si
	if s.chosen_weapon then gui.set_enabled(s.armi[s.chosen_weapon], not s.morte and not si) end
end

-- Hit taken: white flash, push and tilt in the hit direction (dx: toward where
-- it pushes, in the world; without it, from the front), squash, head snapping,
-- tail whipping
function M.hit(s, dx)
	if s.morte then return end
	local d = (dx and dx ~= 0) and (dx > 0 and 1 or -1) * s.face or -1
	s.flash = 1
	s.v[SHOVE] = s.v[SHOVE] - 9 * d
	s.v[SQ] = s.v[SQ] - 4
	s.v[LEAN] = s.v[LEAN] - 5 * d
	s.v[HEAD] = s.v[HEAD] - 8 * d
	s.v[TAIL] = s.v[TAIL] + 4 * d
	if s.cloth then CLOTH.push(s.cloth, (dx and dx ~= 0) and (dx > 0 and 1 or -1) * s.cape.tune.hit * s.h or 0, s.cape.tune.hit * s.h * 0.4) end
	s.ui_action, s.action_t = "colpito", 0
end

-- The weapon in hand's joint (its origin at the pivot, x along the weapon): a node
-- parented here follows it (the Forge's molten drop in the ladle's bowl)
function M.weapon_joint(s, name)
	return s.armi[name or s.chosen_weapon]
end

-- The throw clip of the weapon in hand (st.lancio), or nil
function M.throw_clip(s)
	local armed = s.armed[s.chosen_weapon]
	return armed and armed.lancio
end

-- Shot fired: the weapon recoils along its axis (the body neither bends nor
-- squashes: it would move the hand off the aim), head and tail snap
function M.fire(s, kind)
	local k = kind == "shards" and 0.5 or 1
	s.v[KICK] = s.v[KICK] + 14 * k
	s.v[HEAD] = s.v[HEAD] + 3 * k
	s.v[TAIL] = s.v[TAIL] - 1.5 * k
	if s.cloth then CLOTH.push(s.cloth, -s.face * s.cape.tune.fire * k * s.h, 0) end
end

-- Lunge dash: stretches forward and bends
function M.lunge(s)
	s.v[SQ] = s.v[SQ] + 6
	s.v[LEAN] = s.v[LEAN] + 8
	s.v[HEAD] = s.v[HEAD] + 4
	s.v[TAIL] = s.v[TAIL] - 3
end

-- Defeat: the weapon drops, it falls backward and fades
function M.die(s)
	if s.morte then return end
	s.morte = 0
	s.flash = 0
	s.ui_action = nil
	flash_fx(s, 0)
	face_img(s, "testa_ko")
	gui.set_enabled(s.para, false)
end

return M
