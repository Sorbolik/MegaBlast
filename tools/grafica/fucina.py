# I pezzi e gli sfondi dell'interfaccia "Fucina contro Abisso" (client/ui/kit.lua),
# dai disegni di Codex (art/WB-022, i pezzi piccoli di art/WB-029).
#   python3 tools/grafica/fucina.py
# Scrive:
#   client/assets/fucina/*.png          i pezzi senza il verde, per l'atlante fucina.
#       Un pezzo lungo (primario, piastre, scheggia, piastrina) e' in tre parti:
#       _sx e _dx interi, _cx il mezzo, che il gioco allunga solo in largo. Cosi' i
#       bordi non si deformano mai e restano al doppio della misura sullo schermo.
#       Il pannello e' in nove parti (angoli interi, lati allungati in un verso).
#   client/assets/fette/*.png, client/ui/fette.atlas, client/ui/slices.lua   le nove fette
#       dei gironi (art/WB-026)
#   client/paintings/backdrops/*.jpg, client/ui/backdrops.lua   gli sfondi dei menu
#       (art/WB-028 e la campagna di art/WB-027)
#   client/paintings/clients/*.jpg     i busti dei clienti delle Commesse (WB-086, WB-087)
#   client/ui/pieces.lua                le misure di ogni pezzo (generato)
#   client/ui/fucina.atlas              l'atlante (generato)
# Servono numpy, scipy e Pillow.
import math
import os
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter
from scipy import ndimage as ndi

QUI = os.path.dirname(os.path.abspath(__file__))
RADICE = os.path.join(QUI, "..", "..")
ART = os.path.join(RADICE, "art")
OUT = os.path.join(RADICE, "client", "assets", "fucina")


def senza_verde(percorso):
    a = np.array(Image.open(percorso).convert("RGB")).astype(float)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    m = np.maximum(r, b)
    ex = g - m
    alfa = 1 - np.clip((ex - 30) / 110, 0, 1)
    g2 = np.where(ex > 0, m, g)
    return np.dstack([r, g2, b, alfa * 255]).astype(np.uint8)


def pezzi(o, minimo=2000):
    lab, _ = ndi.label(ndi.binary_dilation(o[..., 3] > 40, iterations=3))
    res = []
    for i, sl in enumerate(ndi.find_objects(lab)):
        if (lab[sl] == i + 1).sum() < minimo:
            continue
        res.append((sl[0].start, sl[1].start, o[sl]))
    return res


def caldo(arr):
    a = arr.astype(float)
    lum = a[..., :3].mean(axis=2)
    tappe = [(0, (242, 100, 25)), (22, (242, 100, 25)), (38, (77, 33, 16)), (60, (92, 40, 18)), (110, (255, 183, 3)), (255, (255, 230, 150))]
    out = a.copy()
    for c in range(3):
        out[..., c] = np.interp(lum, [s[0] for s in tappe], [s[1][c] for s in tappe])
    return out.astype(np.uint8)


def alta(arr, h):
    im = Image.fromarray(arr, "RGBA")
    if im.size[1] > h:
        im = im.resize((round(im.size[0] * h / im.size[1]), h), Image.LANCZOS)
    return im


def salva(im, nome):
    im.save(os.path.join(OUT, nome + ".png"), optimize=True)


MISURE = {}
BUSTI = os.path.join(RADICE, "client", "paintings", "clients")


def intero(nome, arr, h):
    im = alta(arr, h)
    salva(im, nome)
    MISURE[nome] = (im.size[0], im.size[1])


def tre(nome, arr, h, capo=0.24):
    """Un pezzo lungo in tre parti: i due capi interi e la striscia in mezzo."""
    im = alta(arr, h)
    w = im.size[0]
    c = round(w * capo)
    salva(im.crop((0, 0, c, h)), nome + "_sx")
    salva(im.crop((w - c, 0, w, h)), nome + "_dx")
    # il mezzo intero, non una colonna ripetuta: i pezzi sono storti apposta, e solo
    # cosi' i bordi continuano senza scalini dove un capo finisce (Sergio, 12 nov)
    salva(im.crop((c, 0, w - c, h)), nome + "_cx")
    MISURE[nome] = (w, h, c)
    if nome not in ("barra_stendardo", "barra_stendardo_chiara", "solco", "filo_fondo", "filo_bordo"):    # (sfumati)
        SPAZI[nome] = spazio(im)


SPAZI = {}


