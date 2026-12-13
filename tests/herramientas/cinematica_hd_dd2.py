"""La cinemática inicial en alta resolución (×4), como los mapas: de las imágenes grandes del autor en `arte/intro/`.

    python tests/herramientas/cinematica_hd_dd2.py [--vista carpeta]

- Fondos: `1_caida.jpg` … `5_invierno.jpg` → `assets/sprites_hd/cinematica/dd2_<n>_fondo.png`, recortados igual que
  en `fondos_intro.py` y reducidos con Lanczos a 4 × el tamaño del juego, sin paleta corta (no se posterizan).
  Con el de la escena 5 sale también `dd2_5_cueva.png`: solo la roca, que se abre al salir en la escena 6.
- Piezas de `objetos.jpg` (refugios, troncos, piedra, pez, hoguera) y `sekita_mamuthus.png`: cada mancha se reduce con su máscara
  (el magenta no se mezcla en el borde) a 4 × el tamaño de su versión normal.
- El rayo de sol de la escena 5 (`rayo.png`, sobre negro, para sumarlo con mezcla aditiva) → `dd2_rayo.png`.

TexturaHD las carga en lugar de las normales (misma ruta en `assets/sprites_hd/`); miden lo mismo en el juego.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fondos_intro as fondos  # noqa: E402
import recortar_hojas_intro as hojas  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
NORMAL = RAIZ / "assets" / "sprites" / "cinematica"
SALIDA = RAIZ / "assets" / "sprites_hd" / "cinematica"
E = 4


def fondo_hd(fuente: str, tamano: tuple[int, int]) -> Image.Image:
    imagen = Image.open(fondos.FUENTE / fuente).convert("RGB")
    recorte = fondos.recortar(imagen, tamano)
    return recorte.resize((tamano[0] * E, tamano[1] * E), Image.Resampling.LANCZOS).convert("RGBA")


def roca_hd(imagen: Image.Image) -> np.ndarray:
    """Lo mismo que `fondos_intro.roca_de_cueva` (lo oscuro y pardo que toca el borde), a la medida HD."""
    pix = np.asarray(imagen).astype(int)
    luz = pix[..., :3].max(axis=2)
    oscura = (luz < 118) & ~((pix[..., 2] > pix[..., 0] + 14) & (luz > 40))
    etiquetas, _ = ndimage.label(oscura)
    borde = np.unique(np.concatenate([etiquetas[0], etiquetas[-1], etiquetas[:, 0], etiquetas[:, -1]]))
    roca = np.isin(etiquetas, borde[borde > 0])
    # Cierra los huecos pequeños (estrellas y copos sobre la roca) y suaviza el borde.
    for _ in range(2):
        roca = ndimage.uniform_filter(roca.astype(float), size=2 * E + 1) >= 0.6
    huecos, _ = ndimage.label(~roca)
    tamanos = np.bincount(huecos.ravel())
    return roca | ((tamanos[huecos] < 60 * E * E) & (huecos > 0))


def cueva_hd(fondo: Image.Image) -> Image.Image:
    sola = np.asarray(fondo).copy()
    sola[~roca_hd(fondo), 3] = 0
    return Image.fromarray(sola)


def pieza_hd(pix: np.ndarray, mascara: np.ndarray, tamano: tuple[int, int]) -> Image.Image:
    """La mancha a `tamano` × E: color medio solo de sus píxeles (sin magenta), borde con alfa limpio."""
    destino = (tamano[0] * E, tamano[1] * E)
    cubre = np.asarray(Image.fromarray(mascara.astype(np.float32), "F").resize(destino, Image.Resampling.BOX))
    canales = []
    for c in range(3):
        capa = Image.fromarray((pix[..., c] * mascara).astype(np.float32), "F")
        canales.append(np.asarray(capa.resize(destino, Image.Resampling.BOX)))
    rgb = np.clip(np.stack(canales, axis=-1) / np.maximum(cubre[..., None], 1e-6), 0, 255)
    alfa = np.where(cubre > 0.5, 255, 0)
    return Image.fromarray(np.dstack([rgb, alfa]).astype(np.uint8))


def sekita_mamuthus() -> Image.Image:
    """Sekita montado en su Mamuthus (`arte/intro/sekita_mamuthus.png`, del autor, fondo magenta): un solo dibujo
    que mide ALTO_SEKITA_MAMUTHUS en el juego. También guarda la versión normal (paleta corta, como las demás)."""
    pix = np.asarray(Image.open(fondos.FUENTE / "sekita_mamuthus.png").convert("RGB")).astype(float)
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    figura = ndimage.binary_erosion(~((r - g > 100) & (b - g > 100)), iterations=2)   # sin el borde rosado
    ys, xs = np.nonzero(figura)
    caja = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
    factor = (ys.max() + 1 - ys.min()) / ALTO_SEKITA_MAMUTHUS
    normal = hojas.reducir(pix[caja], figura[caja], factor)
    normal.save(NORMAL / "dd2_sekita_mamuthus.png")
    return pieza_hd(pix[caja], figura[caja], normal.size)


ALTO_SEKITA_MAMUTHUS = 70
## El rayo de sol de la escena 5 (`arte/intro/rayo.png`, del autor, sobre negro): mide esto de alto en el juego.
ALTO_RAYO = 100


def rayo() -> Image.Image:
    """Luz para sumar (mezcla aditiva): el negro no suma nada. Sin el ruido casi negro del fondo y recortado al haz.
    También guarda la versión normal."""
    pix = np.asarray(Image.open(fondos.FUENTE / "rayo.png").convert("RGB")).astype(float)
    pix = np.clip((pix - 12.0) * 255.0 / 243.0, 0, 255)   # el fondo, negro puro
    ys, xs = np.nonzero(pix.max(axis=2) > 28)
    imagen = Image.fromarray(pix[ys.min():ys.max() + 1, xs.min():xs.max() + 1].astype(np.uint8))
    tamano = (round(imagen.width * ALTO_RAYO / imagen.height), ALTO_RAYO)
    imagen.resize(tamano, Image.Resampling.BOX).save(NORMAL / "dd2_rayo.png")
    return imagen.resize((tamano[0] * E, tamano[1] * E), Image.Resampling.LANCZOS).convert("RGBA")


def main() -> None:
    vista = None
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
    SALIDA.mkdir(parents=True, exist_ok=True)
    salidas: dict[str, Image.Image] = {}
    for n, (fuente, tamano, _) in fondos.FONDOS.items():
        fondo = fondo_hd(fuente, tamano)
        salidas[f"dd2_{n}_fondo"] = fondo
        if n == 5:
            salidas["dd2_5_cueva"] = cueva_hd(fondo)
    pix = np.asarray(Image.open(hojas.FUENTE / "objetos.jpg").convert("RGB")).astype(float)
    etiquetas, orden = hojas.manchas(pix)
    destinos = hojas.HOJAS["objetos.jpg"]
    if len(orden) != len(destinos):
        raise SystemExit(f"objetos.jpg: {len(orden)} piezas, se esperaban {len(destinos)}")
    for (etiqueta, caja), (_, nombre, _) in zip(orden, destinos):
        tamano = Image.open(NORMAL / f"{nombre}.png").size
        salidas[nombre] = pieza_hd(pix[caja], etiquetas[caja] == etiqueta, tamano)
    salidas["dd2_sekita_mamuthus"] = sekita_mamuthus()
    salidas["dd2_rayo"] = rayo()
    for nombre, imagen in salidas.items():
        normal = Image.open(NORMAL / f"{nombre}.png").size
        if imagen.size != (normal[0] * E, normal[1] * E):
            raise SystemExit(f"{nombre}: {imagen.size}, se esperaba {normal} × {E}")
        imagen.save(SALIDA / f"{nombre}.png")
        if vista:
            imagen.save(vista / f"{nombre}.png")
        print(f"{nombre}: {imagen.width}×{imagen.height} (en el juego {normal[0]}×{normal[1]})")


if __name__ == "__main__":
    main()
