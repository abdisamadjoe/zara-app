#!/usr/bin/env python3
"""Makes every app icon and splash image from assets/brand/mark.svg.

    python3 tool/brand_icons.py        needs the cairosvg package and ffmpeg

The mark must be one flat colour (#437E17) on nothing. When Zara's own logo arrives, replace the file, run
this again, and update ZaraMark in lib/core/widgets/zara_logo.dart, which draws the same shape inside the app.
"""
import pathlib
import re
import subprocess

import cairosvg

ROOT = pathlib.Path(__file__).resolve().parent.parent
RES = ROOT / 'android/app/src/main/res'
IOS = ROOT / 'ios/Runner/Assets.xcassets'
GREEN = '#437E17'
SPLASH = 88  # The size SplashScreen draws it at.
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}

svg = (ROOT / 'assets/brand/mark.svg').read_text()
x, y, w, h = map(float, re.search(r'viewBox="([^"]+)"', svg).group(1).split())
inner = re.sub(r'<title>.*?</title>', '', re.search(r'<svg[^>]*>(.*)</svg>', svg, re.S).group(1))
white = inner.replace(GREEN, '#FFFFFF')


def draw(path, px, mark, canvas, background=None, radius=0, opaque=False):
    """The white mark, [mark] units wide, in the middle of a [canvas] unit square saved at [px] pixels."""
    scale = mark / max(w, h)
    dx, dy = (canvas - w * scale) / 2 - x * scale, (canvas - h * scale) / 2 - y * scale
    fill = f'<rect width="{canvas}" height="{canvas}" rx="{radius}" fill="{background}"/>' if background else ''
    doc = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {canvas} {canvas}">{fill}'
           f'<g transform="translate({dx} {dy}) scale({scale})">{white}</g></svg>')
    path.parent.mkdir(parents=True, exist_ok=True)
    png = cairosvg.svg2png(bytestring=doc.encode(), output_width=round(px), output_height=round(px))
    if opaque:  # The App Store refuses icons with an alpha channel.
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', '-', '-pix_fmt', 'rgb24', str(path)], input=png, check=True)
    else:
        path.write_bytes(png)


for name, d in DENSITIES.items():
    # Android 8 and later: a 108dp layer of which the middle 66dp is always visible.
    draw(RES / f'mipmap-{name}/ic_launcher_foreground.png', 108 * d, 42, 108)
    # Android 7.
    draw(RES / f'mipmap-{name}/ic_launcher.png', 48 * d, 24, 48, GREEN, radius=10)
    draw(RES / f'drawable-{name}/ic_notification.png', 24 * d, 19, 24)
    draw(RES / f'drawable-{name}/splash_mark.png', SPLASH * d, SPLASH, SPLASH)
# Android 12 and later draws the splash icon on a 288dp square.
draw(RES / 'drawable-xxxhdpi/splash_icon.png', 288 * 4, SPLASH, 288)

for icon in (IOS / 'AppIcon.appiconset').glob('Icon-App-*.png'):
    size, factor = re.match(r'Icon-App-([\d.]+)x[\d.]+@(\d)x', icon.name).groups()
    draw(icon, float(size) * int(factor), 50, 100, GREEN, opaque=True)
for factor, suffix in ((1, ''), (2, '@2x'), (3, '@3x')):
    draw(IOS / f'LaunchImage.imageset/LaunchImage{suffix}.png', SPLASH * factor, SPLASH, SPLASH)
