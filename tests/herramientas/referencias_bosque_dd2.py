"""Referencias de los personajes del bosque: cada figura de la hoja del autor
(`Pjs para hoja de caminar/2 - Bosque.png`, 8 × 2 figuras con su nombre debajo, fondo gris) recortada en un
PNG con fondo transparente (sin el gris ni la sombra suave que el autor dejó alrededor), para adjuntarla a Gemini al pedir su hoja de caminar y para los retratos.

    python tests/herramientas/referencias_bosque_dd2.py

Salida: arte/referencias/personajes/bosque/<nombre>.png
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

RAIZ = Path(__file__).resolve().parents[2]
HOJA = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Pjs para hoja de caminar" / "2 - Bosque.png"
SALIDA = RAIZ / "arte" / "referencias" / "personajes" / "bosque"
NOMBRES = [
    ["olmo", "aira", "bellota", "terron", "raiz_hombre", "raiz_mujer", "terraza_hombre", "terraza_mujer"],
    ["vigia_del_risco", "nino_con_plumas", "tejedora_de_cuerdas", "recolectora", "vecino_de_la_hamaca",
     "nina_con_parasiphon", "abuelo_de_las_plantas", "musico"],
]
## Alto de cada fila de figuras (sin el nombre de debajo), en px de la hoja.
FILAS = [(0, 340), (380, 720)]
ANCHO_CELDA = 300
## Manchas del gris del fondo encerradas en la figura, desde este tamaño (px), se quitan.
MANCHA_FONDO = 40
## La sombra suave que el autor dejó alrededor de cada figura es el gris del fondo oscurecido: un píxel es
## fondo o sombra si es ese gris por un factor entre SOMBRA_MIN y 1,02 (con TOLERANCIA de desvío por canal).
## Por debajo de SOMBRA_MIN empieza el contorno oscuro de la figura, que se queda.
SOMBRA_MIN = 0.45
TOLERANCIA = 9
## Una mancha gris encerrada en la figura es fondo si al menos la cuarta parte es el gris exacto del fondo, o
## si es sombra (luminosidad media desde MEDIA_SOMBRA; el pelo negro es más oscuro y se queda).
MEDIA_SOMBRA = 85
## Zonas grises de la figura (caja x0, y0, x1, y1 en px de la celda): la piedra de las herramientas y la
## barba blanca del abuelo. Ahí no se busca sombra ni se abren huecos encerrados.
PIEDRAS = {
    "abuelo_de_las_plantas": [(85, 0, 205, 140)],
    "bellota": [(178, 295, 240, 332)],
    "terron": [(195, 5, 255, 58), (45, 95, 85, 130)],
    "terraza_hombre": [(45, 58, 95, 125)],
    "terraza_mujer": [(55, 265, 105, 325)],
}


def es_fondo(celda: np.ndarray, gris: np.ndarray) -> np.ndarray:
    factor = celda.sum(-1) / gris.sum()
    desvio = np.abs(celda - factor[..., None] * gris).max(-1)
    return (factor >= SOMBRA_MIN) & (factor <= 1.02) & (desvio <= TOLERANCIA)


def main() -> None:
    pix = np.asarray(Image.open(HOJA).convert("RGB")).astype(int)
    gris = pix[5, 5]
    SALIDA.mkdir(parents=True, exist_ok=True)
    for fila, (y0, y1) in enumerate(FILAS):
        for col, nombre in enumerate(NOMBRES[fila]):
            celda = pix[y0:y1, col * ANCHO_CELDA:(col + 1) * ANCHO_CELDA]
            exacto = np.abs(celda - gris).sum(-1) <= 24
            sombra = es_fondo(celda, gris)
            protegido = np.zeros(sombra.shape, bool)
            for x0, y0p, x1, y1p in PIEDRAS.get(nombre, []):
                protegido[y0p:y1p, x0:x1] = True
            sombra &= ~protegido
            fondo = exacto | sombra
            etiquetas, n = ndimage.label(fondo)
            borde = np.unique(np.concatenate([etiquetas[0], etiquetas[-1], etiquetas[:, 0], etiquetas[:, -1]]))
            figura = ~np.isin(etiquetas, borde[borde > 0])
            # El gris encerrado (entre el brazo y la cadera, bajo la capa, dentro de una cuerda) también es fondo.
            tamanos = np.bincount(etiquetas.ravel(), minlength=n + 1)
            exactos = np.bincount(etiquetas.ravel(), weights=exacto.ravel(), minlength=n + 1)
            luz = np.bincount(etiquetas.ravel(), weights=celda.mean(-1).ravel(), minlength=n + 1) / np.maximum(tamanos, 1)
            hueco = (tamanos >= MANCHA_FONDO) & ((exactos >= 0.25 * tamanos) | (luz >= MEDIA_SOMBRA))
            hueco[0] = False
            figura &= ~(hueco[etiquetas] & ~protegido)
            figura = ndimage.binary_opening(figura, iterations=1)
            # Solo la figura (y lo que la toca): fuera los restos sueltos de la sombra.
            partes, _ = ndimage.label(figura)
            cuanto = np.bincount(partes.ravel())
            cuanto[0] = 0
            figura = cuanto[partes] >= cuanto.max() * 0.02
            ys, xs = np.nonzero(figura)
            rgba = np.dstack([celda, np.where(figura, 255, 0)]).astype(np.uint8)
            rgba = rgba[max(0, ys.min() - 4):ys.max() + 5, max(0, xs.min() - 4):xs.max() + 5]
            Image.fromarray(rgba).save(SALIDA / f"{nombre}.png")
            print(nombre, rgba.shape[1], "×", rgba.shape[0])


if __name__ == "__main__":
    main()
