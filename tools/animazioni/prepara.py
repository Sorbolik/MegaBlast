#!/usr/bin/env python3
"""Prepara l'editor delle animazioni del diavoletto in una pagina sola.

Mette dentro tools/animazioni/editor.html i pezzi veri del diavoletto
(client/assets/devil/*.png), i perni (client/battle/devil.lua), le
pelli disegnate sullo stampino (client/battle/skins.lua), per ogni personaggio
(client/battle/characters.lua) le sue animazioni, i suoi perni spostati e le sue
impugnature (client/battle/characters/<nome>/animations.lua, pivots.lua,
grips.lua) e le sue hitbox (client/sim/body.lua), l'altezza del disegno
(client/sim/game.lua), le armi in mano (client/battle/weapons.lua, immagini
in client/assets/weapons),
la taratura del mantello (client/battle/cape_tuning.lua, immagini in client/assets/capes)
e i colori delle squadre (client/ui/ui.lua), e scrive
simulazione/animazioni/editor.html: si apre col doppio clic (Chrome o Edge
salvano direttamente nei file del gioco) e si pubblica com'è
come Artifact di claude.ai.

    python3 tools/animazioni/prepara.py
"""
import base64
import json
import re
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
QUI = Path(__file__).resolve().parent


def leggi(p):
    return (REPO / p).read_text(encoding="utf-8")


def shader_web(fp):
    """client/battle/cape.fp (GLSL 140 di Defold) in GLSL ES 1.0 per il WebGL
    dell'editor: lo stesso shader del gioco, senza copiarlo a mano."""
    righe = [r for r in fp.splitlines() if not r.startswith("#version") and r.strip() != "out vec4 out_fragColor;"]
    fp = "\n".join(righe)
    fp = re.sub(r"^in ", "varying ", fp, flags=re.M)
    fp = re.sub(r"uniform \w+\s*\{(.*?)\};", lambda m: "".join("uniform " + x.strip() + "\n" for x in m.group(1).split("\n") if x.strip()), fp, flags=re.S)
    fp = re.sub(r"\btexture\(", "texture2D(", fp).replace("out_fragColor", "gl_FragColor")
    return "#extension GL_OES_standard_derivatives : enable\nprecision highp float;\n" + fp


