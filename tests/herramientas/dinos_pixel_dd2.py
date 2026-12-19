"""Dinos de combate de Dino-dots 2 desde las hojas de pixel art de píxel grande de Gemini (como DD1).

    python tests/herramientas/dinos_pixel_dd2.py [N ...] [--vista carpeta]

Entrada: `~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Dinos pixel/tanda_<N>.png` (o la
`tanda_<N>_v<K>.png` más nueva). Cada hoja es una pantalla de 336×208 píxeles de juego ampliada, con
fondo magenta y 5 dinos mirando a la izquierda: 3 arriba y 2 abajo, en el orden de TANDAS.

Gemini no respeta una cuadrícula regular (entrega unos 1280×792 con píxeles de 3 a 4 px) y llena
casi toda la celda pida lo que pida, así que el tamaño de cada dino se decide aquí, con las reglas
del autor de herramientas/sprites_dinos.py:
  - La evolución final de una línea de Dino-dots 1 mide 1/0.75 de su base de DD1 (tope FINAL_MAX).
  - En una línea nueva, la final mide lo de LINEAS y la base el 75 % de la final.
  - El tamaño es el lado del área visible (raíz de los píxeles opacos): alas y colas no cuentan como cuerpo.
  - Nada pasa de MAXIMO (del lado del rival no caben más de 76 px de alto).
Cada dino se reduce desde el dibujo original (nunca dos veces) justo a su tamaño (ver a_sprite), con
una paleta corta propia. Salida: `assets/sprites/dinos/<id>.png`, recortado a la figura.
"""

import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from mapas_dd2 import a_mayoria  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Dinos pixel"
SALIDA = RAIZ / "assets" / "sprites" / "dinos"
DD1 = RAIZ.parent / "Juego Dino-dots" / "assets" / "sprites" / "dinos"
HOJA = (336, 208)
## Centro de cada celda (112×104): 3 arriba y 2 abajo, centradas.
CENTROS = [(56, 52), (168, 52), (280, 52), (112, 156), (224, 156)]
## Figuras más pequeñas que esto (en píxeles de juego) son motas sueltas.
MINIMO = 12
## Colores de cada dino, contorno aparte (los de Dino-dots 1 usan unos 30-60).
COLORES = 24
## Lo más grande que cabe en combate (ancho, alto); los legendarios, algo más ancho.
MAXIMO = (92, 74)
MAXIMO_LEGENDARIO = (100, 74)

## Reglas de tamaño (herramientas/sprites_dinos.py): lado de la final y proporción de la base.
FINAL_MAX = 66
BASE = 0.75
## (base, final, lado de la final si la línea es nueva; None = 1/0.75 de la base de DD1)
LINEAS = [
    ("t_rey", "t_doom", None), ("veloraz", "uthabite", None), ("carnivex", "carnopress", None),
    ("dracobeast", "pyrobeast", None), ("mozza", "deprax", None), ("ictiorey", "shastatitan", None),
    ("dunkletipus", "xiphaudax", None), ("spirokraken", "gigactopus", None), ("trice", "styleaf", None),
    ("parasiphon", "lambeaurorus", None), ("brontopress", "diploquake", None), ("estegostrius", "mirambique", None),
    ("saberbeast", "meganflow", None), ("mamuthus", "tundruthus", None), ("arctodus", "angusurus", None),
    ("pterocatcher", "quetzalodon", 62), ("phorusrhacos", "titanis", 64), ("hieratorei", "argelenken", 66),
    ("voltardilla", "fulgopetauro", 54), ("criolophus", "glacitaurus", 62), ("pachydomo", "stygiferro", 62),
    ("minmetal", "ankylomaza", 66), ("truenolobo", "aenoborus", 60), ("manglespino", "deltaspino", 66),
    ("ferroboa", "tormentoboa", 64),
    # Rutas legendarias (2026-12-19): solo en HD, sin hoja de píxel grande.
    ("komodo", "megalania", 66), ("beipiaosaurus", "therizinosaurus", 66), ("jabalodon", "entherror", 64),
    ("wakaleo", "thylacoleo", 58),
]
SOLOS = {"elasmodraco": 62}
## Dinos con un brillo suave alrededor del cuerpo en el dibujo de Gemini: se pelan sus capas claras.
SIN_HALO = {"voltardilla"}
LEGENDARIOS = {"yutyrano": 74, "lavasuchus": 74, "silvatherium": 74, "gigantopitlan": 74}

