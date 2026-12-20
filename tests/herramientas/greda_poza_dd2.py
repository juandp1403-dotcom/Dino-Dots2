"""Greda metida en su poza de barro (Termas del Vapor, Hito 25), para ponerla quieta sobre el mapa.

Toma su diseño de Gemini («Pj volcan/disenos/greda.png», fondo gris liso), quita el fondo desde los bordes,
recorta y la deja a la escala de los personajes del mapa: `assets/sprites_hd/personajes/greda_poza.png` (HD)
y `assets/sprites/personajes/greda_poza.png` (un cuarto).

Uso:  python tests/herramientas/greda_poza_dd2.py
"""
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Pj volcan" / "disenos" / "greda.png"
RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / "assets" / "sprites" / "personajes" / "greda_poza.png"
SALIDA_HD = RAIZ / "assets" / "sprites_hd" / "personajes" / "greda_poza.png"
## Alto en el mapa (píxeles de 480×320): cabeza y torso, que asoman del barro (~1,7 casillas).
ALTO = 27
TOLERANCIA = 26


def quitar_fondo(rgb: np.ndarray) -> np.ndarray:
    """Alfa 0 en lo que se parece al gris del borde y se alcanza desde los bordes."""
    alto, ancho, _ = rgb.shape
    fondo = np.median(np.concatenate([rgb[0], rgb[-1], rgb[:, 0], rgb[:, -1]]), axis=0)
    parecido = np.abs(rgb.astype(int) - fondo.astype(int)).max(axis=2) <= TOLERANCIA
    fuera = np.zeros((alto, ancho), bool)
    cola = deque()
    for x in range(ancho):
        cola.extend([(0, x), (alto - 1, x)])
    for y in range(alto):
        cola.extend([(y, 0), (y, ancho - 1)])
    while cola:
        y, x = cola.popleft()
        if fuera[y, x] or not parecido[y, x]:
            continue
        fuera[y, x] = True
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < alto and 0 <= nx < ancho and not fuera[ny, nx]:
                cola.append((ny, nx))
    return np.where(fuera, 0, 255).astype(np.uint8)


def main() -> None:
    imagen = Image.open(ORIGEN).convert("RGB")
    rgb = np.asarray(imagen)
    alfa = quitar_fondo(rgb)
    # La mano suelta del borde izquierdo (de otra figura) no es de Greda: solo el trozo más grande.
    rgba = Image.fromarray(np.dstack([rgb, alfa]))
    caja = rgba.getchannel("A").getbbox()
    rgba = rgba.crop(caja)
    columnas = np.asarray(rgba.getchannel("A")).max(axis=0) > 0
    # Corta lo que quede separado a la izquierda por una franja vacía.
    vacias = np.where(~columnas)[0]
    if len(vacias) and vacias[0] < rgba.width * 0.15:
        rgba = rgba.crop((int(vacias[vacias < rgba.width * 0.15].max()) + 1, 0, rgba.width, rgba.height))
        rgba = rgba.crop(rgba.getchannel("A").getbbox())
    alto_hd = ALTO * 4
    ancho_hd = round(rgba.width * alto_hd / rgba.height)
    hd = rgba.resize((ancho_hd, alto_hd), Image.LANCZOS)
    SALIDA_HD.parent.mkdir(parents=True, exist_ok=True)
    hd.save(SALIDA_HD)
    pequena = hd.resize((max(1, ancho_hd // 4), ALTO), Image.BOX)
    pequena.save(SALIDA)
    print(f"greda_poza: {pequena.width}×{pequena.height} | HD {hd.width}×{hd.height}")


if __name__ == "__main__":
    main()
