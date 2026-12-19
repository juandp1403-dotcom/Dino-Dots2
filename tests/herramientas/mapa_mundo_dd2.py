"""El dibujo del Mapa de la madre (MapaMundo): de `Imagenes evolucion/mapa_mundo/mundo_mapa.png` (Gemini, sobre
el boceto de las regiones; 1248×832) a `assets/sprites/ui/mapa_mundo.png` (240×160) y su HD ×4 (960×640).

    python tests/herramientas/mapa_mundo_dd2.py [--vista carpeta]

`--vista` guarda el dibujo con los lugares de `scripts/datos/mapa_mundo.gd` encima, para comprobar que cada uno
cae en su región.
"""
import re
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "mapa_mundo" / "mundo_mapa.png"
ANCHO, ALTO, ESCALA = 240, 160, 4


def main() -> None:
    dibujo = Image.open(ORIGEN).convert("RGB")
    hd = dibujo.resize((ANCHO * ESCALA, ALTO * ESCALA), Image.Resampling.LANCZOS)
    normal = dibujo.resize((ANCHO, ALTO), Image.Resampling.LANCZOS).filter(ImageFilter.UnsharpMask(1, 60, 2))
    for carpeta, imagen in (("sprites", normal), ("sprites_hd", hd)):
        ruta = RAIZ / "assets" / carpeta / "ui" / "mapa_mundo.png"
        imagen.save(ruta)
        print(ruta.relative_to(RAIZ), imagen.size)
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        datos = (RAIZ / "scripts" / "datos" / "mapa_mundo.gd").read_text(encoding="utf-8")
        marcas = hd.copy()
        d = ImageDraw.Draw(marcas)
        for nombre, tipo, x, y in re.findall(r'"nombre": "([^"]+)", "tipo": Tipo\.(\w+).*?"pos": Vector2i\((\d+), (\d+)\)', datos):
            x, y = int(x) * ESCALA, int(y) * ESCALA
            r = {"PUEBLO": 12, "RUTA": 7, "SANTUARIO": 9}[tipo]
            d.rectangle([x - r, y - r, x + r, y + r], outline=(255, 0, 0), width=3)
            d.text((x + r + 2, y - 6), nombre, fill=(255, 255, 0))
        marcas.save(vista / "mapa_mundo_lugares.png")


if __name__ == "__main__":
    main()