def main():
    diavoletto = leggi("client/battle/devil.lua")
    # le immagini che i pezzi usano (img e tinta)
    nomi = sorted(set(re.findall(r'(?:img|tint) = "([a-z0-9_]+)"', diavoletto)))
    immagini = {}
    for n in nomi:
        dati = (REPO / "client/assets/devil" / (n + ".png")).read_bytes()
        immagini[n] = "data:image/png;base64," + base64.b64encode(dati).decode()
    # le pelli dello stampino (tools/stampino/taglia.py), coi loro pezzi
    pelli = leggi("client/battle/skins.lua")
    # in SVG quelle che ce l'hanno (tools/stampino/pelli/svg, da taglia.py --tavolozza):
    # nell'editor restano nitide con lo zoom
    # i mantelli (cape = { img = ... }) sono immagini a parte, in client/assets/capes
    mantelli = sorted(set(re.findall(r'cape = \{ img = "([a-z0-9_]+)"', pelli)))
    for n in mantelli:
        dati = (REPO / "client/assets/capes" / (n + ".png")).read_bytes()
        immagini["mantelli/" + n] = "data:image/png;base64," + base64.b64encode(dati).decode()
    for n in sorted(set(re.findall(r'(?:img|tint) = "([a-z0-9_]+)"', pelli)) - set(mantelli)):
        svg = REPO / "tools/stampino/pelli/svg" / (n + ".svg")
        if svg.exists():
            immagini[n] = "data:image/svg+xml;base64," + base64.b64encode(svg.read_bytes()).decode()
            continue
        dati = (REPO / "client/assets/skins" / (n + ".png")).read_bytes()
        immagini[n] = "data:image/png;base64," + base64.b64encode(dati).decode()
    # le armi in mano (solo quelle, non i colpi), come armi/nome
    armi = leggi("client/battle/weapons.lua")
    in_mano = armi.split("shots = {")[0]
    for n in sorted(set(re.findall(r'(?:img|tint) = "([a-z0-9_]+)"', in_mano))):
        dati = (REPO / "client/assets/weapons" / (n + ".png")).read_bytes()
        immagini["armi/" + n] = "data:image/png;base64," + base64.b64encode(dati).decode()
    # gli angoli a riposo delle armi nella mano (battle/scoria.lua)
    scoria = leggi("client/battle/scoria.lua")
    blocco = re.search(r"local ARMI = \{(.*?)\n\}", scoria, re.S).group(1)
    # il personaggio di tutti nel gioco: l'editor parte con quello addosso
    personaggio = re.findall(r'"(\w+)"', re.search(r"M\.PERSONAGGIO = \{(.*?)\}", scoria).group(1))
    riposo = {n: float(v) for n, v in re.findall(r"(\w+) = (-?[0-9.]+)", blocco)}
    game = leggi("client/sim/game.lua")
    # il disegno è alto game.DISEGNO_H = REF_H * CORPO
    assert "M.DISEGNO_H = M.REF_H * M.CORPO" in game, "l'editor misura il diavoletto come sim/game.lua"
    misura = {k: float(re.search(r"M\.%s = ([0-9.]+)" % k, game).group(1)) for k in ("REF_H", "CORPO")}
    # la gravità, la corsa e il salto del gioco (pixel del mondo), per il mantello
    assert "M.U = M.REF_H / 3.612" in game and "M.GRAVITY = 25 * M.U" in game, "il mantello dell'editor misura come sim/game.lua"
    u = misura["REF_H"] / 3.612
    passo = {k: float(re.search(r"%s = ([0-9.]+) \* M\.U" % k, game).group(1)) * u for k in ("walk_speed", "jump_height")}
    squadre = re.search(r"SQUADRA = \{(.*)\}", leggi("client/ui/ui.lua")).group(1)
    colori = [[float(x) for x in c.split(",")] for c in re.findall(r"c\(([^)]*)\)", squadre)]
    # ogni personaggio coi suoi file: cambiarne uno non cambia gli altri
    nomi_p = re.findall(r"^\t(\w+) = \{$", leggi("client/battle/characters.lua"), re.M)
    personaggi = {n: {
        "animazioni": leggi("client/battle/characters/%s/animations.lua" % n),
        "perni": leggi("client/battle/characters/%s/pivots.lua" % n),
        "impugnature": leggi("client/battle/characters/%s/grips.lua" % n),
        # quanto è grande nel gioco (Caronte il doppio): l'editor ci misura le hitbox
        "scala": float((re.search(r"^\t%s = \{\n\t\tscale = ([0-9.]+)," % n, leggi("client/battle/characters.lua"), re.M)
                        or [None, 1])[1]),
    } for n in nomi_p}
    corpo = leggi("client/sim/body.lua")
    attivo = re.search(r'active = "(\w+)"', corpo).group(1)
    assert attivo == personaggio[0] and attivo in personaggi, "le hitbox del gioco sono del personaggio di tutti"
    dati = {
        "diavoletto": diavoletto,
        "personaggi": personaggi,
        "attivo": attivo,
        "pelli": pelli,
        "armi": armi,
        "armi_riposo": riposo,
        "personaggio": personaggio,
        "immagini": immagini,
        "disegno_h": misura["REF_H"] * misura["CORPO"],
        "corpo": corpo,
        "squadre": colori,
        "mantello": leggi("client/battle/cape_tuning.lua"),
        "cape_fp": shader_web(leggi("client/battle/cape.fp")),
        "gravita": 25 * u,
        "corsa": passo["walk_speed"],
        "salto": passo["jump_height"],
    }
    testo = json.dumps(dati, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    pagina = (QUI / "editor.html").read_text(encoding="utf-8")
    assert pagina.count("/*DATI*/") == 1
    pagina = pagina.replace("/*DATI*/", testo)
    uscita = REPO / "simulazione/animazioni/editor.html"
    uscita.parent.mkdir(parents=True, exist_ok=True)
    uscita.write_text(pagina, encoding="utf-8")
    print("OK: %s (%d KB)" % (uscita.relative_to(REPO), uscita.stat().st_size // 1024))


if __name__ == "__main__":
    main()
