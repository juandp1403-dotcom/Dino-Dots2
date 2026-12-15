"""Referencias de los personajes de los ríos: cada figura de las hojas del autor en `Pj rio/` (4 figuras por
imagen, 2688×1512, fondo gris con viñeta) recortada en un PNG con fondo transparente, como
`referencias_bosque_dd2.py`. Sirven para adjuntarlas a Gemini y para los retratos de combate.

    python tests/herramientas/referencias_rio_dd2.py

Salida: arte/referencias/personajes/rio/<nombre>.png
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

import referencias_bosque_dd2 as bosque

RAIZ = Path(__file__).resolve().parents[2]
CARPETA = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Pj rio"
SALIDA = RAIZ / "arte" / "referencias" / "personajes" / "rio"
## Hoja → [(nombre, x0, x1)] en px de la hoja vista a 1066 de ancho (×2,52 para la hoja real); y de 60 a 560.
CORTES = {
    "Pescador del muelle, Vendedora de pescado, Nina de las balsas y Nino de la aldea.png": [
        ("pescador_del_muelle", 15, 305), ("vendedora_de_pescado", 305, 545), ("nina_de_las_balsas", 548, 795),
        ("nino_de_la_aldea", 805, 1010)],
    "Abuelo Remo, Don Cambalache, Caudal y Centella.png": [
        ("abuelo_remo", 40, 265), ("don_cambalache", 268, 548), ("caudal", 548, 785), ("centella", 785, 1045)],
}
ESCALA = 2688 / 1066
Y = (60, 560)


def recortar(celda: np.ndarray) -> np.ndarray:
    """La figura de una celda con fondo gris (y su sombra suave) en RGBA, ajustada a su caja."""
    borde = np.concatenate([celda[0], celda[-1], celda[:, 0], celda[:, -1]])
    gris = np.median(borde, axis=0)
    exacto = np.abs(celda - gris).sum(-1) <= 30
    fondo = exacto | bosque.es_fondo(celda, gris)
    etiquetas, n = ndimage.label(fondo)
    del_borde = np.unique(np.concatenate([etiquetas[0], etiquetas[-1], etiquetas[:, 0], etiquetas[:, -1]]))
    figura = ~np.isin(etiquetas, del_borde[del_borde > 0])
    tamanos = np.bincount(etiquetas.ravel(), minlength=n + 1)
    exactos = np.bincount(etiquetas.ravel(), weights=exacto.ravel(), minlength=n + 1)
    hueco = (tamanos >= bosque.MANCHA_FONDO * 4) & (exactos >= 0.5 * tamanos)
    hueco[0] = False
    figura &= ~hueco[etiquetas]
    figura = ndimage.binary_opening(figura, iterations=1)
    partes, _ = ndimage.label(figura)
    cuanto = np.bincount(partes.ravel())
    cuanto[0] = 0
    figura = cuanto[partes] >= cuanto.max() * 0.02
    ys, xs = np.nonzero(figura)
    rgba = np.dstack([celda, np.where(figura, 255, 0)]).astype(np.uint8)
    return rgba[max(0, ys.min() - 4):ys.max() + 5, max(0, xs.min() - 4):xs.max() + 5]


def main() -> None:
    SALIDA.mkdir(parents=True, exist_ok=True)
    for hoja, figuras in CORTES.items():
        pix = np.asarray(Image.open(CARPETA / hoja).convert("RGB")).astype(int)
        for nombre, x0, x1 in figuras:
            celda = pix[int(Y[0] * ESCALA):int(Y[1] * ESCALA), int(x0 * ESCALA):int(x1 * ESCALA)]
            rgba = recortar(celda)
            Image.fromarray(rgba).save(SALIDA / f"{nombre}.png")
            print(nombre, rgba.shape[1], "×", rgba.shape[0])


if __name__ == "__main__":
    main()