TANDAS = {
    1: ["t_doom", "uthabite", "carnopress", "pyrobeast", "deprax"],
    2: ["shastatitan", "xiphaudax", "gigactopus", "styleaf", "lambeaurorus"],
    3: ["diploquake", "mirambique", "meganflow", "tundruthus", "angusurus"],
    4: ["pterocatcher", "quetzalodon", "phorusrhacos", "titanis", "hieratorei"],
    5: ["argelenken", "voltardilla", "fulgopetauro", "criolophus", "glacitaurus"],
    6: ["pachydomo", "stygiferro", "minmetal", "ankylomaza", "truenolobo"],
    7: ["aenoborus", "manglespino", "deltaspino", "ferroboa", "tormentoboa"],
    8: ["elasmodraco", "yutyrano", "lavasuchus", "silvatherium", "gigantopitlan"],
    9: ["komodo", "megalania", "beipiaosaurus", "therizinosaurus", "jabalodon", "entherror", "wakaleo", "thylacoleo"],
}


## Dinos con rayos finos que, al reducirlos, se mezclan con el magenta y salen morados.
RAYOS = {"meganflow"}
RAYO = (255, 226, 80)
GARRA = (62, 42, 30)


def pintar_rayos(sprite: np.ndarray) -> np.ndarray:
    """Los píxeles morados vuelven a ser rayos amarillos; en la franja de los pies, borde de garra."""
    s = sprite.copy()
    r, g, b, a = (s[..., i].astype(int) for i in range(4))
    morado = (a > 0) & (b - g > 25) & (r - g > 10) & (r < 200)
    pies = np.zeros_like(morado)
    pies[int(s.shape[0] * 0.86):] = True
    s[morado & ~pies, :3] = RAYO
    s[morado & pies, :3] = GARRA
    return s


def es_magenta(rgb: np.ndarray) -> np.ndarray:
    r, g, b = (rgb[..., i].astype(int) for i in range(3))
    return (r - g > 90) & (b - g > 90) & (np.abs(r - b) < 90)


def lado(img: np.ndarray) -> float:
    """Raíz del área visible."""
    return math.sqrt((img[..., 3] > 0).sum())


def ultima_version(n: int) -> Path | None:
    """tanda_<n>.png o, si las hay, la tanda_<n>_v<K>.png de K más alto."""
    versiones = sorted(ORIGEN.glob("tanda_%d_v*.png" % n), key=lambda r: int(r.stem.rsplit("_v", 1)[1]))
    if versiones:
        return versiones[-1]
    ruta = ORIGEN / ("tanda_%d.png" % n)
    return ruta if ruta.exists() else None


def recortes(ruta: Path) -> list:
    """El trozo del dibujo original de cada celda (RGB, con su magenta), o None si está vacía.

    Las figuras se encuentran en la hoja reducida a 336×208 y su caja se lleva al original."""
    pix = np.asarray(Image.open(ruta).convert("RGB"))
    hoja = a_mayoria(pix, *HOJA)
    escala = (pix.shape[1] / HOJA[0], pix.shape[0] / HOJA[1])
    etiquetas, _ = ndimage.label(~es_magenta(hoja), structure=np.ones((3, 3)))
    cajas: list = [None] * len(CENTROS)
    for i, caja in enumerate(ndimage.find_objects(etiquetas)):
        pieza = etiquetas[caja] == i + 1
        if pieza.sum() < MINIMO:
            continue
        ys, xs = np.nonzero(pieza)
        cy, cx = ys.mean() + caja[0].start, xs.mean() + caja[1].start
        celda = min(range(len(CENTROS)), key=lambda c: (CENTROS[c][0] - cx) ** 2 + (CENTROS[c][1] - cy) ** 2)
        y0, y1, x0, x1 = caja[0].start, caja[0].stop, caja[1].start, caja[1].stop
        if cajas[celda]:
            a = cajas[celda]
            y0, y1, x0, x1 = min(y0, a[0]), max(y1, a[1]), min(x0, a[2]), max(x1, a[3])
        cajas[celda] = (y0, y1, x0, x1)
    trozos = []
    for caja in cajas:
        if caja is None:
            trozos.append(None)
            continue
        y0, y1, x0, x1 = caja
        trozos.append(pix[max(0, round((y0 - 1) * escala[1])):round((y1 + 1) * escala[1]),
                          max(0, round((x0 - 1) * escala[0])):round((x1 + 1) * escala[0])])
    return trozos


def borde(figura: np.ndarray) -> np.ndarray:
    """Píxeles de la figura que tocan el fondo (4 vecinos)."""
    lleno = np.pad(figura, 1)
    interior = lleno[:-2, 1:-1] & lleno[2:, 1:-1] & lleno[1:-1, :-2] & lleno[1:-1, 2:]
    return figura & ~interior


