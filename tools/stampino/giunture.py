#!/usr/bin/env python3
"""L'esame delle giunture: i contratti di tools/stampino/giunture.json rispettati
in tutte le pose vere del gioco.

Strada A (Sergio, 2 dic, docs/decisioni/personaggi.md): la corazza è un pezzo
sopra (posto `busto_sopra`) disegnato sopra la gamba davanti; sotto c'è il busto
nudo. Ogni giunto ha una zona (centro sul perno, raggio) e un tipo di contatto:

  - fusione: stessa pelle sopra e sotto, il pezzo sopra finisce senza riga
    (il corpo nudo: lo garantiscono le regole dei prompt, qui non si misura);
  - copertura: un pezzo con la sua riga copre l'altro in ogni rotazione.

Per ogni corazza, all'anca davanti: o la corazza resta fuori dalla zona (una
corazza corta, sopra l'anca resta pelle su pelle), o la copre, e allora del
busto nudo dentro la zona non si deve vedere niente fuori dalla gamba e dalla
corazza. Le pose sono quelle delle clip del personaggio campionate da
battle/pose.lua (tools/stampino/pose_gambe.lua), con la gamba un po' oltre
gli estremi (le molle la portano un filo più in là); la geometria è quella di
battle/scoria.lua (giunti, perni spostati, pezzi di battle/skins.lua).

  python3 tools/stampino/giunture.py              # l'esame (in tools/controlli/tutti.sh)
  python3 tools/stampino/giunture.py --foto DIR   # più la posa peggiore di ogni corazza

Controlla anche che nei pezzi dell'equipaggiamento non resti nessun buchino
trasparente da cui si vede il corpo (buchi.py).

Le corazze in `in_attesa` (con la scheda che le rifà) non fanno fallire l'esame:
si elencano come avvisi.
"""
import json
import math
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.dirname(os.path.dirname(QUI))
PELLI = os.path.join(RADICE, "client", "assets", "skins")
PX = 2          # pixel per unità del disegno (nel gioco 4: per l'esame basta la metà)
X0, X1, Y0, Y1 = -70, 90, -20, 170


def lua_json(codice):
    return json.loads(subprocess.check_output(["luajit", "-e", codice], cwd=RADICE).decode())


def dati(personaggio):
    """skins.lua, i punti del diavoletto e le pose del personaggio, dal codice del gioco."""
    js = r'''
package.path = "client/?.lua;" .. package.path
local function enc(v)
  local t = type(v)
  if t == "table" then
    if #v > 0 or next(v) == nil then
      local o = {} for i = 1, #v do o[i] = enc(v[i]) end return "[" .. table.concat(o, ",") .. "]"
    end
    local ks = {} for k in pairs(v) do ks[#ks + 1] = tostring(k) end table.sort(ks)
    local o = {} for _, k in ipairs(ks) do o[#o + 1] = string.format("%q", k) .. ":" .. enc(v[k]) end
    return "{" .. table.concat(o, ",") .. "}"
  elseif t == "string" then return string.format("%q", v)
  elseif t == "number" then return string.format("%.4f", v)
  elseif t == "boolean" then return tostring(v) end
  return "null"
end
io.write(enc({ skins = require("battle.skins").skins, points = require("battle.devil").points }))
'''
    d = lua_json(js)
    pose = json.loads(subprocess.check_output(
        ["luajit", os.path.join("tools", "stampino", "pose_gambe.lua"), personaggio], cwd=RADICE).decode())
    return d, pose


_cache = {}


def immagine(nome):
    if nome not in _cache:
        _cache[nome] = Image.open(os.path.join(PELLI, nome + ".png")).convert("RGBA")
    return _cache[nome]


def misurata(nome, w, h, sp):
    chiave = (nome, w, h, sp)
    if chiave not in _cache:
        im = immagine(nome).resize((w, h), Image.LANCZOS)
        _cache[chiave] = im.transpose(Image.FLIP_LEFT_RIGHT) if sp else im
    return _cache[chiave]


def metti(tela, p, giunto, perno, ang):
    """Il pezzo p (centro e misura in unità) nel giunto, girato di ang (radianti),
    come battle/scoria.lua: centro = giunto + R(ang) (p - perno spostato)."""
    dx, dy = p["x"] - perno[0], p["y"] - perno[1]
    c, s = math.cos(ang), math.sin(ang)
    cx, cy = giunto[0] + dx * c - dy * s, giunto[1] + dx * s + dy * c
    im = misurata(p["img"], max(1, round(p["w"] * PX)), max(1, round(p["h"] * PX)), bool(p.get("sp")))
    im = im.rotate(math.degrees(ang), resample=Image.BICUBIC, expand=True)
    tela.alpha_composite(im, (round((cx - X0) * PX - im.width / 2), round((Y1 - cy) * PX - im.height / 2)))


def posto(skins, look, spot):
    """I pezzi di un posto con le pelli di look, dal basso (come dress() di scoria.lua)."""
    per = {}
    for n in look:
        per[skins[n]["category"]] = skins[n]
    strati = []
    from_rep = None
    for n in look:
        p = skins[n]["pieces"].get(spot)
        if p and p["mode"] == "replace":
            from_rep = p
    if from_rep:
        strati.append(from_rep)
    for n in look:
        p = skins[n]["pieces"].get(spot)
        if p and p["mode"] != "replace":
            strati.append(p)
    return strati


