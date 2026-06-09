#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成 MacPath 的 App 图标。
主题：复制路径 —— 蓝色圆角底 + 白色卡片 + 文件夹 + 面包屑路径 + 复制角标。

产物：
  App/MacPath/Assets.xcassets/AppIcon.appiconset/   （Xcode 资源目录，含 Contents.json）
  build/icon/MacPath.iconset/                        （供 iconutil 生成 .icns）
  build/icon/AppIcon-master.png                      （1024 预览）
"""
import os
import math
import json
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
APPICONSET = os.path.join(HERE, "Assets.xcassets", "AppIcon.appiconset")
OUTDIR = os.path.join(HERE, "..", "build", "icon")
ICONSET = os.path.join(OUTDIR, "MacPath.iconset")

S = 1024  # master canvas


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def rrect(draw, box, r, **kw):
    draw.rounded_rectangle(box, radius=r, **kw)


def render():
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))

    # ---- 圆角底（连续大圆角，接近 macOS squircle）----
    margin = 92
    box = (margin, margin, S - margin, S - margin)
    side = S - 2 * margin
    radius = int(side * 0.235)

    # 垂直蓝色渐变
    top = (96, 162, 255)   # 60A2FF
    bot = (37, 92, 214)    # 255CD6
    grad = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grad)
    for y in range(S):
        gd.line([(0, y), (S, y)], fill=lerp(top, bot, y / (S - 1)) + (255,))

    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle(box, radius=radius, fill=255)

    # 底部柔和投影
    shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        (box[0], box[1] + 22, box[2], box[3] + 22), radius=radius, fill=(20, 40, 90, 90))
    shadow = shadow.filter(ImageFilter.GaussianBlur(26))
    img = Image.alpha_composite(img, shadow)
    img.paste(grad, (0, 0), mask)

    # 顶部高光（让底色更有质感）
    sheen = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(sheen).rounded_rectangle(
        (box[0], box[1], box[2], box[1] + side * 0.5), radius=radius, fill=(255, 255, 255, 26))
    smask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(smask).rounded_rectangle(box, radius=radius, fill=255)
    img = Image.alpha_composite(img, Image.composite(sheen, Image.new("RGBA", (S, S), (0, 0, 0, 0)), smask))

    d = ImageDraw.Draw(img)

    # ---- 白色卡片（代表“被复制的内容”）----
    cx0, cy0, cx1, cy1 = 300, 322, 724, 778
    # 卡片投影
    csh = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(csh).rounded_rectangle((cx0, cy0 + 14, cx1, cy1 + 14), radius=46, fill=(10, 30, 80, 80))
    img = Image.alpha_composite(img, csh.filter(ImageFilter.GaussianBlur(18)))
    d = ImageDraw.Draw(img)
    rrect(d, (cx0, cy0, cx1, cy1), 46, fill=(255, 255, 255, 255))

    # ---- 复制角标：卡片后面再露出一张错位的卡片右上角 ----
    off = 30
    back = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(back).rounded_rectangle(
        (cx0 + off, cy0 - off, cx1 + off, cy1 - off), radius=46, fill=(214, 230, 255, 255))
    bmask = Image.new("L", (S, S), 0)
    # 只显示露出卡片右上角那部分（卡片范围之外）
    ImageDraw.Draw(bmask).rounded_rectangle((cx0 + off, cy0 - off, cx1 + off, cy1 - off), radius=46, fill=255)
    ImageDraw.Draw(bmask).rounded_rectangle((cx0, cy0, cx1, cy1), radius=46, fill=0)
    img = Image.alpha_composite(img, Image.composite(back, Image.new("RGBA", (S, S), (0, 0, 0, 0)), bmask))
    d = ImageDraw.Draw(img)
    # 重新画前卡片边缘干净
    rrect(d, (cx0, cy0, cx1, cy1), 46, fill=(255, 255, 255, 255))

    # ---- 卡片内容 ----
    blue = (45, 108, 220)
    lblue = (150, 188, 250)
    pad = 54
    ix0 = cx0 + pad
    ix1 = cx1 - pad

    # 1) 文件夹图形（蓝色）
    fx0, fy0 = ix0, cy0 + 70
    fw, fh = 150, 116
    # 文件夹后片（凸出的小标签）
    rrect(d, (fx0, fy0 - 26, fx0 + 72, fy0 + 24), 14, fill=blue)
    rrect(d, (fx0, fy0, fx0 + fw, fy0 + fh), 20, fill=blue)
    rrect(d, (fx0 + 12, fy0 + 16, fx0 + fw - 12, fy0 + fh), 14, fill=(86, 142, 240))

    # 面包屑路径：文件夹右侧的 ›  ›  分段
    chx = fx0 + fw + 34
    chy = fy0 + fh / 2
    for k in range(3):
        x = chx + k * 70
        d.line([(x, chy - 24), (x + 26, chy), (x, chy + 24)], fill=lblue, width=16, joint="curve")

    # 2) 路径文本（两条灰色圆角线，长短不一，像路径字符串）
    ty = fy0 + fh + 56
    rrect(d, (ix0, ty, ix1, ty + 30), 15, fill=(214, 222, 236))
    rrect(d, (ix0, ty + 56, ix0 + (ix1 - ix0) * 0.62, ty + 86), 15, fill=(224, 230, 242))

    # ---- 卡片顶部的“夹子”（让它更像剪贴板/被复制）----
    clw = 150
    clx0 = (cx0 + cx1) / 2 - clw / 2
    rrect(d, (clx0, cy0 - 26, clx0 + clw, cy0 + 34), 18, fill=(206, 220, 244))
    rrect(d, (clx0 + 24, cy0 - 40, clx0 + clw - 24, cy0 + 8), 16, fill=(232, 240, 252))

    return img


# 各像素尺寸（appiconset 用）
PNG_SIZES = [16, 32, 64, 128, 256, 512, 1024]

# appiconset Contents.json 条目： (size, scale, px)
ENTRIES = [
    ("16x16", "1x", 16), ("16x16", "2x", 32),
    ("32x32", "1x", 32), ("32x32", "2x", 64),
    ("128x128", "1x", 128), ("128x128", "2x", 256),
    ("256x256", "1x", 256), ("256x256", "2x", 512),
    ("512x512", "1x", 512), ("512x512", "2x", 1024),
]

# iconutil .iconset 文件名
ICNS_NAMES = {
    16: "icon_16x16.png", 32: "icon_32x32.png", 64: "icon_32x32@2x.png",
    128: "icon_128x128.png", 256: "icon_256x256.png", 512: "icon_512x512.png",
    1024: "icon_512x512@2x.png",
}
ICNS_EXTRA = {32: "icon_16x16@2x.png", 256: "icon_128x128@2x.png", 512: "icon_256x256@2x.png"}


def main():
    os.makedirs(APPICONSET, exist_ok=True)
    os.makedirs(ICONSET, exist_ok=True)
    os.makedirs(OUTDIR, exist_ok=True)

    master = render()
    master.save(os.path.join(OUTDIR, "AppIcon-master.png"))

    resized = {}
    for px in PNG_SIZES:
        resized[px] = master.resize((px, px), Image.LANCZOS)

    # appiconset pngs
    images = []
    for size, scale, px in ENTRIES:
        fname = f"icon_{size}_{scale}.png"
        resized[px].save(os.path.join(APPICONSET, fname))
        images.append({"filename": fname, "idiom": "mac", "scale": scale, "size": size})
    contents = {"images": images, "info": {"author": "xcode", "version": 1}}
    with open(os.path.join(APPICONSET, "Contents.json"), "w") as f:
        json.dump(contents, f, indent=2)

    # iconset for iconutil
    for px, name in ICNS_NAMES.items():
        resized[px].save(os.path.join(ICONSET, name))
    for px, name in ICNS_EXTRA.items():
        resized[px].save(os.path.join(ICONSET, name))

    print("appiconset ->", APPICONSET)
    print("iconset    ->", ICONSET)
    print("master     ->", os.path.join(OUTDIR, "AppIcon-master.png"))


if __name__ == "__main__":
    main()
