"""Herramienta: el dino volador que lleva al jugador (VOLAR, GDD 6.3.8).

    python tests/herramientas/vuelo_dd2.py [--vista carpeta]

Los dibujos (`Imagenes evolucion/objetos/vuelo_dino_chico_gemini.png` y `vuelo_dino_chica_gemini.png`: Gemini
repintó el pterosaurio del diseño del autor, `vuelo_dino_chico.png` / `vuelo_dino_chica.png`, con el sombreado de
la montura del agua) tienen 4 cuadros de 512 px sobre magenta: abajo y arriba en la primera fila, izquierda y
derecha en la segunda. Cada personaje cuelga de las patas del dino, con su propia pose: siempre las dos hojas.

Sale una hoja por personaje de 4 cuadros (abajo, arriba, izquierda, derecha) de LADO×LADO px del juego, con los
pies del jugador en (LADO / 2, PIE): `assets/sprites/personajes/vuelo_jugador.png`, `vuelo_jugadora.png` y su HD (×4).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from dinos_hd_dd2 import fondo_magenta  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "objetos"
HOJAS = {"vuelo_jugador": "vuelo_dino_chico_gemini.png", "vuelo_jugadora": "vuelo_dino_chica_gemini.png"}
## Postgame (Hito 35): el mismo vuelo con la ropa de Espejismo (Gemini repintó solo la ropa).
HOJAS.update({"vuelo_jugador_espejismo": "vuelo_dino_chico_espejismo_gemini.png",
              "vuelo_jugadora_espejismo": "vuelo_dino_chica_espejismo_gemini.png"})
ESCALA_HD = 4
LADO, PIE = 64, 60
## Px HD por px del dibujo: el niño mide unos 240 px del dibujo y el jugador, unos 30 del juego (120 HD).
ESCALA = 0.5
CUADROS = [(0, 0), (1, 0), (0, 1), (1, 1)]


def recortar(cuadro: np.ndarray) -> np.ndarray:
    rgba = np.zeros((*cuadro.shape[:2], 4), np.uint8)
    rgba[..., :3] = cuadro
    rgba[..., 3] = np.where(fondo_magenta(cuadro), 0, 255)
    r, g, b = (cuadro[..., i].astype(int) for i in range(3))
    # El borde teñido de magenta (rojo y azul por encima del verde) se va; la piel y la ropa no lo tienen.
    rgba[..., 3][(r > g + 45) & (b > g + 45)] = 0
    return rgba


def pies(rgba: np.ndarray) -> tuple[int, int]:
    """Los pies del niño: la fila opaca más baja y el centro de lo opaco en sus últimas 40 filas."""
    opaco = rgba[..., 3] > 0
    filas = np.where(opaco.any(1))[0]
    abajo = filas.max()
    xs = np.where(opaco[abajo - 40:abajo + 1].any(0))[0]
    return int((xs.min() + xs.max()) / 2), int(abajo)


def main() -> None:
    lado_hd, pie_hd = LADO * ESCALA_HD, PIE * ESCALA_HD
    hechas = []
    for salida, archivo in HOJAS.items():
        if not (ORIGEN / archivo).exists():
            print(f"falta {archivo}")
            continue
        dibujo = np.asarray(Image.open(ORIGEN / archivo).convert("RGB"))
        hoja = Image.new("RGBA", (lado_hd * 4, lado_hd), (0, 0, 0, 0))
        for indice, (col, fila) in enumerate(CUADROS):
            rgba = recortar(dibujo[fila * 512:(fila + 1) * 512, col * 512:(col + 1) * 512])
            px, py = pies(rgba)
            imagen = Image.fromarray(rgba).resize((round(512 * ESCALA), round(512 * ESCALA)), Image.LANCZOS)
            lienzo = Image.new("RGBA", (lado_hd, lado_hd), (0, 0, 0, 0))
            lienzo.paste(imagen, (lado_hd // 2 - round(px * ESCALA), pie_hd - round(py * ESCALA)), imagen)
            hoja.alpha_composite(lienzo, (indice * lado_hd, 0))
        for carpeta, imagen in (("sprites_hd", hoja), ("sprites", hoja.resize((LADO * 4, LADO), Image.BOX))):
            ruta = RAIZ / "assets" / carpeta / "personajes" / f"{salida}.png"
            imagen.save(ruta)
        print(f"{salida}: {hoja.size} HD, {LADO * 4}×{LADO} en el juego; pies en ({LADO // 2}, {PIE})")
        hechas.append(hoja)
    if "--vista" in sys.argv:
        carpeta = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista = Image.new("RGBA", (hechas[0].width, hechas[0].height * 2), (40, 70, 50, 255))
        for i, hoja in enumerate(hechas):
            vista.alpha_composite(hoja, (0, i * hoja.height))
        vista.save(carpeta / "vuelo_hojas.png")


if __name__ == "__main__":
    main()
