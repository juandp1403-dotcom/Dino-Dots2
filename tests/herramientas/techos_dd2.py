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
    # La baranda de la pasarela (son "vallas": no se vuelven transparentes): solo los postes y la cuerda.
    "puerto_junco": [(3, 12, 30, 13, "baranda")],
    # En la nieve, "nieve": el suelo es lo claro y poco saturado (mascara_nieve); "marron": solo la madera.
    "velecium": [(20, 7, 25, 8, "nieve")],   # la punta de la yurta grande
    "deshielo": [(4, 4, 9, 6, "nieve"), (20, 3, 24, 5, "nieve")],   # las puntas de las dos yurtas
    "colmillo_blanco": [
        (19, 4, 22, 6),   # el arco de colmillos de la entrada a la cueva
        (4, 4, 7, 5, "marron"), (23, 4, 27, 6, "marron"), (23, 11, 28, 12, "nieve"), (4, 12, 8, 14, "nieve"),   # las carpas
    ],
    # La parte alta de las rocas sobre el hielo (son "vallas"); "roca": lo que no es hielo azul.
    "glaciar_1": [(8, 6, 10, 7, "roca"), (12, 10, 14, 11, "roca"), (20, 8, 22, 9, "roca"), (6, 12, 8, 13, "roca")],
    # La baranda del borde sur de las plataformas laterales (son "vallas"): la franja de la baranda.
    "gran_arbol_copa": [
        (1, 10, 7, 11, [(1.4, 10.58), (6.1, 10.58), (6.1, 11.0), (1.4, 11.0)]),
        (23, 10, 29, 11, [(23.6, 10.55), (28.8, 10.55), (28.8, 11.0), (23.6, 11.0)]),
    ],
    "aldea_raiz": [
        (3, 10, 7, 12, [(4.5, 10.0), (5.15, 10.0), (5.7, 10.25), (5.98, 10.5), (6.4, 11.0), (6.5, 11.5), (6.65, 12.0),
                         (3.2, 12.0), (3.35, 11.5), (3.37, 11.0), (3.75, 10.5), (4.03, 10.25)]),
        (22, 10, 28, 12),
    ],
}


def silueta(techo: tuple) -> np.ndarray:
    x0, y0, x1, y1, puntos = techo[:5]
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


def mascara_baranda(hd: np.ndarray, x0: int, y0: int, x1: int, y1: int) -> np.ndarray:
    """Los postes y la cuerda de una baranda sobre una pasarela de tablones (Puerto Junco). Los postes se
    reconocen donde bajan al agua, justo bajo la pasarela (lo marrón entre lo azul); la cuerda, por su alma
    clara entre los postes, con su contorno oscuro."""
    alto, ancho = (y1 - y0) * CASILLA_HD, (x1 - x0) * CASILLA_HD
    techo = np.zeros((alto, ancho), dtype=bool)
    p = hd.astype(int)
    agua = y1 * CASILLA_HD + 8
    fila = p[agua, :, 0] - p[agua, :, 2]
    postes, inicio = [], None
    for x in range(x0 * CASILLA_HD, x1 * CASILLA_HD + 1):
        marron = x < x1 * CASILLA_HD and fila[x] > 30 and p[agua, x, 0] > 60
        if marron and inicio is None:
            inicio = x
        elif not marron and inicio is not None:
            if 10 <= x - inicio <= 30:
                postes.append((inicio - 6, x + 6))
            inicio = None
    lienzo = Image.new("L", (ancho, alto), 0)
    dibujo = ImageDraw.Draw(lienzo)
    arriba = 12   # el capuchón del poste asoma por encima de la casilla
    for a, b in postes:
        a, b = a - x0 * CASILLA_HD, b - x0 * CASILLA_HD
        dibujo.ellipse((a, arriba, b, arriba + 22), fill=255)
        dibujo.rectangle((a, arriba + 11, b, alto), fill=255)
    techo |= np.asarray(lienzo) > 0
    # La cuerda: entre cada par de postes cuelga en curva. Se busca su alma clara (filas 12.3-12.9 de la
    # casilla) y se ajusta una parábola, que se dibuja con su grosor; donde no hay cuerda (el hueco del muelle)
    # no hay puntos y no se dibuja nada.
    zona = p[y0 * CASILLA_HD:y1 * CASILLA_HD, x0 * CASILLA_HD:x1 * CASILLA_HD]
    alma = (zona[:, :, 0] >= 180) & (zona[:, :, 1] >= 135)
    alma[:18] = False
    alma[50:] = False
    for (a1, b1), (a2, b2) in zip(postes, postes[1:]):
        desde, hasta = b1 - x0 * CASILLA_HD, a2 - x0 * CASILLA_HD
        ys, xs = np.where(alma[:, max(0, desde):max(0, hasta)])
        if xs.size < 12:
            continue
        xs = xs + desde
        curva = np.polyfit(xs, ys, 2)
        resto = np.abs(np.polyval(curva, xs) - ys)
        if (resto < 4).sum() >= 8:
            curva = np.polyfit(xs[resto < 4], ys[resto < 4], 2)
        for x in range(max(0, desde - 4), min(ancho, hasta + 4)):
            y = int(round(np.polyval(curva, x)))
            techo[max(0, y - 6):min(alto, y + 7), x] = True
    return techo


