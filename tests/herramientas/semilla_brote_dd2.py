"""La Semilla Madre recién plantada en el Bosque Hondo (historia.md, escena 7): el montículo de tierra con su brote,
del dibujo de Gemini (`objetos/semilla_brote.png`, fondo magenta). Va encima del hoyo del claro (bosque_hondo_1.gd).

    python tests/herramientas/semilla_brote_dd2.py

- assets/sprites_hd/mapas/objetos/semilla_brote.png  (×4, el que usa el juego)
- assets/sprites/mapas/objetos/semilla_brote.png     (tamaño normal)
"""
from pathlib import Path

import numpy as np
from PIL import Image

from iconos_gemini_dd2 import sin_magenta

RAIZ = Path(__file__).resolve().parents[2]
GEMINI = Path("C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion/objetos/semilla_brote.png")
HD = RAIZ / "assets" / "sprites_hd" / "mapas" / "objetos" / "semilla_brote.png"
NORMAL = RAIZ / "assets" / "sprites" / "mapas" / "objetos" / "semilla_brote.png"
E = 4
## Ancho en píxeles del juego: el montículo tapa el hoyo del dibujo (3 casillas).
ANCHO = 52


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


if __name__ == "__main__":
    main()
