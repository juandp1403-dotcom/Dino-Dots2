"""Techos de los mapas de Dino-dots 2: la parte alta de carpas y casas, recortada del propio dibujo del mapa,
para dibujarla encima del jugador (nodo PrimerPlano). Así se puede pasar por detrás de la punta de una
carpa en vez de chocar con ella, como en los juegos de GBA.

    python tests/herramientas/techos_dd2.py [mapa ...] [--vista carpeta]

Cada techo es un rectángulo de casillas (x0, y0, x1, y1; x1 e y1 excluidos) que en generar_niveles.gd va en
"techos" y cuyas casillas son transitables. Dentro del rectángulo se quita el suelo: se rellena desde los
borde de arriba y la mitad alta de los lados por los colores parecidos a los del suelo de ese borde; lo que queda unido al
borde de abajo (donde la carpa sigue) es el techo. Si el techo se parece al suelo (las carpas rojas sobre la
tierra ocre), lleva además un polígono con su silueta (en casillas) y el techo es lo que queda dentro.
Entrada: assets/sprites_hd/mapas/<mapa>.png (1920×1280) y assets/sprites/mapas/<mapa>.png (480×320).
Salida:  assets/sprites_hd/mapas/<mapa>_techos.png y assets/sprites/mapas/<mapa>_techos.png (RGBA).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.spatial import cKDTree

RAIZ = Path(__file__).resolve().parents[2]
HD = RAIZ / "assets" / "sprites_hd" / "mapas"
NORMAL = RAIZ / "assets" / "sprites" / "mapas"
CASILLA_HD = 64
ESCALA = 4
## Distancia de color (RGB) hasta la que un píxel cuenta como suelo del borde.
UMBRAL = 26.0

## mapa → techos (x0, y0, x1, y1) en casillas. Deben coincidir con "techos" de generar_niveles.gd.
TECHOS: dict[str, list[tuple]] = {
    "refugio_risco": [
        # Carpa roja de Rufina: las varas y la corona de plumas.
        (3, 9, 7, 11, [(4.3, 9.33), (4.55, 9.25), (4.75, 9.22), (5.0, 9.22), (5.2, 9.28), (5.35, 9.35), (5.05, 9.9),
                        (5.0, 10.0), (5.25, 10.25), (5.55, 10.5), (5.85, 10.75), (6.08, 11.0), (3.98, 11.0), (4.1, 10.75),
                        (4.3, 10.5), (4.45, 10.25), (4.62, 10.0), (4.55, 9.75)]),
        (9, 9, 13, 11),   # carpa verde de Harry
    ],
    "aldea_raiz": [
        (3, 10, 7, 12, [(4.5, 10.0), (5.15, 10.0), (5.7, 10.25), (5.98, 10.5), (6.4, 11.0), (6.5, 11.5), (6.65, 12.0),
                         (3.2, 12.0), (3.35, 11.5), (3.37, 11.0), (3.75, 10.5), (4.03, 10.25)]),
        (22, 10, 28, 12),
    ],
}


def silueta(techo: tuple) -> np.ndarray:
    x0, y0, x1, y1, puntos = techo
    lienzo = Image.new("L", ((x1 - x0) * CASILLA_HD, (y1 - y0) * CASILLA_HD), 0)
    ImageDraw.Draw(lienzo).polygon([((x - x0) * CASILLA_HD, (y - y0) * CASILLA_HD) for x, y in puntos], fill=255)
    return np.asarray(lienzo) > 0


def mascara(pix: np.ndarray) -> np.ndarray:
    alto, ancho = pix.shape[:2]
    medio = alto // 2   # más abajo, los lados del rectángulo ya cortan la carpa
    borde = np.concatenate([pix[:3].reshape(-1, 3), pix[:medio, :3].reshape(-1, 3), pix[:medio, -3:].reshape(-1, 3)])
    muestras = np.unique((borde // 4) * 4, axis=0).astype(float)
    distancia, _ = cKDTree(muestras).query(pix.reshape(-1, 3).astype(float))
    parecido = (distancia <= UMBRAL).reshape(alto, ancho)
    etiquetas, _ = ndimage.label(parecido)
    semillas = set(np.unique(etiquetas[:3])) | set(np.unique(etiquetas[:medio, :3])) | set(np.unique(etiquetas[:medio, -3:]))
    semillas.discard(0)
    suelo = np.isin(etiquetas, list(semillas))
    techo = ~suelo
    techo = ndimage.binary_opening(techo, iterations=2)
    partes, _ = ndimage.label(techo)
    abajo = set(np.unique(partes[-4:])) - {0}
    techo = np.isin(partes, list(abajo))
    techo = ndimage.binary_fill_holes(techo)
    return ndimage.binary_dilation(techo, iterations=1)


def generar(mapa: str, vista: Path | None) -> None:
    hd = np.asarray(Image.open(HD / f"{mapa}.png").convert("RGB"))
    normal = np.asarray(Image.open(NORMAL / f"{mapa}.png").convert("RGB"))
    alfa_hd = np.zeros(hd.shape[:2], dtype=bool)
    for techo in TECHOS[mapa]:
        x0, y0, x1, y1 = techo[:4]
        recorte = (slice(y0 * CASILLA_HD, y1 * CASILLA_HD), slice(x0 * CASILLA_HD, x1 * CASILLA_HD))
        alfa_hd[recorte] |= silueta(techo) if len(techo) > 4 else mascara(hd[recorte])
    # A la resolución del juego: el píxel es techo si la mitad de sus 4×4 lo son.
    alto, ancho = normal.shape[:2]
    alfa = alfa_hd.reshape(alto, ESCALA, ancho, ESCALA).mean(axis=(1, 3)) >= 0.5
    Image.fromarray(np.dstack([hd, alfa_hd * 255]).astype(np.uint8), "RGBA").save(HD / f"{mapa}_techos.png")
    Image.fromarray(np.dstack([normal, alfa * 255]).astype(np.uint8), "RGBA").save(NORMAL / f"{mapa}_techos.png")
    print(f"{mapa}: {len(TECHOS[mapa])} techos")
    if vista is not None:
        fondo = Image.new("RGBA", (hd.shape[1], hd.shape[0]), (255, 0, 255, 255))
        fondo.alpha_composite(Image.open(HD / f"{mapa}_techos.png"))
        fondo.convert("RGB").save(vista / f"{mapa}_techos_vista.png")


def main() -> None:
    argumentos = sys.argv[1:]
    vista = None
    if "--vista" in argumentos:
        i = argumentos.index("--vista")
        vista = Path(argumentos[i + 1])
        del argumentos[i:i + 2]
    for mapa in argumentos or list(TECHOS):
        generar(mapa, vista)


if __name__ == "__main__":
    main()
