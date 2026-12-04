#!/usr/bin/env python3
"""Misura sul telefono i bot che pensano qui o su un altro core (docs/prestazioni.md,
"Bot su un altro core").

Serve l'APK "CON I LOG" (Actions > APK su Telegram > log) e il telefono collegato con adb
(senza cavo: docs/prestazioni.md, "I log dal telefono, senza cavo"). Con quell'APK le partite
di allenamento si alternano da sole: una coi bot sull'altro core, una coi bot qui. Il gioco
scrive nel log le righe MISURA (client/ui/frames.lua); questo strumento intanto campiona ogni
pochi secondi corrente e temperatura della batteria, CPU dei thread e memoria del gioco, e alla
fine mette tutto in un rapporto che confronta le due maniere.

    python tools/prestazioni/telefono.py misura            # fino a Invio (o --minuti N)
    python tools/prestazioni/telefono.py rapporto CARTELLA  # rifà il rapporto dai file salvati

Scrive simulazione/telefono/<data>/: log.txt, campioni.jsonl, rapporto.md.
Per un confronto che vale: telefono staccato dalla corrente, stessa luminosità, almeno
4 partite (2 e 2) sulla stessa mappa, modo e difficoltà.
"""
import argparse
import datetime
import json
import pathlib
import re
import statistics
import subprocess
import sys
import threading
import time

RADICE = pathlib.Path(__file__).resolve().parents[2]
BATTERIA = "/sys/class/power_supply/battery"


def pacchetto():
    for riga in (RADICE / "client" / "game.project").read_text(encoding="utf-8").splitlines():
        m = re.match(r"\s*package\s*=\s*(\S+)", riga)
        if m:
            return m.group(1)
    sys.exit("package non trovato in client/game.project")


def adb(*args, timeout=30):
    try:
        r = subprocess.run(["adb", *args], capture_output=True, text=True, timeout=timeout, errors="replace")
    except FileNotFoundError:
        sys.exit("adb non trovato: servono gli Android Platform-Tools nel PATH")
    except subprocess.TimeoutExpired:
        return ""
    return r.stdout


def campione(pkg):
    """Un campione: ora del telefono, batteria, CPU dei thread, memoria."""
    pid = adb("shell", "pidof", pkg).strip().split(" ")[0]
    comando = (f"date +%s.%N; cat {BATTERIA}/current_now {BATTERIA}/voltage_now {BATTERIA}/temp 2>/dev/null;"
               " echo ---; dumpsys battery | grep -E 'level|temperature|voltage';")
    if pid:
        comando += f" echo ---; top -H -b -n 1 -p {pid} | tail -n +6 | head -n 12; echo ---; dumpsys meminfo {pid} | grep -E 'TOTAL PSS|TOTAL:|Native Heap|Graphics'"
    testo = adb("shell", comando)
    parti = testo.split("---")
    testa = parti[0].split()
    c = {"pid": pid or None}
    try:
        c["t"] = float(testa[0])
    except (IndexError, ValueError):
        c["t"] = time.time()
    numeri = [int(x) for x in testa[1:] if re.fullmatch(r"-?\d+", x)]
    if len(numeri) >= 2:
        # microampere e microvolt (alcuni telefoni danno i milliampere: sotto 20000 si moltiplica)
        corrente = abs(numeri[0])
        if corrente < 20000:
            corrente *= 1000
        c["watt"] = corrente / 1e6 * numeri[1] / 1e6
    if len(numeri) >= 3:
        c["gradi"] = numeri[2] / 10
    if len(parti) > 1:
        m = re.search(r"level: (\d+)", parti[1])
        if m:
            c["livello"] = int(m.group(1))
        m = re.search(r"temperature: (\d+)", parti[1])
        if m and "gradi" not in c:
            c["gradi"] = int(m.group(1)) / 10
    if len(parti) > 2:
        c["thread"] = thread_cpu(parti[2])
    if len(parti) > 3:
        m = re.search(r"TOTAL(?: PSS)?:?\s+(\d+)", parti[3])
        if m:
            c["mb"] = int(m.group(1)) / 1024
    return c


