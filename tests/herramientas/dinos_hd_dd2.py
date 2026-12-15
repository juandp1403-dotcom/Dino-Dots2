"""Dinos de Dino-dots 2 en alta resolución (opción A): sus píxeles reales, a 4 veces su tamaño lógico.

    python tests/herramientas/dinos_hd_dd2.py [id ...] [--vista carpeta]

El juego sigue siendo de 240×160, pero se dibuja a 960×640 (escala ×4). Los dinos llevan 4 píxeles
reales por cada píxel del juego, así que conservan todo el detalle del dibujo del autor: en
combate, en los menús y achicados en las cinemáticas. El catálogo los carga como texturas que
miden su tamaño lógico (TexturaHD).

Entrada: `~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Dinos/<Nombre>.jpeg`, un dino por
imagen (2048×2048, fondo magenta), dibujado como pixel art con una cuadrícula regular de 5 a 8 px.
1. Se encuentra el tamaño de esa cuadrícula y se toma un color por celda: el dino a su resolución
   nativa (unos 180-250 px), sin el magenta ni las motas.
2. Tamaño en el juego, con las reglas del autor (dinos_pixel_dd2.py: LINEAS, SOLOS, LEGENDARIOS):
   la final de una línea de DD1 mide 1/0.75 de su base de DD1; la base, el 75 % de su final; nada
   pasa de la caja de combate. El tamaño es el lado del área visible (raíz de los píxeles opacos).
3. Se escala el dibujo nativo (Lanczos, con el alfa premultiplicado para no teñir el borde) a 4
   veces ese tamaño, con el ancho y el alto múltiplos de 4 (un píxel del juego = 4×4 reales).
Salida: `assets/sprites_hd/dinos/<id>.png` (TexturaHD la usa en lugar de `assets/sprites/dinos/<id>.png`).
"""

import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dinos_pixel_dd2 as reglas  # noqa: E402
from mapas_dd2 import _periodo, cuadricula_nativa  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Dinos"
SALIDA = RAIZ / "assets" / "sprites_hd" / "dinos"
## Píxeles reales por píxel del juego.
ESCALA = 4
## Archivos con un nombre que no es el id en mayúscula.
ARCHIVOS = {"t_doom": "T-DOOm", "elasmodraco": "Elasmosdraco", "tundruthus": "Tindruthus"}


def archivo(id_dino: str) -> Path:
    nombre = ARCHIVOS.get(id_dino, id_dino[0].upper() + id_dino[1:])
    for extension in (".jpeg", ".jpg", ".png"):
        ruta = ORIGEN / (nombre + extension)
        if ruta.exists():
            return ruta
    return ORIGEN / (nombre + ".jpeg")


def fondo_magenta(rgb: np.ndarray) -> np.ndarray:
    """El fondo: el magenta que toca el borde de la imagen y, dentro de la figura, solo los huecos de magenta
    PURO (entre las patas, bajo la cola). Las manchas moradas del dibujo (sombras como las del Parasiphon,
    160-64-224) tiran a magenta pero están rodeadas por el dino: se quedan, para que no salgan huecos."""
    magenta = reglas.es_magenta(rgb)
    etiquetas, _ = ndimage.label(magenta)
    del_borde = set(np.unique(np.concatenate([etiquetas[0], etiquetas[-1], etiquetas[:, 0], etiquetas[:, -1]]))) - {0}
    fondo = np.isin(etiquetas, list(del_borde))
    r, g, b = (rgb[..., i].astype(int) for i in range(3))
    puro = magenta & (r > 200) & (b > 200) & (g < 60)
    huecos, n = ndimage.label(puro & ~fondo)
    for i in range(1, n + 1):
        if (huecos == i).sum() >= 4:
            fondo |= huecos == i
    return fondo


