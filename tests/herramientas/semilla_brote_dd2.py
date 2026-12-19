"""La Semilla Madre recién plantada en el Bosque Hondo (historia.md, escena 7): el montículo de tierra con su brote,
del dibujo de Gemini (`objetos/semilla_brote.png`, fondo magenta). Va encima del hoyo del claro (bosque_hondo_1.gd).

    python tests/herramientas/semilla_brote_dd2.py

- assets/sprites_hd/mapas/objetos/semilla_brote.png  (×4, el que usa el juego)
- assets/sprites/mapas/objetos/semilla_brote.png     (tamaño normal)
- assets/sprites{_hd,}/mapas/objetos/semilla_parche.png: arena del mismo dibujo, clonada de al lado, que tapa el
  montón de tierra que se sacó al cavar (con la semilla plantada, la tierra volvió al hoyo).
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from iconos_gemini_dd2 import sin_magenta

RAIZ = Path(__file__).resolve().parents[2]
GEMINI = Path("C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion/objetos/semilla_brote.png")
HD = RAIZ / "assets" / "sprites_hd" / "mapas" / "objetos" / "semilla_brote.png"
NORMAL = RAIZ / "assets" / "sprites" / "mapas" / "objetos" / "semilla_brote.png"
E = 4
## Ancho en píxeles del juego: el montículo tapa el hoyo del dibujo (3 casillas).
ANCHO = 58
FONDO_HD = RAIZ / "assets" / "sprites_hd" / "mapas" / "bosque_hondo_1.png"
## El montón de tierra del dibujo, en píxeles HD (bosque_hondo_1.gd, PARCHE = esto / 4), y de dónde se clona la arena.
PARCHE = (1328, 520, 1428, 584)
ORIGEN = (-92, 32)


def main() -> None:
    rgba = sin_magenta(GEMINI)
    ys, xs = np.nonzero(rgba[..., 3] > 0.05)
    recorte = Image.fromarray((rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1] * 255).round().astype(np.uint8))
    alto = round(recorte.height * ANCHO / recorte.width)
    grande = recorte.resize((ANCHO * E, alto * E), Image.LANCZOS)
    normal = recorte.resize((ANCHO, alto), Image.BOX)
    for ruta, imagen in ((HD, grande), (NORMAL, normal)):
        ruta.parent.mkdir(parents=True, exist_ok=True)
        imagen.save(ruta)
        print(ruta.relative_to(RAIZ), imagen.size)
    parche()


def parche() -> None:
    x0, y0, x1, y1 = PARCHE
    fondo = Image.open(FONDO_HD).convert("RGB")
    arena = fondo.crop((x0 + ORIGEN[0], y0 + ORIGEN[1], x1 + ORIGEN[0], y1 + ORIGEN[1])).convert("RGBA")
    mascara = Image.new("L", arena.size, 0)
    ImageDraw.Draw(mascara).ellipse((6, 6, arena.width - 6, arena.height - 6), fill=255)
    arena.putalpha(mascara.filter(ImageFilter.GaussianBlur(3)))
    for ruta, imagen in ((HD.with_name("semilla_parche.png"), arena),
            (NORMAL.with_name("semilla_parche.png"), arena.resize((arena.width // E, arena.height // E), Image.BOX))):
        imagen.save(ruta)
        print(ruta.relative_to(RAIZ), imagen.size)


if __name__ == "__main__":
    main()
