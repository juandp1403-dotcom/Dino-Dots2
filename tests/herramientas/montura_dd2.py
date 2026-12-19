"""Herramienta: la montura del agua (el dino acuático sobre el que va el jugador) desde el diseño del autor.

    python tests/herramientas/montura_dd2.py [--vista carpeta]

El diseño (`Imagenes evolucion/objetos/montura_agua.png`, fondo magenta) tiene 4 cuadros de 512 px: abajo y arriba
en la primera fila, izquierda y derecha en la segunda. En cada uno, el chico va de pie sobre una silueta de dino
azul con su espuma. Aquí se separa la montura (los azules y la espuma) de la figura, se rellena lo que tapaban sus
botas y se escala a la medida del jugador del juego: así se dibuja encima la hoja real del chico o de la chica.

Sale una hoja de 4 cuadros (abajo, arriba, izquierda, derecha) de ANCHO×ALTO px del juego, con los pies del
jugador en (ANCHO / 2, PIE): `assets/sprites/personajes/montura_agua.png` y su HD (×4).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).parent))
from dinos_hd_dd2 import fondo_magenta  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
DISENO = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "objetos" / "montura_agua.png"
JUGADOR_HD = RAIZ / "assets" / "sprites_hd" / "personajes" / "jugador.png"
SALIDA = RAIZ / "assets" / "sprites" / "personajes" / "montura_agua.png"
SALIDA_HD = RAIZ / "assets" / "sprites_hd" / "personajes" / "montura_agua.png"
ESCALA_HD = 4
ANCHO, ALTO, PIE = 56, 32, 12
## Orden de los cuadros del diseño (columna, fila de 512 px) → abajo, arriba, izquierda, derecha.
CUADROS = [(0, 0), (1, 0), (0, 1), (1, 1)]
COLOR_LOMO = (45, 38, 115)


def separar(cuadro: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Máscaras de la montura y de la figura del chico en un cuadro RGB."""
    figura = ~fondo_magenta(cuadro)
    r, g, b = (cuadro[..., i].astype(int) for i in range(3))
    azul = (b > r + 25) & (b > g + 15)
    espuma = (r > 170) & (g > 170) & (b > 200) & (b >= r)
    montura = figura & (azul | espuma)
    # Fuera motas sueltas de azul dentro del chico (reflejos de los ojos, costuras).
    etiquetas, n = ndimage.label(montura)
    tamanos = ndimage.sum(montura, etiquetas, range(1, n + 1))
    grandes = np.isin(etiquetas, [i + 1 for i, t in enumerate(tamanos) if t >= 300])
    # El chico: lo que no es azul y está unido a su cabeza (lo de arriba de la montura). El resto (bordes oscuros
    # y espuma suavizada del dibujo) es de la montura.
    resto = figura & ~grandes
    partes, _ = ndimage.label(resto)
    tope = np.where(grandes.any(1))[0].min()
    arriba = set(np.unique(partes[:tope])) - {0}
    chico = np.isin(partes, list(arriba))
    return figura & ~chico, chico


def rellenar_botas(rgba: np.ndarray, montura: np.ndarray, chico: np.ndarray) -> None:
    """Lo que tapaban las botas: en cada fila, lo del chico que cae entre dos trozos de montura pasa a ser lomo."""
    alto_chico = np.where(chico.any(1))[0]
    pies = alto_chico.max()
    for y in range(max(0, pies - 120), pies + 1):
        xs = np.where(montura[y])[0]
        if xs.size < 2:
            continue
        entre = chico[y].copy()
        entre[: xs.min()] = False
        entre[xs.max() + 1:] = False
        rgba[y, entre] = (*COLOR_LOMO, 255)


def alto_jugador_hd() -> tuple[int, int]:
    """Alto de la figura del cuadro quieto mirando abajo de la hoja HD y la fila de sus pies (en px HD)."""
    hoja = np.asarray(Image.open(JUGADOR_HD).convert("RGBA"))
    cuadro = hoja[:128, :96, 3] > 40
    filas = np.where(cuadro.any(1))[0]
    return int(filas.max() - filas.min() + 1), int(filas.max())


def main() -> None:
    diseno = np.asarray(Image.open(DISENO).convert("RGB"))
    alto_hd, pie_hd = alto_jugador_hd()
    hoja_hd = Image.new("RGBA", (ANCHO * ESCALA_HD * 4, ALTO * ESCALA_HD), (0, 0, 0, 0))
    escala = None
    for indice, (col, fila) in enumerate(CUADROS):
        cuadro = diseno[fila * 512:(fila + 1) * 512, col * 512:(col + 1) * 512]
        montura, chico = separar(cuadro)
        filas = np.where(chico.any(1))[0]
        columnas = np.where(chico.any(0))[0]
        if escala is None:   # el chico de frente da la medida: tan alto como el del juego
            escala = alto_hd / (filas.max() - filas.min() + 1)
        rgba = np.zeros((512, 512, 4), np.uint8)
        rgba[..., :3] = cuadro
        rgba[..., 3] = np.where(montura, 255, 0)
        rellenar_botas(rgba, montura, chico)
        pie = (int(columnas.min() + columnas.max()) // 2, int(filas.max()))
        imagen = Image.fromarray(rgba)
        tam = (round(512 * escala), round(512 * escala))
        chica = imagen.resize(tam, Image.LANCZOS)
        destino = (ANCHO * ESCALA_HD // 2 - round(pie[0] * escala),
                   PIE * ESCALA_HD - round(pie[1] * escala))
        # Cada cuadro en su lienzo: lo que sobre de los bordes no cae en el vecino.
        lienzo = Image.new("RGBA", (ANCHO * ESCALA_HD, ALTO * ESCALA_HD), (0, 0, 0, 0))
        lienzo.paste(chica, destino, chica)
        hoja_hd.alpha_composite(lienzo, (indice * ANCHO * ESCALA_HD, 0))
    SALIDA_HD.parent.mkdir(parents=True, exist_ok=True)
    hoja_hd.save(SALIDA_HD)
    hoja_hd.resize((ANCHO * 4, ALTO), Image.BOX).save(SALIDA)
    print(f"montura_agua: {hoja_hd.size} HD, {ANCHO * 4}×{ALTO} en el juego; escala {escala:.3f}; "
          f"pies del jugador en la fila {pie_hd / ESCALA_HD:.1f} de su cuadro")
    if "--vista" in sys.argv:
        carpeta = Path(sys.argv[sys.argv.index("--vista") + 1])
        fondo = Image.new("RGBA", hoja_hd.size, (40, 90, 140, 255))
        fondo.alpha_composite(hoja_hd)
        fondo.save(carpeta / "montura_agua_vista.png")


if __name__ == "__main__":
    main()
