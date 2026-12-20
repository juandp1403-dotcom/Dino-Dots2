"""Iconos de la mochila desde los dibujos de Gemini del autor (prompts_gemini_objetos_glaciar.md): fondo magenta
plano, un objeto centrado. Quita el magenta (y el borde rosado que deja), recorta el objeto en un cuadrado con
un poco de aire y lo reduce a 64×64 (HD) y 16×16 (juego).

    python tests/herramientas/iconos_gemini_dd2.py [--vista carpeta]

Lee `C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion/objetos/<id>.png` y escribe
assets/sprites_hd/ui/objetos/<id>.png y assets/sprites/ui/objetos/<id>.png.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

from redes_hd import guardar

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path("C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion/objetos")
ICONOS = ["hoja_calmante", "unguento_caliente", "antidoto", "colmillo_hielo", "hoja_roble", "pluma_viento", "escama_rio", "rayo_ambar", "mapa",
          "superpocion", "ambar", "megapocion", "sol_arena", "martillo_obsidiana", "raiz_vigorosa", "brasa_eterna"]
## Aire alrededor del objeto, en fracción del lado.
MARGEN = 0.05


def sin_magenta(ruta: Path) -> np.ndarray:
    """RGBA en 0..1: el magenta y lo rosado del borde, transparentes; solo la mancha grande y lo que la toca."""
    pix = np.asarray(Image.open(ruta).convert("RGB")).astype(int)
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    fondo = (r - g > 70) & (b - g > 70)
    figura = ndimage.binary_opening(~fondo, iterations=2)
    figura = ndimage.binary_erosion(figura, iterations=2)   # el anillo rosado del antialias
    etiquetas, n = ndimage.label(figura)
    if n > 1:
        tamanos = np.bincount(etiquetas.ravel())
        tamanos[0] = 0
        figura = np.isin(etiquetas, np.nonzero(tamanos > tamanos.max() * 0.01)[0])
    # Los huecos de dentro vuelven, salvo los que son fondo (el ojo de un cordón): esos se recortan como el borde.
    figura = ndimage.binary_fill_holes(figura) & ~ndimage.binary_dilation(fondo, iterations=2)
    return np.dstack([pix / 255.0, figura.astype(float)])


def cuadrado(rgba: np.ndarray) -> np.ndarray:
    filas = np.where(rgba[..., 3].max(axis=1) > 0)[0]
    columnas = np.where(rgba[..., 3].max(axis=0) > 0)[0]
    recorte = rgba[filas[0]:filas[-1] + 1, columnas[0]:columnas[-1] + 1]
    alto, ancho = recorte.shape[:2]
    lado = int(round(max(alto, ancho) * (1.0 + 2.0 * MARGEN)))
    cuadro = np.zeros((lado, lado, 4))
    y, x = (lado - alto) // 2, (lado - ancho) // 2
    cuadro[y:y + alto, x:x + ancho] = recorte
    return cuadro


def main() -> None:
    hechos = []
    for ident in ICONOS:
        icono = cuadrado(sin_magenta(ORIGEN / f"{ident}.png"))
        hd = RAIZ / "assets" / "sprites_hd" / "ui" / "objetos" / f"{ident}.png"
        guardar(icono, 64, hd)
        guardar(icono, 16, RAIZ / "assets" / "sprites" / "ui" / "objetos" / f"{ident}.png")
        hechos.append(ident)
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        todos = ["pocion", "superpocion", "hierba_med", "ambar", "red", "lena_tribu"] + hechos
        hoja = Image.new("RGBA", (len(todos) * 72, 144), (58, 50, 44, 255))
        for i, ident in enumerate(todos):
            for fila, carpeta in enumerate(["sprites_hd", "sprites"]):
                ruta = RAIZ / "assets" / carpeta / "ui" / "objetos" / f"{ident}.png"
                if not ruta.exists():  # los iconos viejos solo tienen la versión de 16
                    ruta = RAIZ / "assets" / "sprites" / "ui" / "objetos" / f"{ident}.png"
                img = Image.open(ruta).convert("RGBA")
                img = img.resize((64, 64), Image.Resampling.NEAREST)
                hoja.alpha_composite(img, (i * 72 + 4, fila * 72 + 4))
        hoja.resize((hoja.width * 2, hoja.height * 2), Image.Resampling.NEAREST).save(vista / "iconos_gemini.png")


if __name__ == "__main__":
    main()
