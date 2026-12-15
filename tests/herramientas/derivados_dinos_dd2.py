"""Rehace lo que sale del sprite de un dino cuando su dibujo cambia (rediseños del autor o de Gemini).

    python tests/herramientas/derivados_dinos_dd2.py <id> [<id> ...]

1. `assets/sprites/dinos/<id>.png` (240×160, tamaño lógico) a partir de `assets/sprites_hd/dinos/<id>.png`
   (dinos_hd_dd2.py): un cuarto de su tamaño, sin medios tonos en el borde.
2. Lo que sale de ese sprite, sin volver a pintar lo demás:
   - ui/icono.png                          (pintar_icono.py: t_rey)
"""

import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
SPRITES = RAIZ / "assets" / "sprites"
HD = RAIZ / "assets" / "sprites_hd" / "dinos"


def logico(id_dino: str) -> Image.Image:
	hd = Image.open(HD / (id_dino + ".png")).convert("RGBA")
	a = np.asarray(hd).astype(float)
	alfa = a[..., 3:4] / 255.0
	pre = np.concatenate([a[..., :3] * alfa, a[..., 3:4]], axis=-1)
	h, w = hd.height // 4, hd.width // 4
	bloques = pre[: h * 4, : w * 4].reshape(h, 4, w, 4, 4).mean(axis=(1, 3))
	op = bloques[..., 3:4]
	rgb = np.where(op > 0, bloques[..., :3] / np.maximum(op, 1e-6) * 255.0, 0)
	salida = np.concatenate([np.clip(rgb, 0, 255), np.where(op > 110, 255, 0)], axis=-1).astype(np.uint8)
	img = Image.fromarray(salida, "RGBA")
	return img.crop(img.getbbox())


def main(ids: list[str]) -> None:
	for id_dino in ids:
		img = logico(id_dino)
		img.save(SPRITES / "dinos" / (id_dino + ".png"))
		print(f"dinos/{id_dino}.png {img.width}×{img.height}")
		if id_dino == "t_rey":
			subprocess.run([sys.executable, str(Path(__file__).parent / "pintar_icono.py")], check=True, cwd=RAIZ)
			print("  ui/icono.png")


if __name__ == "__main__":
	main(sys.argv[1:])