def mascara_roca(pix: np.ndarray) -> np.ndarray:
    """Una roca sobre el hielo: el hielo es azul claro; la roca (gris, con su nieve) no. Lo que toque el borde
    de abajo."""
    p = pix.astype(int)
    hielo = (p[:, :, 2] - p[:, :, 0] > 25) & (p.max(axis=2) > 110)
    partes, _ = ndimage.label(ndimage.binary_opening(~hielo, iterations=1))
    abajo = set(np.unique(partes[-3:])) - {0}
    return ndimage.binary_dilation(ndimage.binary_fill_holes(np.isin(partes, list(abajo))), iterations=1)


def mascara_marron(pix: np.ndarray) -> np.ndarray:
    """Solo la madera (las varas de una carpa blanca junto al hielo): las manchas cálidas grandes."""
    p = pix.astype(float)
    madera = (p[:, :, 0] - p[:, :, 2] > 14) & (p.max(axis=2) < 235)
    partes, n = ndimage.label(ndimage.binary_closing(madera, iterations=1))
    tamanos = ndimage.sum(np.ones_like(partes), partes, range(1, n + 1))
    grandes = [i + 1 for i, t in enumerate(tamanos) if t >= 60]
    return ndimage.binary_dilation(ndimage.binary_fill_holes(np.isin(partes, grandes)), iterations=1)


def mascara_nieve(pix: np.ndarray) -> np.ndarray:
    """En los mapas nevados: es suelo lo claro y poco saturado (la nieve y sus sombras azuladas); lo demás que
    toque el borde de abajo es el techo (los huecos de nieve sobre la carpa se rellenan)."""
    p = pix.astype(float)
    brillo = p.max(axis=2)
    saturacion = (brillo - p.min(axis=2)) / np.maximum(brillo, 1)
    azulado = p[:, :, 2] >= p[:, :, 0] - 6
    nieve = (brillo > 150) & (saturacion < 0.22) & azulado
    techo = ndimage.binary_opening(~nieve, iterations=1)
    partes, _ = ndimage.label(techo)
    abajo = set(np.unique(partes[-3:])) - {0}
    techo = ndimage.binary_fill_holes(np.isin(partes, list(abajo)))
    return ndimage.binary_dilation(techo, iterations=1)


def generar(mapa: str, vista: Path | None) -> None:
    hd = np.asarray(Image.open(HD / f"{mapa}.png").convert("RGB"))
    normal = np.asarray(Image.open(NORMAL / f"{mapa}.png").convert("RGB"))
    alfa_hd = np.zeros(hd.shape[:2], dtype=bool)
    for techo in TECHOS[mapa]:
        x0, y0, x1, y1 = techo[:4]
        recorte = (slice(y0 * CASILLA_HD, y1 * CASILLA_HD), slice(x0 * CASILLA_HD, x1 * CASILLA_HD))
        if len(techo) > 4 and techo[4] == "baranda":
            alfa_hd[recorte] |= mascara_baranda(hd, x0, y0, x1, y1)
        elif len(techo) > 4 and techo[4] == "roca":
            alfa_hd[recorte] |= mascara_roca(hd[recorte])
        elif len(techo) > 4 and techo[4] == "nieve":
            alfa_hd[recorte] |= mascara_nieve(hd[recorte])
        elif len(techo) > 4 and techo[4] == "marron":
            alfa_hd[recorte] |= mascara_marron(hd[recorte])
        else:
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
