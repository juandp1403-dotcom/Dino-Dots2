"""El cráneo humano de los objetos del suelo (mundo.md 8.3, objetos.md), con una sombra suave debajo, para ponerlo
en cualquier mapa con un objeto dentro. Sale del dibujo de Gemini del autor (`objetos/craneo_suelo.png`, fondo
magenta); si no está, de uno de los cráneos que el autor dibujó en la Sala de los cráneos (`glaciar_2.png`, HD).

    python tests/herramientas/craneo_suelo_dd2.py [--vista carpeta]

- assets/sprites_hd/mapas/objetos/craneo_suelo.png  (×4, el que usa el juego)
- assets/sprites/mapas/objetos/craneo_suelo.png     (tamaño normal)
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = RAIZ / "assets" / "sprites_hd" / "mapas" / "glaciar_2.png"
GEMINI = Path("C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion/objetos/craneo_suelo.png")
HD = RAIZ / "assets" / "sprites_hd" / "mapas" / "objetos" / "craneo_suelo.png"
NORMAL = RAIZ / "assets" / "sprites" / "mapas" / "objetos" / "craneo_suelo.png"
E = 4
## Zona del cráneo de arriba a la derecha (casillas 18-19, 5-6), en píxeles del HD.
ZONA = (18 * 64, 5 * 64 + 16, 20 * 64, 7 * 64)
## Lienzo final y ancho del cráneo, en píxeles del juego (más pequeño que los dibujados: es un objeto).
LADO = 16
ANCHO = 12
## El de Gemini es redondo (no aplastado como los del mapa): un poco más estrecho para que quepa en la casilla.
ANCHO_GEMINI = 10


def de_gemini() -> Image.Image:
    from iconos_gemini_dd2 import sin_magenta
    rgba = sin_magenta(GEMINI)
    ys, xs = np.nonzero(rgba[..., 3])
    recorte = (rgba[ys.min():ys.max() + 1, xs.min():xs.max() + 1] * 255).round().astype(np.uint8)
    return Image.fromarray(recorte)


def del_mapa() -> Image.Image:
    pix = np.asarray(Image.open(ORIGEN).convert("RGB")).astype(int)
    x0, y0, x1, y1 = ZONA
    zona = pix[y0:y1, x0:x1]
    r, g, b = zona[..., 0], zona[..., 1], zona[..., 2]
    hueso = (r > 150) & (r - b > 18)
    hueso = ndimage.binary_opening(hueso, iterations=1)
    etiquetas, _ = ndimage.label(hueso)
    tamanos = np.bincount(etiquetas.ravel())
    tamanos[0] = 0
    hueso = etiquetas == tamanos.argmax()
    oscuro = zona.max(axis=-1) < 95
    figura = hueso | (oscuro & ndimage.binary_dilation(hueso, iterations=5))
    figura = ndimage.binary_fill_holes(ndimage.binary_closing(figura, iterations=7))
    ys, xs = np.nonzero(figura)
    recorte = np.dstack([zona, np.where(figura, 255, 0)]).astype(np.uint8)[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    return Image.fromarray(recorte)


def main() -> None:
    craneo = de_gemini() if GEMINI.exists() else del_mapa()
    escala = (ANCHO_GEMINI if GEMINI.exists() else ANCHO) * E / craneo.width
    craneo = craneo.resize((round(craneo.width * escala), round(craneo.height * escala)), Image.Resampling.LANCZOS)
    alfa = np.asarray(craneo)[..., 3]
    craneo.putalpha(Image.fromarray(np.where(alfa > 110, 255, 0).astype(np.uint8)))
    lado = LADO * E
    lienzo = Image.new("RGBA", (lado, lado))
    sombra = Image.new("RGBA", (lado, lado))
    dibujo = ImageDraw.Draw(sombra)
    ancho = craneo.width * 0.9
    pie = (lado + craneo.height) // 2 + 2
    dibujo.ellipse(((lado - ancho) / 2, pie - 9, (lado + ancho) / 2, pie + 3), fill=(20, 24, 40, 80))
    lienzo.alpha_composite(sombra)
    lienzo.alpha_composite(craneo, ((lado - craneo.width) // 2, (lado - craneo.height) // 2))
    HD.parent.mkdir(parents=True, exist_ok=True)
    NORMAL.parent.mkdir(parents=True, exist_ok=True)
    lienzo.save(HD)
    lienzo.resize((LADO, LADO), Image.Resampling.BOX).save(NORMAL)
    print(f"cráneo {craneo.width}×{craneo.height} → {HD.relative_to(RAIZ)} ({lado}×{lado})")
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        fondo = Image.new("RGBA", lienzo.size, (140, 170, 200, 255))
        fondo.alpha_composite(lienzo)
        fondo.resize((lado * 5, lado * 5), Image.Resampling.NEAREST).save(vista / "craneo_suelo.png")


if __name__ == "__main__":
    main()