def paleta_kmeans(colores: np.ndarray, k: int, vueltas: int = 12) -> tuple:
    """Los `k` colores que mejor resumen `colores` (N×3) y a cuál va cada uno."""
    datos = colores.astype(float)
    k = min(k, len(np.unique(colores, axis=0)))
    # Arranque estable: colores repartidos por brillo, no al azar.
    orden = np.argsort(datos.sum(1))
    centros = datos[orden[np.linspace(0, len(datos) - 1, k).astype(int)]].copy()
    for _ in range(vueltas):
        asignado = ((datos[:, None, :] - centros[None]) ** 2).sum(2).argmin(1)
        for c in range(k):
            if (asignado == c).any():
                centros[c] = datos[asignado == c].mean(0)
    return centros, ((datos[:, None, :] - centros[None]) ** 2).sum(2).argmin(1)


def sin_sueltos(indices: np.ndarray, vueltas: int = 2) -> np.ndarray:
    """Un píxel cuyo color no comparte ningún vecino toma el color más común de sus vecinos."""
    alto, ancho = indices.shape
    for _ in range(vueltas):
        nuevo = indices.copy()
        for y in range(alto):
            for x in range(ancho):
                propio = indices[y, x]
                if propio < 0:
                    continue
                vecinos = indices[max(0, y - 1):y + 2, max(0, x - 1):x + 2].ravel()
                vecinos = vecinos[vecinos >= 0]
                if len(vecinos) > 3 and (vecinos == propio).sum() == 1:
                    otros, cuentas = np.unique(vecinos[vecinos != propio], return_counts=True)
                    nuevo[y, x] = otros[cuentas.argmax()]
        indices = nuevo
    return indices


def sin_halo_original(trozo: np.ndarray, figura: np.ndarray, capas: int) -> np.ndarray:
    """Pela del borde de la figura (en el dibujo original) las capas claras de un brillo alrededor."""
    claro = trozo.astype(int).mean(2) > 165
    for _ in range(capas):
        figura = figura & ~(borde(figura) & claro)
    return figura


