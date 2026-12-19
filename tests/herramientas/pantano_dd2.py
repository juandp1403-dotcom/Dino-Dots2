"""Herramienta: la capa de los hongos luminosos del Pantano Relámpago.

    python tests/herramientas/pantano_dd2.py

`Mapas rios/pantano_relampago_hongos.png` (RGBA, a la medida del dibujo del mapa) tiene solo los hongos que
brillan del mapa iluminado: el juego la pone encima de `pantano_relampago_luz` y la hace latir. Sale a la medida
del mapa (480×320) y en HD (×4) en `assets/sprites{,_hd}/mapas/pantano_relampago_hongos.png`.
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Mapas rios" / "pantano_relampago_hongos.png"
NOMBRE = "pantano_relampago_hongos.png"


def main() -> None:
    capa = Image.open(ORIGEN).convert("RGBA")
    for carpeta, tam in (("sprites", (480, 320)), ("sprites_hd", (1920, 1280))):
        destino = RAIZ / "assets" / carpeta / "mapas" / NOMBRE
        capa.resize(tam, Image.LANCZOS).save(destino)
        print(f"{destino.relative_to(RAIZ)}: {tam[0]}×{tam[1]}")


if __name__ == "__main__":
    main()
