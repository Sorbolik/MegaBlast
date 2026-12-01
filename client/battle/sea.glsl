// Il mare del Limbo disegnato dal gioco (Sergio, 1 dic 2026: «il mare non sente la gravità»),
// come la prova https://claude.ai/artifact/6wq3fmVr9hDw5WxkhtmEjc: onde, schiuma, riflessi e il
// bordo di china. Quando la mappa si gira il mare resta appeso in alto, si gonfia e cade a lingue
// davanti a tutto (le gocce sono particelle, battle/sea.lua); quando si raddrizza risale dal fondo.
// Tutto in unità della scena (1280 x 720, y in giù), i bordi lisci di un pixel dello schermo.
//
// Le GUI di Defold hanno al più 16 materiali e il gioco li usa tutti: il mare sta nel materiale del
// velo dei passaggi (ui/transition.fp, che lo include), che non usa il blu del colore.
// Il nodo è un rettangolo del mondo (battle/sea.lua): x da SEA_X0 a SEA_X1, y (in su) da SEA_Y0 a
// SEA_Y1 da fermo o a SEA_Y2 mentre cade. Il colore del nodo (battle/sea.lua):
//   r  la parte frazionaria del tempo (secondi)
//   g  i secondi interi (0-15) / 255: tutto torna uguale ogni 16 secondi
//   b  da 0,05 a 0,45 il mare fermo: il livello (mondo) = (b - 0,05) * 1000 - 100;
//      da 0,5 la caduta: il tempo dalla fine del giro = (b - 0,5) * 8 - 1 (sotto zero è ancora appeso)
//   a  quanto si vede

const highp float SEA_X0 = -3000.0;
const highp float SEA_X1 = 4920.0;
const highp float SEA_Y0 = -2400.0;
const highp float SEA_Y1 = 400.0;
const highp float SEA_Y2 = 3480.0;

const highp float GIRO = 0.39269908;   // 2 pi / 16
const mediump vec3 SEA = vec3(0.220, 0.369, 0.376);    // #385e60
const mediump vec3 DEEP = vec3(0.157, 0.278, 0.294);   // #28474b
const mediump vec3 LIT = vec3(0.365, 0.541, 0.541);    // #5d8a8a
const mediump vec3 FOAM = vec3(0.694, 0.816, 0.808);   // #b1d0ce
const mediump vec3 INK = vec3(0.122, 0.169, 0.173);    // #1f2b2c
const mediump vec3 GLINT = vec3(0.827, 0.910, 0.894);  // #d3e8e4
// la caduta: quanto resta appeso a gonfiarsi, la gravità (scena / s^2), dov'è il pelo appeso
const highp float HOLD = 0.35;
const highp float G = 1200.0;
const highp float TOP = 58.67;

highp float sq(highp float x) { return x * x; }
highp float hash(highp float n) { return fract(sin(n * 127.1) * 43758.5453); }

// le onde del pelo e la loro pendenza
highp float surf(highp float x, highp float t, highp float amp)
{
    return amp * (0.6 * sin(x * 0.052 + t * GIRO * 5.0) + 0.3 * sin(x * 0.11 - t * GIRO * 7.0)
                + 0.5 * sin(x * 0.021 + t * GIRO * 2.0));
}
highp float surf_d(highp float x, highp float t, highp float amp)
{
    return amp * (0.0312 * cos(x * 0.052 + t * GIRO * 5.0) + 0.033 * cos(x * 0.11 - t * GIRO * 7.0)
                + 0.0105 * cos(x * 0.021 + t * GIRO * 2.0));
}

// rumore liscio lungo x, da 0 a 1 circa (lo stesso di battle/sea.lua)
highp float noise(highp float x, highp float f, highp vec3 ph)
{
    return 0.5 + 0.25 * sin(x * f + ph.x) + 0.15 * sin(x * f * 2.3 + ph.y) + 0.1 * sin(x * f * 5.1 + ph.z);
}
const highp vec3 PH0 = vec3(1.3, 4.4, 2.1);
const highp vec3 PH3 = vec3(5.2, 0.7, 3.6);
const highp vec3 PH6 = vec3(2.8, 6.0, 0.4);

highp float fd(highp float tt, highp float k) { return tt > 0.0 ? 0.5 * G * tt * tt * k : 0.0; }

// il fronte (sotto) e la coda (sopra) della lama che cade, nella colonna x
highp vec2 edges(highp float x, highp float t, highp float wt)
{
    highp float n1 = noise(x, 0.0045, PH0), n2 = noise(x, 0.017, PH3), n3 = noise(x, 0.011, PH6);
    highp float tt = t - HOLD;
    if (tt < 0.0) {
        highp float k = min(1.0, t / HOLD);
        // si gonfia: le onde del mare appeso diventano le pance che stanno per staccarsi
        return vec2(TOP + (6.0 + 30.0 * n2 * n1) * k * k - surf(1280.0 - x, wt, 3.0) * (1.0 - k), -400.0);
    }
    return vec2(TOP + 30.0 * n2 * n1 + fd(tt + 0.05 * n1, 0.5 + 1.1 * n2 * n2 + 0.3 * n1),
                -400.0 + fd(tt - 0.12 - 0.16 * (1.0 - n3), 0.75 + 0.9 * n3 * n3));
}

