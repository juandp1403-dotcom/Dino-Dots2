"""Mapa de flujo del humo de Tova en la Cima de las gemas (lo usa HumoTova): por dónde y cuánto se mueve el humo del
dibujo. R y G, la dirección (0,5 = quieto); B, cuánto humo hay (0 en el cráter, el cielo, la montaña y los cristales).

    python tests/herramientas/humo_tova_dd2.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SALIDA = Path(__file__).resolve().parents[2] / "assets/sprites/mapas/efectos/humo_tova_flujo.png"
## Zona del dibujo HD (1920×1280) que se mueve; la misma de HumoTova.ZONA (×4).
X0, Y0, ANCHO, ALTO = 944, 0, 496, 208
## La columna de humo: (x, y, medio ancho), en píxeles del dibujo HD, del cráter hacia arriba a la derecha.
COLUMNA = [(1067, 114, 9), (1069, 100, 13), (1078, 84, 20), (1094, 64, 30), (1116, 48, 36), (1150, 40, 40), (1190, 36, 44),
           (1230, 24, 42), (1270, 12, 40), (1320, 2, 36), (1390, -8, 30), (1450, -14, 24)]


def main() -> None:
    p = np.array(COLUMNA, dtype=float)
    fino = np.linspace(0, len(p) - 1, 240)
    xs, ys, rs = (np.interp(fino, range(len(p)), p[:, k]) for k in range(3))
    dx, dy = np.gradient(xs), np.gradient(ys)
    largo = np.hypot(dx, dy)
    mascara = Image.new("L", (ANCHO, ALTO), 0)
    dibujo = ImageDraw.Draw(mascara)
    for x, y, r in zip(xs - X0, ys - Y0, rs):
        dibujo.ellipse((x - r, y - r, x + r, y + r), fill=255)
    b = np.asarray(mascara.filter(ImageFilter.GaussianBlur(7)), dtype=float) / 255
    yy, xx = np.mgrid[0:ALTO, 0:ANCHO]
    cerca = np.argmin((xx[..., None] - (xs - X0)) ** 2 + (yy[..., None] - (ys - Y0)) ** 2, axis=2)
    # Junto al cráter el humo casi no se corre (si no, arrastraría la montaña).
    b *= np.clip((112 - (yy + Y0)) / 34, 0, 1)
    # Lo que está fuera del borde derecho de la zona se queda quieto, sin corte.
    b *= np.clip((ANCHO - 1 - xx) / 50, 0, 1)
    rojo, verde = (dx / largo)[cerca], (dy / largo)[cerca]
    # La dirección, suave: sin costuras entre un tramo y otro.
    imagen = np.dstack([rojo * 0.5 + 0.5, verde * 0.5 + 0.5, b])
    capas = [Image.fromarray((imagen[..., k] * 255).astype(np.uint8)) for k in range(3)]
    capas[:2] = [c.filter(ImageFilter.GaussianBlur(6)) for c in capas[:2]]
    Image.merge("RGB", capas).save(SALIDA, optimize=True)


if __name__ == "__main__":
    main()