def thread_cpu(testo):
    """Le righe di top -H: { nome del thread: % di un core }. La colonna della CPU è quella
    dopo lo stato (R/S/D...), il nome del thread la penultima colonna di testo."""
    out = {}
    for riga in testo.splitlines():
        campi = riga.split()
        if len(campi) < 10 or not campi[0].isdigit():
            continue
        try:
            i = next(k for k, v in enumerate(campi) if v in ("R", "S", "D", "I", "T", "Z"))
            cpu = float(campi[i + 1].replace(",", "."))
        except (StopIteration, IndexError, ValueError):
            continue
        # dopo %CPU: %MEM, TIME+, THREAD, PROCESS
        nome = campi[i + 4] if len(campi) > i + 4 else campi[-1]
        out[nome] = out.get(nome, 0) + cpu
    return out


def misura(args):
    pkg = pacchetto()
    if "device" not in adb("devices").split("\n", 1)[-1]:
        sys.exit("nessun telefono collegato con adb (adb devices)")
    cartella = RADICE / "simulazione" / "telefono" / datetime.datetime.now().strftime("%Y-%m-%d_%H%M")
    cartella.mkdir(parents=True, exist_ok=True)
    adb("logcat", "-c")
    adb("shell", "dumpsys", "batterystats", "--reset")
    ferma = threading.Event()
    if args.minuti:
        threading.Timer(args.minuti * 60, ferma.set).start()
    threading.Thread(target=lambda: (input(), ferma.set()), daemon=True).start()
    print(f"Misuro {pkg}: gioca le partite di allenamento (almeno 4), poi premi Invio qui.")
    n = 0
    with open(cartella / "campioni.jsonl", "w", encoding="utf-8") as f:
        while not ferma.is_set():
            f.write(json.dumps(campione(pkg)) + "\n")
            f.flush()
            n += 1
            ferma.wait(args.ogni)
    (cartella / "log.txt").write_text(adb("logcat", "-d", "-v", "epoch", "-s", "defold:*", timeout=120), encoding="utf-8")
    (cartella / "batterystats.txt").write_text(adb("shell", "dumpsys", "batterystats", "--charged", pkg, timeout=120), encoding="utf-8")
    print(f"{n} campioni in {cartella}")
    rapporto(cartella)


def leggi_log(testo):
    """Le partite misurate: [{ core, t0, t1, io, bot, fine, scatti: {causa: n}, tornati }]"""
    partite, aperta = [], None
    for riga in testo.splitlines():
        m = re.match(r"\s*(\d+\.\d+)", riga)
        t = float(m.group(1)) if m else None
        if "MISURA " in riga:
            campi = dict(re.findall(r"(\w+)=(\S+)", riga.split("MISURA ", 1)[1]))
            if riga.rstrip().endswith(" inizio"):
                aperta = {"core": campi.get("core"), "t0": t, "scatti": {}, "tornati": False}
            elif aperta and "turno" in campi:
                aperta[campi["turno"]] = {k: float(v) for k, v in campi.items() if k not in ("core", "turno")}
            elif aperta and " fine " in riga:
                aperta["fine"] = {k: float(v) for k, v in campi.items() if k != "core"}
                aperta["t1"] = t
                partite.append(aperta)
                aperta = None
        elif aperta and "SCATTO" in riga:
            m = re.search(r"causa: (.*)$", riga)
            causa = m.group(1).strip() if m else "?"
            aperta["scatti"][causa] = aperta["scatti"].get(causa, 0) + 1
        elif aperta and "[pensiero]" in riga:
            aperta["tornati"] = True
    return partite


def media(valori):
    valori = [v for v in valori if v is not None]
    return statistics.fmean(valori) if valori else None


def pesata(partite, turno, campo):
    """La media di un campo sui frame di tutte le partite (pesata coi frame)."""
    tot, n = 0, 0
    for p in partite:
        x = p.get(turno)
        if x and campo in x:
            tot += x[campo] * x["n"]
            n += x["n"]
    return tot / n if n else None