def nativo(ruta: Path) -> np.ndarray:
    """El dino a su resolución nativa, RGBA, recortado a la figura."""
    pix = np.asarray(Image.open(ruta).convert("RGB"))
    a = pix.astype(float)
    periodos = []
    for eje in (0, 1):
        bordes = np.abs(np.diff(a, axis=eje)).sum(2)
        perfil = bordes.mean(1 if eje == 0 else 0)
        periodos.append(_periodo(perfil - perfil.mean(), 3.5, 12.0, 0.02)[0])
    rgb = cuadricula_nativa(pix, sum(periodos) / 2)
    figura = ~fondo_magenta(rgb)
    # Fuera las motas sueltas (restos del JPEG en el magenta).
    etiquetas, _ = ndimage.label(figura, structure=np.ones((3, 3)))
    tamanos = np.bincount(etiquetas.ravel())
    grande = tamanos[1:].max()
    figura = np.isin(etiquetas, [i for i in range(1, len(tamanos)) if tamanos[i] >= max(6, grande * 0.002)])
    # El borde que aún tira a magenta (mezcla del JPEG) también fuera.
    r, g, b = (rgb[..., i].astype(int) for i in range(3))
    figura &= ~(reglas.borde(figura) & (r - g > 40) & (b - g > 40))
    ys, xs = np.nonzero(figura)
    rgb = rgb[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    figura = figura[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    rgba = np.dstack([rgb, np.where(figura, 255, 0)]).astype(np.uint8)
    rgba[~figura, :3] = 0
    return rgba


def escalar(rgba: np.ndarray, factor: float) -> np.ndarray:
    """Lanczos con el alfa premultiplicado; el borde queda limpio (alfa 0 o 255)."""
    alto, ancho = rgba.shape[:2]
    nuevo = (max(1, round(ancho * factor)), max(1, round(alto * factor)))
    alfa = rgba[..., 3:4].astype(float) / 255.0
    premul = np.dstack([rgba[..., :3] * alfa, alfa * 255.0]).astype(np.float32)
    canales = [np.asarray(Image.fromarray(premul[..., c], "F").resize(nuevo, Image.LANCZOS)) for c in range(4)]
    a = np.clip(canales[3], 0, 255)
    opaco = a >= 128
    color = np.dstack([np.clip(canales[c] / np.maximum(a / 255.0, 1e-3), 0, 255) for c in range(3)])
    salida = np.zeros((nuevo[1], nuevo[0], 4), np.uint8)
    salida[opaco, :3] = color[opaco].astype(np.uint8)
    salida[opaco, 3] = 255
    return salida


def a_multiplo(rgba: np.ndarray) -> np.ndarray:
    """Relleno transparente hasta que ancho y alto sean múltiplos de ESCALA (los pies abajo)."""
    alto, ancho = rgba.shape[:2]
    falta_y, falta_x = (-alto) % ESCALA, (-ancho) % ESCALA
    return np.pad(rgba, ((falta_y, 0), (falta_x // 2, falta_x - falta_x // 2), (0, 0)))


def a_lado(rgba: np.ndarray, objetivo: float, caja: tuple) -> np.ndarray:
    """El dino escalado para que en el juego (÷ ESCALA) su lado visible mida `objetivo` y quepa en `caja`."""
    factor = objetivo * ESCALA / reglas.lado(rgba)
    alto, ancho = rgba.shape[:2]
    factor = min(factor, caja[0] * ESCALA / ancho, caja[1] * ESCALA / alto)
    return a_multiplo(escalar(rgba, factor))


def main() -> None:
    argumentos = sys.argv[1:]
    vista = None
    if "--vista" in argumentos:
        i = argumentos.index("--vista")
        vista = Path(argumentos[i + 1])
        del argumentos[i:i + 2]
    SALIDA.mkdir(parents=True, exist_ok=True)
    # Los de Dino-dots 2 y las bases de Dino-dots 1 (las que llegan; las demás siguen con su sprite de siempre).
    todos = [d for n in reglas.TANDAS for d in reglas.TANDAS[n]] + [b for b, _, lado in reglas.LINEAS if lado is None]
    pedidos = argumentos or todos
    nativos = {d: nativo(archivo(d)) for d in todos if archivo(d).exists()}
    hechos: dict = {}
    for base, final, lado_final in reglas.LINEAS:
        if lado_final is None:
            lado_final = min(reglas.lado_dd1(base) / reglas.BASE, reglas.FINAL_MAX)
        if final in nativos:
            hechos[final] = a_lado(nativos[final], lado_final, reglas.MAXIMO)
            lado_final = reglas.lado(hechos[final]) / ESCALA
        if base in nativos:
            hechos[base] = a_lado(nativos[base], lado_final * reglas.BASE, reglas.MAXIMO)
    for nombre, objetivo in reglas.SOLOS.items():
        if nombre in nativos:
            hechos[nombre] = a_lado(nativos[nombre], objetivo, reglas.MAXIMO)
    for nombre, objetivo in reglas.LEGENDARIOS.items():
        if nombre in nativos:
            hechos[nombre] = a_lado(nativos[nombre], objetivo, reglas.MAXIMO_LEGENDARIO)
    vistos = []
    for id_dino in pedidos:
        if id_dino not in hechos:
            if not argumentos and id_dino not in [d for n in reglas.TANDAS for d in reglas.TANDAS[n]]:
                continue   # base de Dino-dots 1 sin imagen todavía
            print("  ojo: falta la imagen de %s (%s)" % (id_dino, archivo(id_dino).name))
            continue
        imagen = hechos[id_dino]
        Image.fromarray(imagen).save(SALIDA / ("%s.png" % id_dino))
        alto, ancho = imagen.shape[:2]
        print("%s: nativo %d×%d → %d×%d (en el juego %d×%d, lado %.0f)" % (
            id_dino, nativos[id_dino].shape[1], nativos[id_dino].shape[0], ancho, alto,
            ancho // ESCALA, alto // ESCALA, reglas.lado(imagen) / ESCALA))
        vistos.append(Image.fromarray(imagen))
    if vista and vistos:
        por_fila = 8
        filas = (len(vistos) + por_fila - 1) // por_fila
        mosaico = Image.new("RGBA", (por_fila * 400, filas * 310), (226, 234, 240, 255))
        for i, imagen in enumerate(vistos):
            mosaico.alpha_composite(imagen, ((i % por_fila) * 400, (i // por_fila) * 310 + 300 - imagen.height))
        mosaico.save(vista / "dinos_hd.png")


if __name__ == "__main__":
    main()
