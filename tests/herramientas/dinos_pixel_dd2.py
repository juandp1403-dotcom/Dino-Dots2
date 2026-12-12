"""Dinos de combate de Dino-dots 2 desde las hojas de pixel art de píxel grande de Gemini (como DD1).

    python tests/herramientas/dinos_pixel_dd2.py [N ...] [--vista carpeta]

Entrada: `~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Dinos pixel/tanda_<N>.png` (o la
`tanda_<N>_v<K>.png` más nueva). Cada hoja es una
pantalla de 336×208 píxeles de juego ampliada (unas 7 veces), con fondo magenta y 5 dinos mirando
a la izquierda: 3 arriba y 2 abajo, en el orden de TANDAS.

Si Gemini respetó una cuadrícula regular, se recupera exacta (un color por píxel de juego). Si no
(lo normal: entrega unos 1280×792 con píxeles de 3 a 4 px irregulares), se reduce por votación
justo a 336×208, que es casi el tamaño de su píxel y apenas mezcla nada. En los dos casos cada dino
queda del tamaño al que lo dibujó Gemini, con una paleta corta propia, y va a su celda.
Salida: `assets/sprites/dinos/<id>.png`, recortado a la figura.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from mapas_dd2 import a_mayoria, cuadricula_nativa  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Dinos pixel"
SALIDA = RAIZ / "assets" / "sprites" / "dinos"
HOJA = (336, 208)
## Centro de cada celda (112×104): 3 arriba y 2 abajo, centradas.
CENTROS = [(56, 52), (168, 52), (280, 52), (112, 156), (224, 156)]
## Figuras más pequeñas que esto son motas sueltas.
MINIMO = 12
## Colores de cada dino (los de Dino-dots 1 usan unos 30-60 tras quitar el ruido).
COLORES = 40
## Lo más grande que cabe en combate (ancho, alto): del lado del rival no caben más de 76 de alto.
MAXIMO = (92, 74)

TANDAS = {
    1: ["t_doom", "uthabite", "carnopress", "pyrobeast", "deprax"],
    2: ["shastatitan", "xiphaudax", "gigactopus", "styleaf", "lambeaurorus"],
    3: ["diploquake", "mirambique", "meganflow", "tundruthus", "angusurus"],
    4: ["pterocatcher", "quetzalodon", "phorusrhacos", "titanis", "hieratorei"],
    5: ["argelenken", "voltardilla", "fulgopetauro", "criolophus", "glacitaurus"],
    6: ["pachydomo", "stygiferro", "minmetal", "ankylomaza", "truenolobo"],
    7: ["aenoborus", "manglespino", "deltaspino", "ferroboa", "tormentoboa"],
    8: ["elasmodraco", "yutyrano", "lavasuchus", "silvatherium", "gigantopitlan"],
}


def es_magenta(rgb: np.ndarray) -> np.ndarray:
    r, g, b = (rgb[..., i].astype(int) for i in range(3))
    return (r - g > 90) & (b - g > 90) & (np.abs(r - b) < 90)


def leer_hoja(ruta: Path, tamano: tuple = HOJA) -> np.ndarray:
    """La hoja en píxeles de juego (`tamano`), RGBA, con el magenta transparente."""
    pix = np.asarray(Image.open(ruta).convert("RGB"))
    nativa = cuadricula_nativa(pix, pix.shape[1] / tamano[0])
    alto, ancho = nativa.shape[:2]
    if abs(ancho - tamano[0]) > 4 or abs(alto - tamano[1]) > 4:
        nativa = a_mayoria(pix, *tamano)
    figura = ~es_magenta(nativa)
    return np.dstack([nativa, np.where(figura, 255, 0)]).astype(np.uint8)


def figuras_de(ruta: Path) -> list:
    """Las 5 figuras, con un solo factor para toda la hoja: el más grande cabe en MAXIMO.

    Gemini llena casi toda la celda pida lo que pida, así que el tamaño en el juego se decide aquí.
    Se reduce siempre desde el original (nunca se reduce dos veces), y la proporción entre los dinos
    de la hoja (el 75 % de las preevoluciones) se mantiene."""
    figuras = separar(leer_hoja(ruta))
    medidas = [f.shape[:2] for f in figuras if f is not None]
    k = min(1.0, min(MAXIMO[1] / max(h for h, _ in medidas), MAXIMO[0] / max(w for _, w in medidas)))
    if k < 1.0:
        tamano = (round(HOJA[0] * k), round(HOJA[1] * k))
        print("  %s: a %d×%d para que el más grande quepa en %d×%d" % (ruta.name, *tamano, *MAXIMO))
        figuras = separar(leer_hoja(ruta, tamano))
        # Por el redondeo puede quedar 1 px de más: otro paso un poco menor.
        while max(f.shape[0] for f in figuras if f is not None) > MAXIMO[1] or max(f.shape[1] for f in figuras if f is not None) > MAXIMO[0]:
            tamano = (tamano[0] - 3, round((tamano[0] - 3) * HOJA[1] / HOJA[0]))
            figuras = separar(leer_hoja(ruta, tamano))
    return figuras


def ultima_version(n: int) -> Path | None:
    """tanda_<n>.png o, si las hay, la tanda_<n>_v<K>.png de K más alto."""
    versiones = sorted(ORIGEN.glob("tanda_%d_v*.png" % n), key=lambda r: int(r.stem.rsplit("_v", 1)[1]))
    if versiones:
        return versiones[-1]
    ruta = ORIGEN / ("tanda_%d.png" % n)
    return ruta if ruta.exists() else None


def separar(hoja: np.ndarray) -> list:
    """Las 5 figuras de la hoja, en el orden de las celdas (None si una celda está vacía)."""
    alto, ancho = hoja.shape[:2]
    escala = (ancho / HOJA[0], alto / HOJA[1])
    centros = [(x * escala[0], y * escala[1]) for x, y in CENTROS]
    etiquetas, cuantas = ndimage.label(hoja[..., 3] > 0, structure=np.ones((3, 3)))
    por_celda: list = [np.zeros((alto, ancho), bool) for _ in centros]
    for i, caja in enumerate(ndimage.find_objects(etiquetas)):
        pieza = etiquetas == i + 1
        if pieza.sum() < MINIMO:
            continue
        ys, xs = np.nonzero(pieza)
        cy, cx = ys.mean(), xs.mean()
        celda = min(range(len(centros)), key=lambda c: (centros[c][0] - cx) ** 2 + (centros[c][1] - cy) ** 2)
        por_celda[celda] |= pieza
    figuras = []
    for mascara in por_celda:
        if not mascara.any():
            figuras.append(None)
            continue
        ys, xs = np.nonzero(mascara)
        recorte = hoja[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
        recorte[..., 3] = np.where(mascara[ys.min():ys.max() + 1, xs.min():xs.max() + 1], 255, 0)
        # La paleta se reparte solo entre los colores del dino: el fondo toma uno de ellos.
        opaco = recorte[..., 3] > 0
        recorte[~opaco, :3] = recorte[opaco][:, :3][0]
        paleta = Image.fromarray(np.ascontiguousarray(recorte[..., :3])).quantize(COLORES, Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
        recorte[..., :3] = np.asarray(paleta.convert("RGB"))
        recorte[recorte[..., 3] == 0, :3] = 0
        figuras.append(recorte)
    return figuras


def main() -> None:
    argumentos = sys.argv[1:]
    vista = None
    if "--vista" in argumentos:
        i = argumentos.index("--vista")
        vista = Path(argumentos[i + 1])
        del argumentos[i:i + 2]
    tandas = [int(a) for a in argumentos] or [n for n in TANDAS if ultima_version(n) is not None]
    hechos = []
    for n in tandas:
        ruta = ultima_version(n)
        print("tanda %d: %s" % (n, ruta.name))
        figuras = figuras_de(ruta)
        for id_dino, figura in zip(TANDAS[n], figuras):
            if figura is None:
                print("  ojo: falta %s en la tanda %d" % (id_dino, n))
                continue
            Image.fromarray(figura).save(SALIDA / ("%s.png" % id_dino))
            colores = len(np.unique(figura[figura[..., 3] > 0][:, :3], axis=0))
            print("%s %d×%d, %d colores" % (id_dino, figura.shape[1], figura.shape[0], colores))
            hechos.append(Image.fromarray(figura))
    if vista and hechos:
        ancho = sum(h.width + 6 for h in hechos[:5])
        filas = (len(hechos) + 4) // 5
        mosaico = Image.new("RGBA", (max(ancho, 500), filas * 104), (200, 210, 190, 255))
        for fila in range(filas):
            x = 0
            for h in hechos[fila * 5:fila * 5 + 5]:
                mosaico.alpha_composite(h, (x, fila * 104 + 100 - h.height))
                x += h.width + 6
        mosaico.resize((mosaico.width * 3, mosaico.height * 3), Image.NEAREST).save(vista / "dinos_pixel_x3.png")


if __name__ == "__main__":
    main()
