"""Retratos del protagonista de Dino-dots 2 (chico y chica) para la pantalla de elegir personaje, reducidos de las
referencias del autor (`arte/referencias/personajes/tundra/jugador.png` y `jugadora.png`).

    python tests/herramientas/retratos_dd2.py

Salida en assets/sprites/personajes/retratos/:
  jugador.png, jugadora.png            de cuerpo entero, 64 px de alto
  jugador_mini.png, jugadora_mini.png  hoja de 3×4 cuadros de 24×32 con la figura de frente (para el teclado del
                                       nombre, hasta que estén las hojas de caminar del mapa)
"""

from pathlib import Path

import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / "arte" / "referencias" / "personajes" / "tundra"
SALIDA = RAIZ / "assets" / "sprites" / "personajes" / "retratos"
CUADRO = (24, 32)


def reducir(imagen: Image.Image, alto: int, colores: int = 32) -> Image.Image:
    """Promedia solo los píxeles de la figura (el fondo no se mezcla en el borde) y ajusta a una paleta corta."""
    pix = np.asarray(imagen.convert("RGBA")).astype(float)
    caja = Image.fromarray(pix[..., 3].astype(np.uint8)).getbbox()
    pix = pix[caja[1]:caja[3], caja[0]:caja[2]]
    destino = (max(1, round(pix.shape[1] * alto / pix.shape[0])), alto)
    cubre = np.asarray(Image.fromarray(pix[..., 3].astype(np.uint8)).resize(destino, Image.Resampling.BOX)) / 255.0
    canales = [np.asarray(Image.fromarray((pix[..., c] * pix[..., 3] / 255.0).astype(np.float32), mode="F")
                          .resize(destino, Image.Resampling.BOX)) for c in range(3)]
    rgb = np.clip(np.stack(canales, -1) / np.maximum(cubre[..., None], 1e-6), 0, 255).astype(np.uint8)
    salida = np.asarray(Image.fromarray(rgb).quantize(colores, dither=Image.Dither.NONE).convert("RGBA")).copy()
    salida[..., 3] = np.where(cubre > 0.5, 255, 0)
    return Image.fromarray(salida)


def hoja_mini(figura: Image.Image) -> Image.Image:
    """Los 12 cuadros con la figura de frente; en los de paso sube 1 px, para que se vea viva."""
    hoja = Image.new("RGBA", (CUADRO[0] * 3, CUADRO[1] * 4))
    for fila in range(4):
        for columna in range(3):
            x = columna * CUADRO[0] + (CUADRO[0] - figura.width) // 2
            y = fila * CUADRO[1] + CUADRO[1] - figura.height - (1 if columna else 0)
            hoja.alpha_composite(figura, (x, max(fila * CUADRO[1], y)))
    return hoja


def main() -> None:
    for nombre in ("jugador", "jugadora"):
        imagen = Image.open(FUENTE / f"{nombre}.png")
        retrato = reducir(imagen, 64)
        retrato.save(SALIDA / f"{nombre}.png")
        hoja_mini(reducir(imagen, 30)).save(SALIDA / f"{nombre}_mini.png")
        print(nombre, retrato.size)


if __name__ == "__main__":
    main()
