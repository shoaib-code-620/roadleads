"""Draws the app icon set: a map pin with a road running into it. Run from app/: python scripts/make_icons.py"""
from PIL import Image, ImageDraw

ASPHALT, AMBER, CLEAR = (22, 27, 34, 255), (255, 176, 0, 255), (0, 0, 0, 0)
S = 4096  # draw large, then scale down for smooth edges

def mark(scale, pin=AMBER, road=ASPHALT, lane=AMBER, bg=CLEAR, size=1024):
    im = Image.new('RGBA', (S, S), bg)
    d = ImageDraw.Draw(im)
    u = S * scale / 100
    ox = oy = S / 2 - 50 * u
    p = lambda x, y: (ox + x * u, oy + y * u)
    d.ellipse([p(18, 4), p(82, 68)], fill=pin)
    d.polygon([p(21.5, 50), p(50, 97), p(78.5, 50)], fill=pin)
    d.polygon([p(44, 14), p(56, 14), p(68, 62), p(32, 62)], fill=road)
    for top, bottom, half in ((18, 24, 0.9), (30, 40, 1.5), (47, 60, 2.2)):
        d.polygon([p(50 - half * 0.7, top), p(50 + half * 0.7, top), p(50 + half, bottom), p(50 - half, bottom)], fill=lane)
    return im.resize((size, size), Image.LANCZOS)

out = 'assets/images/'
mark(0.72, bg=ASPHALT).convert('RGB').save(out + 'icon.png')
mark(0.54).save(out + 'android-icon-foreground.png')
Image.new('RGB', (1024, 1024), ASPHALT[:3]).save(out + 'android-icon-background.png')
# Android tints this one, so the road is cut out of the pin.
mark(0.54, pin=(255, 255, 255, 255), road=CLEAR, lane=(255, 255, 255, 255)).save(out + 'android-icon-monochrome.png')
mark(0.98, size=512).save(out + 'splash-icon.png')
mark(0.96, size=48).save(out + 'favicon.png')