def a_sprite(trozo: np.ndarray, factor: float, sin_halo: bool = False) -> np.ndarray:
    """El trozo reducido `factor` veces como pixel art limpio:

    1. Se aplana la textura fina (mediana del tamaño de un píxel final): el pelaje y los trazos de
       la ilustración de Gemini, al reducirse, salían como cuadros sueltos sin sentido.
    2. Cada píxel final es el promedio de su zona sin el magenta; es opaco si el dino cubre más de la mitad.
    3. Paleta corta (k-means) solo con los colores del dino, y fuera los píxeles sueltos.
    4. Contorno exterior de 1 px en un tono oscuro de su propio color, como los dinos de Dino-dots 1."""
    alto, ancho = max(1, round(trozo.shape[0] / factor)), max(1, round(trozo.shape[1] / factor))
    figura = ~es_magenta(trozo)
    if sin_halo:
        figura = sin_halo_original(trozo, figura, max(2, round(factor * 1.5)))
    tam = max(3, int(round(factor)) | 1)
    plano = np.asarray(Image.fromarray(trozo).filter(ImageFilter.MedianFilter(tam))).astype(np.float32)
    peso = figura.astype(np.float32)
    def caja(canal: np.ndarray) -> np.ndarray:
        return np.asarray(Image.fromarray(canal, "F").resize((ancho, alto), Image.BOX))
    cubierto = caja(peso)
    color = np.dstack([caja(plano[..., c] * peso) for c in range(3)]) / np.maximum(cubierto, 1e-6)[..., None]
    opaco = cubierto > 0.5
    # Fuera las motas, salvo piezas propias del dino (llamas, chispas) de cierto tamaño.
    etiquetas, _ = ndimage.label(opaco, structure=np.ones((3, 3)))
    tamanos = np.bincount(etiquetas.ravel())
    grande = tamanos[1:].max() if len(tamanos) > 1 else 0
    opaco = np.isin(etiquetas, [i for i in range(1, len(tamanos)) if tamanos[i] >= max(4, grande * 0.004)])
    ys, xs = np.nonzero(opaco)
    opaco = opaco[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    color = color[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    centros, asignado = paleta_kmeans(color[opaco], COLORES)
    indices = np.full(opaco.shape, -1)
    indices[opaco] = asignado
    indices = sin_sueltos(indices)
    rgb = np.zeros(opaco.shape + (3,), np.uint8)
    rgb[opaco] = np.clip(centros[indices[opaco]], 0, 255).astype(np.uint8)
    contorno = borde(opaco)
    rgb[contorno] = (rgb[contorno].astype(float) * 0.35 + np.array([14, 10, 16])).astype(np.uint8)
    return np.dstack([rgb, np.where(opaco, 255, 0)]).astype(np.uint8)


def a_lado(trozo: np.ndarray, objetivo: float, caja: tuple, sin_halo: bool = False) -> np.ndarray:
    """El sprite cuyo lado visible mide `objetivo` (o menos, si no cabe en `caja`)."""
    factor = max(1.0, math.sqrt((~es_magenta(trozo)).sum()) / objetivo)
    sprite = a_sprite(trozo, factor, sin_halo)
    for _ in range(4):
        correccion = lado(sprite) / objetivo
        if abs(correccion - 1.0) < 0.015:
            break
        factor = max(1.0, factor * correccion)
        sprite = a_sprite(trozo, factor, sin_halo)
    while sprite.shape[1] > caja[0] or sprite.shape[0] > caja[1]:
        factor *= max(1.01, min(1.2, max(sprite.shape[1] / caja[0], sprite.shape[0] / caja[1])))
        sprite = a_sprite(trozo, factor, sin_halo)
    return sprite


def lado_dd1(id_dino: str) -> float:
    return lado(np.asarray(Image.open(DD1 / ("%s.png" % id_dino)).convert("RGBA")))


def main() -> None:
    argumentos = sys.argv[1:]
    vista = None
    if "--vista" in argumentos:
        i = argumentos.index("--vista")
        vista = Path(argumentos[i + 1])
        del argumentos[i:i + 2]
    tandas = [int(a) for a in argumentos] or [n for n in TANDAS if ultima_version(n) is not None]
    # Las líneas cruzan tandas (Hieratorei en la 4, Argelenken en la 5): se leen todas las que haya.
    trozos: dict = {}
    for n in TANDAS:
        ruta = ultima_version(n)
        if ruta is None:
            continue
        for id_dino, trozo in zip(TANDAS[n], recortes(ruta)):
            if trozo is not None:
                trozos[id_dino] = trozo
    pedidos = {d for n in tandas for d in TANDAS[n]}

    hechos: dict = {}
    for base, final, lado_final in LINEAS:
        if lado_final is None:
            lado_final = min(lado_dd1(base) / BASE, FINAL_MAX)
        if final in trozos:
            hechos[final] = a_lado(trozos[final], lado_final, MAXIMO, final in SIN_HALO)
            lado_final = lado(hechos[final])
        if base in trozos:
            hechos[base] = a_lado(trozos[base], lado_final * BASE, MAXIMO, base in SIN_HALO)
    for nombre, objetivo in SOLOS.items():
        if nombre in trozos:
            hechos[nombre] = a_lado(trozos[nombre], objetivo, MAXIMO, nombre in SIN_HALO)
    for nombre, objetivo in LEGENDARIOS.items():
        if nombre in trozos:
            hechos[nombre] = a_lado(trozos[nombre], objetivo, MAXIMO_LEGENDARIO, nombre in SIN_HALO)

    vistos = []
    for n in tandas:
        for id_dino in TANDAS[n]:
            if id_dino not in hechos:
                print("  ojo: falta %s en la tanda %d" % (id_dino, n))
                continue
            sprite = hechos[id_dino]
            if id_dino in RAYOS:
                sprite = pintar_rayos(sprite)
            Image.fromarray(sprite).save(SALIDA / ("%s.png" % id_dino))
            print("%s %d×%d, lado %.0f" % (id_dino, sprite.shape[1], sprite.shape[0], lado(sprite)))
            vistos.append(Image.fromarray(sprite))
    if vista and vistos:
        filas = (len(vistos) + 4) // 5
        mosaico = Image.new("RGBA", (520, filas * 80), (200, 210, 190, 255))
        for fila in range(filas):
            x = 0
            for h in vistos[fila * 5:fila * 5 + 5]:
                mosaico.alpha_composite(h, (x, fila * 80 + 77 - h.height))
                x += h.width + 6
        mosaico.resize((mosaico.width * 3, mosaico.height * 3), Image.NEAREST).save(vista / "dinos_pixel_x3.png")
    sin_hacer = pedidos - set(hechos)
    if sin_hacer:
        print("Sin dibujo todavía:", ", ".join(sorted(sin_hacer)))


if __name__ == "__main__":
    main()
