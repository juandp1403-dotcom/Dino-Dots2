"""Herramienta: la montura del agua (el dino acuático sobre el que va el jugador).

    python tests/herramientas/montura_dd2.py [--vista carpeta]

El dibujo (`Imagenes evolucion/objetos/montura_agua_gemini.png`, de Gemini sobre el diseño del autor
`montura_agua.png`, fondo magenta) tiene 4 cuadros de 512 px: abajo y arriba en la primera fila, izquierda y
derecha en la segunda, sin jinete: un dino marino de caparazón escamado, medio hundido, con su espuma. Se quita
el magenta, se escala a la medida del juego y los pies del jugador se apoyan en el centro del caparazón
(`PIES`): encima se dibuja la hoja real del chico o de la chica.

Sale una hoja de 4 cuadros (abajo, arriba, izquierda, derecha) de ANCHO×ALTO px del juego, con los pies del
jugador en (ANCHO / 2, PIE): `assets/sprites/personajes/montura_agua.png` y su HD (×4).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from dinos_hd_dd2 import fondo_magenta  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
DISENO = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "objetos" / "montura_agua_gemini.png"
JUGADOR_HD = RAIZ / "assets" / "sprites_hd" / "personajes" / "jugador.png"
SALIDA = RAIZ / "assets" / "sprites" / "personajes" / "montura_agua.png"
SALIDA_HD = RAIZ / "assets" / "sprites_hd" / "personajes" / "montura_agua.png"
ESCALA_HD = 4
ANCHO, ALTO, PIE = 56, 40, 18
## Orden de los cuadros del dibujo (columna, fila de 512 px) → abajo, arriba, izquierda, derecha.
CUADROS = [(0, 0), (1, 0), (0, 1), (1, 1)]
## Dónde pisa el jugador en cada cuadro (px del cuadro de 512): el centro del caparazón.
PIES = [(256, 262), (255, 305), (318, 338), (190, 338)]
## Px del juego por px del dibujo: de frente, con las aletas abiertas, mide unos 30 px (el jugador, unos 32 de alto).
ESCALA = 30 / 395


def alto_jugador_hd() -> tuple[int, int]:
    """Alto de la figura del cuadro quieto mirando abajo de la hoja HD y la fila de sus pies (en px HD)."""
    hoja = np.asarray(Image.open(JUGADOR_HD).convert("RGBA"))
    cuadro = hoja[:128, :96, 3] > 40
    filas = np.where(cuadro.any(1))[0]
    return int(filas.max() - filas.min() + 1), int(filas.max())


def main() -> None:
    dibujo = np.asarray(Image.open(DISENO).convert("RGB"))
    hoja_hd = Image.new("RGBA", (ANCHO * ESCALA_HD * 4, ALTO * ESCALA_HD), (0, 0, 0, 0))
    escala = ESCALA * ESCALA_HD
    for indice, (col, fila) in enumerate(CUADROS):
        cuadro = dibujo[fila * 512:(fila + 1) * 512, col * 512:(col + 1) * 512]
        rgba = np.zeros((512, 512, 4), np.uint8)
        rgba[..., :3] = cuadro
        rgba[..., 3] = np.where(fondo_magenta(cuadro), 0, 255)
        # Sin tinte magenta en los bordes: el dino y la espuma son verde azulado, nunca más rojos que verdes.
        rgba[..., 0] = np.minimum(rgba[..., 0], rgba[..., 1])
        imagen = Image.fromarray(rgba)
        chica = imagen.resize((round(512 * escala), round(512 * escala)), Image.LANCZOS)
        pie = PIES[indice]
        destino = (ANCHO * ESCALA_HD // 2 - round(pie[0] * escala), PIE * ESCALA_HD - round(pie[1] * escala))
        # Cada cuadro en su lienzo: lo que sobre de los bordes no cae en el vecino.
        lienzo = Image.new("RGBA", (ANCHO * ESCALA_HD, ALTO * ESCALA_HD), (0, 0, 0, 0))
        lienzo.paste(chica, destino, chica)
        hoja_hd.alpha_composite(lienzo, (indice * ANCHO * ESCALA_HD, 0))
    SALIDA_HD.parent.mkdir(parents=True, exist_ok=True)
    hoja_hd.save(SALIDA_HD)
    hoja_hd.resize((ANCHO * 4, ALTO), Image.BOX).save(SALIDA)
    print(f"montura_agua: {hoja_hd.size} HD, {ANCHO * 4}×{ALTO} en el juego; pies en ({ANCHO // 2}, {PIE})")
    if "--vista" in sys.argv:
        carpeta = Path(sys.argv[sys.argv.index("--vista") + 1])
        fondo = Image.new("RGBA", (hoja_hd.width, hoja_hd.height + 64), (24, 40, 44, 255))
        fondo.alpha_composite(hoja_hd, (0, 64))
        # El jugador quieto encima, con los pies donde los pone el juego.
        jugador = Image.open(JUGADOR_HD).convert("RGBA")
        _, pie_hd = alto_jugador_hd()
        for indice, fila_hoja in enumerate([0, 1, 2, 3]):
            figura = jugador.crop((0, fila_hoja * 128, 96, (fila_hoja + 1) * 128))
            fondo.alpha_composite(figura, (indice * ANCHO * ESCALA_HD + ANCHO * ESCALA_HD // 2 - 48, PIE * ESCALA_HD - pie_hd + 64))
        fondo.resize((fondo.width * 2, fondo.height * 2), Image.NEAREST).save(carpeta / "montura_agua_vista.png")


if __name__ == "__main__":
    main()
