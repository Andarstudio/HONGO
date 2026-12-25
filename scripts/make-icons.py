#!/usr/bin/env python3
"""Generate HONGO "big H" icons. Needs Pillow.
Usage: make-icons.py --out DIR [--ios FILE]
"""
import argparse, os
from PIL import Image, ImageDraw

S = 1024


def draw(size, rounded=True):
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0) if rounded else (0, 0, 0, 255))
    d = ImageDraw.Draw(img)
    if rounded:
        d.rounded_rectangle((0, 0, S - 1, S - 1), radius=224, fill=(0, 0, 0, 255),
                            outline=(60, 60, 60, 255), width=20)
    white = (255, 255, 255, 255)
    accent = (0, 229, 255, 255)
    d.rectangle((232, 192, 384, 832), fill=white)
    d.rectangle((640, 192, 792, 832), fill=white)
    d.rectangle((384, 444, 640, 580), fill=accent)
    return img.resize((size, size), Image.LANCZOS)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out")
    ap.add_argument("--ios")
    a = ap.parse_args()
    if a.out:
        os.makedirs(a.out, exist_ok=True)
        for n in (16, 22, 24, 32, 48, 64, 128, 256, 512, 1024):
            draw(n).save(os.path.join(a.out, "icon-%d.png" % n))
        draw(256).save(os.path.join(a.out, "hongo.ico"), format="ICO",
                       sizes=[(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)])
    if a.ios:
        os.makedirs(os.path.dirname(os.path.abspath(a.ios)), exist_ok=True)
        draw(1024, rounded=False).convert("RGB").save(a.ios)


if __name__ == "__main__":
    main()
