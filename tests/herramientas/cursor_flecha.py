"""El cursor de los menús: la flecha de hueso y cuerda del autor (arte/ui/cursor_flecha.png).

Se reduce desde la imagen original y se guarda en alta resolución (×4, como los dinos):
assets/sprites_hd/ui/cursor_menu.png. TexturaHD la dibuja a ANCHO×ALTO píxeles del juego, con
mipmaps, así que se ve fina. assets/sprites/ui/cursor_menu.png es la misma flecha a 1× (respaldo).
Uso: python tests/herramientas/cursor_flecha.py
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).parent))
import dinos_hd_dd2 as hd  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = RAIZ / "arte/ui/cursor_flecha.png"
ANCHO = 14   # píxeles del juego
ESCALA = 4


def flecha() -> np.ndarray:
    """La flecha recortada a su figura (la imagen ya trae el fondo transparente)."""
    rgba = np.asarray(Image.open(ORIGEN).convert("RGBA")).copy()
    opaco = rgba[..., 3] > 128
    etiquetas, cuantas = ndimage.label(opaco, structure=np.ones((3, 3)))
    tamanos = np.bincount(etiquetas.ravel())
    opaco = np.isin(etiquetas, [i for i in range(1, cuantas + 1) if tamanos[i] >= 200])
    rgba[~opaco] = 0
    ys, xs = np.nonzero(opaco)
    return rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def main() -> None:
    nativa = flecha()
    print("original", nativa.shape[1], "×", nativa.shape[0])
    alta = hd.escalar(nativa, ANCHO * ESCALA / nativa.shape[1])
    falta = (-alta.shape[0]) % ESCALA
    alta = np.pad(alta, ((falta // 2, falta - falta // 2), (0, 0), (0, 0)))
    destino = RAIZ / "assets/sprites_hd/ui/cursor_menu.png"
    destino.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(alta).save(destino)
    baja = hd.escalar(alta, 1.0 / ESCALA)
    Image.fromarray(baja).save(RAIZ / "assets/sprites/ui/cursor_menu.png")
    print(destino.relative_to(RAIZ), alta.shape[1], "×", alta.shape[0], "→ en el juego", alta.shape[1] // ESCALA, "×", alta.shape[0] // ESCALA)


if __name__ == "__main__":
    main()
