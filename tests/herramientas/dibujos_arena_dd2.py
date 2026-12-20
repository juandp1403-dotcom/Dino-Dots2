"""Los dibujos de la Abuela Arena (historia.md, capítulo 4, escena 2): el volcán, el muchacho con sus dinos y
Sekita con sus dos bestias, en surcos sobre la arena (dibujo de Gemini, 2026-12-19).

    python tests/herramientas/dibujos_arena_dd2.py

Lee «objetos cinematica/dibujos_arena.png» y escribe assets/sprites/cinematica/dd2_dibujos_arena.png (240×160)
y assets/sprites_hd/cinematica/dd2_dibujos_arena.png (960×640); además dd2_dibujos_arena_lisa.png, la misma arena con
los surcos borrados (se rellenan con la arena de alrededor y su grano), sobre la que se trazan los dibujos.
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "objetos cinematica" / "dibujos_arena.png"


def _caja(x: np.ndarray, r: int, eje: int) -> np.ndarray:
    pad = [(r + 1, r) if i == eje else (0, 0) for i in range(x.ndim)]
    x = np.pad(x, pad, mode="edge")
    suma = np.cumsum(x, eje)
    n = x.shape[eje]
    return (np.take(suma, range(2 * r + 1, n), eje) - np.take(suma, range(0, n - 2 * r - 1), eje)) / (2 * r + 1)


def _desenfocar(x: np.ndarray, r: int) -> np.ndarray:
    for _ in range(3):
        x = _caja(_caja(x, r, 0), r, 1)
    return x


def arena_lisa(imagen: Image.Image) -> Image.Image:
    """Borra los surcos: lo que es bastante más oscuro que la arena de alrededor se rellena con el color
    promedio de la arena limpia cercana más el grano de otra arena limpia."""
    a = np.asarray(imagen).astype(float)
    luz = a.mean(2)
    alrededor = _desenfocar(luz, 18)
    surco = Image.fromarray(((luz < alrededor - 22) * 255).astype(np.uint8))
    surco = np.asarray(surco.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.MaxFilter(5))) > 0
    limpia = (~surco).astype(float)
    peso = _desenfocar(limpia, 15)
    color = np.stack([_desenfocar(a[..., c] * limpia, 15) for c in range(3)], 2) / np.maximum(peso, 1e-3)[..., None]
    grano = a - np.stack([_desenfocar(a[..., c], 1) for c in range(3)], 2)
    relleno = np.zeros_like(a)
    puesto = np.zeros(surco.shape, bool)
    for dy in (0, 60, -60, 120):
        ok = ~np.roll(surco, dy, 0) & ~puesto
        relleno[ok] = np.roll(grano, dy, 0)[ok]
        puesto |= ok
    lisa = np.where(surco[..., None], np.clip(color + relleno, 0, 255), a)
    return Image.fromarray(lisa.astype(np.uint8))


def main() -> None:
    dibujo = Image.open(ORIGEN).convert("RGB")
    for carpeta, tamano in (("sprites", (240, 160)), ("sprites_hd", (960, 640))):
        ruta = RAIZ / "assets" / carpeta / "cinematica" / "dd2_dibujos_arena.png"
        dibujo.resize(tamano, Image.Resampling.LANCZOS).save(ruta)
        print(ruta.relative_to(RAIZ))
    lisa = arena_lisa(dibujo.resize((960, 640), Image.Resampling.LANCZOS))
    for carpeta, tamano in (("sprites", (240, 160)), ("sprites_hd", (960, 640))):
        ruta = RAIZ / "assets" / carpeta / "cinematica" / "dd2_dibujos_arena_lisa.png"
        lisa.resize(tamano, Image.Resampling.LANCZOS).save(ruta)
        print(ruta.relative_to(RAIZ))


if __name__ == "__main__":
    main()
