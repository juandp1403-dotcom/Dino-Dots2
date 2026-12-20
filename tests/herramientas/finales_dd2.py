"""Las pantallas finales (historia.md, capítulo 6, escenas 4a y 4b) al tamaño del juego.

    python tests/herramientas/finales_dd2.py

Entrada: ~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Finales/final_<tundra|cima>_<chico|chica>.png (3:2).
Salida, como los fondos de la intro (`fondos_intro.py`, `cinematica_hd_dd2.py`):
- `assets/sprites/cinematica/final_<...>.png`: 240×160, la media de cada bloque y una paleta corta.
- `assets/sprites_hd/cinematica/final_<...>.png`: 960×640 con Lanczos, sin paleta corta.
"""

import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fondos_intro as fondos  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Finales"
NORMAL = RAIZ / "assets" / "sprites" / "cinematica"
HD = RAIZ / "assets" / "sprites_hd" / "cinematica"
TAMANO = (240, 160)
COLORES = 64
NOMBRES = ["final_tundra_chico", "final_tundra_chica", "final_cima_chico", "final_cima_chica"]


def main() -> None:
    HD.mkdir(parents=True, exist_ok=True)
    for nombre in NOMBRES:
        fuente = ORIGEN / f"{nombre}.png"
        if not fuente.exists():
            print(f"falta {fuente.name}")
            continue
        imagen = Image.open(fuente).convert("RGB")
        fondos.reducir(imagen, TAMANO, COLORES).save(NORMAL / f"{nombre}.png")
        grande = (TAMANO[0] * 4, TAMANO[1] * 4)
        fondos.recortar(imagen, TAMANO).resize(grande, Image.Resampling.LANCZOS).save(HD / f"{nombre}.png")
        print(f"{nombre}: listo")


if __name__ == "__main__":
    main()
