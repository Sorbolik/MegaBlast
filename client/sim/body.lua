-- The imp's body in the simulation, in world pixels measured from the center
-- of the feet, for each character. The animation editor writes it
-- (tools/animazioni), but it is physics: the game uses the active character's
-- (everyone's, battle/scoria.lua M.PERSONAGGIO), for everyone, server included;
-- the other characters' change nothing until one becomes active. Not the drawing
-- (which is game.DISEGNO_H tall).
--   walk: the walking capsule (terrain, pushes between robots, crates, who stands on whom)
--   hit: where you get hit (projectiles, explosions, sword, punch, lunge, orbs): a circle on
--     the head (center above the feet) and a capsule on the body, standing on the feet
--     (Sergio, 30 Nov 2026). A precise shot on the head is a headshot (config.lua HEADSHOT).
return {
	active = "apprendista_nuovo",
	apprendista_nuovo = { walk = { width = 20, height = 46.2 }, hit = { head = { radius = 13, center = 42 }, body = { width = 34, height = 34 } } },
	apprendista = { walk = { width = 20, height = 46.2 }, hit = { head = { radius = 13, center = 42 }, body = { width = 34, height = 34 } } },
	-- Caronte, the boss: twice the apprentice (Sergio, 1 Dec 2026), also where he gets hit
	caronte = { walk = { width = 41, height = 120.9 }, hit = { head = { radius = 22.6, center = 112.2 }, body = { width = 65.5, height = 93.6 } } },
	favilla = { walk = { width = 20, height = 46.2 }, hit = { head = { radius = 13, center = 42 }, body = { width = 34, height = 34 } } },
}
