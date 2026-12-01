-- Made by tools/grafica/armi.py, do not edit by hand.
-- The weapons in world units (shots from their center), x forward and
-- y up. For each one: image (tint: the parts in the team color), center
-- (x, y) and size (w, h). Where the hand holds them: battle/characters/<name>/grips.lua.
return {
	weapons = {
		missile = { img = "missile", tint = "missile_tinta", x = 2.50, y = -0.75, w = 28.00, h = 14.85 },
		sniper = { img = "sniper", tint = "sniper_tinta", x = 6.25, y = 0.00, w = 31.50, h = 7.77 },
		grenade = { img = "grenade", tint = "grenade_tinta", x = 4.50, y = 3.25, w = 12.00, h = 16.97 },
		shards = { img = "shards", tint = "shards_tinta", x = 5.50, y = 0.00, w = 30.00, h = 18.31 },
		punch = { img = "punch", tint = "punch_tinta", x = 5.00, y = 0.00, w = 17.00, h = 10.70 },
		sword = { img = "sword", tint = "sword_tinta", x = 18.75, y = 0.00, w = 47.50, h = 15.40 },
		teleport = { img = "teleport", tint = "teleport_tinta", x = 5.00, y = 1.25, w = 11.00, h = 11.71 },
		eagle = { img = "eagle", tint = "eagle_tinta", x = 8.25, y = -1.00, w = 24.50, h = 13.57 },
		hook = { img = "hook", tint = "hook_tinta", x = 7.00, y = -1.70, w = 16.40, h = 11.25 },
		chain = { img = "chain", tint = "chain_tinta", x = 5.00, y = 0.00, w = 26.00, h = 14.80 },
		mallet = { img = "mallet", tint = "mallet_tinta", x = 20.25, y = -0.25, w = 52.50, h = 14.95 },
		lunge = { img = "lunge", tint = "lunge_tinta", x = 16.50, y = 0.00, w = 52.00, h = 15.12 },
		bellows = { img = "bellows", tint = "bellows_tinta", x = 6.25, y = 0.00, w = 28.50, h = 16.82 },
		boomerang = { img = "boomerang", tint = "boomerang_tinta", x = 5.50, y = 3.50, w = 28.00, h = 16.64 },
		tar = { img = "tar", tint = "tar_tinta", x = 4.25, y = 3.25, w = 11.50, h = 13.69 },
		drill = { img = "drill", tint = "drill_tinta", x = 5.50, y = -0.75, w = 34.00, h = 10.76 },
		vortex = { img = "vortex", tint = "vortex_tinta", x = 4.50, y = 2.25, w = 13.00, h = 12.63 },
		cannon = { img = "cannon", tint = "cannon_tinta", x = 3.54, y = -1.00, w = 24.92, h = 18.75 },
		petard = { img = "petard", tint = "petard_tinta", x = 4.25, y = 3.25, w = 10.85, h = 19.38 },
		mestolo = { img = "mestolo", tint = "mestolo_tinta", x = 44.46, y = 1.36, w = 126.00, h = 17.71 },
		remo = { img = "remo", tint = "remo_tinta", x = 22.00, y = 0.00, w = 72.00, h = 6.31 },
	},
	pieces = {
		uncino = { img = "uncino", tint = nil, x = 5.25, y = 0.00, w = 14.50, h = 7.52 },
		cannone_grande = { img = "cannone_grande", tint = "cannone_grande_tinta", x = 6.73, y = -1.90, w = 47.35, h = 35.62 },
		palla_cannonata = { img = "palla_cannonata", tint = "palla_cannonata_tinta", x = 0.00, y = 0.00, w = 24.00, h = 24.78 },
		guscio_su = { img = "guscio_su", tint = nil, x = 0.00, y = 0.00, w = 24.00, h = 24.78 },
		guscio_giu = { img = "guscio_giu", tint = nil, x = 0.00, y = 0.00, w = 24.00, h = 24.78 },
	},
	shots = {
		razzo = { img = "razzo", tint = "razzo_tinta", x = 0.00, y = 0.00, w = 27.20, h = 14.99 },
		palla = { img = "palla", tint = "palla_tinta", x = 0.00, y = 0.00, w = 12.80, h = 13.16 },
		uovo = { img = "uovo", tint = "uovo_tinta", x = 0.00, y = 0.00, w = 17.60, h = 24.89 },
		scheggia = { img = "scheggia", tint = "scheggia_tinta", x = 0.40, y = 0.00, w = 15.20, h = 5.23 },
		globo = { img = "globo", tint = "globo_tinta", x = 0.00, y = 0.00, w = 16.00, h = 17.04 },
		giano = { img = "giano", tint = "giano_tinta", x = 0.00, y = 0.00, w = 16.00, h = 17.53 },
		falce = { img = "falce", tint = "falce_tinta", x = 0.40, y = -0.80, w = 20.00, h = 11.89 },
		fiasco = { img = "fiasco", tint = "fiasco_tinta", x = 0.00, y = 0.00, w = 17.60, h = 20.95 },
		punta = { img = "punta", tint = "punta_tinta", x = 2.00, y = 0.00, w = 23.20, h = 10.80 },
		petardo_volo = { img = "petardo_volo", tint = "petardo_volo_tinta", x = 0.00, y = 0.80, w = 13.44, h = 24.00 },
		voragine_volo = { img = "voragine_volo", tint = "voragine_volo_tinta", x = 0.00, y = 0.00, w = 16.00, h = 15.54 },
	},
}