// quanto copre una riga larga w centrata a distanza d (aa: un pixel dello schermo)
mediump float line(highp float d, highp float w, highp float aa)
{
    return 1.0 - smoothstep(w * 0.5 - aa * 0.5, w * 0.5 + aa * 0.5, abs(d));
}

// il mare con il pelo: d la profondità sotto il pelo (positiva in acqua), x lungo il pelo
mediump vec4 body(highp float d, highp float x, highp float t, highp float aa)
{
    mediump float water = smoothstep(-aa * 0.5, aa * 0.5, d);
    mediump vec3 c = mix(SEA, DEEP, clamp(d / 160.0, 0.0, 1.0));
    // i riflessi: tratti chiari che scorrono piano, due file (tornano uguali ogni 16 s)
    for (int k = 0; k < 2; k++) {
        highp float fk = float(k);
        highp float v = 46.0 * (2.0 + fk) / 16.0;
        highp float xx = x - t * v + fk * 23.0;
        highp float i = floor(xx / 46.0);
        highp float h1 = hash(i + 17.0 * fk), h2 = hash(i * 1.7 + 5.0 + fk), h3 = hash(i * 2.3 + 9.0 + fk);
        highp float len = 10.0 + 26.0 * h2;
        highp float gx = i * 46.0 + (46.0 - len) * h3;
        highp float gy = 14.0 + 70.0 * h1 + 2.0 * sin(t * GIRO * 3.0 + i);
        highp float px = clamp(xx, gx, gx + len);
        highp float dist = length(vec2(xx - px, d - gy));
        c = mix(c, GLINT, 0.55 * line(dist, 2.2, aa));
    }
    c = mix(c, FOAM, line(d - 5.0, 6.0, aa));
    mediump float ink = line(d, 3.2, aa);
    c = mix(c, INK, ink);
    mediump float a = max(water, ink);
    return vec4(c * a, a);
}

// tc: il punto nel nodo, da 0 a 1 (y in su); col: il colore del nodo
mediump vec4 sea(highp vec2 tc, highp vec4 col)
{
    mediump float a = max(col.a, 0.0001);
    highp float t = floor(col.g / a * 255.0 + 0.5) + col.r / a;
    highp float b = col.b / a;
    highp vec2 w = vec2(mix(SEA_X0, SEA_X1, tc.x), mix(SEA_Y0, b < 0.5 ? SEA_Y1 : SEA_Y2, tc.y));
    // nella scena: x a destra, y in giù, il mondo diviso 1,5
    highp vec2 p = vec2(w.x / 1.5, (1080.0 - w.y) / 1.5);
    // un pixel dello schermo, in unità della scena
    highp float aa = max(length(vec2(dFdx(p.y), dFdy(p.y))), 0.05);
    mediump vec4 c;
    if (b < 0.5) {
        // il mare fermo (o che risale): il pelo a livello L del mondo, onde più alte mentre sale
        highp float L = (b - 0.05) * 1000.0 - 100.0;
        highp float amp = 3.0 + 5.0 * clamp(1.0 - L / 88.0, 0.0, 1.0);
        highp float s = 720.0 - L / 1.5 + surf(p.x, t, amp);
        highp float d = (p.y - s) / sqrt(1.0 + sq(surf_d(p.x, t, amp)));
        c = body(d, p.x, t, aa);
    } else {
        highp float tf = (b - 0.5) * 8.0 - 1.0;
        if (tf < 0.0) {
            // ancora appeso in alto, il pelo verso il basso (la mappa sta finendo di girare)
            highp float x = 1280.0 - p.x;
            highp float s = TOP - surf(x, t, 3.0);
            highp float d = (s - p.y) / sqrt(1.0 + sq(surf_d(x, t, 3.0)));
            c = body(d, x, t, aa);
        } else {
            // cade: la lama fra la coda e il fronte, a lingue
            highp vec2 e = edges(p.x, tf, t);
            highp vec2 e1 = edges(p.x + 1.0, tf, t);
            highp float dl = (e.x - p.y) / sqrt(1.0 + (e1.x - e.x) * (e1.x - e.x));
            highp float dt = (p.y - e.y) / sqrt(1.0 + (e1.y - e.y) * (e1.y - e.y));
            mediump float water = smoothstep(-aa * 0.5, aa * 0.5, min(dl, dt));
            highp float g = clamp((p.y + 120.0) / 840.0, 0.0, 1.0);
            mediump vec3 col = g < 0.5 ? mix(DEEP, SEA, g * 2.0) : mix(SEA, LIT, g * 2.0 - 1.0);
            // la luce lungo il fronte, dentro, dove la lama è spessa
            mediump float lit = line(dl - 9.0, 3.5, aa) * step(23.0, e.x - e.y) * 0.65;
            col = mix(col, FOAM, lit);
            mediump float ink = max(line(dl, 3.0, aa) * smoothstep(-1.5 - aa, -1.5, dt),
                                    line(dt, 3.0, aa) * smoothstep(-1.5 - aa, -1.5, dl));
            water *= 0.97;
            col = mix(col, INK, ink);
            mediump float al = max(water, ink);
            c = vec4(col * al, al);
        }
    }
    return c * a;
}
