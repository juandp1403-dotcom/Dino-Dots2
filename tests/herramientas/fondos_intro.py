"""Pasa los fondos de la cinemática inicial (pintados aparte, en `arte/intro/`) a la cuadrícula del juego.

Cada imagen fuente es pixel art grande (unos 9 px por píxel de arte). Aquí se recorta a su formato, se reduce a
los píxeles de arte del juego y se ajusta a una paleta corta sin trama, para que los bordes queden nítidos.

    python tests/herramientas/fondos_intro.py [--vista carpeta]

Salida: `assets/sprites/cinematica/dd2_<n>_fondo.png` y `dd2_5_cueva.png` (solo la roca de la cueva de la
escena 5, que se abre alrededor al salir en la escena 6).
"""

import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / "arte" / "intro"
SALIDA = RAIZ / "assets" / "sprites" / "cinematica"

# nombre de la fuente, tamaño en el juego, colores de la paleta
FONDOS = {
    1: ("1_caida.jpg", (240, 192), 64),
    2: ("2_refugios.jpg", (373, 160), 64),
    3: ("3_duelo.jpg", (240, 160), 56),
    4: ("4_tova.jpg", (240, 427), 64),
    5: ("5_invierno.jpg", (240, 160), 56),
}


def recortar(imagen: Image.Image, tamano: tuple[int, int]) -> Image.Image:
    """Recorta al centro hasta el formato del tamaño pedido (sin deformar)."""
    ancho, alto = imagen.size
    objetivo = tamano[0] / tamano[1]
    if ancho / alto > objetivo:
        nuevo = round(alto * objetivo)
        x = (ancho - nuevo) // 2
        return imagen.crop((x, 0, x + nuevo, alto))
    nuevo = round(ancho / objetivo)
    y = (alto - nuevo) // 2
    return imagen.crop((0, y, ancho, y + nuevo))


def reducir(imagen: Image.Image, tamano: tuple[int, int], colores: int) -> Image.Image:
    """A los píxeles del juego: la media de cada bloque, y una paleta corta para quitar el borroso."""
    pequena = recortar(imagen.convert("RGB"), tamano).resize(tamano, Image.Resampling.BOX)
    return pequena.quantize(colores, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGBA")


def roca_de_cueva(imagen: Image.Image) -> np.ndarray:
    """La roca de la cueva: lo oscuro que toca el borde de la imagen (la boca queda fuera)."""
    pix = np.asarray(imagen).astype(int)
    alto, ancho = pix.shape[:2]
    luz = pix[..., :3].max(axis=2)
    # Roca: oscura y parda (el cielo de la noche es oscuro pero azul).
    oscura = (luz < 118) & ~((pix[..., 2] > pix[..., 0] + 14) & (luz > 40))
    roca = np.zeros((alto, ancho), bool)
    cola = deque()
    for x in range(ancho):
        for y in (0, alto - 1):
            if oscura[y, x]:
                cola.append((y, x))
    for y in range(alto):
        for x in (0, ancho - 1):
            if oscura[y, x]:
                cola.append((y, x))
    while cola:
        y, x = cola.popleft()
        if roca[y, x] or not oscura[y, x]:
            continue
        roca[y, x] = True
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < alto and 0 <= nx < ancho and not roca[ny, nx]:
                cola.append((ny, nx))
    # Cierra los huecos pequeños (estrellas y copos sobre la roca).
    for _ in range(2):
        vecinos = sum(np.roll(np.roll(roca, dy, 0), dx, 1) for dy in (-1, 0, 1) for dx in (-1, 0, 1))
        roca |= vecinos >= 6
    return roca


def piezas_de_cueva(imagen: Image.Image) -> dict[str, Image.Image]:
    """Solo la roca de la cueva, para que la boca se abra alrededor al salir (escena 6)."""
    sola = np.asarray(imagen).copy()
    sola[~roca_de_cueva(imagen), 3] = 0
    return {"dd2_5_cueva": Image.fromarray(sola)}


def main() -> None:
    vista = None
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
    salidas: dict[str, Image.Image] = {}
    for n, (fuente, tamano, colores) in FONDOS.items():
        fondo = reducir(Image.open(FUENTE / fuente), tamano, colores)
        salidas[f"dd2_{n}_fondo"] = fondo
        if n == 5:
            salidas.update(piezas_de_cueva(fondo))
    for nombre, imagen in salidas.items():
        imagen.save(SALIDA / f"{nombre}.png")
        if vista:
            imagen.resize((imagen.width * 3, imagen.height * 3), Image.Resampling.NEAREST).save(vista / f"{nombre}.png")
    print("fondos:", ", ".join(salidas))


if __name__ == "__main__":
    main()
