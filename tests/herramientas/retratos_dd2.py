"""Retratos del protagonista de Dino-dots 2 (chico y chica) para la pantalla de elegir personaje.

    python tests/herramientas/retratos_dd2.py

Las referencias del autor (`arte/referencias/personajes/tundra/jugador.png` y `jugadora.png`) son pixel art ampliado
(cada píxel mide unos 8 px). Primero se recuperan sus píxeles exactos (`referencias.nativa`, ~130 px de alto) y
después se llevan al tamaño de la pantalla por mayoría de color (no promediando, que emborrona), con contorno oscuro
de 1 px en todo el borde, como pide la guía de pixel art.

Salida en assets/sprites/personajes/retratos/jugador.png y jugadora.png (88 px de alto).
"""

import sys
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / "herramientas"))
from referencias import _cuadricula  # noqa: E402

FUENTE = RAIZ / "arte" / "referencias" / "personajes" / "tundra"
SALIDA = RAIZ / "assets" / "sprites" / "personajes" / "retratos"
ALTO = 88
CELDA = 8.0


def nativa_rgba(ruta: Path) -> np.ndarray:
    """Un píxel por celda de la cuadrícula del autor, con su transparencia."""
    a = np.asarray(Image.open(ruta).convert("RGBA")).astype(float)
    centros = []
    for eje, largo in ((0, a.shape[0]), (1, a.shape[1])):
        periodo, inicio = _cuadricula(a[..., :3], eje, CELDA)
        centros.append([c for c in (inicio + (k + 0.5) * periodo for k in range(-1, int(largo / periodo) + 1))
                        if 1 < c < largo - 2])
    r = 2
    salida = np.zeros((len(centros[0]), len(centros[1]), 4), np.uint8)
    for j, y in enumerate(centros[0]):
        for i, x in enumerate(centros[1]):
            celda = a[max(0, int(y) - r):int(y) + r + 1, max(0, int(x) - r):int(x) + r + 1].reshape(-1, 4)
            salida[j, i] = np.median(celda, axis=0)
    salida[..., 3] = np.where(salida[..., 3] > 127, 255, 0)
    return salida


def a_mayoria(pix: np.ndarray, alto: int) -> np.ndarray:
    """Cada píxel nuevo toma el color que más cubre su zona (los colores se agrupan un poco para votar)."""
    filas = np.nonzero(pix[..., 3].any(1))[0]
    columnas = np.nonzero(pix[..., 3].any(0))[0]
    pix = pix[filas[0]:filas[-1] + 1, columnas[0]:columnas[-1] + 1]
    factor = pix.shape[0] / alto
    ancho = max(1, round(pix.shape[1] / factor))
    salida = np.zeros((alto, ancho, 4), np.uint8)
    for j in range(alto):
        for i in range(ancho):
            y0, y1 = int(j * factor), max(int(j * factor) + 1, int((j + 1) * factor))
            x0, x1 = int(i * factor), max(int(i * factor) + 1, int((i + 1) * factor))
            zona = pix[y0:y1, x0:x1].reshape(-1, 4)
            opacos = zona[zona[:, 3] > 0]
            if len(opacos) * 2 < len(zona):
                continue
            votos = Counter(tuple(int(v) // 12 for v in p[:3]) for p in opacos)
            ganador = votos.most_common(1)[0][0]
            elegidos = [p for p in opacos if tuple(int(v) // 12 for v in p[:3]) == ganador]
            salida[j, i, :3] = np.mean(elegidos, axis=0)[:3]
            salida[j, i, 3] = 255
    return salida


def contorno(pix: np.ndarray) -> np.ndarray:
    """El borde de la figura en un tono oscuro de su propio color (contorno de color, no negro puro)."""
    opaco = pix[..., 3] > 0
    borde = opaco & ~(np.roll(opaco, 1, 0) & np.roll(opaco, -1, 0) & np.roll(opaco, 1, 1) & np.roll(opaco, -1, 1))
    salida = pix.copy()
    for y, x in zip(*np.nonzero(borde)):
        color = pix[y, x, :3].astype(float)
        if color.sum() > 150:
            salida[y, x, :3] = (color * 0.35 + np.array([20, 12, 18])).astype(np.uint8)
    return salida


def main() -> None:
    for nombre in ("jugador", "jugadora"):
        retrato = contorno(a_mayoria(nativa_rgba(FUENTE / f"{nombre}.png"), ALTO))
        Image.fromarray(retrato).save(SALIDA / f"{nombre}.png")
        print(nombre, retrato.shape[1], "×", retrato.shape[0])


if __name__ == "__main__":
    main()