def spazio(im):
    """Dove c'e' piu' spazio per scrivere su un pezzo lungo: il rettangolo piu' grande
    di tinta piena, lontano da bordo, borchie e graffi (Sergio, 12 nov: le scritte
    dove c'e' piu' spazio, mai sui bordi). Torna i margini (sinistra, alto, destra, basso)."""
    a = np.asarray(im).astype(float)
    h, w = a.shape[:2]
    tinta = np.median(a[int(h * 0.4):int(h * 0.6), int(w * 0.35):int(w * 0.65), :3].reshape(-1, 3), axis=0)
    piena = (a[..., 3] > 250) & (np.abs(a[..., :3] - tinta).sum(axis=2) < 36)
    piena = ndi.binary_erosion(piena, iterations=max(2, h // 40))
    meglio, dove = 0, (0, 0, w, h)
    alte = np.zeros(w, int)
    for y in range(h):
        alte = np.where(piena[y], alte + 1, 0)
        pila = []
        for x in range(w + 1):
            v = alte[x] if x < w else 0
            da = x
            while pila and pila[-1][1] >= v:
                da, alt = pila.pop()
                # alto almeno il 42% del pezzo: ci stanno un nome e la sua riga
                if alt >= h * 0.42 and alt * (x - da) > meglio:
                    meglio, dove = alt * (x - da), (da, y - alt + 1, x, y + 1)
            pila.append((da, v))
    return (dove[0], dove[1], w - dove[2], h - dove[3])


def nove(nome, arr, lato, angolo=0.2):
    im = alta(arr, lato).resize((lato, lato), Image.LANCZOS)
    c = round(lato * angolo)
    xs = [(0, c), (c, lato - c), (lato - c, lato)]
    k = 1
    for (y0, y1) in xs:
        for (x0, x1) in xs:
            p = im.crop((x0, y0, x1, y1))
            salva(p, "%s_%d" % (nome, k))
            k += 1
    MISURE[nome] = (lato, lato, c)


def fai_pezzi():
    p = os.path.join(ART, "WB-022")
    # (il lingotto di WB-022 non c'e' piu': il pulsante primario e' quello di WB-052)
    tre("scheggia", pezzi(senza_verde(os.path.join(p, "pezzo_ghiaccio.png")))[0][2], 200, 0.2)
    pan = pezzi(senza_verde(os.path.join(p, "pezzo_pannello.png")))[0][2]
    # (pannello e pannello_caldo: la card minimale disegnata in vettori, fai_card_filo;
    # di questo foglio resta la targa chiara alta, un ritratto)
    # (il pannello e' piu' scuro delle piastre: schiarito prima, cosi' viene avorio)
    su = pan.astype(float)
    su[..., :3] = np.where(su[..., :3].mean(axis=2, keepdims=True) > 18, su[..., :3] + 30, su[..., :3])
    nove("pannello_chiaro", chiaro(np.clip(su, 0, 255).astype(np.uint8)), 480)
    cs = sorted(pezzi(senza_verde(os.path.join(p, "pezzo_piastre.png"))), key=lambda t: t[0])
    for nome, t in zip(["piastra_freccia", "piastra_storta", "piastra_stendardo"], cs):
        tre(nome, t[2], 200)
    tre("piastra_calda", caldo(cs[1][2]), 200)
    cs = pezzi(senza_verde(os.path.join(p, "pezzo_piccoli.png")), 800)
    ymid = np.mean([t[0] for t in cs])
    su = sorted([t for t in cs if t[0] < ymid], key=lambda t: t[1])
    giu = sorted([t for t in cs if t[0] >= ymid], key=lambda t: t[1])
    tre("piastrina", su[0][2], 120, 0.3)
    tre("piastrina_calda", caldo(su[0][2]), 120, 0.3)
    tre("piastrina_chiara", chiaro(su[0][2]), 120, 0.3)
    for nome, t in zip(["indietro", "brace", "fiamma"], su[1:]):
        intero(nome, t[2], 120)
    # (la scaglia e la gemma di questo foglio sono state rifatte con WB-072: fai_monete)
    for nome, t in zip(["brace_spenta", "lucchetto"], giu):
        intero(nome, t[2], 120)


def fai_monete():
    """Le monete e il buono del Fabbro di WB-072 (Sergio, 18 nov): l'Ossidiana del primo giro
    (monete_2: la gemma sfaccettata nera e viola col filo magenta), la Scaglia e il buono del
    secondo giro (scavate_2: fiammella e martello scavati dentro), tutti alti uguali."""
    p = os.path.join(ART, "WB-072")
    primo = sorted(pezzi(senza_verde(os.path.join(p, "monete_2.png"))), key=lambda t: t[1])
    secondo = sorted(pezzi(senza_verde(os.path.join(p, "scavate_2.png"))), key=lambda t: t[1])
    intero("gemma", primo[0][2], 120)
    intero("scaglia", secondo[0][2], 120)
    intero("buono", secondo[1][2], 120)


def fai_commesse():
    """I materiali delle Commesse (WB-084, 23 nov): materiali_a_1 (due file da tre) e
    materiali_b_2 (i frammenti di famiglia sono in fai_frammenti).
    Il verde si toglie solo fuori dalla china (l'Acqua dello Stige e il Leviatano sono verdi
    dentro). Ognuno al centro di un quadrato, cosi' in una griglia hanno tutti lo stesso
    ingombro: 192 px, il doppio della misura piu' grande sullo schermo (96)."""
    p = os.path.join(ART, "WB-084")

    def fuori(percorso):
        rgb = np.array(Image.open(percorso).convert("RGB"))
        o = senza_verde(percorso)
        lab, _ = ndi.label(o[..., 3] < 255)
        bordo = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
        sfondo = np.isin(lab, bordo[bordo > 0])
        o[~sfondo, :3] = rgb[~sfondo]
        o[~sfondo, 3] = 255
        return o

    def quadrato(nome, arr, lato=192):
        im = Image.fromarray(arr, "RGBA")
        k = (lato - 4) / max(im.size)
        im = im.resize((round(im.size[0] * k), round(im.size[1] * k)), Image.LANCZOS)
        q = Image.new("RGBA", (lato, lato), (0, 0, 0, 0))
        q.paste(im, ((lato - im.size[0]) // 2, (lato - im.size[1]) // 2))
        salva(q, nome)
        MISURE[nome] = (lato, lato)

    a = pezzi(fuori(os.path.join(p, "materiali_a_1.png")))
    assert len(a) == 6, len(a)
    ymid = np.mean([t[0] for t in a])
    a = sorted([t for t in a if t[0] < ymid], key=lambda t: t[1]) + sorted([t for t in a if t[0] >= ymid], key=lambda t: t[1])
    b = sorted(pezzi(fuori(os.path.join(p, "materiali_b_2.png"))), key=lambda t: t[1])
    assert len(b) == 5, len(b)
    nomi = ["scoria", "piuma", "vento", "grandine", "scheggia", "stige", "tomba", "sangue", "sabbia", "pece", "ghiaccio"]
    for nome, t in zip(nomi, a + b):
        quadrato("materiale_" + nome, t[2])



def fai_frammenti(lato=192):
    """I frammenti di famiglia di WB-116 (Sergio, 1 dic: la strada A, la scheggia strappata
    dalla corazza del set, e il secondo foglio): cinque schegge in fila nell'ordine corvo,
    fabbro, fornace, leviatano, vuoto, ognuna con la sua schegginetta. Sfondo magenta:
    l'alfa viene dalla distanza dal magenta del foglio, che nei pixel di bordo si toglie
    dal colore (niente frange rosa), e il contorno di fuori torna a china. Le schegge si
    separano per colonne vuote (cosi' la schegginetta resta con la sua). Ognuna al centro
    di un quadrato di 192 px, il doppio della misura piu' grande sullo schermo (96),
    ridotta premoltiplicata."""
    im = np.asarray(Image.open(os.path.join(ART, "WB-116", "frammenti_2.png")).convert("RGB")).astype(float)
    bordo = np.concatenate([im[0], im[-1], im[:, 0], im[:, -1]])
    fondo = np.median(bordo, axis=0)
    d = np.sqrt(((im - fondo) ** 2).sum(axis=2))
    al = np.clip((d - 40.0) / 70.0, 0, 1)
    # niente pulviscolo: solo le macchie grandi
    lab, _ = ndi.label(al > 0.5)
    conta = np.bincount(lab.ravel())
    grandi = np.isin(lab, np.nonzero(conta > 300)[0][1:])
    al = al * ndi.binary_dilation(grandi, iterations=4)
    a3 = al[..., None]
    rgb = np.clip(np.where(a3 > 0.01, (im - (1 - a3) * fondo) / np.maximum(a3, 0.01), 0), 0, 255)
    fascia = ndi.binary_dilation(al < 0.5, iterations=4)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    viola = (b > g + 12) & (r + g + b < 360)
    rgb[fascia & (viola | (al < 1)) & (al > 0)] = (20, 12, 10)
    colonne = (al > 0.5).any(axis=0)
    corse, x = [], 0
    while x < len(colonne):
        if colonne[x]:
            x0 = x
            while x < len(colonne) and colonne[x]:
                x += 1
            corse.append((x0, x))
        x += 1
    corse = [c for c in corse if c[1] - c[0] > 40]
    assert len(corse) == 5, corse
    for nome, (x0, x1) in zip(["corvo", "fabbro", "fornace", "leviatano", "vuoto"], corse):
        ys = np.nonzero((al[:, x0:x1] > 0).any(axis=1))[0]
        y0, y1 = ys[0], ys[-1] + 1
        sa = al[y0:y1, x0:x1, None]
        pre = np.dstack([rgb[y0:y1, x0:x1] * sa, sa * 255]).astype(np.uint8)
        pz = Image.fromarray(pre, "RGBa")
        k = (lato - 4) / max(pz.size)
        pz = pz.resize((round(pz.size[0] * k), round(pz.size[1] * k)), Image.LANCZOS)
        q = Image.new("RGBa", (lato, lato), (0, 0, 0, 0))
        q.paste(pz, ((lato - pz.size[0]) // 2, (lato - pz.size[1]) // 2))
        q = np.asarray(q.convert("RGBA")).copy()
        q[q[..., 3] == 0, :3] = (20, 12, 10)
        salva(Image.fromarray(q, "RGBA"), "frammento_" + nome)
        MISURE["frammento_" + nome] = (lato, lato)

def fai_bottega():
    """La carta dei cartellini e il Fabbro al banco delle Commesse (WB-085, 23 nov).
    Il cartellino e' il foglio largo di cartellino_1 in nove parti, con gli angoli quadrati
    presi alla misura di Codex (100 px: sullo schermo 34, il doppio e' 68) cosi' la china
    e l'orecchia non si deformano; il lato alto viene dal tratto liscio prima del rinforzo
    del foro, e il rinforzo e' un pezzo a parte (cartellino_foro) che il gioco mette al
    centro, sotto il chiodo. Il Fabbro e' la variante 1, senza la pergamena del fondo
    (tolta solo dove tocca il bordo del foglio: i baffi hanno quasi lo stesso colore),
    alto 1000: sullo schermo 500."""
    p = os.path.join(ART, "WB-085")
    o = senza_verde(os.path.join(p, "cartellino_1.png"))
    x0, y0, x1, y1, c = 799, 302, 1430, 718, 100
    xs = [(x0, x0 + c), (x0 + c, 1060), (x1 - c, x1)]
    ys = [(y0, y0 + c), (y0 + c, y1 - c), (y1 - c, y1)]
    k = 1
    for r, (ya, yb) in enumerate(ys):
        for q, (xa, xb) in enumerate(xs):
            # (sotto e in mezzo il tratto intero: solo in alto c'e' il rinforzo da saltare)
            if q == 1 and r > 0:
                xb = x1 - c
            salva(Image.fromarray(o[ya:yb, xa:xb], "RGBA"), "cartellino_%d" % k)
            k += 1
    MISURE["cartellino"] = (x1 - x0, y1 - y0, c)
    foro = Image.fromarray(o[y0:372, 1064:1176], "RGBA")
    salva(foro, "cartellino_foro")
    MISURE["cartellino_foro"] = foro.size

    rgb = np.array(Image.open(os.path.join(p, "fabbro_al_banco_1.png")).convert("RGB")).astype(float)
    fondo = np.median(np.concatenate([rgb[:8].reshape(-1, 3), rgb[-8:].reshape(-1, 3)]), axis=0)
    dist = np.abs(rgb - fondo).sum(axis=2)
    lab, _ = ndi.label(dist < 60)
    bordo = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    # (e la pergamena chiusa fra il braccio destro e il fianco)
    fuori = np.isin(lab, bordo[bordo > 0]) | (lab == lab[895, 746])
    # il contorno: i pixel fra pergamena e china, sfumati e ripuliti dal colore del fondo
    vicino = ndi.binary_dilation(fuori, iterations=3) & ~fuori
    alfa = np.where(fuori, 0.0, 1.0)
    alfa[vicino] = np.clip((255 - rgb[vicino].mean(axis=1)) / 200, 0, 1)
    col = rgb.copy()
    m = vicino & (alfa > 0.02)
    col[m] = np.clip((rgb[m] - (1 - alfa[m])[:, None] * fondo) / alfa[m][:, None], 0, 255)
    arr = np.dstack([col, alfa * 255]).astype(np.uint8)
    ys_, xs_ = np.where(arr[..., 3] > 20)
    intero("fabbro_al_banco", arr[ys_.min():ys_.max() + 1, xs_.min():xs_.max() + 1], 1000)

    # i busti dei clienti (WB-086: Caronte, variante 2 scelta da Sergio il 23 nov): chiede,
    # contento, fiero; dentro la cornice di china (il gioco la ridisegna), alla misura di
    # Codex (366 x 485: il ritratto piu' grande sullo schermo e' 180 x 240)
    # e gli altri sette (WB-087, 23 nov): le varianti consigliate da Claude, da confermare
    # con Sergio. I riquadri dei busti stanno sempre da x 390, 773, 1156 (373 di larghezza);
    # l'alto della cornice si cerca (la riga di china piu' lunga), poi 485 in giu': stessa
    # misura per tutti, il taglio sotto e' il petto
    fogli = {"caronte": ("WB-086", 2), "minosse": ("WB-087", 2), "cerbero": ("WB-087", 1),
             "plutone": ("WB-087", 1), "flegias": ("WB-087", 1), "medusa": ("WB-087", 1),
             "minotauro": ("WB-087", 1), "malacoda": ("WB-087", 2)}
    for cliente, (scheda, variante) in fogli.items():
        cs = Image.open(os.path.join(ART, scheda, "%s_%d.png" % (cliente, variante))).convert("RGBA")
        scuro = np.asarray(cs.convert("RGB")).astype(int).sum(axis=2) < 360
        righe = np.where(scuro[:, 400:750].sum(axis=1) > 245)[0]
        alto = int(righe.min()) + 4
        # chiede (i cartellini), contento e fiero (la scena della consegna, 23 nov): non
        # nell'atlante (sarebbe salito a 8192) ma JPEG in client/paintings/clients/, caricati
        # solo quando si vedono (ui/illustrations.lua): il fondo del busto e' carta piena
        for nome, x in (("chiede", 394), ("contento", 777), ("fiero", 1160)):
            im = cs.crop((x, alto, x + 366, alto + 485)).convert("RGB")
            im.save(os.path.join(BUSTI, "%s_%s.jpg" % (cliente, nome)), quality=92)


def fai_badge_clienti():
    """Il badge di ogni cliente a 10 perle (Sergio, 23 nov): come il cerchietto del profilo,
    la testa parte dalla base del cerchio e sopra (e di lato) puo' uscire. Il busto chiede
    ritagliato dalla carta (la carta che tocca i bordi e le macchie grandi chiuse), messo
    con la testa al centro del disco; sotto la linea di mezzo si taglia col cerchio, sopra
    no. Il disco e l'anello del colore del filo li disegna il gioco (ui/tag_card.lua):
    qui il disco e' D = 128 (2x il badge piu' grande, 64 nel profilo), centro a (CX, CY)."""
    from scipy import ndimage
    D, W, H = 128, 360, 208
    CX, CY = W // 2, H - D // 2 - 4
    # dove sta la testa nel busto (366 x 485): centro x, y e larghezza, a occhio
    teste = {"caronte": (150, 175, 170), "minosse": (172, 150, 190), "cerbero": (183, 125, 260),
             "plutone": (165, 135, 190), "flegias": (150, 160, 200), "medusa": (170, 140, 170),
             "minotauro": (195, 170, 230), "malacoda": (115, 150, 150)}
    for cliente, (hx, hy, hw) in teste.items():
        im = np.asarray(Image.open(os.path.join(BUSTI, cliente + "_chiede.jpg")).convert("RGB")).astype(int)
        fondo = np.median(np.concatenate([im[0], im[:, 0], im[:, -1]]), axis=0)
        carta = np.abs(im - fondo).sum(axis=2) < 60
        lab, n = ndimage.label(carta)
        bordo = set(np.unique(np.concatenate([lab[0], lab[:, 0], lab[:, -1]]))) - {0}
        grandi = {i + 1 for i, k in enumerate(ndimage.sum(carta, lab, range(1, n + 1))) if k > 400}
        fuori = np.isin(lab, list(bordo | grandi))
        figura = ndimage.binary_opening(~fuori, iterations=1)
        lab2, n2 = ndimage.label(figura)
        figura = lab2 == (np.argmax(ndimage.sum(figura, lab2, range(1, n2 + 1))) + 1)
        alfa = Image.fromarray((figura * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
        busto = Image.fromarray(np.dstack([im.astype(np.uint8), np.asarray(alfa)]), "RGBA")
        k = D * 0.95 / hw
        busto = busto.resize((round(busto.size[0] * k), round(busto.size[1] * k)), Image.LANCZOS)
        tela = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        tela.alpha_composite(busto, (round(CX - hx * k), round(CY - D * 0.12 - hy * k)))
        a = np.asarray(tela).copy()
        yy, xx = np.mgrid[0:H, 0:W]
        dentro = (xx - CX + 0.5) ** 2 + (yy - CY + 0.5) ** 2 <= (D / 2) ** 2
        # fuori dal cerchio resta solo la testa (sopra la linea di mezzo, attaccata al
        # centro della testa): non il remo o la lancia che spuntano di lato
        sopra = (yy < CY) & (a[..., 3] > 40) & ~dentro | (yy < CY) & dentro & (a[..., 3] > 40)
        lab3, _ = ndimage.label(sopra, structure=np.ones((3, 3)))
        testa = lab3 == lab3[round(CY - D * 0.12), CX]
        a[..., 3] = np.where(dentro | testa, a[..., 3], 0)
        ys, xs = np.where(a[..., 3] > 0)
        x0, x1 = xs.min(), xs.max() + 1
        # il pezzo si ritaglia ai bordi veri; il centro del disco il gioco lo legge
        # dal box (sinistra e alto = dove sta il centro, destra e basso il resto)
        y0 = ys.min()
        out = Image.fromarray(a[y0:, x0:x1], "RGBA")
        salva(out, "badge_" + cliente)
        MISURE["badge_" + cliente] = (out.size[0], out.size[1])
        SPAZI["badge_" + cliente] = (CX - x0, CY - y0, x1 - CX, H - CY)


def fai_medaglia_jackpot():
    """La medaglia del jackpot della Fornace (WB-094, Sergio 24 nov): un badge del profilo,
    il disco d'oro intero largo 128 (2x il badge più grande, 64 nel profilo), ritagliato
    come i pezzi della Fornace (tools/grafica/fornace.py)."""
    import sys
    sys.path.insert(0, QUI)
    from fornace import ritaglia, stretto
    im = stretto(ritaglia(os.path.join(ART, "WB-094", "medaglia_jackpot_1.png")))
    im = im.resize((128, round(im.size[1] * 128 / im.size[0])), Image.LANCZOS)
    salva(im, "medaglia_jackpot")
    MISURE["medaglia_jackpot"] = im.size
    # le medaglie dei rintocchi (WB-095, Sergio 24 nov: 6 e 10 colpi sugli stampi in un tiro)
    md = ritaglia(os.path.join(ART, "WB-095", "medaglie_rintocchi_1.png"))
    for nome, box in (("medaglia_rintocchi_6", (0, 0, 760, 1024)), ("medaglia_rintocchi_10", (760, 0, 1536, 1024))):
        im = stretto(md.crop(box))
        im = im.resize((128, round(im.size[1] * 128 / im.size[0])), Image.LANCZOS)
        salva(im, nome)
        MISURE[nome] = im.size
    # quella degli 8, di acciaio azzurrato (WB-096, variante 2)
    im = stretto(ritaglia(os.path.join(ART, "WB-096", "medaglia_8_2.png")))
    im = im.resize((128, round(im.size[1] * 128 / im.size[0])), Image.LANCZOS)
    salva(im, "medaglia_rintocchi_8")
    MISURE["medaglia_rintocchi_8"] = im.size


def fai_perle():
    """Le perle del livello e lo slot della firma di WB-074 (Sergio, 18 nov: il modo ufficiale
    di mostrare gli upgrade). Dal foglio perle_2: sopra le tre perline (vuota, piena grigia che
    il gioco colora del grado, prossima in brace), sotto i tre slot (vuoto, acceso, rovente)."""
    tutti = pezzi(senza_verde(os.path.join(ART, "WB-074", "perle_2.png")))
    ymid = np.mean([t[0] for t in tutti])
    su = sorted([t for t in tutti if t[0] < ymid], key=lambda t: t[1])
    giu = sorted([t for t in tutti if t[0] >= ymid], key=lambda t: t[1])
    for nome, t in zip(["perla_vuota", "perla_piena", "perla_prossima"], su):
        intero(nome, t[2], 64)
    for nome, t in zip(["slot_vuoto", "slot_acceso", "slot_rovente"], giu):
        intero(nome, t[2], 128)


def fai_stendardo():
    """Il riquadro del profilo in home (WB-075, Sergio 18 nov: «facciamo la d1»): anello e
    stendardo in un pezzo solo (stendardo_1), con l'incavo della barra e la moneta del livello
    forgiati dentro; il riempimento della barra e' quello dritto di barra_2, senza la punta
    (Sergio: «o metti bene la capocchia, oppure lasci senza»). Capi corti: con poca esperienza
    la barra resta corta."""
    p = os.path.join(ART, "WB-075")
    st = max(pezzi(senza_verde(os.path.join(p, "stendardo_1.png"))), key=lambda t: t[2].size)
    intero("stendardo", st[2], 224)
    barra = sorted(pezzi(senza_verde(os.path.join(p, "barra_2.png"))), key=lambda t: t[0])
    tre("barra_stendardo", barra[1][2], 16, 0.03)
    # la stessa striscia senza tinta: il gioco le da' il colore (gelo, menta, viola)
    tre("barra_stendardo_chiara", neutro(barra[1][2]), 16, 0.03)
    fai_solco()


def fai_solco():
    """Il solco di tutte le barre (Sergio, 23 nov: «tutte le barre di progresso devono essere
    lineari, prendendo esattamente l'asset [...] dell'esperienza»): l'incavo dello stendardo
    della home ridisegnato in vettori, da solo, per allungarlo. Misure in sedicesimi
    dell'altezza come nel disegno di WB-075: contorno d'inchiostro, il gradino chiaro in
    alto dentro, il fondo scuro dove sta la striscia (da 8 a 27 su 32), il labbro chiaro
    sotto. Il gioco lo usa con kit.bar."""
    S, U = 4, 4                     # quattro volte, e 4 pixel per unita' (alto 32 unita')
    W, G = 160, 32
    k = S * U
    im = Image.new("RGBA", (W * k, G * k), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    def pill(x0, y0, x1, y1, col):
        d.rounded_rectangle((x0 * k, y0 * k, x1 * k - 1, y1 * k - 1), (y1 - y0) / 2 * k, fill=col)
    pill(0, 3, W, 32, (0x74, 0x5F, 0x76, 255))        # il labbro sotto
    pill(0, 0, W, 29, (0x00, 0x00, 0x00, 255))        # l'inchiostro
    pill(2, 2, W - 2, 27, (0x3A, 0x2E, 0x3E, 255))    # il gradino
    pill(2, 8, W - 2, 27, (0x17, 0x10, 0x16, 255))    # il fondo
    im = im.resize((W * U, G * U), Image.LANCZOS)
    tre("solco", np.asarray(im), G * U, 0.1)


def fai_secondario():
    """Il pulsante secondario (Sergio, 18 nov, «Ferro liscio» della pagina delle proposte:
    quello di Codex di WB-071 sembrava un primario): ferro scuro piatto, contorno
    d'inchiostro dritto, una luce piatta in alto e lo spessore sotto; nel capo sinistro
    niente incavo: la moneta o l'icona sporge dal capo sinistro, grande e
    un po' storta (Sergio, 18 nov, «moneta che sporge»). Disegnato qui in vettori (quattro volte piu' grande, poi
    ridotto), in tre parti come gli altri pezzi lunghi. Premuto: la faccia scende e lo
    spessore sparisce; spento: ferro freddo grigio-blu."""
    stati = {
        # nome: (altezza in tutto, ferro, luce). «chiaro»: col mouse o la luce del controller
        # sopra (Sergio, 23 nov: «all'hover cambino sfumatura di colore»), una tinta piatta
        # piu' chiara, niente aloni. «principale»: lo stesso disegno in ferro rovente
        # (Sergio, 23 nov: «come il secondario [...] ma di un colore leggermente diverso»)
        "secondario_acceso": (120, (0x3A, 0x33, 0x40), (0x50, 0x48, 0x5A)),
        "secondario_chiaro": (120, (0x46, 0x3E, 0x4E), (0x61, 0x57, 0x6D)),
        "secondario_premuto": (114, (0x33, 0x2D, 0x39), (0x44, 0x3D, 0x4C)),
        "secondario_spento": (120, (0x4A, 0x55, 0x60), (0x5C, 0x67, 0x72)),
        "principale_acceso": (120, (0x4C, 0x28, 0x1F), (0x6C, 0x2B, 0x19)),
        "principale_chiaro": (120, (0x5C, 0x30, 0x25), (0x83, 0x34, 0x1E)),
        "principale_premuto": (114, (0x44, 0x27, 0x1F), (0x5B, 0x29, 0x1C)),
        "principale_spento": (120, (0x4A, 0x55, 0x60), (0x5C, 0x67, 0x72)),
    }
    for nome, (h, ferro, luce) in stati.items():
        lastra(nome, h, ferro, luce)
    # le scritte dopo la moneta, lontano dai bordi
    SPAZI["secondario_acceso"] = (118, 14, 26, 24)
    SPAZI["principale_acceso"] = (118, 14, 26, 24)
    # la freccina dell'indietro (Sergio, 23 nov: «tutta bianca come prima, basta che non si
    # incontri cosi' male in punta, e che sia ben definito il <»): un pezzo solo, la punta
    # unita ad angolo vivo, i capi tondi, niente contorno
    fai_freccina()
    fai_croce()
    fai_interruttore()


def lastra(nome, h, ferro, luce):
    """La lastra del Ferro liscio (fai_secondario) coi colori dati, alta h (premuta 114)."""
    S = 4                       # il disegno a quattro volte, ridotto: bordi lisci
    W, FACE, R, INK = 520, 108, 30, 7
    nero = (0x0A, 0x08, 0x0B, 255)
    im = Image.new("RGBA", (W * S, h * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    top = 0                 # la faccia in alto, sotto lo spessore (12, premuto 6)
    # lo spessore: l'inchiostro sotto la faccia
    d.rounded_rectangle((0, top * S + 8 * S, W * S - 1, h * S - 1), R * S, fill=nero)
    # la faccia: contorno, ferro, la luce in alto (solo dentro il ferro)
    d.rounded_rectangle((0, top * S, W * S - 1, (top + FACE) * S - 1), R * S, fill=nero)
    dentro = (INK * S, (top + INK) * S, (W - INK) * S - 1, (top + FACE - INK) * S - 1)
    d.rounded_rectangle(dentro, (R - INK) * S, fill=ferro + (255,))
    maschera = Image.new("L", im.size, 0)
    ImageDraw.Draw(maschera).rounded_rectangle(dentro, (R - INK) * S, fill=255)
    banda = Image.new("L", im.size, 0)
    ImageDraw.Draw(banda).rectangle((0, 0, W * S, (top + INK + (FACE - 2 * INK) * 0.34) * S), fill=255)
    im.paste(Image.new("RGBA", im.size, luce + (255,)), (0, 0), ImageChops.multiply(maschera, banda))
    im = im.resize((W, h), Image.LANCZOS)
    tre(nome, np.asarray(im), h, 0.26)


# Le porte della home (Sergio, 24 nov: proposta B, «i pulsanti riempiti col colore»): il
# Ferro liscio tinto del colore del posto, e la sua icona grande di WB-089 senza cornice
# che sporge dal capo verso il bordo. (porta, colore, foglio, posto da 0 a 3 nella riga)
PORTE = [
    ("campagna", (214, 62, 42), "WB-089/porte_scenette_2", 0),
    ("allenamento", (90, 200, 170), "WB-089/porte_oggetti_2", 1),
    ("eventi", (240, 190, 60), "WB-089/porte_scenette_1", 2),
    # la bancarella col fondo di assi (WB-091, variante 1: Sergio, 24 nov, «fa vedere quello
    # che c'è dietro»): un foglio con una sola icona
    ("armeria", (176, 124, 70), "WB-091/bancarella_chiusa_1", None),
]


def tinta(rgb, col, quanto=0.75):
    """Il ferro tinto: mescolato al colore del posto (come la proposta B approvata)."""
    base = np.array(rgb, float)
    chiaro = base + (255 - base) * 0.35
    molt = chiaro * np.array(col, float) / 255
    return tuple(int(round(v)) for v in base + (molt - base) * quanto)


def fai_porte():
    for porta, col, foglio, posto in PORTE:
        for stato, (h, ferro, luce) in {
            "acceso": (120, (0x3A, 0x33, 0x40), (0x50, 0x48, 0x5A)),
            "chiaro": (120, (0x46, 0x3E, 0x4E), (0x61, 0x57, 0x6D)),
            "premuto": (114, (0x33, 0x2D, 0x39), (0x44, 0x3D, 0x4C)),
        }.items():
            lastra("porta_%s_%s" % (porta, stato), h, tinta(ferro, col), tinta(luce, col))
        # l'icona: il verde tolto come per le icone delle azioni, via i puntini staccati
        o = senza_verde(os.path.join(ART, foglio + ".png"))
        w = o.shape[1] // 4 if posto is not None else o.shape[1]
        cella = o[:, (posto or 0) * w:((posto or 0) + 1) * w].copy()
        lab, n = ndi.label(cella[..., 3] > 40)
        if n:
            grandi = ndi.sum(np.ones_like(lab), lab, range(1, n + 1))
            for i, g in enumerate(grandi):
                if g < 400:
                    cella[lab == i + 1, 3] = 0
        ys, xs = np.nonzero(cella[..., 3] > 40)
        pezzo = cella[max(0, ys.min() - 4):ys.max() + 5, max(0, xs.min() - 4):xs.max() + 5]
        # alta il doppio di come la mostra la home (136 px a 1280 x 720): nitida fino a 2560
        intero("porta_icona_" + porta, pezzo, 280)
    fai_azioni()
    fai_card_filo()
    fai_cornice_pezzo()
    fai_filo_corto()


# le icone delle azioni (WB-088, Sergio 23 nov: «ogni singolo tasto deve avere la sua
# iconcina alla sinistra»): (nome, foglio, variante, posto da 0 a 7 nella griglia 4 x 2).
# Scelta di Claude fra le due varianti, icona per icona
AZIONI = [
    ("gioca", 1, 2, 0), ("indossa", 1, 1, 1), ("potenzia", 1, 2, 2), ("consegna", 1, 1, 3),
    ("pronto", 1, 1, 4), ("salva", 1, 1, 5), ("torna", 1, 2, 6), ("esci", 1, 2, 7),
    ("chiama", 2, 2, 0), ("scambia", 2, 1, 1), ("cambia", 2, 1, 2), ("prova", 2, 2, 3),
    ("riprova", 2, 1, 4), ("elenco", 2, 2, 5), ("salta", 2, 2, 6), ("vedi", 2, 2, 7),
    ("mira", 3, 2, 0), ("rileggi", 3, 2, 1), ("tasti", 3, 1, 2), ("profilo", 3, 1, 3),
    ("annulla", 3, 1, 4), ("ripristina", 3, 1, 5), ("uno_contro_uno", 3, 1, 6), ("via", 3, 1, 7),
]


def fai_azioni():
    p = os.path.join(ART, "WB-088")
    fogli = {}
    for nome, foglio, var, posto in AZIONI:
        k = (foglio, var)
        if k not in fogli:
            fogli[k] = senza_verde(os.path.join(p, "azioni_%d_%d.png" % k))
        o = fogli[k]
        h, w = o.shape[0] // 2, o.shape[1] // 4
        cella = o[(posto // 4) * h:(posto // 4 + 1) * h, (posto % 4) * w:(posto % 4 + 1) * w]
        ys, xs = np.nonzero(cella[..., 3] > 40)
        pezzo = cella[max(0, ys.min() - 4):ys.max() + 5, max(0, xs.min() - 4):xs.max() + 5]
        # quadrato, il disegno in mezzo: tutte le icone della stessa grandezza sul pulsante
        lato = max(pezzo.shape[:2])
        q = np.zeros((lato, lato, 4), np.uint8)
        y0, x0 = (lato - pezzo.shape[0]) // 2, (lato - pezzo.shape[1]) // 2
        q[y0:y0 + pezzo.shape[0], x0:x0 + pezzo.shape[1]] = pezzo
        intero("az_" + nome, q, 160)


def fai_card_filo():
    """La card minimale (Sergio, 23 nov: «minimale, magari con dei fili nelle cornici e dei
    punti negli angoli», al posto del pannello coi quattro chiodini): il fondo scuro, un filo
    sottile dentro la cornice e un punto in ogni angolo, colori pieni e niente aloni (come
    il Ferro liscio). Il colore del filo dice lo stato: ferro (riposo), oro (scelta, il tuo),
    gelo (un evento), brace, spento (chiusa). In nove parti, gli angoli 48 su 192: il gioco
    li disegna a circa 22, la meta'."""
    S, L, C = 4, 192, 48
    fondo = (0x18, 0x14, 0x1C)
    stati = {
        # nome: (filo, punto, spessore del filo, raggio del punto, opacita' del fondo)
        "pannello": ((0x4A, 0x45, 0x50), (0xF4, 0xEC, 0xE1), 4, 8, 240),
        "pannello_caldo": ((0xFF, 0xB7, 0x03), (0xFF, 0xB7, 0x03), 6, 10, 245),
        "pannello_gelo": ((0x38, 0xB6, 0xFF), (0x38, 0xB6, 0xFF), 5, 9, 240),
        "pannello_brace": ((0xF2, 0x64, 0x19), (0xF2, 0x64, 0x19), 5, 9, 240),
        "pannello_spento": ((0x34, 0x30, 0x38), (0x4A, 0x45, 0x50), 4, 8, 170),
    }
    for nome, (filo, punto, spessore, raggio, alfa) in stati.items():
        im = Image.new("RGBA", (L * S, L * S), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        d.rounded_rectangle((0, 0, L * S - 1, L * S - 1), 10 * S, fill=fondo + (alfa,))
        i = 5
        d.rounded_rectangle((i * S, i * S, (L - i) * S - 1, (L - i) * S - 1), 6 * S,
                            outline=filo + (255,), width=spessore * S)
        c = i + spessore / 2
        for cx, cy in ((c, c), (L - c, c), (c, L - c), (L - c, L - c)):
            d.ellipse(((cx - raggio) * S, (cy - raggio) * S, (cx + raggio) * S, (cy + raggio) * S), fill=(0x0A, 0x08, 0x0B, 255))
            r2 = raggio - 3
            d.ellipse(((cx - r2) * S, (cy - r2) * S, (cx + r2) * S, (cy + r2) * S), fill=punto + (255,))
        nove(nome, np.asarray(im), L, C / L)


def fai_cornice_pezzo():
    """La card dei pezzi (Sergio, 27 nov, scopo 6 di docs/ui-catalogo.md): una cornice d'inchiostro
    con dentro una fascia bianca, che il gioco tinge col colore del posto (gear_ui.TINT), e il
    fondo scuro a parte. Quattro pezzi in nove parti, angoli 48 su 192 (il gioco li disegna a
    circa 22): il fondo, la cornice (fascia bianca fra due inchiostri, dentro vuota), la luce
    (solo la fascia, per la luce che passa: battle/flash.fp) e l'anello sottile della linea
    d'oro dei pezzi indossati. Colori pieni, niente aloni, come il Ferro liscio."""
    S, L, C = 4, 192, 48
    INK = (0x0B, 0x08, 0x0D, 255)
    R, A, B = 30, 6.5, 21.5          # il raggio fuori, dove comincia e finisce la fascia

    def rr(d, i, r, **kw):
        d.rounded_rectangle((i * S, i * S, (L - i) * S - 1, (L - i) * S - 1), max(1, r) * S, **kw)

    def giu(im):
        return np.asarray(im.resize((L, L), Image.LANCZOS))

    im = Image.new("RGBA", (L * S, L * S), (0, 0, 0, 0))
    rr(ImageDraw.Draw(im), 0, R, fill=(0x14, 0x0F, 0x18, 255))
    nove("cornice_pezzo_fondo", giu(im), L, C / L)

    def anello(da, a, colore):
        im = Image.new("RGBA", (L * S, L * S), (0, 0, 0, 0))
        rr(ImageDraw.Draw(im), da, R - da, fill=colore)
        buco = Image.new("L", (L * S, L * S), 0)
        rr(ImageDraw.Draw(buco), a, max(2, R - a), fill=255)
        im.putalpha(ImageChops.subtract(im.getchannel("A"), buco))
        return im

    cornice = anello(0, B + 4.5, INK)
    cornice.alpha_composite(anello(A, B, (255, 255, 255, 255)))
    nove("cornice_pezzo", giu(cornice), L, C / L)
    nove("cornice_pezzo_luce", giu(anello(A, B, (255, 255, 255, 255))), L, C / L)

    im = Image.new("RGBA", (L * S, L * S), (0, 0, 0, 0))
    rr(ImageDraw.Draw(im), 4, 12, outline=(255, 255, 255, 255), width=round(4.4 * S))
    nove("anello_oro", giu(im), L, C / L)


def fai_filo_corto():
    """Le etichette e i filtri (Sergio, 23 nov, scopo 7 di docs/ui-catalogo.md): un filo
    sottile intorno alla parola, sul fondo scuro della card minimale, al posto delle
    piastrine. Due pezzi in tre parti: il fondo e il filo bianco, che il gioco tinge."""
    S, W, H = 4, 256, 64
    for nome, filo in (("filo_fondo", False), ("filo_bordo", True)):
        im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        if filo:
            d.rounded_rectangle((2 * S, 2 * S, (W - 2) * S - 1, (H - 2) * S - 1), 18 * S,
                                outline=(255, 255, 255, 255), width=4 * S)
        else:
            d.rounded_rectangle((2 * S, 2 * S, (W - 2) * S - 1, (H - 2) * S - 1), 18 * S,
                                fill=(0x18, 0x14, 0x1C, 235))
        tre(nome, np.asarray(im.resize((W, H), Image.LANCZOS)), H, 0.125)


def fai_freccina():
    S, W, H, T = 4, 56, 80, 14      # misure del disegno, T lo spessore del tratto
    im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    tip, top, bot = (12.0, H / 2), (W - 12.0, 10.0), (W - 12.0, H - 10.0)
    ux, uy = top[0] - tip[0], top[1] - tip[1]
    l = math.hypot(ux, uy)
    ux, uy = ux / l, uy / l
    nx, ny = -uy, ux                # normale del braccio in alto (verso l'interno, giu')
    h = T / 2
    # il gomito: dove si incontrano i bordi dei due bracci (simmetrici sull'asse orizzontale)
    sin_a = abs(uy)
    out_tip = (tip[0] - h / sin_a, tip[1])
    in_tip = (tip[0] + h / sin_a, tip[1])
    poli = [out_tip, (top[0] - nx * h, top[1] - ny * h), (top[0] + nx * h, top[1] + ny * h), in_tip,
            (bot[0] + nx * h, bot[1] - ny * h), (bot[0] - nx * h, bot[1] + ny * h)]
    d.polygon([(x * S, y * S) for x, y in poli], fill=(0xF4, 0xEC, 0xE1, 255))
    for cx, cy in (top, bot):
        d.ellipse(((cx - h) * S, (cy - h) * S, (cx + h) * S, (cy + h) * S), fill=(0xF4, 0xEC, 0xE1, 255))
    intero("freccina", np.asarray(im), 96)
    # (le monete del foglio monete_* non sono piaciute a Sergio: si rifanno con WB-072)


def fai_croce():
    # la X che chiude le finestre (Sergio, 27 nov: «una bella x fatta bene», senza lastra
    # ma col rilievo dei pulsanti): contorno d'inchiostro spesso, faccia di ferro chiara con
    # la luce in alto, l'ombra nera sotto come la lastra. croce_premuta: scesa sull'ombra
    S, W, H = 8, 40, 46             # misure del disegno (la X sta in 40 x 40, 6 sotto per l'ombra)

    def tratti(dy, spess, colore, im):
        d = ImageDraw.Draw(im)
        r = spess / 2
        for (x0, y0), (x1, y1) in (((10, 10), (30, 30)), ((30, 10), (10, 30))):
            d.line(((x0 * S, (y0 + dy) * S), (x1 * S, (y1 + dy) * S)), fill=colore, width=round(spess * S))
            for cx, cy in ((x0, y0 + dy), (x1, y1 + dy)):
                d.ellipse(((cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S), fill=colore)

    def croce(giu):
        im = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
        if not giu:
            tratti(4, 15, (0, 0, 0, 255), im)
        dy = 3 if giu else 0
        tratti(dy, 15, (0x0B, 0x08, 0x0D, 255), im)
        # la faccia: dal bianco caldo in alto al ferro in basso
        faccia = Image.new("L", im.size, 0)
        tratti(dy, 8, 255, faccia)
        y = np.linspace(0, 1, H * S)[:, None]
        top, mid, bot = np.array([255, 246, 230.]), np.array([227, 216, 198.]), np.array([169, 157, 140.])
        k = np.clip(((y * H) - (10 + dy - 4)) / 28, 0, 1)[..., None]
        col = np.where(k < 0.55, top + (mid - top) * (k / 0.55), mid + (bot - mid) * ((k - 0.55) / 0.45))
        col = np.broadcast_to(col, (H * S, W * S, 3))
        if giu:
            col = col * 0.9
        f = np.dstack([col, np.asarray(faccia)]).astype(np.uint8)
        im.alpha_composite(Image.fromarray(f, "RGBA"))
        # il filo di luce sulle due metà in alto
        luce = Image.new("RGBA", im.size, (0, 0, 0, 0))
        d = ImageDraw.Draw(luce)
        for a, b in (((11.5, 10.5 + dy), (19, 18 + dy)), ((28.5, 10.5 + dy), (22, 17 + dy))):
            d.line(((a[0] * S, a[1] * S), (b[0] * S, b[1] * S)), fill=(255, 255, 255, 215), width=round(2.2 * S))
        im.alpha_composite(luce)
        return np.asarray(im)

    intero("croce", croce(False), 112)
    intero("croce_premuta", croce(True), 112)


def fai_interruttore():
    # l'interruttore fra due modi della stessa azione (Sergio, 27 nov: «mi piaceva lo switch
    # che avevi fatto in anteprima»): una pista scura con contorno d'inchiostro e l'ombra
    # nera dei pulsanti, divisa a meta'; la meta' scelta nel ferro rovente del principale.
    # Due pezzi interi, 300 x 46 sullo schermo (+3 d'ombra), al doppio: interruttore_sx
    # (scelta la sinistra) e interruttore_dx
    S, W, H, R, B, O = 2, 300, 46, 12, 3, 3
    INK, FONDO, ACCESO = (0x0B, 0x08, 0x0D, 255), (0x24, 0x1C, 0x2B, 255), (0x6C, 0x2B, 0x19, 255)
    for lato in ("sx", "dx"):
        im = Image.new("RGBA", (W * S, (H + O) * S), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        d.rounded_rectangle((0, O * S, W * S - 1, (H + O) * S - 1), R * S, fill=(0, 0, 0, 255))
        d.rounded_rectangle((0, 0, W * S - 1, H * S - 1), R * S, fill=INK)
        dentro = (B * S, B * S, (W - B) * S - 1, (H - B) * S - 1)
        d.rounded_rectangle(dentro, (R - B) * S, fill=FONDO)
        # la meta' scelta: la stessa forma tagliata a meta'
        mezza = Image.new("RGBA", im.size, (0, 0, 0, 0))
        ImageDraw.Draw(mezza).rounded_rectangle(dentro, (R - B) * S, fill=ACCESO)
        m = np.asarray(mezza).copy()
        if lato == "sx":
            m[:, W * S // 2:] = 0
        else:
            m[:, :W * S // 2] = 0
        im.alpha_composite(Image.fromarray(m, "RGBA"))
        # il filo di luce in alto sulla meta' accesa, come sulla lastra
        x0, x1 = (B + 4, W // 2 - 4) if lato == "sx" else (W // 2 + 4, W - B - 4)
        d = ImageDraw.Draw(im)
        d.line((x0 * S, (B + 2) * S, x1 * S, (B + 2) * S), fill=(0xA0, 0x4A, 0x2E, 255), width=2 * S)
        # il taglio in mezzo
        d.rectangle(((W // 2 - 1.5) * S, 0, (W // 2 + 1.5) * S, H * S - 1), fill=INK)
        nome = "interruttore_" + lato
        im.save(os.path.join(OUT, nome + ".png"), optimize=True)
        MISURE[nome] = im.size


def griglia(percorso, per_riga, minimo=1500):
    """I pezzi di un foglio in ordine di lettura: righe dall'alto, in ogni riga da sinistra."""
    cs = sorted(pezzi(senza_verde(percorso), minimo), key=lambda t: t[0])
    out = []
    for n in per_riga:
        out += sorted(cs[:n], key=lambda t: t[1])
        cs = cs[n:]
    return [t[2] for t in out]


def neutro(arr):
    """Un pezzo colorato fatto chiaro e senza tinta (la china resta): il gioco gli da' il colore."""
    a = arr.astype(float)
    lum = a[..., :3].max(axis=2)
    v = np.interp(lum, [0, 40, 150, 255], [10, 10, 225, 255])
    out = a.copy()
    for c in range(3):
        out[..., c] = v
    return out.astype(np.uint8)


def fai_piccoli():
    """I pezzi piccoli di WB-029: segni, barre e tacche, cornici tonde, linguetta."""
    p = os.path.join(ART, "WB-029")
    segni = griglia(os.path.join(p, "pezzo_segni_1.png"), [3, 3])
    for nome, a in zip(["stella", "stella_spenta", "medaglia", "ingranaggio", "corona", "freccia"], segni):
        intero(nome, a, 128)
    barre = griglia(os.path.join(p, "pezzo_barre_1.png"), [1, 1, 1, 1, 1], 600)
    # (guscio e barre di questo foglio non si usano piu': le barre sono il solco della
    # home, fai_solco, Sergio 23 nov)
    intero("tacca", barre[3], 72)
    tondi = griglia(os.path.join(p, "pezzo_tondi_1.png"), [2, 2])
    for nome, a in zip(["tondo_ferro", "tondo_oro"], tondi):
        intero(nome, a, 200)
    # (la linguetta e la linguetta chiara non si usano piu': le linguette dei menu sono solo scritte)


def chiaro(arr):
    """La piastra chiara (il nome del giocatore, la scelta fatta): avorio, china fuori."""
    a = arr.astype(float)
    lum = a[..., :3].mean(axis=2)
    tappe = [(0, (10, 8, 11)), (22, (10, 8, 11)), (38, (201, 190, 174)), (60, (244, 236, 225)), (110, (255, 250, 240)), (255, (255, 255, 255))]
    out = a.copy()
    for c in range(3):
        out[..., c] = np.interp(lum, [s[0] for s in tappe], [s[1][c] for s in tappe])
    return out.astype(np.uint8)


def fai_filo():
    """Il filo: brace a sinistra, gelo a destra (il gioco lo allunga solo in largo)."""
    tappe = [(0, (242, 100, 25)), (0.3, (255, 183, 3)), (0.5, (255, 243, 176)), (0.7, (202, 240, 248)), (1, (56, 182, 255))]
    x = np.linspace(0, 1, 256)
    riga = np.stack([np.interp(x, [t[0] for t in tappe], [t[1][c] for t in tappe]) for c in range(3)], axis=1)
    im = np.zeros((4, 256, 4), np.uint8)
    im[..., :3] = riga[None, :, :]
    im[..., 3] = 255
    salva(Image.fromarray(im, "RGBA"), "filo")


FETTE = ["limbo", "lussuria", "gola", "avarizia", "ira", "eresia", "violenza", "frode", "tradimento"]
# quanto e' larga una fetta nell'atlante: il doppio di come il gioco la mostra
# da vicino (client/menu/campaign.lua, SLICE_W), tre per riga in 4096
FETTA_W = 1340


def fai_fette():
    """Le nove fette dei gironi (WB-026): senza verde, tagliate al disegno, in un atlante loro."""
    out = os.path.join(RADICE, "client", "assets", "fette")
    os.makedirs(out, exist_ok=True)
    righe = []
    for nome in FETTE:
        o = senza_verde(os.path.join(ART, "WB-026", "fetta_%s.png" % nome))
        ys, xs = np.where(o[..., 3] > 40)
        im = Image.fromarray(o[ys.min():ys.max() + 1, xs.min():xs.max() + 1], "RGBA")
        im = im.resize((FETTA_W, round(im.size[1] * FETTA_W / im.size[0])), Image.LANCZOS)
        # colori piatti: 256 colori bastano e la fetta pesa un terzo (l'APK ha il tetto a 50 MB)
        im.quantize(256, method=Image.FASTOCTREE, dither=Image.NONE).save(os.path.join(out, "fetta_%s.png" % nome), optimize=True)
        righe.append((nome, im.size))
    with open(os.path.join(RADICE, "client", "ui", "fette.atlas"), "w") as f:
        for nome, _ in righe:
            f.write('images {\n  image: "/assets/fette/fetta_%s.png"\n}\n' % nome)
        f.write("margin: 2\nextrude_borders: 2\ninner_padding: 0\n")
    with open(os.path.join(RADICE, "client", "ui", "slices.lua"), "w") as f:
        f.write("-- Generated by tools/grafica/fucina.py: the slices of the circles (atlas fette),\n")
        f.write("-- from the first down: the image and its size in pixels.\nreturn {\n")
        for nome, (w, h) in righe:
            f.write('\t{ image = "fetta_%s", w = %d, h = %d },\n' % (nome, w, h))
        f.write("}\n")


LUOGHI = ["cortile", "forgia", "limbo", "lussuria", "gola", "avarizia", "ira", "eresia", "violenza", "frode", "tradimento"]


def fai_sfondi():
    """Gli sfondi dei menu: il posto della campagna a cui e' arrivato il giocatore,
    dietro a ogni schermata (Sergio, 13 nov; stile fumetto di WB-030, gli altri posti
    di WB-031). JPEG in client/paintings/backdrops/luogo_<posto>.jpg (il gioco ne carica
    uno alla volta). Scrive anche a che altezza e' il pavimento dipinto: il gioco lo
    mette sul filo."""
    out = os.path.join(RADICE, "client", "paintings", "backdrops")
    os.makedirs(out, exist_ok=True)
    righe = []
    for luogo in LUOGHI:
        nome = "sfondo_home_%s_fumetto.png" % luogo
        percorso = os.path.join(ART, "WB-030", nome)
        if not os.path.exists(percorso):
            percorso = os.path.join(ART, "WB-031", "sfondo_home_%s.png" % luogo)
        # alla risoluzione del disegno, senza rimpicciolire, e quasi senza perdita
        # (Sergio, 12 nov: «usa la massima risoluzione»)
        im = Image.open(percorso).convert("RGB")
        im.save(os.path.join(out, luogo + ".jpg"), quality=95, subsampling=0, optimize=True)
        a = np.asarray(im.convert("L")).astype(float)
        h, w = a.shape
        fascia = a[int(h * 0.72):int(h * 0.95), int(w * 0.25):int(w * 0.75)]
        y = int(h * 0.72) + int(np.abs(np.diff(fascia, axis=0)).mean(axis=1).argmax())
        righe.append((luogo, (h - y) / h))
    with open(os.path.join(RADICE, "client", "ui", "backdrops.lua"), "w") as f:
        f.write("-- Generated by tools/grafica/fucina.py: the painting of each place of the campaign\n")
        f.write("-- (/paintings/backdrops/<place>.jpg), behind the screens that ask for the place reached;\n")
        f.write("-- how high its painted floor is, from the bottom, as a part of its height: the game puts it on the thread.\nreturn {\n")
        for nome, pav in righe:
            f.write("\t%s = %.3f,\n" % (nome, pav))
        f.write("}\n")


# I pezzi dei menu nuovi (Sergio, 14 nov: Figma «RIORGANIZZAZIONE MENU · 14 nov»), gia'
# ritagliati senza verde in art/WB-0xx/ritagli. Ognuno alto il doppio della misura piu'
# grande a cui lo mostra il Figma (1280 x 720), cosi' resta nitido fino a 2560 x 1440.
# (nome nell'atlante, file, altezza in pixel, cartella)
MENU_INTERI = [
    # la home: il piedistallo (le porte: fai_porte)
    # il piedistallo dell'apprendista nel cielo del Limbo (WB-090, Sergio 24 nov: la 2B, la
    # roccia coi due sassolini; al posto della grata di WB-050 e dello zainetto di WB-048)
    ("piedistallo", "piedistallo_roccia_2", 399, "WB-090"),
    # i simboli dei tipi dei pezzi (WB-079, dalle icone dei nostri pezzi: i filtri dello
    # ZAINO); le caselle di WB-078 hanno lasciato il posto alle card dei pezzi (27 nov,
    # fai_cornice_pezzo)
    ("tipo_elmo", "tipo_elmo", 80, "WB-079"),
    ("tipo_corazza", "tipo_corazza", 80, "WB-079"),
    ("tipo_mantello", "tipo_mantello", 80, "WB-079"),
    ("tipo_stivali", "tipo_stivali", 80, "WB-079"),
    ("tipo_guanti", "tipo_guanti", 80, "WB-079"),
    # livelli, segni (WB-044)
    ("chiodo", "chiodo", 40, "WB-044"),
    ("sconto", "sconto", 64, "WB-044"),
    ("podio_1", "podio_1", 420, "WB-044"),
    ("podio_2", "podio_2", 352, "WB-044"),
    ("podio_3", "podio_3", 304, "WB-044"),
    ("ic_2contro2", "ic_2contro2", 260, "WB-044"),
    ("ic_stanza", "ic_stanza", 120, "WB-044"),
    ("ic_calendario", "ic_calendario", 88, "WB-044"),
    # segni dei modi e dei badge (WB-047)
    ("ic_torneo", "ic_torneo", 128, "WB-047"),
    ("ic_maglio", "ic_maglio", 140, "WB-047"),
    ("ic_notte", "ic_notte", 108, "WB-047"),
]
# dove si scrive su un pezzo, misurato sul disegno (margini sinistra, alto, destra, basso),
# quando la misura automatica (spazio) non lo trova
SPAZI_MISURATI = {}
# i pezzi lunghi in tre parti (nome, file, altezza, capo, cartella): si allunga solo il mezzo
MENU_TRE = [
    ("pillola", "pillola", 104, 0.2, "WB-044"),
]
FAMIGLIE = ["fabbro", "corvo", "fornace", "leviatano", "vuoto"]
POSTI = ["elmo", "corazza", "mantello", "stivali"]


def corpo(arr):
    """Il rettangolo del corpo di una scheda (senza la fiamma o i cristalli che escono):
    le righe e le colonne piene almeno a meta'. Torna x0, y0, x1, y1."""
    m = arr[..., 3] > 128
    righe, colonne = m.sum(axis=1), m.sum(axis=0)
    ys = np.where(righe > 0.5 * righe.max())[0]
    xs = np.where(colonne > 0.5 * colonne.max())[0]
    return xs[0], ys[0], xs[-1] + 1, ys[-1] + 1


def scheda(nome, arr, fregio=None):
    """Una scheda di WB-060 in nove parti (angoli interi, lati allungati in un verso,
    il mezzo piatto) piu' il suo fregio: l'angolo grande con la fiamma (in basso a
    sinistra) o coi cristalli (in alto a destra), che esce dal corpo e si disegna
    intero sopra. fregio = (dove, dentro in largo, dentro in alto) in pixel del disegno.
    Nelle misure del fregio, box dice di quanto esce dal corpo (sinistra, alto, destra, basso)."""
    x0, y0, x1, y1 = corpo(arr)
    im = Image.fromarray(arr, "RGBA")
    c = round((y1 - y0) * 0.24)
    xs = [(x0, x0 + c), (x0 + c, x1 - c), (x1 - c, x1)]
    ys = [(y0, y0 + c), (y0 + c, y1 - c), (y1 - c, y1)]
    # i lati accanto al fregio si prendono dove il fregio e' finito: il gioco li
    # allunga da li', cosi' la fiamma o i cristalli non finiscono stirati nel lato
    dove, dx, dy = fregio or (None, 0, 0)
    k = 1
    for r, (ya, yb) in enumerate(ys):
        for q, (xa, xb) in enumerate(xs):
            if dove == "fiamma" and (r, q) == (2, 1):
                xa = x0 + dx
            elif dove == "fiamma" and (r, q) == (1, 0):
                yb = y1 - dy
            elif dove == "cristalli" and (r, q) == (0, 1):
                xb = x1 - dx
            elif dove == "cristalli" and (r, q) == (1, 2):
                ya = y0 + dy
            p = im.crop((xa, ya, xb, yb))
            # il mezzo e' piatto: basta un quadratino
            if r == 1 and q == 1:
                p = p.crop((p.size[0] // 2 - 8, p.size[1] // 2 - 8, p.size[0] // 2 + 8, p.size[1] // 2 + 8))
            salva(p, "%s_%d" % (nome, k))
            k += 1
    MISURE[nome] = (x1 - x0, y1 - y0, c)
    if fregio:
        h, w = arr.shape[:2]
        if dove == "fiamma":
            taglio = (0, y1 - dy, x0 + dx, h)
            fuori = (x0, 0, 0, h - y1)
        else:
            taglio = (x1 - dx, 0, w, y0 + dy)
            fuori = (0, y0, w - x1, 0)
        p = im.crop(taglio)
        salva(p, nome + "_fregio")
        MISURE[nome + "_fregio"] = p.size
        SPAZI[nome + "_fregio"] = fuori


def fai_segni():
    """I segni di chi sale e chi scende (WB-061, foglio 1: piatto, senza il riflesso
    bianco): avorio, il gioco li tinge."""
    segni = griglia(os.path.join(ART, "WB-061", "segni_sale_scende_1.png"), [3], 20000)
    for nome, a in zip(["segno_sale", "segno_scende"], segni):
        intero(nome, a, 96)


def ritaglio(cartella, nome):
    return np.array(Image.open(os.path.join(ART, cartella, "ritagli", nome + ".png")).convert("RGBA"))


def verde(arr):
    """La stessa spunta, verde: chi ha premuto PRONTO nella scelta delle armi
    (Sergio, 16 nov). Gira solo la tinta: luci, ombre e contorno restano."""
    hsv = np.array(Image.fromarray(arr[..., :3], "RGB").convert("HSV"))
    hsv[..., 0] = 82  # da oro a verde (tinta 0..255)
    out = arr.copy()
    out[..., :3] = np.array(Image.fromarray(hsv, "HSV").convert("RGB"))
    return out


def fai_menu():
    for nome, f, h, d in MENU_INTERI:
        intero(nome, ritaglio(d, f), h)
        if nome in SPAZI_MISURATI:
            SPAZI[nome] = SPAZI_MISURATI[nome]
    intero("spunta_verde", verde(ritaglio("WB-044", "spunta")), 56)
    for nome, f, h, c, d in MENU_TRE:
        tre(nome, ritaglio(d, f), h, c)
    # (il pulsante primario e' il Ferro liscio in ferro rovente: fai_secondario)
    # le icone dei pezzi (WB-043): base e forgiata per famiglia e posto; il posto vuoto
    for f in FAMIGLIE:
        for p in POSTI:
            for g in ("base", "forgiato"):
                intero("ic_%s_%s_%s" % (f, p, g), ritaglio("WB-043", "ic_%s_%s_%s" % (f, p, g)), 240)
    for p in POSTI:
        intero("vuoto_" + p, ritaglio("WB-043", "vuoto_" + p), 240)
    # i guanti, quinto posto (WB-076, Sergio 19 nov); la sagoma vuota da WB-070
    for f in FAMIGLIE:
        for g in ("base", "forgiato"):
            intero("ic_%s_guanti_%s" % (f, g), ritaglio("WB-076", "ic_%s_guanti_%s" % (f, g)), 240)
    intero("vuoto_guanti", ritaglio("WB-076", "vuoto_guanti"), 240)


def trasparente(percorso):
    """Un foglio di Codex gia' trasparente (WB-062, WB-067): via l'alone di pixel
    mezzi trasparenti attorno ai pezzi (la china esterna e' piena)."""
    a = np.array(Image.open(percorso).convert("RGBA")).astype(float)
    al = a[..., 3]
    a[..., 3] = np.clip((al - 90) / 100, 0, 1) * 255
    return a.astype(np.uint8)


def griglia_trasparente(percorso, per_riga, minimo=1500):
    cs = sorted(pezzi(trasparente(percorso), minimo), key=lambda t: t[0])
    out = []
    for n in per_riga:
        out += sorted(cs[:n], key=lambda t: t[1])
        cs = cs[n:]
    return [t[2] for t in out]


def fai_bivio():
    """I Sigilli col bivio (WB-062, foglio 1, Sergio 15 nov): per acceso, spento e
    chiuso il binario dei punti (in tre parti, si allunga), il nodo del gradino, i
    rami su e giu', la piastra del potere (in nove parti). E le tacche dei punti,
    le fiammelle dei punti liberi, i pulsanti meno e piu' (foglio 1 delle tacche)."""
    p = os.path.join(ART, "WB-062")
    o = trasparente(os.path.join(p, "pezzi_bivio_1.png"))
    # i rami su e giu' a volte si toccano: un pezzo troppo alto si taglia nella riga
    # piu' vuota a meta' altezza
    tutti = []
    for y, x, a in pezzi(o, 3000):
        h = a.shape[0]
        if h > 250:
            piene = (a[..., 3] > 0).sum(axis=1)
            k = int(h * 0.35) + int(np.argmin(piene[int(h * 0.35):int(h * 0.65)]))
            tutti += [(y, x, a[:k]), (y + k, x, a[k:])]
        else:
            tutti.append((y, x, a))
    righe = {}
    for y, x, a in tutti:
        r = int((y + a.shape[0] / 2) / (o.shape[0] / 3))
        righe.setdefault(r, []).append((y, x, a))
    for r, stato in enumerate(("acceso", "spento", "chiuso")):
        riga = righe[r]
        # da sinistra: binario, nodo, i due rami (su sopra, giu' sotto), piastra
        riga.sort(key=lambda t: t[1])
        binario, nodo = riga[0][2], riga[1][2]
        rami = sorted(riga[2:4], key=lambda t: t[0])
        su, giu = rami[0][2], rami[1][2]
        piastra = riga[4][2]
        # i rami su e giu' li disegna il codice (quelli del foglio sono troppo larghi
        # per cinque gradini in una riga); binario e nodo chiusi non servono
        if stato != "chiuso":
            tre("bivio_binario_" + stato, binario, 40, 0.3)
            intero("bivio_nodo_" + stato, nodo, 96)
        scheda("bivio_piastra_" + stato, piastra)
    t = griglia_trasparente(os.path.join(p, "tacche_1.png"), [2, 2, 2, 4], 1500)
    # (le prime quattro del foglio, le tacche a rombo, non servono piu': Sergio, 16 nov)
    nomi = [None, None, None, None, "punto_libero", "punto_speso",
            "tasto_meno", "tasto_meno_spento", "tasto_piu", "tasto_piu_spento"]
    for nome, a in zip(nomi, t):
        if nome:
            intero(nome, a, 96 if nome.startswith("tasto") else 64)
    fai_tacca_sigillo()


def tondo_storto(w, h, raggi, n=24):
    """I punti di un rettangolo w x h con un raggio per angolo (alto sx, alto dx,
    basso dx, basso sx): la forma un po' storta dei pezzi."""
    centri = [(raggi[0], raggi[0], 180), (w - raggi[1], raggi[1], 270), (w - raggi[2], h - raggi[2], 0), (raggi[3], h - raggi[3], 90)]
    punti = []
    for (cx, cy, a0), r in zip(centri, raggi):
        for i in range(n + 1):
            a = np.radians(a0 + 90 * i / n)
            punti.append((cx + r * np.cos(a), cy + r * np.sin(a)))
    return punti


def fai_tacca_sigillo():
    """La tacca dei punti dei Sigilli (Sergio, 16 nov: stretta e alta come nella
    bozza approvata, 13 x 24 con gli angoli 5 3 6 3 e il bordo d'inchiostro):
    disegnata qui, bianca, il gioco la tinge del colore della via."""
    from PIL import ImageDraw
    k = 8 * 4  # quattro volte la misura sullo schermo, disegnata otto volte piu' grande
    w, h, bordo = 13 * k, 24 * k, 2 * k
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.polygon(tondo_storto(w, h, [5 * k, 3 * k, 6 * k, 3 * k]), fill=(18, 11, 12, 255))
    dentro = tondo_storto(w - 2 * bordo, h - 2 * bordo, [3 * k, 1.5 * k, 4 * k, 1.5 * k])
    d.polygon([(x + bordo, y + bordo) for x, y in dentro], fill=(255, 255, 255, 255))
    im = im.resize((w // 8, h // 8), Image.LANCZOS)
    salva(im, "tacca_sigillo")
    MISURE["tacca_sigillo"] = im.size


def fai_profilo():
    """Il Profilo (WB-067, fogli 1): il nastro della vittoria (fiamma) e della
    sconfitta (schegge), in tre parti; il pulsante per rivedere, normale e premuto;
    le medaglie dei record, bronzo, argento, oro e il posto vuoto."""
    p = os.path.join(ART, "WB-067")
    n = griglia_trasparente(os.path.join(p, "nastri_e_rivedi_1.png"), [2, 2], 3000)
    tre("nastro_vittoria", n[0], 96, 0.3)
    intero("rivedi", n[1], 120)
    tre("nastro_sconfitta", n[2], 96, 0.3)
    intero("rivedi_premuto", n[3], 120)
    m = griglia_trasparente(os.path.join(p, "medaglie_1.png"), [4], 3000)
    for nome, a in zip(["medaglia_bronzo", "medaglia_argento", "medaglia_oro", "medaglia_vuota"], m):
        intero(nome, a, 80)
    fai_record()


# le icone dei record, nell'ordine del foglio (gli id di client/menu/milestones.lua)
RECORD = ["nel_vuoto", "abbattuti", "a_segno", "danno", "globi", "colpo_lungo", "casse", "vinte", "cadute"]
LATO_RECORD = 96


def fai_record():
    """Le nove icone dei record (WB-069, foglio 1): una griglia 3 x 3. Ogni icona
    e' fatta di piu' pezzi staccati (la scintilla del martello, i punti dell'arco),
    quindi si taglia a caselle e non a pezzi; ognuna va al centro di un quadrato,
    cosi' nel gioco hanno tutte lo stesso ingombro. Delle cadute resta solo il
    diavoletto: le lineette di movimento sono nere e sul ferro scuro non si vedono."""
    a = trasparente(os.path.join(ART, "WB-069", "icone_record_1.png"))
    pieno = a[..., 3] > 40
    ys, xs = np.where(pieno)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    for i, nome in enumerate(RECORD):
        r, c = divmod(i, 3)
        cy0, cy1 = y0 + (y1 - y0) * r // 3, y0 + (y1 - y0) * (r + 1) // 3
        cx0, cx1 = x0 + (x1 - x0) * c // 3, x0 + (x1 - x0) * (c + 1) // 3
        casella = a[cy0:cy1, cx0:cx1].copy()
        if nome == "cadute":
            lab, n = ndi.label(casella[..., 3] > 40)
            grande = 1 + int(np.argmax(ndi.sum(casella[..., 3] > 40, lab, range(1, n + 1))))
            casella[lab != grande] = 0
        ky, kx = np.where(casella[..., 3] > 40)
        im = Image.fromarray(casella[ky.min():ky.max() + 1, kx.min():kx.max() + 1], "RGBA")
        k = (LATO_RECORD - 4) / max(im.size)
        im = im.resize((round(im.size[0] * k), round(im.size[1] * k)), Image.LANCZOS)
        tela = Image.new("RGBA", (LATO_RECORD, LATO_RECORD), (0, 0, 0, 0))
        tela.alpha_composite(im, ((LATO_RECORD - im.size[0]) // 2, (LATO_RECORD - im.size[1]) // 2))
        salva(tela, "record_" + nome)
        MISURE["record_" + nome] = (LATO_RECORD, LATO_RECORD)


def fai_atlante():
    nomi = sorted(f for f in os.listdir(OUT) if f.endswith(".png"))
    with open(os.path.join(RADICE, "client", "ui", "fucina.atlas"), "w") as f:
        for n in nomi:
            f.write('images {\n  image: "/assets/fucina/%s"\n}\n' % n)
        f.write("margin: 2\nextrude_borders: 2\ninner_padding: 0\n")


def fai_misure():
    with open(os.path.join(RADICE, "client", "ui", "pieces.lua"), "w") as f:
        f.write("-- Generated by tools/grafica/fucina.py: the size in pixels of every piece of the\n")
        f.write("-- fucina atlas (w, h and, for the pieces in three or nine parts, the cap c;\n-- box: the margins left, top, right, bottom of the room to write in).\nreturn {\n")
        for k in sorted(MISURE):
            m = MISURE[k]
            box = k in SPAZI and ", box = { %d, %d, %d, %d }" % SPAZI[k] or ""
            f.write("\t%s = { w = %d, h = %d%s%s },\n" % (k, m[0], m[1], len(m) > 2 and ", c = %d" % m[2] or "", box))
        f.write("}\n")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(BUSTI, exist_ok=True)
    fai_pezzi()
    fai_monete()
    fai_commesse()
    fai_frammenti()
    fai_bottega()
    fai_perle()
    fai_stendardo()
    fai_secondario()
    fai_porte()
    fai_piccoli()
    fai_menu()
    fai_segni()
    fai_bivio()
    fai_profilo()
    fai_fette()
    fai_sfondi()
    fai_filo()
    fai_badge_clienti()
    fai_medaglia_jackpot()
    fai_misure()
    fai_atlante()
    print("OK")
