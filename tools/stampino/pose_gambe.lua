-- Le pose vere del busto e della gamba davanti in tutte le clip di un personaggio,
-- campionate con battle/pose.lua (lo stesso codice del gioco): servono all'esame
-- delle giunture (tools/stampino/giunture.py), che non rifà il rig a mano.
--
--   luajit tools/stampino/pose_gambe.lua apprendista_nuovo > pose.json
--
-- Scrive un JSON: { perni = {...}, pose = { { clip, t, busto, busto_x, busto_y,
-- gamba_a, gamba_a_x, alza_a, gamba_davanti }, ... } }. gamba_davanti dice se
-- nella clip la gamba davanti si vede.
package.path = "client/?.lua;" .. package.path
local pose = require "battle.pose"
local nome = arg[1] or "apprendista_nuovo"
local A = require("battle.characters." .. nome .. ".animations")
local perni = require("battle.characters." .. nome .. ".pivots")

local function num(v) return string.format("%.4f", v) end
local nomi = {}
for n in pairs(A) do nomi[#nomi + 1] = n end
table.sort(nomi)
local out = {}
local p = pose.new()
for _, n in ipairs(nomi) do
	local c = A[n]
	local passi = 24
	for i = 0, passi do
		local t = c.duration * i / passi
		pose.reset(p)
		pose.add(p, c, t, 1)
		out[#out + 1] = string.format(
			'{"clip":"%s","t":%s,"busto":%s,"busto_x":%s,"busto_y":%s,"gamba_a":%s,"gamba_a_x":%s,"alza_a":%s,"gamba_davanti":%s}',
			n, num(t), num(p.busto), num(p.busto_x), num(p.busto_y), num(p.gamba_a), num(p.gamba_a_x), num(p.alza_a),
			p.mostra_gamba_a > 0.5 and p.mostra_busto > 0.5 and "true" or "false")
	end
end
local pv = {}
for k, v in pairs(perni) do pv[#pv + 1] = string.format('"%s":[%s,%s]', k, num(v[1]), num(v[2])) end
table.sort(pv)
io.write('{"perni":{' .. table.concat(pv, ",") .. '},"pose":[\n' .. table.concat(out, ",\n") .. "\n]}\n")
