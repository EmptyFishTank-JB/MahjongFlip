"""Redraws the studio logo (tools/logo.png, pixel art) in the tiles' own colours, flat, for
bake_faces.gd to engrave. The tank keeps its pixels; the words and the circle are drawn
afresh so they stay sharp.
  blender -b --factory-startup --python tools/make_logo.py
  godot_console --path . --script res://tools/bake_faces.gd -- logo"""
import os

import bpy
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
N = 100  # the pixel art's own grid, 5.12 picture pixels each
P = 5.12
SIZE = (2048, 2688)  # the flat picture, shaped like a tile's face
LOGO = 1720  # how wide the logo is on it, inside the tile's rounded edges
IVORY, BLACK, RED, GREEN = "f8f3e4", "22262b", "b8322a", "1d7a4c"  # as in tile_art.gd
FONT = {"E":"11111 10000 10000 11110 10000 10000 11111","M":"10001 11011 10101 10101 10001 10001 10001","P":"11110 10001 10001 11110 10000 10000 10000","T":"11111 00100 00100 00100 00100 00100 00100","Y":"10001 10001 01010 00100 00100 00100 00100","F":"11111 10000 10000 11110 10000 10000 10000","I":"11111 00100 00100 00100 00100 00100 11111","S":"01111 10000 10000 01110 00001 00001 11110","H":"10001 10001 10001 11111 10001 10001 10001","A":"01110 10001 10001 11111 10001 10001 10001","N":"10001 11001 11001 10101 10011 10011 10001","K":"10001 10010 10100 11000 10100 10010 10001",".":"00000 00000 00000 00000 00000 00110 00110"," ":"00000 "*6+"00000","2":"01110 10001 00001 00110 01000 10000 11111","0":"01110 10001 10011 10101 11001 10001 01110","1":"00100 01100 00100 00100 00100 00100 01110"}


def colour(text):
    return np.array([int(text[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def load(path):
    image = bpy.data.images.load(path)
    image.colorspace_settings.name = "Non-Color"
    wide, high = image.size
    return np.array(image.pixels[:], np.float32).reshape(high, wide, 4)[::-1, :, :3]


def save(picture, path):
    high, wide = picture.shape[:2]
    image = bpy.data.images.new("logo", wide, high)
    image.colorspace_settings.name = "Non-Color"
    image.pixels = np.dstack([picture, np.ones((high, wide))])[::-1].astype(np.float32).ravel()
    image.filepath_raw = path
    image.file_format = "PNG"
    image.save()


def tank():
    """Which grid pixels are ink: the lines and the gravel, without the words and circle."""
    source = load(os.path.join(HERE, "logo.png"))
    grey = np.zeros((N, N))
    for y in range(N):
        for x in range(N):
            cy, cx = (y + 0.5) * P, (x + 0.5) * P
            patch = source[int(cy - 1.2):int(cy + 1.8), int(cx - 1.2):int(cx + 1.8)].reshape(-1, 3)
            grey[y, x] = np.median(patch, 0) @ (0.3, 0.59, 0.11)
    y, x = np.mgrid[0:N, 0:N]
    far = np.hypot(x - 49.5, y - 49.5)
    words = (y >= 14) & (y <= 26) & (x >= 17) & (x <= 82) & ~((y >= 22) & (x <= 43))
    circle = (far >= 44) & ~((x >= 18) & (x <= 40) & (y >= 68) & (y <= 85))
    gone = words | circle | (far >= 49)
    gravel = (grey > 0.45) & (grey < 0.86) & (y >= 60) & (y <= 69) & (x >= 21) & (x <= 69)
    return ((grey < 0.285) | gravel) & ~gone


def words(n):
    out = np.zeros((n, n), bool)
    k = n / 512
    for text, x0, y0, ux, uy in (("EMPTYFISHTANK", 98, 79, 4.12, 4.0), ("EST. 2021", 250, 112, 3.1, 2.9)):
        for i, letter in enumerate(text):
            for row, bits in enumerate(FONT[letter].split()):
                for column, bit in enumerate(bits):
                    if bit == "1":
                        x, y = x0 + (i * 6 + column) * ux, y0 + row * uy
                        out[round(y * k):round((y + uy) * k), round(x * k):round((x + ux) * k)] = True
    return out


grid = (np.arange(LOGO) * N / LOGO).astype(int)
gx, gy = np.meshgrid(grid, grid)
far = np.hypot(gx - 49.5, gy - 49.5)
logo = np.empty((LOGO, LOGO, 3))
logo[:] = colour(IVORY)
logo[(far > 46.4) & (far < 48.7)] = colour(GREEN)
logo[tank()[grid][:, grid]] = colour(BLACK)
logo[words(LOGO)] = colour(RED)
flat = np.empty((SIZE[1], SIZE[0], 3))
flat[:] = colour(IVORY)
left, top = (SIZE[0] - LOGO) // 2, (SIZE[1] - LOGO) // 2
flat[top:top + LOGO, left:left + LOGO] = logo
save(flat, os.path.join(HERE, "logo_flat.png"))
