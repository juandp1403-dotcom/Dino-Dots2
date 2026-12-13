"""El arte de la pantalla de la mochila, recortado de la imagen del autor (arte/ui/idea_mochila.jpg).

- mochila.png: la mochila de cuero sobre el mimbre (el panel izquierdo).
- bolsillo.png: la vasija de barro en su recuadro (la placa del bolsillo abierto).
Cada uno se guarda en alta resolución (×4) en assets/sprites_hd/ui/ y a 1× en assets/sprites/ui/
(respaldo). TexturaHD los dibuja a su tamaño del juego con mipmaps.
Uso: python tests/herramientas/ui_mochila.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = RAIZ / "arte/ui/idea_mochila.jpg"
ESCALA = 4
# La imagen mide 2688×1512; las cajas están en sus píxeles. Tamaño en el juego (ancho, alto).
PIEZAS = {
    "mochila": ((122, 330, 886, 866), (74, 52)),
    "bolsillo": ((111, 933, 277, 1080), (18, 16)),
}


def main() -> None:
    imagen = Image.open(ORIGEN).convert("RGB")
    for nombre, (caja, tamano) in PIEZAS.items():
        pieza = imagen.crop(caja)
        alta = pieza.resize((tamano[0] * ESCALA, tamano[1] * ESCALA), Image.LANCZOS)
        baja = pieza.resize(tamano, Image.LANCZOS)
        for carpeta, dibujo in (("assets/sprites_hd/ui", alta), ("assets/sprites/ui", baja)):
            destino = RAIZ / carpeta / (nombre + ".png")
            destino.parent.mkdir(parents=True, exist_ok=True)
            dibujo.save(destino)
        print(nombre, tamano, "→", alta.size)


if __name__ == "__main__":
    main()