def esamina(d, pose, contratti, corazza, foto=None):
    skins, pt = d["skins"], d["points"]
    base = contratti["personaggio"]
    look = [base, corazza]
    perni = pose["perni"]
    sb, sg = perni.get("busto", [0, 0]), perni.get("gamba", [0, 0])
    J_busto = (pt["bacino"][0] + sb[0], pt["bacino"][1] + sb[1])
    J_gamba = (pt["anche"][0] + sg[0], pt["anche"][1] + sg[1])
    busto, sopra, gamba = posto(skins, look, "busto"), posto(skins, look, "busto_sopra"), posto(skins, look, "gamba")
    if not sopra:
        return None
    zona = contratti["giunti"]["anca_davanti"]
    W, H = (X1 - X0) * PX, (Y1 - Y0) * PX
    margine = contratti["oltre_gli_estremi"]
    # le pose uguali (una clip ferma, le stesse pose in più clip) si guardano una volta
    angoli, viste = [], set()
    for p in pose["pose"]:
        chiave = tuple(round(p[c], 2) for c in ("busto", "busto_x", "busto_y", "gamba_a", "gamba_a_x", "alza_a"))
        if p["gamba_davanti"] and chiave not in viste:
            viste.add(chiave)
            angoli.append(p)
    ga = [p["gamba_a"] for p in angoli]
    # le pose vere più gli estremi allargati (le molle)
    extra = []
    for a in (min(ga) - margine, max(ga) + margine):
        q = dict(angoli[0]); q.update(gamba_a=a, clip="estremo", t=0)
        extra.append(q)
    peggio = None
    yy, xx = np.mgrid[0:H, 0:W]
    for q in angoli + extra:
        gb = (J_busto[0] + q["busto_x"], J_busto[1] + q["busto_y"])
        gg = (J_gamba[0] + q["gamba_a_x"], J_gamba[1] + q["alza_a"])
        t_b, t_g, t_s = (Image.new("RGBA", (W, H)) for _ in range(3))
        for p in busto:
            metti(t_b, p, gb, sb, q["busto"])
        for p in gamba:
            metti(t_g, p, gg, sg, q["gamba_a"])
        for p in sopra:
            metti(t_s, p, gb, sb, q["busto"])
        cx, cy = (gg[0] - X0) * PX, (Y1 - gg[1]) * PX
        dentro = (xx - cx) ** 2 + (yy - cy) ** 2 <= (zona["raggio"] * PX) ** 2
        a_b = np.asarray(t_b)[..., 3] > 128
        a_g = np.asarray(t_g)[..., 3] > 128
        a_s = np.asarray(t_s)[..., 3] > 128
        z = dentro & a_b
        if not z.sum():
            continue
        copre = (z & a_s).sum() / z.sum()
        scoperto = (z & ~a_s & ~a_g).sum() / z.sum()
        corta = copre < contratti["corta_se_copre_meno_di"]
        voto = 0 if corta else scoperto
        if peggio is None or voto > peggio[0]:
            peggio = (voto, q, copre, (t_b, t_g, t_s, cx, cy))
    voto, q, copre, (t_b, t_g, t_s, cx, cy) = peggio
    ok = voto <= contratti["scoperto_max"]
    if foto:
        tela = Image.new("RGBA", t_b.size, (236, 232, 224, 255))
        for t in (t_b, t_g, t_s):
            tela.alpha_composite(t)
        r = zona["raggio"] * PX
        ImageDraw.Draw(tela).ellipse((cx - r, cy - r, cx + r, cy + r), outline=(0, 160, 255, 255), width=3)
        tela.convert("RGB").save(os.path.join(foto, f"giuntura_{corazza}.png"))
    return ok, voto, copre, q


def main():
    foto = None
    if "--foto" in sys.argv:
        foto = sys.argv[sys.argv.index("--foto") + 1]
        os.makedirs(foto, exist_ok=True)
    contratti = json.load(open(os.path.join(QUI, "giunture.json")))
    d, pose = dati(contratti["personaggio"])
    corazze = sorted(n for n, s in d["skins"].items() if s["category"] == "corazza")
    falliti, avvisi, esaminate = [], [], 0
    for c in corazze:
        r = esamina(d, pose, contratti, c, foto)
        if r is None:
            # una corazza che sostituisce ancora il busto: vietato (strada A)
            falliti.append(f"{c}: non ha il pezzo busto_sopra (la corazza va sopra la gamba)")
            continue
        esaminate += 1
        ok, voto, copre, q = r
        riga = (f"{c}: all'anca resta scoperto il {voto:.0%} del busto (copre il {copre:.0%}),"
                f" clip {q['clip']}, gamba {math.degrees(q['gamba_a']):.0f} gradi")
        if ok:
            print("ok", c)
        elif c.replace("_forgiato", "") in contratti["in_attesa"]:
            avvisi.append(riga + " (in attesa di " + contratti["in_attesa"][c.replace("_forgiato", "")] + ")")
        else:
            falliti.append(riga)
    # nessun buchino dentro i pezzi: dal buco si vedrebbe il corpo (buchi.py, Sergio 2 dic)
    sys.path.insert(0, QUI)
    import buchi
    for f in buchi.pezzi():
        n = int(buchi.buchini(np.asarray(Image.open(f).convert("RGBA"))[..., 3]).sum())
        if n:
            falliti.append(f"{os.path.basename(f)}: {n} pixel di buchini (python3 tools/stampino/buchi.py)")
    for a in avvisi:
        print("AVVISO", a)
    for f in falliti:
        print("FAIL", f)
    if falliti:
        sys.exit(1)
    print(f"OK: {esaminate} corazze, {len(avvisi)} in attesa")


if __name__ == "__main__":
    main()
