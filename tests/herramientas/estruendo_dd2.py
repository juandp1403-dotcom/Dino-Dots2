"""El escenario de los Estruendo en Aldea Tres Ríos (historia.md, capítulo 3, escena 2): los tambores de piel de
Mamuthus con las banderas, encima de la plataforma de combate, y la red con banderines que cierra el río. Dibujos de
Gemini con fondo magenta (`Mapas rios/escenario_estruendo.png` y `red_estruendo.png`); aldea_tres_rios.gd los pone
hasta vencer a Bombo.

    python tests/herramientas/estruendo_dd2.py

- assets/sprites_hd/mapas/objetos/<nombre>.png  (×4, el que usa el juego)
- assets/sprites/mapas/objetos/<nombre>.png     (tamaño normal)
"""
from pathlib import Path

import numpy as np
from PIL import Image

from iconos_gemini_dd2 import sin_magenta

RAIZ = Path(__file__).resolve().parents[2]
GEMINI = Path("C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion/Mapas rios")
E = 4
## Ancho en píxeles del juego: el escenario ocupa el fondo de la plataforma (3,5 casillas); la red cruza el río.
ANCHOS = {"escenario_estruendo": 58, "red_estruendo": 104}


def main() -> None:
    for nombre, ancho in ANCHOS.items():
        rgba = sin_magenta(GEMINI / f"{nombre}.png")
        ys, xs = np.nonzero(rgba[..., 3] > 0.05)
        recorte = Image.fromarray((rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1] * 255).round().astype(np.uint8))
        alto = round(recorte.height * ancho / recorte.width)
        for carpeta, escala, filtro in (("sprites_hd", E, Image.LANCZOS), ("sprites", 1, Image.BOX)):
            ruta = RAIZ / "assets" / carpeta / "mapas" / "objetos" / f"{nombre}.png"
            ruta.parent.mkdir(parents=True, exist_ok=True)
            recorte.resize((ancho * escala, alto * escala), filtro).save(ruta)
            print(ruta.relative_to(RAIZ), (ancho * escala, alto * escala))


if __name__ == "__main__":
    main()
