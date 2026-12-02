-- The capes' tuning (battle/scoria.lua, battle/cloth.lua), one line per set
-- family (the family is in the cape's image name, mantello_<family>...). The
-- animation editor's Mantello panel writes this file ("Manda a Claude"): tune it
-- there, live, on the apprentice running, jumping and shooting.
--
-- Drawing units of the devil (it is about 200 tall), seconds, radians:
--   gravity     how fast it falls (units/s^2)
--   drag        how much the air brakes it (1/s)
--   follow      how much of the air around the runner it carries along (0-1):
--               higher, the running tugs it less
--   top_speed   no point goes faster than this from the shoulders (units/s): the brake
--   bend        how much a joint bends at most from the one before
--   back, forward  where the first segment can go from straight down
--   lean        a push backward, a share of gravity: hanging, it stays a little behind
--   turn        how fast back and front swap when the devil turns (1/s)
--   length      how long it hangs from where it is attached
--   top         how wide at the shoulders
--   hem, hem_fly   how wide at the hem hanging still and flying fast
--   at          where it is attached, moved from the skin's point (x forward, y up)
--   breath      a slow sway standing still (units/s^2)
--   wave        a ripple toward the hem (units)
--   hit, fire   the push of a hit taken and of a shot (world units per second, per character height)
-- body: the circles it doesn't go into (x, y, r, on the devil standing still), every cape.
-- Every family has the flat drawing of WB-119; the others start from the Fabbro's
-- numbers with a touch of their material: the Corvo's feathers lighter, the
-- Fornace's fireproof cloth heavier and stiffer.
return {
	families = {
		fabbro = { gravity = 4200, drag = 12, follow = 0, top_speed = 150, bend = 0.12, back = 1.45, forward = 0.45, lean = 0.16, turn = 6, length = 90, top = 49, hem = 52, hem_fly = 75, at = { -2, -8 }, breath = 0, wave = 0, hit = 9, fire = 11 },
		vuoto = { gravity = 4200, drag = 12, follow = 0, top_speed = 150, bend = 0.12, back = 1.45, forward = 0.45, lean = 0.16, turn = 6, length = 90, top = 49, hem = 52, hem_fly = 75, at = { -2, -8 }, breath = 0, wave = 0, hit = 9, fire = 11 },
		corvo = { gravity = 3600, drag = 14, follow = 0, top_speed = 150, bend = 0.14, back = 1.45, forward = 0.45, lean = 0.16, turn = 6, length = 90, top = 49, hem = 52, hem_fly = 80, at = { -2, -8 }, breath = 0, wave = 0, hit = 9, fire = 11 },
		fornace = { gravity = 4800, drag = 12, follow = 0, top_speed = 150, bend = 0.1, back = 1.45, forward = 0.45, lean = 0.16, turn = 6, length = 90, top = 49, hem = 52, hem_fly = 68, at = { -2, -8 }, breath = 0, wave = 0, hit = 9, fire = 11 },
		leviatano = { gravity = 4200, drag = 12, follow = 0, top_speed = 150, bend = 0.12, back = 1.45, forward = 0.45, lean = 0.16, turn = 6, length = 90, top = 49, hem = 52, hem_fly = 78, at = { -2, -8 }, breath = 0, wave = 0, hit = 9, fire = 11 },
	},
	body = { 8, 90, 20, 4, 64, 17, 12, 34, 10, -12, 34, 10 },
}
