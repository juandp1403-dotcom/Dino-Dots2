"""Los barrotes de las jaulas del Cañón de los Huesos (historia.md, capítulo 4, escena 5): recortados del mismo
dibujo (mapas/canon_huesos.png en HD), para poner a los dinos robados dentro de cada jaula, entre el dibujo y sus
barrotes.

    python tests/herramientas/jaulas_canon_dd2.py

La madera son los tonos claros de las ramas (más verdes que la roca roja), solo donde son delgados (la arena
del suelo es del mismo tono pero ancha), y su contorno oscuro; el suelo de dentro queda transparente. Escribe assets/sprites/mapas/canon_huesos_barrotes.png
(480×320) y su HD (1920×1280).
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = RAIZ / "assets" / "sprites_hd" / "mapas" / "canon_huesos.png"
## Las jaulas en el dibujo de Gemini (1248×832): izquierda, arriba, derecha arriba y derecha abajo.
JAULAS = [(638, 212, 762, 352), (738, 152, 864, 285), (1033, 248, 1159, 377), (1025, 366, 1154, 504)]


def barrotes(imagen: Image.Image) -> Image.Image:
    a = np.asarray(imagen.convert("RGB")).astype(int)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    clara = (g / np.maximum(r, 1) > 0.62) & ((r + g + b) > 230)
    # Las ramas son delgadas; la arena del suelo, ancha: lo que sobrevive a una apertura grande es suelo.
    lado = max(5, round(15 * a.shape[1] / 1920)) | 1
    capa = Image.fromarray((clara * 255).astype(np.uint8))
    ancha = np.asarray(capa.filter(ImageFilter.MinFilter(lado)).filter(ImageFilter.MaxFilter(lado))) > 0
    clara &= ~ancha
    cerca = np.asarray(Image.fromarray((clara * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))) > 0
    madera = clara | (cerca & ((r + g + b) < 260))
    k = a.shape[1] / 1248
    mascara = np.zeros(madera.shape, bool)
    for x0, y0, x1, y1 in JAULAS:
        x0, y0, x1, y1 = (int(v * k) for v in (x0, y0, x1, y1))
        mascara[y0:y1, x0:x1] = madera[y0:y1, x0:x1]
    return Image.fromarray(np.dstack([a, mascara * 255]).astype(np.uint8), "RGBA")


def main() -> None:
    hd = barrotes(Image.open(ORIGEN))
    for carpeta, tamano in (("sprites_hd", hd.size), ("sprites", (480, 320))):
        ruta = RAIZ / "assets" / carpeta / "mapas" / "canon_huesos_barrotes.png"
        (hd if tamano == hd.size else hd.resize(tamano, Image.Resampling.LANCZOS)).save(ruta)
        print(ruta.relative_to(RAIZ))


if __name__ == "__main__":
    main()
