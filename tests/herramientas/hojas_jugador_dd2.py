"""Hojas de caminar del protagonista de Dino-dots 2 y fondo de la pantalla de elegir personaje, desde las imágenes
del autor en `arte/jugador/` (fondo magenta).

    python tests/herramientas/hojas_jugador_dd2.py [--vista carpeta]

- `jugador_caminar.jpg`, `jugadora_caminar.jpg`: 3 columnas (quieto, paso izquierdo, paso derecho) × 4 filas (abajo,
  arriba, izquierda, derecha) → `assets/sprites/personajes/jugador.png` y `jugadora.png`, hojas de 3×4 cuadros de
  24×32 como las de Dino-dots 1. Cada cuadro se reduce por mayoría de color (nítido) con contorno de 1 px; en cada
  fila los cuadros conservan su posición relativa (los pies no bailan).
- `fondo_elegir.jpg` → `assets/sprites/ui/personaje_fondo_dd2.png` (240×112).
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fondos_intro import reducir  # noqa: E402
from retratos_dd2 import a_mayoria, contorno  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / "arte" / "jugador"
PERSONAJES = RAIZ / "assets" / "sprites" / "personajes"
CUADRO = (24, 32)
ALTO_FIGURA = 30


def celdas(ruta: Path) -> tuple[np.ndarray, list[list[tuple]]]:
    """La hoja sin el magenta y, por celda de la cuadrícula 3×4, la caja de su figura (todas las manchas de la celda)."""
    pix = np.asarray(Image.open(ruta).convert("RGB")).astype(int)
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    figura = ndimage.binary_opening(~((r - g > 100) & (b - g > 100)), iterations=2)
    etiquetas, cuantas = ndimage.label(figura)
    alto, ancho = figura.shape
    cajas: list[list] = [[None] * 3 for _ in range(4)]
    for i, caja in enumerate(ndimage.find_objects(etiquetas)):
        if (etiquetas[caja] == i + 1).sum() < 400:
            continue
        fila = min(3, int((caja[0].start + caja[0].stop) / 2 / (alto / 4)))
        columna = min(2, int((caja[1].start + caja[1].stop) / 2 / (ancho / 3)))
        y0, y1, x0, x1 = caja[0].start, caja[0].stop, caja[1].start, caja[1].stop
        if cajas[fila][columna]:
            a = cajas[fila][columna]
            y0, y1, x0, x1 = min(y0, a[0]), max(y1, a[1]), min(x0, a[2]), max(x1, a[3])
        cajas[fila][columna] = (y0, y1, x0, x1)
    rgba = np.dstack([pix, np.where(figura, 255, 0)]).astype(np.uint8)
    return rgba, cajas


def hoja(ruta: Path) -> Image.Image:
    rgba, cajas = celdas(ruta)
    alto_hoja, ancho_hoja = rgba.shape[:2]
    # Un solo factor para toda la hoja: la figura de frente, quieta, mide ALTO_FIGURA.
    frente = cajas[0][0]
    factor = (frente[1] - frente[0]) / ALTO_FIGURA
    salida = Image.new("RGBA", (CUADRO[0] * 3, CUADRO[1] * 4))
    for fila in range(4):
        quieto = cajas[fila][0]
        celda_x = ancho_hoja / 3
        centro_quieto = (quieto[2] + quieto[3]) / 2 - 0 * celda_x
        pies = max(c[1] for c in cajas[fila])
        for columna in range(3):
            y0, y1, x0, x1 = cajas[fila][columna]
            trozo = rgba[y0:y1, x0:x1]
            alto = max(1, round((y1 - y0) / factor))
            figura = Image.fromarray(contorno(a_mayoria(trozo, alto)))
            # Posición relativa a la figura quieta de su fila (desplazada a su celda en la hoja del autor).
            centro = (x0 + x1) / 2 - columna * celda_x
            x = round(CUADRO[0] / 2 + (centro - centro_quieto) / factor - figura.width / 2)
            y = round(CUADRO[1] - 1 - (pies - y1) / factor - figura.height)
            x = min(max(0, x), CUADRO[0] - figura.width)
            y = min(max(0, y), CUADRO[1] - figura.height)
            salida.alpha_composite(figura, (columna * CUADRO[0] + x, fila * CUADRO[1] + y))
    return salida


def main() -> None:
    vista = None
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
    for nombre in ("jugador", "jugadora"):
        imagen = hoja(FUENTE / f"{nombre}_caminar.jpg")
        imagen.save(PERSONAJES / f"{nombre}.png")
        if vista:
            imagen.resize((imagen.width * 5, imagen.height * 5), Image.Resampling.NEAREST).save(vista / f"{nombre}.png")
    fondo = reducir(Image.open(FUENTE / "fondo_elegir.jpg"), (240, 112), 64)
    fondo.save(RAIZ / "assets" / "sprites" / "ui" / "personaje_fondo_dd2.png")
    if vista:
        fondo.resize((720, 336), Image.Resampling.NEAREST).save(vista / "fondo_elegir.png")
    print("Listo: jugador.png, jugadora.png, personaje_fondo_dd2.png")


if __name__ == "__main__":
    main()
