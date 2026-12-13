"""El fuego de la hoguera de Colmillo Blanco: los troncos y las llamas de las hogueras del autor
(`arte/intro/objetos.jpg`, las 4 de abajo: apagada, chispa, llama y fuego grande), sin su anillo de piedras,
para ponerlos dentro del anillo frío que ya está dibujado en el mapa (`colmillo_blanco.png`).

    python tests/herramientas/hoguera_colmillo_dd2.py [--vista carpeta]

De cada hoguera se queda lo cálido (troncos pardos y llamas naranjas y amarillas) y se descarta lo gris
(las piedras) y el magenta. Se reduce para que su anillo mida lo que el del mapa (ANCHO_ANILLO píxeles del
juego) y las 4 se guardan en un lienzo común, con el pie del anillo en el borde de abajo, para que
cambiar de una a otra no mueva el fuego:

- assets/sprites_hd/mapas/objetos/colmillo_fuego_<0..3>.png  (×4, la que usa el juego)
- assets/sprites/mapas/objetos/colmillo_fuego_<0..3>.png     (la misma a tamaño normal)
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import recortar_hojas_intro as hojas  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
HD = RAIZ / "assets" / "sprites_hd" / "mapas" / "objetos"
NORMAL = RAIZ / "assets" / "sprites" / "mapas" / "objetos"
E = 4
## Ancho del anillo de piedras del mapa, en píxeles del juego (colmillo_blanco.png, x 111-168).
ANCHO_ANILLO = 57
## Las hogueras son las 4 últimas piezas de objetos.jpg (refugios, troncos, piedra, pez, hoguera 0..3).
PRIMERA_HOGUERA = 8


## El anillo de las hogueras del autor es una elipse: alto ≈ ALTO_ANILLO × ancho.
ALTO_ANILLO = 0.6


def calido(pix: np.ndarray, mascara: np.ndarray) -> np.ndarray:
    """Lo pardo, naranja y amarillo de la pieza (troncos y llamas), sin las piedras: en la franja del anillo
    solo cuenta su hueco (una elipse en el centro), porque el fuego tiñe de naranja las piedras de alrededor."""
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    alto, ancho = mascara.shape
    alto_anillo = ALTO_ANILLO * ancho
    y, x = np.mgrid[0:alto, 0:ancho]
    cy = alto - 0.56 * alto_anillo
    hueco = ((x - ancho / 2) / (0.3 * ancho)) ** 2 + ((y - cy) / (0.26 * alto_anillo)) ** 2 <= 1.0
    encima = y < alto - alto_anillo * 0.75
    # Encima del anillo solo valen las llamas (muy saturadas): las piedras de atrás, teñidas, no.
    saturado = (pix.max(axis=-1) - pix.min(axis=-1)) / np.maximum(pix.max(axis=-1), 1) > 0.5
    tibio = (hueco & (((r - b > 38) & (r > 60)) | ((r > g) & (g >= b) & (r - b > 14))))
    tibio |= encima & saturado & (r > 150)
    tibio &= mascara
    # El contorno oscuro de troncos y llamas: lo muy oscuro pegado a lo cálido.
    oscuro = mascara & (pix.max(axis=-1) < 70)
    tibio |= oscuro & ndimage.binary_dilation(tibio, iterations=3)
    tibio = ndimage.binary_opening(tibio, iterations=1) | (tibio & (r > 200))
    # Fuera las motas sueltas (bordes de piedra que quedaron).
    etiquetas, cuantas = ndimage.label(tibio)
    tamanos = ndimage.sum(tibio, etiquetas, range(1, cuantas + 1))
    grandes = np.isin(etiquetas, [i + 1 for i, t in enumerate(tamanos) if t >= 120])
    return ndimage.binary_fill_holes(grandes)  # el corazón amarillo pálido de la llama


def reducir(pix: np.ndarray, mascara: np.ndarray, factor: float) -> Image.Image:
    alto, ancho = mascara.shape
    destino = (max(1, round(ancho * factor)), max(1, round(alto * factor)))
    cubre = np.asarray(Image.fromarray(mascara.astype(np.float32), "F").resize(destino, Image.Resampling.BOX))
    canales = []
    for c in range(3):
        capa = Image.fromarray((pix[..., c] * mascara).astype(np.float32), "F")
        canales.append(np.asarray(capa.resize(destino, Image.Resampling.BOX)))
    rgb = np.clip(np.stack(canales, axis=-1) / np.maximum(cubre[..., None], 1e-6), 0, 255)
    alfa = np.where(cubre > 0.45, 255, 0)
    return Image.fromarray(np.dstack([rgb, alfa]).astype(np.uint8))


def main() -> None:
    vista = None
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
    pix = np.asarray(Image.open(hojas.FUENTE / "objetos.jpg").convert("RGB")).astype(float)
    etiquetas, orden = hojas.manchas(pix)
    hogueras = orden[PRIMERA_HOGUERA:PRIMERA_HOGUERA + 4]
    if len(hogueras) != 4:
        raise SystemExit(f"objetos.jpg: faltan hogueras ({len(orden)} piezas)")
    piezas = []
    for etiqueta, caja in hogueras:
        mascara = etiquetas[caja] == etiqueta
        ancho_anillo = caja[1].stop - caja[1].start
        factor = ANCHO_ANILLO * E / ancho_anillo
        imagen = reducir(pix[caja], calido(pix[caja], mascara), factor)
        piezas.append(imagen)
    # Lienzo común: el ancho del anillo (más aire) y la altura de la más alta; pie abajo, centrado.
    ancho = max(p.width for p in piezas) + 2 * E
    ancho += (-ancho) % E
    alto = max(p.height for p in piezas) + E
    alto += (-alto) % E
    HD.mkdir(parents=True, exist_ok=True)
    NORMAL.mkdir(parents=True, exist_ok=True)
    for i, pieza in enumerate(piezas):
        lienzo = Image.new("RGBA", (ancho, alto))
        lienzo.alpha_composite(pieza, ((ancho - pieza.width) // 2, alto - pieza.height))
        nombre = f"colmillo_fuego_{i}.png"
        lienzo.save(HD / nombre)
        lienzo.resize((ancho // E, alto // E), Image.Resampling.BOX).save(NORMAL / nombre)
        if vista:
            fondo = Image.new("RGBA", lienzo.size, (40, 44, 52, 255))
            fondo.alpha_composite(lienzo)
            fondo.resize((ancho * 2, alto * 2), Image.Resampling.NEAREST).save(vista / nombre)
        print(f"{nombre}: {ancho}×{alto} (en el juego {ancho // E}×{alto // E})")


if __name__ == "__main__":
    main()
