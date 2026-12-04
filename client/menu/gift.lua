-- The gift of a girone's BOTTEGA (Sergio, 30 Nov: «non farei un livello, ma un regalo ... puoi
-- scegliere tra 3 pezzi», preview https://claude.ai/artifact/YBv6YoyfqCLLFHmd7TaomA): it opens
-- from the BOTTEGA's coin on the girone's board, once the girone's secret is found
-- (sim/wallet.lua, board_gift). It is the ZAINO with three pieces only: on the left the
-- apprentice, in the middle the three cards one under the other with the Smith beside
-- them, on the right the stats. A tap tries a piece on (stats compared), PRENDI makes it
-- yours and wears it; the other two go and the screen says so, AVANTI goes back to the
-- board. Leaving without picking keeps the gift for later.
--
--   local s = gift.new(prof, id, color)          -- id: the girone ("limbo")
--   gift.update(s, dt)
--   gift.on_input(s, action_id, action) -> "indietro" or nil
--   gift.destroy(s)

local ui = require "ui.ui"
local kit = require "ui.kit"
local coins = require "ui.coins"
local screen = require "ui.screen"
local audio = require "ui.audio"
local scoria = require "battle.scoria"
local profile = require "menu.profile"
local wallet = require "sim.wallet"
local progress = require "sim.progress"
local gear_ui = require "menu.gear_ui"
local outline = require "menu.outline"
local sheen = require "ui.sheen"
local T = require("lang.text").gift
local TB = require("lang.text").backpack
local common = require("lang.text").common

local M = {}

local KC = kit.C
-- the three cards, one under the other; the Smith beside them
local CARD_X, CARD_Y, CARD_GAP = 430, 173, 10
local SMITH_X, SMITH_Y, FACE = 745, 190, 96
local GROUPS = { "left", "mid", "rt", "right", "low" }

local function copy(t)
	if type(t) ~= "table" then return t end
	local o = {}
	for k, v in pairs(t) do o[k] = copy(v) end
	return o
end

-- the Smith's face in a round, d wide, its top left at (x, y) of g
local function smith(g, x, y, d, face)
	kit.pic(g, "tondo_oro", x - 4, y - 4, d + 8, d + 8)
	local clip = gui.new_pie_node(vmath.vector3(x + d / 2 - g.ox, g.oy - (y + d / 2), 0), vmath.vector3(d - 6, d - 6, 0))
	gui.set_clipping_mode(clip, gui.CLIPPING_MODE_STENCIL)
	gui.set_adjust_mode(clip, gui.ADJUST_FIT)
	gui.set_parent(clip, g.node)
	local img = gui.new_box_node(vmath.vector3(0, 0, 0), vmath.vector3(d, d, 0))
	gui.set_adjust_mode(img, gui.ADJUST_FIT)
	gui.set_texture(img, "ritratti")
	gui.play_flipbook(img, face)
	gui.set_parent(img, clip)
end

-- the pieces to pick from: the cards, the piece tried on the apprentice, its stats
local function picking(s)
	local p = s.prof
	local a = profile.active_loadout(p)
	local try = s.sel and { s.sel.set, s.sel.slot } or nil
	local gear, look = gear_ui.tried(s, a, try)
	s.gear_on = gear
	gear_ui.devil(s, s.left, 215, 600, 395, look)
	gear_ui.light_try(s, try)
	if try then
		kit.text(s.left, kit.upper(TB.trying), 24, 184, 20, KC.HOT, "start", 0.5)
		kit.text(s.left, kit.upper(TB.trying_line), 24, 206, 16, KC.SAND, "start", 0.5)
	end
	local g = s.mid
	s.sheen = sheen.new(g, 330, 1050)
	for i, pc in ipairs(s.gift.pieces) do
		local y = CARD_Y + (i - 1) * (gear_ui.CARD_H + CARD_GAP)
		local sel = s.sel == pc
		local card = gear_ui.card(g, CARD_X, y, { set = pc.set, slot = pc.slot, level = s.gift.level, lit = 0, sel = sel, sheen = s.sheen })
		if sel then gui.set_position(card.node, gui.get_position(card.node) + vmath.vector3(0, 5, 0)) end
		kit.zone(g, s.buttons, CARD_X, y, gear_ui.CARD_W, gear_ui.CARD_H, "pezzo:" .. i)
	end
	smith(g, SMITH_X, SMITH_Y, FACE, try and "fabbro_spiega" or "fabbro_fiera")
	kit.text(g, T.smith, SMITH_X + FACE + 12, SMITH_Y + 40, 22, KC.HOT, "start", 1)
	local lines = #s.gift.pieces == 0 and T.nothing_left or try and T.say_try or T.say_pick
	for i, line in ipairs(lines) do kit.text(g, line, SMITH_X, SMITH_Y + FACE + 28 + (i - 1) * 27, 20, KC.SAND) end

	local a2
	if try then
		a2 = copy(a)
		a2.gear[try[2]] = try[1]
	end
	gear_ui.stats_short(s, s.rt, 1040, 106, 210, a, a2)

	local room = screen.width() - (1280 - 980) - 24 - 140
	local voucher = #s.gift.pieces == 0
	kit.foot_text(s.low, voucher and T.hint_voucher or TB.hint_try, 140, 652, 21, KC.SAND, room)
	kit.foot_text(s.low, T.hint_one, 140, 680, 17, KC.MUTE, room)
	if s.sel then gear_ui.outside(s.mid, s.buttons, "fuori") end
	local ready = try ~= nil or voucher
	s.action = kit.action(s.right, T.take, 980, 628, 276, 80, { icon = "az_indossa", size = 44, off = not ready })
	kit.button(s.buttons, s.action, "prendi", { main = true, spento = not ready })