def peggiore(partite, turno, campo):
    valori = [p[turno][campo] for p in partite if p.get(turno) and campo in p[turno]]
    return max(valori) if valori else None


def fmt(v, cifre=1, unita=""):
    return "n.d." if v is None else f"{v:.{cifre}f}{unita}"


def rapporto(cartella):
    cartella = pathlib.Path(cartella)
    partite = leggi_log((cartella / "log.txt").read_text(encoding="utf-8", errors="replace"))
    campioni = [json.loads(r) for r in (cartella / "campioni.jsonl").read_text(encoding="utf-8").splitlines() if r.strip()]
    for p in partite:
        p["campioni"] = [c for c in campioni if p["t0"] and p["t1"] and p["t0"] <= c["t"] <= p["t1"]]
    gruppi = {"qui": [p for p in partite if p["core"] == "qui"], "altro": [p for p in partite if p["core"] == "altro"]}
    righe = ["# Bot qui o su un altro core: misura sul telefono", "",
             f"Cartella `{cartella.name}`, {len(partite)} partite misurate "
             f"({len(gruppi['qui'])} coi bot qui, {len(gruppi['altro'])} sull'altro core).", ""]
    if len(gruppi["qui"]) < 2 or len(gruppi["altro"]) < 2:
        righe += ["**Poche partite: servono almeno 2 e 2 perché il confronto valga.**", ""]

    def colonna(nome, calcola, cifre=1, unita="", meglio=None):
        a, b = calcola(gruppi["qui"]), calcola(gruppi["altro"])
        esito = ""
        if a is not None and b is not None and meglio and abs(b - a) > 1e-9:
            esito = "meglio" if (b < a) == (meglio == "basso") else "peggio"
        diff = "" if a is None or b is None else f"{b - a:+.{cifre}f}{unita}"
        righe.append(f"| {nome} | {fmt(a, cifre, unita)} | {fmt(b, cifre, unita)} | {diff} | {esito} |")

    def dei_campioni(campo, quali=None):
        def f(ps):
            return media([c.get(campo) for p in ps for c in p["campioni"]])
        return f

    def cpu(nome):
        def f(ps):
            valori = []
            for p in ps:
                for c in p["campioni"]:
                    th = c.get("thread")
                    if th is None:
                        continue
                    valori.append(sum(th.values()) if nome is None else th.get(nome, 0))
            return media(valori)
        return f

    righe += ["| Misura | Bot qui | Altro core | Differenza | |", "|---|---|---|---|---|"]
    for turno, titolo in (("bot", "turni dei bot"), ("io", "turni tuoi")):
        colonna(f"FPS medi, {titolo}", lambda ps, t=turno: pesata(ps, t, "fps"), 1, "", "alto")
        colonna(f"Frame al 99%, {titolo}", lambda ps, t=turno: pesata(ps, t, "p99"), 2, " ms", "basso")
        colonna(f"Frame peggiore, {titolo}", lambda ps, t=turno: peggiore(ps, t, "max"), 1, " ms", "basso")
        colonna(f"Scatti al minuto, {titolo}", lambda ps, t=turno: (
            60 * sum(p[t]["scatti"] for p in ps if p.get(t)) / max(1e-9, sum(p[t]["secondi"] for p in ps if p.get(t)))
            if any(p.get(t) for p in ps) else None), 2, "", "basso")
        colonna(f"Lua per frame, media, {titolo}", lambda ps, t=turno: pesata(ps, t, "lua_medio"), 3, " ms", "basso")
        colonna(f"Lua per frame al 99%, {titolo}", lambda ps, t=turno: pesata(ps, t, "lua_p99"), 2, " ms", "basso")
        colonna(f"Lua per frame, peggiore, {titolo}", lambda ps, t=turno: peggiore(ps, t, "lua_max"), 1, " ms", "basso")
    # quanto dura davvero un turno dei bot rispetto ai suoi tick (1 = nessuna attesa)
    colonna("Tempo vero dei turni dei bot / tempo di gioco", lambda ps: (
        sum(p["bot"]["secondi"] for p in ps if p.get("bot")) / max(1e-9, sum(p["fine"]["tick_bot"] for p in ps if p.get("bot")) / 60)
        if any(p.get("bot") for p in ps) else None), 3, "", "basso")
    colonna("Frame in attesa dell'altro core, a partita", lambda ps: media([p["fine"].get("attese") for p in ps]), 1, "", "basso")
    colonna("Potenza dalla batteria", dei_campioni("watt"), 2, " W", "basso")
    colonna("Temperatura della batteria", dei_campioni("gradi"), 1, " °C", "basso")
    colonna("CPU del gioco, tutti i thread (% di un core)", cpu(None), 1, "", "basso")
    colonna("CPU del thread dei bot (pensiero)", cpu("pensiero"), 1, "", None)
    colonna("Memoria del gioco (PSS)", dei_campioni("mb"), 0, " MB", "basso")
    colonna("Memoria di Lua a fine partita", lambda ps: media([p["fine"].get("kb_lua") for p in ps]), 0, " KB", "basso")
    righe.append("")

    scatti = {}
    for nome, ps in gruppi.items():
        for p in ps:
            for causa, n in p["scatti"].items():
                scatti.setdefault(causa, {"qui": 0, "altro": 0})[nome] += n
    if scatti:
        righe += ["## Scatti per causa", "", "| Causa | Bot qui | Altro core |", "|---|---|---|"]
        righe += [f"| {c} | {v['qui']} | {v['altro']} |" for c, v in sorted(scatti.items())]
        righe.append("")
    tornati = sum(1 for p in gruppi["altro"] if p["tornati"])
    righe += ["## Partite identiche", "",
              f"Partite sull'altro core in cui i bot sono tornati a pensare qui (partita diversa o altro core muto): **{tornati}** "
              f"su {len(gruppi['altro'])}. Deve essere 0.", "",
              "## Le partite", "", "| # | Core | Secondi | Tick | FPS bot | p99 bot | Lua max bot | Attese | W | °C |", "|---|---|---|---|---|---|---|---|---|---|"]
    for i, p in enumerate(partite, 1):
        b = p.get("bot") or {}
        righe.append(f"| {i} | {p['core']} | {fmt(p['fine'].get('secondi'))} | {fmt(p['fine'].get('tick'), 0)} | {fmt(b.get('fps'))} | "
                     f"{fmt(b.get('p99'), 2)} | {fmt(b.get('lua_max'))} | {fmt(p['fine'].get('attese'), 0)} | "
                     f"{fmt(media([c.get('watt') for c in p['campioni']]), 2)} | {fmt(media([c.get('gradi') for c in p['campioni']]))} |")
    livelli = [c["livello"] for c in campioni if "livello" in c]
    if livelli:
        righe += ["", f"Batteria dal {livelli[0]}% al {livelli[-1]}% in {(campioni[-1]['t'] - campioni[0]['t']) / 60:.0f} minuti (tutta la sessione)."]
    testo = "\n".join(righe) + "\n"
    (cartella / "rapporto.md").write_text(testo, encoding="utf-8")
    print(testo)
    print(f"Rapporto in {cartella / 'rapporto.md'}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="comando", required=True)
    m = sub.add_parser("misura", help="campiona il telefono finché giochi, poi scrive il rapporto")
    m.add_argument("--minuti", type=float, default=0, help="si ferma da solo dopo N minuti (0: solo con Invio)")
    m.add_argument("--ogni", type=float, default=4, help="secondi fra un campione e l'altro")
    r = sub.add_parser("rapporto", help="rifà il rapporto da una cartella già misurata")
    r.add_argument("cartella")
    args = ap.parse_args()
    if args.comando == "misura":
        misura(args)
    else:
        rapporto(args.cartella)


if __name__ == "__main__":
    main()
