"""Fondos de combate en HD: el dibujo del autor a 4 píxeles reales por píxel del juego.

    python tests/herramientas/fondos_combate_hd_dd2.py [nombre ...]

A 240×160 (mapas_dd2.py) los fondos de combate se veían demasiado pixelados al lado de los dinos, que van en HD.
Entrada: los mismos dibujos que `mapas_dd2.COMBATES` (~/Pictures/.../Imagenes evolucion/Mapas <zona>/combate_<x>.png).
Salida: assets/sprites_hd/ui/combate_<x>.png, 960×640 (recorte 3:2 al centro y Lanczos, sin paleta corta).
PantallaCombate la carga con TexturaHD: mide lo mismo en el juego.
"""
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fondos_intro as fondos  # noqa: E402
from mapas_dd2 import COMBATES, ORIGEN  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / "assets" / "sprites_hd" / "ui"
TAMANO = (240, 160)


def main() -> None:
    SALIDA.mkdir(parents=True, exist_ok=True)
    nombres = [n for n in sys.argv[1:] if n in COMBATES] or list(COMBATES)
    for nombre in nombres:
        fuente = ORIGEN / COMBATES[nombre] / f"{nombre}.png"
        if not fuente.exists():
            print(f"falta {fuente}")
            continue
        imagen = Image.open(fuente).convert("RGB")
        grande = fondos.recortar(imagen, TAMANO).resize((TAMANO[0] * 4, TAMANO[1] * 4), Image.Resampling.LANCZOS)
        grande.save(SALIDA / f"{nombre}.png")
        print(f"{nombre}: {imagen.size} -> {grande.size}")


if __name__ == "__main__":
    main()
