-- The pivots of caronte moved in the animation editor (tools/animazioni)
-- (only this character's: the others have their own file), in drawing
-- units: per slot, how far the point the piece turns around moves relative to
-- the skeleton (battle/devil.lua). The slot's pieces, base and skins, move the
-- opposite way: still, they stay where they are.
return {
	busto = { -2.3, -14.2 },
	testa = { 18.9, -7.6 },
	braccio = { 2.6, 20.7 },
	braccio_dietro = { -1.8, 20.5 },
	gamba = { -9.1, 9.2 },
	gamba_dietro = { -11.1, 7.5 },
	ala = { -0.9, -7.7 },
	coda = { -3.9, 3.9 },
}
