"""生成 Lew Club App 图标（iOS 全套尺寸）。

依赖：Pillow。用法：python tool/make_icons.py
"""
import os

from PIL import Image, ImageDraw, ImageFilter, ImageFont

W = 1024
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(
    os.path.join(HERE, "..", "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
)
LAUNCH_OUT = os.path.normpath(
    os.path.join(HERE, "..", "ios", "Runner", "Assets.xcassets", "LaunchImage.imageset")
)

CYAN = (47, 208, 255)
PURPLE = (124, 107, 255)


def _font(size):
    for path in (
        "C:/Windows/Fonts/segoeuib.ttf",
        "C:/Windows/Fonts/arialbd.ttf",
        "C:/Windows/Fonts/arial.ttf",
    ):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def _lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def build_base():
    top = (13, 18, 32)
    bottom = (24, 30, 52)
    img = Image.new("RGB", (W, W))
    px = img.load()
    for y in range(W):
        c = _lerp(top, bottom, y / (W - 1))
        for x in range(W):
            px[x, y] = c
    img = img.convert("RGBA")

    # 光斑
    blob = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(blob)
    d.ellipse([-220, -180, 520, 560], fill=(*CYAN, 95))
    img = Image.alpha_composite(img, blob.filter(ImageFilter.GaussianBlur(120)))

    blob2 = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(blob2)
    d.ellipse([540, 600, 1260, 1320], fill=(*PURPLE, 85))
    img = Image.alpha_composite(img, blob2.filter(ImageFilter.GaussianBlur(140)))

    # 中央玻璃卡片
    tile = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(tile)
    s = 560
    x0 = (W - s) // 2
    d.rounded_rectangle(
        [x0, x0, x0 + s, x0 + s],
        radius=130,
        fill=(255, 255, 255, 26),
        outline=(255, 255, 255, 66),
        width=6,
    )
    img = Image.alpha_composite(img, tile)

    # 文字 LC
    font = _font(320)
    draw = ImageDraw.Draw(img)
    bbox = draw.textbbox((0, 0), "LC", font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    tx = (W - tw) // 2 - bbox[0]
    ty = (W - th) // 2 - bbox[1]

    glow = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    dg = ImageDraw.Draw(glow)
    dg.text((tx, ty), "LC", font=font, fill=(*CYAN, 255))
    img = Image.alpha_composite(img, glow.filter(ImageFilter.GaussianBlur(22)))
    draw.text((tx, ty), "LC", font=font, fill=(240, 246, 255, 255))

    return img.convert("RGB")


SIZES = {
    "Icon-App-20x20@1x.png": 20,
    "Icon-App-20x20@2x.png": 40,
    "Icon-App-20x20@3x.png": 60,
    "Icon-App-29x29@1x.png": 29,
    "Icon-App-29x29@2x.png": 58,
    "Icon-App-29x29@3x.png": 87,
    "Icon-App-40x40@1x.png": 40,
    "Icon-App-40x40@2x.png": 80,
    "Icon-App-40x40@3x.png": 120,
    "Icon-App-60x60@2x.png": 120,
    "Icon-App-60x60@3x.png": 180,
    "Icon-App-76x76@1x.png": 76,
    "Icon-App-76x76@2x.png": 152,
    "Icon-App-83.5x83.5@2x.png": 167,
    "Icon-App-1024x1024@1x.png": 1024,
}


def rounded_icon(radius=225):
    base = build_base().convert("RGBA")
    mask = Image.new("L", (W, W), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, W, W], radius=radius, fill=255)
    base.putalpha(mask)
    return base


LAUNCH_SIZES = {
    "LaunchImage.png": 168,
    "LaunchImage@2x.png": 336,
    "LaunchImage@3x.png": 504,
}


def main():
    base = build_base()
    for name, size in SIZES.items():
        out = os.path.join(OUT, name)
        base.resize((size, size), Image.LANCZOS).save(out)
        print("wrote", name, size)
    rounded = rounded_icon()
    for name, size in LAUNCH_SIZES.items():
        out = os.path.join(LAUNCH_OUT, name)
        rounded.resize((size, size), Image.LANCZOS).save(out)
        print("wrote", name, size)
    print("done ->", OUT)


if __name__ == "__main__":
    main()
