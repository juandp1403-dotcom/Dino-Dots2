"""La pantalla de título en alta resolución (×4), desde las imágenes del autor en `arte/maqueta_titulo/`.

    python tests/herramientas/titulo_hd_dd2.py [--vista carpeta]

- `fondo_hd.png` (el risco al amanecer, 3:2) → `ui/titulo_dd2.png`: 960×640 en `assets/sprites_hd/` y 240×160 en
  `assets/sprites/` (con paleta corta, solo de respaldo).
- `logo.png` (la tabla "DINO-DOTS 2" con sus cuerdas, fondo magenta) → `ui/logo_dd2.png`: ANCHO_LOGO píxeles del
  juego de ancho; las cuerdas llegan hasta el borde de arriba de la imagen (cuelga desde fuera de la pantalla).
  Imprime dónde empieza la tabla (los huesos de arriba): es `EscenaTitulo.ALTO_CUERDAS`.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import cinematica_hd_dd2 as hd  # noqa: E402
import recortar_hojas_intro as hojas  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / "arte" / "maqueta_titulo"
NORMAL = RAIZ / "assets" / "sprites" / "ui"
SALIDA = RAIZ / "assets" / "sprites_hd" / "ui"
E = 4
ANCHO_LOGO = 146


def fondo() -> None:
    imagen = Image.open(FUENTE / "fondo_hd.png").convert("RGB")
    imagen.resize((240 * E, 160 * E), Image.Resampling.LANCZOS).save(SALIDA / "titulo_dd2.png")
    normal = imagen.resize((240, 160), Image.Resampling.BOX)
    normal.quantize(64, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB").save(NORMAL / "titulo_dd2.png")


def logo() -> None:
    pix = np.asarray(Image.open(FUENTE / "logo.png").convert("RGB")).astype(float)
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    figura = ndimage.binary_erosion(~((r - g > 90) & (b - g > 90)), iterations=1)
    etiquetas, _ = ndimage.label(figura)
    tamanos = np.bincount(etiquetas.ravel())
    tamanos[0] = 0
    figura = tamanos[etiquetas] > 500   # sin motas sueltas
    ys, xs = np.nonzero(figura)
    caja = (slice(0, ys.max() + 1), slice(xs.min(), xs.max() + 1))   # desde arriba: las cuerdas enteras
    factor = (xs.max() + 1 - xs.min()) / ANCHO_LOGO
    normal = hojas.reducir(pix[caja], figura[caja], factor)
    normal.save(NORMAL / "logo_dd2.png")
    hd.pieza_hd(pix[caja], figura[caja], normal.size).save(SALIDA / "logo_dd2.png")
    # La tabla (con los huesos de arriba): las filas donde la figura es más ancha que las dos cuerdas.
    ancho_fila = figura[caja].sum(axis=1)
    tabla = np.nonzero(ancho_fila > 2 * ancho_fila[5])[0]
    cuerdas = [x for x in range(figura.shape[1]) if figura[5, x]]
    print("logo: %d×%d en el juego; la tabla empieza en y=%.1f; cuerdas en x=%.1f y %.1f" % (
        normal.width, normal.height, tabla.min() / factor,
        (min(cuerdas) - xs.min()) / factor, (max(cuerdas) - xs.min()) / factor))


def main() -> None:
    SALIDA.mkdir(parents=True, exist_ok=True)
    fondo()
    logo()
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
        for nombre in ("titulo_dd2", "logo_dd2"):
            Image.open(SALIDA / f"{nombre}.png").save(vista / f"{nombre}.png")


if __name__ == "__main__":
    main()
