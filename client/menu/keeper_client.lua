-- A girone's keeper beaten the first time becomes your client (Sergio, 2 Dec, proposal 4A of
-- https://claude.ai/artifact/HSo8KzTFFXKYHUtsKAB9JP: «dobbiamo fare capire in una volta sola il fatto
-- che hai sbloccato gli incarichi»). Over the end of the level, before its stars: on the paper of the
-- Smith's tickets the keeper's bust asking (Codex, WB-086), its words, and its welcome order already
-- full (the girone's levels gave the material, sim/orders.lua campaign_won); CONSEGNA delivers it on
-- the spot (the same delivery as the BOTTEGA's, sim/progress.lua consegna): the bust is happy, the
-- rows of what it paid, and a line says the commesse are open. AVANTI and the end of the level shows.
--
--   local kc = keeper_client.new(prof, campagna)  -- campagna: profile.missione's gain.campagna
--   keeper_client.on_input(kc, action_id, action) -> "chiuso" once it is over, else nil
--   keeper_client.destroy(kc)

local ui = require "ui.ui"
local kit = require "ui.kit"
local audio = require "ui.audio"
local orders = require "sim.orders"
local profile = require "menu.profile"
local orders_ui = require "menu.orders_ui"
local delivery = require "menu.orders_delivery"
local illustrations = require "ui.illustrations"
local T = require("lang.text").keeper_client
local common = require("lang.text").common

local M = {}

local KC = kit.C
-- the measures (1280 x 720): the sheet, the bust on its left, the words, the card or the rows on the right
local SHEET = { x = 640, y = 330, w = 1000, h = 380 }
local BUST = { x = 270, y = 318, w = 216, h = 286 }
local WORDS = { x = 420, y = 196, w = 440, size = 26, gap = 36 }
local CARD = { x = 910, y = 196 }
local ROWS = { x = 870, y = 214, gap = 58, icon = 44 }
-- the line that says the orders are open: under the words, on the sheet
local OPEN = { x = 420, y = 470 }

local function vec(x, y) return vmath.vector3(x, y, 0) end

local function bust(kc, face)
	if kc.bust then gui.delete_node(kc.bust) end
	local a = { busts = kc.busts }
	kc.bust = orders_ui.bust_node(a, kc.g.node, kc.client, face, BUST.x, 720 - BUST.y, BUST.w, BUST.h)
end

local function words(kc, text)
	for _, n in ipairs(kc.lines or {}) do gui.delete_node(n) end
	kc.lines = {}
	for i, line in ipairs(kit.wrap(kc.g, text, WORDS.size, WORDS.w)) do
		kc.lines[i] = kit.text(kc.g, line, WORDS.x, WORDS.y + i * WORDS.gap, WORDS.size, KC.INK)
	end
end

local function build(kc)
	M.destroy(kc)
	kc.buttons, kc.bust, kc.lines = {}, nil, nil
	kc.root = gui.new_box_node(vec(0, 0), vec(0, 0))
	gui.set_visible(kc.root, false)
	local g = { node = kc.root, ox = 0, oy = 720 }
	kc.g = g
	-- (the way on where every screen has it: the bottom right corner)
	kc.right = kit.anchor(1280, 720, gui.ANCHOR_RIGHT, gui.ANCHOR_BOTTOM)
	-- the veil over the end of the level, then the sheet
	kit.rect(g, -400, 0, 2080, 720, vmath.vector4(0.04, 0.03, 0.04, 0.82))
	local sheet = kit.group(g, SHEET.x, SHEET.y)
	kit.paper(sheet.node, SHEET.w, SHEET.h)
	local o = kc.order and orders.find(kc.prof, kc.order)
	bust(kc, kc.rows and "contento" or "chiede")
	kit.text(g, T.name[kc.client], BUST.x, BUST.y + BUST.h / 2 + 34, 26, KC.HOT, "middle", 1)
	if kc.rows then
		words(kc, T.thanks[kc.client])
		for i, r in ipairs(kc.rows) do
			local icon, text, n = delivery.row_of(r)
			if icon then
				local y = ROWS.y + (i - 1) * ROWS.gap
				kit.piece(g, icon, ROWS.x, y, ROWS.icon)
				kit.text(g, n, ROWS.x + 34, y + 8, 22, KC.INK, "start", 0.5)
				kit.text(g, text, ROWS.x + 74, y + 8, 18, KC.INK)
			end
		end
		kit.text(g, T.open, OPEN.x, OPEN.y, 22, KC.HOT, "start", 1)
		local go = kit.action(kc.right, common.next, 930, 560, 270, 84, { icon = "az_via" })
		kit.button(kc.buttons, go, "avanti", { main = true })
	else
		words(kc, T.ask[kc.client])
		-- the welcome order, pinned at the right: already full
		if o then orders_ui.client_card({ prof = kc.prof, buttons = {}, busts = kc.busts }, g, o, CARD.x, CARD.y) end
		local go = kit.action(kc.right, T.deliver, 930, 560, 270, 84, { icon = "az_consegna" })
		kit.button(kc.buttons, go, "consegna", { main = true })
	end
end

function M.new(prof, campagna)
	local kc = { prof = prof, client = campagna.cliente, order = campagna.commessa, busts = {} }
	build(kc)
	audio.play("finestra")
	return kc
end

function M.on_input(kc, action_id, action)
	local ui_action = ui.touch(kc.buttons, action_id, action)
	if ui_action == "consegna" then
		local rows = kc.order and profile.act(kc.prof, { k = "consegna", n = kc.order })
		-- (not deliverable: nothing to show, the BOTTEGA has it)
		if not rows then return "chiuso" end
		audio.play("commessa_premio")
		kc.rows = rows
		build(kc)
	elseif ui_action == "avanti" then
		return "chiuso"
	end
	-- (every tap is the scene's while it shows)
	return nil
end

function M.destroy(kc)
	if kc.root then gui.delete_node(kc.root) end
	if kc.right then gui.delete_node(kc.right.node) end
	for _, b in ipairs(kc.busts) do illustrations.client_release(b[1], b[2]) end
	kc.root, kc.right, kc.busts = nil, nil, {}
end

return M
