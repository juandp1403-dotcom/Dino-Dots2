"""Fondos de los 5 corrales de Rufina (uno por región), para la pantalla del corral (PantallaCorral).

    python tests/herramientas/corrales_dd2.py [--vista carpeta]

Cada fondo se recorta a la medida del corral en pantalla (ANCHO×ALTO píxeles del juego, proporción 5:3) y
se guarda en HD (×4, `assets/sprites_hd/ui/corral_<region>.png`) y en pequeño (`assets/sprites/ui/`).
Por región se usa la primera imagen que exista de su lista:
1. `~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Corrales/corral_<region>.png`, el fondo propio del corral
   (prompts en `prompts_gemini_corrales.md`);
2. el fondo de combate de la región (imagen del autor);
3. provisional: un fondo de combate de Dino-dots 1 que se le parezca.
"""
import sys
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
IMAGENES = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion"
UI = RAIZ / "assets" / "sprites" / "ui"
UI_HD = RAIZ / "assets" / "sprites_hd" / "ui"
ANCHO, ALTO = 170, 102
ESCALA = 4
## De dónde se recorta: 0 = arriba, 1 = abajo (se deja ver el cielo y el horizonte, no las plataformas).
ALTURA_RECORTE = 0.3

FUENTES: dict[str, list[Path]] = {
    "tundra": [IMAGENES / "Corrales" / "corral_tundra.png", IMAGENES / "Mapas tundra" / "combate_tundra.png"],
    "bosque": [IMAGENES / "Corrales" / "corral_bosque.png", IMAGENES / "Mapas bosque" / "combate_bosque.png"],
    "rios": [IMAGENES / "Corrales" / "corral_rios.png", IMAGENES / "Mapas rios" / "combate_rio.png"],
    "desierto": [IMAGENES / "Corrales" / "corral_desierto.png", UI / "combate_nivel_2_tesos.png"],
    "volcan": [IMAGENES / "Corrales" / "corral_volcan.png", UI / "combate_nivel_5_cima.png"],
}


def recortar(imagen: Image.Image, ancho: int, alto: int) -> Image.Image:
    """Llena ancho×alto sin deformar: escala por el lado justo y recorta el sobrante."""
    factor = max(ancho / imagen.width, alto / imagen.height)
    nueva = (round(imagen.width * factor), round(imagen.height * factor))
    filtro = Image.NEAREST if factor >= 1 and factor == int(factor) else Image.LANCZOS
    escalada = imagen.resize(nueva, filtro)
    x = (nueva[0] - ancho) // 2
    y = round((nueva[1] - alto) * ALTURA_RECORTE)
    return escalada.crop((x, y, x + ancho, y + alto))


def main() -> None:
    vista = None
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
    UI_HD.mkdir(parents=True, exist_ok=True)
    hechos = []
    for region, fuentes in FUENTES.items():
        fuente = next((f for f in fuentes if f.exists()), None)
        if fuente is None:
            print(f"{region}: sin imagen")
            continue
        imagen = Image.open(fuente).convert("RGB")
        hd = recortar(imagen, ANCHO * ESCALA, ALTO * ESCALA)
        hd.save(UI_HD / f"corral_{region}.png")
        hd.resize((ANCHO, ALTO), Image.LANCZOS).save(UI / f"corral_{region}.png")
        provisional = "" if fuente.parent.name in ("Corrales", "Mapas tundra", "Mapas bosque", "Mapas rios") else "  (provisional)"
        print(f"{region}: {fuente.name}{provisional}")
        hechos.append(hd)
    if vista and hechos:
        mosaico = Image.new("RGB", (ANCHO * ESCALA, ALTO * ESCALA * len(hechos)))
        for i, hd in enumerate(hechos):
            mosaico.paste(hd, (0, i * ALTO * ESCALA))
        mosaico.resize((mosaico.width // 2, mosaico.height // 2)).save(vista / "corrales.png")


if __name__ == "__main__":
    main()