end

-- taken: the piece alone in the middle, the Smith over it
local function taken(s)
	local g = s.mid
	smith(g, 640 - FACE / 2, 150, FACE, "fabbro_ride")
	kit.text(g, T.yours, 640 + 2, 300 + 3, 48, KC.INK, "middle", 1)
	kit.text(g, T.yours, 640, 300, 48, KC.HOT, "middle", 1)
	if s.took then
		s.sheen = sheen.new(g, 330, 1050)
		gear_ui.card(g, 640 - gear_ui.CARD_W / 2, 350, { set = s.took.set, slot = s.took.slot, level = s.gift.level, lit = 0, sel = true, sheen = s.sheen })
		kit.text(g, T.in_backpack, 640, 530, 20, KC.SAND, "middle")
	else
		kit.piece(g, "buono", 640, 400, 72)
		kit.text(g, T.voucher, 640, 480, 20, KC.SAND, "middle")
	end
	local room = screen.width() - (1280 - 980) - 24 - 140
	kit.foot_text(s.low, T.closed, 140, 652, 21, KC.SAND, room)
	kit.foot_text(s.low, T.one_each, 140, 680, 17, KC.MUTE, room)
	s.action = kit.action(s.right, common.next, 980, 628, 276, 80, { icon = "az_indossa", size = 44 })
	kit.button(s.buttons, s.action, "indietro", { main = true })
end

local function build(s)
	if s.head then kit.header_delete(s.head) end
	for _, k in ipairs(GROUPS) do
		if s[k] then gui.delete_node(s[k].node) end
		s[k] = nil
	end
	s.buttons, s.figure, s.action, s.sheen, s.outline, s.pose = {}, nil, nil, nil, nil, nil
	s.head = kit.header(s.buttons, T.title, KC.PURPLE, "indietro", T.back)
	kit.text(s.head.top_left, T.sub, 36, 104, 17, KC.MUTE, "start", 0.5)
	s.wallet = coins.wallet(s.real.scaglie or 0, s.real.ossidiana or 0, kit.group(s.head.top_right, 1110, 44).node, 0, 0)
	coins.vouchers(s.wallet, s.real.buoni or 0)
	s.left = kit.anchor(0, 0, gui.ANCHOR_LEFT)
	s.mid = kit.anchor(0, 0)
	s.rt = kit.anchor(1280, 0, gui.ANCHOR_RIGHT)
	s.right = kit.anchor(1280, 720, gui.ANCHOR_RIGHT, gui.ANCHOR_BOTTOM)
	s.low = kit.anchor(0, 720, gui.ANCHOR_LEFT, gui.ANCHOR_BOTTOM)
	if s.done then
		taken(s)
	else
		picking(s)
		gear_ui.swap_check(s, s.left, s.gear_on, 215, 600, 395, false)
	end
end

function M.new(prof, id, color)
	local s = { real = prof, id = id, colore = color or ui.C.SQUADRA[1] }
	s.gift = wallet.board_gift(prof, id) or { level = 1, pieces = {} }
	-- the apprentice and the stats are shown as if the three pieces were already yours at
	-- the gift's level (gear_ui reads levels from s.prof): a copy, the real profile untouched
	s.prof = copy(prof)
	for _, pc in ipairs(s.gift.pieces) do
		s.prof.posseduti[wallet.key(pc.set, pc.slot)] = true
		s.prof.pezzi[wallet.key(pc.set, pc.slot)] = s.gift.level
	end
	s.back = kit.scene(250, 420, { accent = KC.PURPLE, bg = "camerino" })
	build(s)
	return s
end

function M.update(s, dt)
	if s.figure then scoria.update(s.figure, dt, s.st) end
	if s.outline then outline.update(s.outline) end
	if s.sheen then sheen.update(s.sheen, dt) end
end

local function take(s)
	local p = s.real
	local pc = s.sel
	if not profile.act(p, { k = "regalo", girone = s.id, set = pc and pc.set, slot = pc and pc.slot }) then return end
	if pc then
		-- worn at once, on the loadout in use
		profile.active_loadout(p).gear[pc.slot] = pc.set
		profile.act(p, progress.backpack(p))
		local a = profile.active_loadout(p)
		scoria.set_player(scoria.look_of(a.gear, profile.tier(p, a)))
	end
	audio.play("compra")
	s.took, s.done, s.sel = pc, true, nil
end

function M.on_input(s, action_id, action)
	local ui_action = ui.touch(s.buttons, action_id, action)
	if not ui_action then return nil end
	if ui_action == "indietro" then return ui_action end
	local kind, x = ui_action:match("^(%a+):?(.*)$")
	if kind == "pezzo" then
		s.sel = s.gift.pieces[tonumber(x)]
	elseif kind == "fuori" then
		s.sel = nil
	elseif kind == "prendi" then
		take(s)
	end
	build(s)
	return nil
end

function M.destroy(s)
	outline.off()
	kit.header_delete(s.head)
	for _, k in ipairs(GROUPS) do
		if s[k] then gui.delete_node(s[k].node) end
	end
	kit.scene_drop(s.back)
end

return M
