"""Builds assets/fonts/ZaraIcons.ttf: filled versions of the Lucide icons the app needs solid.

Lucide has outlines only. Shapes are Lucide's own paths (ISC licence) on its 24 grid, scaled up slightly
because the outline icons also have a 2 unit stroke. Needs fontTools: python3 tool/solid_icons.py
"""
import math
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.pens.recordingPen import RecordingPen
from fontTools.pens.reverseContourPen import ReverseContourPen
from fontTools.pens.areaPen import AreaPen
from fontTools.svgLib.path import parse_path

def rounded(x, y, w, h, r):
    return f"M{x+r} {y}H{x+w-r}A{r} {r} 0 0 1 {x+w} {y+r}V{y+h-r}A{r} {r} 0 0 1 {x+w-r} {y+h}H{x+r}A{r} {r} 0 0 1 {x} {y+h-r}V{y+r}A{r} {r} 0 0 1 {x+r} {y}Z"

def circle(x, y, r):
    return f"M{x-r} {y}A{r} {r} 0 0 1 {x+r} {y}A{r} {r} 0 0 1 {x-r} {y}Z"

# name: (code point, filled paths, paths cut out of them, grow to match the outline icons)
ICONS = {
    "house": (0xE001, ["M3 10a2 2 0 0 1 .709-1.528l7-6a2 2 0 0 1 2.582 0l7 6A2 2 0 0 1 21 10v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"],
              ["M9.6 21.2V14.4A1.2 1.2 0 0 1 10.8 13.2H13.2A1.2 1.2 0 0 1 14.4 14.4V21.2Z"], True),
    "orders": (0xE002, [rounded(4, 4, 16, 18, 2), rounded(8, 1.6, 8, 4.8, 1.2)],
               [rounded(8, 10.2, 8, 1.6, .8), rounded(8, 15.2, 5.4, 1.6, .8)], False),
    "heart": (0xE003, ["M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5"], [], True),
    "user": (0xE004, [circle(12, 7, 4.4), "M4 21v-2a5 5 0 0 1 5-5h6a5 5 0 0 1 5 5v2a.6.6 0 0 1-.6.6H4.6A.6.6 0 0 1 4 21Z"], [], False),
    "star": (0xE005, ["M11.525 2.295a.53.53 0 0 1 .95 0l2.31 4.679a2.123 2.123 0 0 0 1.595 1.16l5.166.756a.53.53 0 0 1 .294.904l-3.736 3.638a2.123 2.123 0 0 0-.611 1.878l.882 5.14a.53.53 0 0 1-.771.56l-4.618-2.428a2.122 2.122 0 0 0-1.973 0L6.396 21.01a.53.53 0 0 1-.77-.56l.881-5.139a2.122 2.122 0 0 0-.611-1.879L2.16 9.795a.53.53 0 0 1 .294-.906l5.165-.755a2.122 2.122 0 0 0 1.597-1.16z"], [], True),
    "flame": (0xE006, ["M12 3q1 4 4 6.5t3 5.5a1 1 0 0 1-14 0 5 5 0 0 1 1-3 1 1 0 0 0 5 0c0-2-1.5-3-1.5-5q0-2 2.5-4"], [], True),
    # Drawn for Zara: a scooter facing right. The dark parts are a second glyph that goes on top.
    "scooter": (0xE007, [
        "M1.2 17.6V16.8A4.6 4.6 0 0 1 5.8 12.2H9.4A2 2 0 0 1 11.4 14.2V16.4H14.6L12.3 6.2A1.6 1.6 0 0 1 15.4 5.4L16.2 8.7C16.9 11.4 18 13.5 20.6 14.6A3.6 3.6 0 0 1 23 17.4A.7.7 0 0 1 22.3 18.1H18.6A2 2 0 0 1 16.9 19.2H9.4L8.9 18.3H1.9A.7.7 0 0 1 1.2 17.6Z"], [], False),
    "scooterDark": (0xE008, [
        circle(5.2, 19, 2.9), circle(20, 19, 2.9),
        "M1.6 10.1H8.6A1 1 0 0 1 9.6 11.1V11.6H2.6A1 1 0 0 1 1.6 10.6Z",
        circle(13.2, 3.6, 2.1),
        "M10.6 6.2H14.4A.7.7 0 0 1 14.4 7.6H10.6A.7.7 0 0 1 10.6 6.2Z"],
        [circle(5.2, 19, 1.1), circle(20, 19, 1.1), circle(13.2, 3.6, 0.95)], False),
}

UPEM, S = 960, 40
order = [".notdef"] + list(ICONS)
glyphs = {".notdef": TTGlyphPen(None).glyph()}

def contours(d):
    rec = RecordingPen(); parse_path(d, rec); return rec

for name, (_, solid, holes, grow) in ICONS.items():
    pen = TTGlyphPen(None)
    k = 24 / 22 if grow else 1
    # SVG y runs down and the font's runs up; the em sits on the baseline like Lucide's.
    t = (S * k, 0, 0, -S * k, 12 * S * (1 - k), 12 * S * (1 + k))
    for d, want in [(d, -1) for d in solid] + [(d, 1) for d in holes]:
        rec = contours(d)
        if rec.value[-1][0] not in ("closePath", "endPath"): rec.closePath()
        rec.value = [("closePath", ()) if v[0] == "endPath" else v for v in rec.value]
        area = AreaPen(); rec.replay(TransformPen(area, t))
        out = TransformPen(Cu2QuPen(pen, 1.0), t)
        rec.replay(out if (area.value > 0) == (want > 0) else ReverseContourPen(out))
    glyphs[name] = pen.glyph()

fb = FontBuilder(UPEM, isTTF=True)
fb.setupGlyphOrder(order)
fb.setupCharacterMap({v[0]: n for n, v in ICONS.items()})
fb.setupGlyf(glyphs)
fb.setupHorizontalMetrics({n: (UPEM, 0) for n in order})
fb.setupHorizontalHeader(ascent=UPEM, descent=0)
fb.setupNameTable({"familyName": "ZaraIcons", "styleName": "Regular"})
fb.setupOS2(sTypoAscender=UPEM, sTypoDescender=0, usWinAscent=UPEM, usWinDescent=0)
fb.setupPost()
fb.save("assets/fonts/ZaraIcons.ttf")
print("assets/fonts/ZaraIcons.ttf", len(ICONS), "icons")
