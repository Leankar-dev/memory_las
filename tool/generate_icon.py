"""Gera os assets do ícone do app em assets/icon/ (requer Pillow)."""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

SIZE = 1024
SS = 2  # supersampling para suavizar as bordas
OUT = Path(__file__).resolve().parent.parent / "assets" / "icon"
FONT = "C:/Windows/Fonts/arialbd.ttf"


def gradient(size, top, bottom):
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        t = y / (size - 1)
        color = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(size):
            px[x, y] = color
    return img


def card_layer(w, h, radius, face):
    """Carta com borda branca; `face` desenha o conteúdo interno."""
    layer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.rounded_rectangle((0, 0, w - 1, h - 1), radius, fill=(255, 255, 255, 255))
    face(layer, d, w, h)
    return layer


def back_face(layer, d, w, h):
    m = int(w * 0.07)
    inner = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    grad = gradient(max(w, h), (92, 107, 192), (57, 73, 171)).crop((0, 0, w, h))
    mask = Image.new("L", (w, h), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        (m, m, w - m, h - m), int(w * 0.12), fill=255
    )
    inner.paste(grad, (0, 0), mask)
    layer.alpha_composite(inner)
    font = ImageFont.truetype(FONT, int(h * 0.62))
    d.text((w / 2, h / 2 + h * 0.02), "?", font=font, fill=(255, 255, 255, 255), anchor="mm")


def front_face(layer, d, w, h):
    m = int(w * 0.07)
    d.rounded_rectangle((m, m, w - m, h - m), int(w * 0.12), fill=(255, 248, 225, 255))
    cx, cy, r = w / 2, h / 2, w * 0.33
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(255, 202, 40, 255), outline=(245, 160, 0, 255), width=int(w * 0.02))
    ex, ey, er = r * 0.38, r * 0.25, r * 0.12
    for sign in (-1, 1):
        d.ellipse((cx + sign * ex - er, cy - ey - er * 1.3, cx + sign * ex + er, cy - ey + er * 1.3), fill=(62, 39, 35, 255))
    mr = r * 0.62
    d.arc((cx - mr, cy - mr * 0.7, cx + mr, cy + mr * 0.9), 20, 160, fill=(62, 39, 35, 255), width=int(w * 0.035))


def place(canvas, layer, center, angle):
    rotated = layer.rotate(angle, resample=Image.BICUBIC, expand=True)
    x = int(center[0] - rotated.width / 2)
    y = int(center[1] - rotated.height / 2)
    # a sombra é desenhada no canvas inteiro para o blur não ser cortado
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    mask = rotated.getchannel("A").point(lambda a: int(a * 0.35))
    shadow.paste((0, 0, 0, 255), (x + 8 * SS, y + 16 * SS), mask)
    shadow = shadow.filter(ImageFilter.GaussianBlur(14 * SS))
    canvas.alpha_composite(shadow)
    canvas.alpha_composite(rotated, (x, y))


def foreground():
    s = SIZE * SS
    canvas = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    w, h, radius = 346 * SS, 458 * SS, 58 * SS
    place(canvas, card_layer(w, h, radius, back_face), (375 * SS, 540 * SS), 9)
    place(canvas, card_layer(w, h, radius, front_face), (640 * SS, 495 * SS), -9)
    return canvas.resize((SIZE, SIZE), Image.LANCZOS)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    bg = gradient(SIZE, (30, 136, 229), (94, 53, 177)).convert("RGBA")
    fg = foreground()
    bg.save(OUT / "icon_background.png")
    fg.save(OUT / "icon_foreground.png")
    full = bg.copy()
    full.alpha_composite(fg)
    full.convert("RGB").save(OUT / "icon.png")


if __name__ == "__main__":
    main()
