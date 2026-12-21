"""Icono del juego: la cabeza de Lavasuchus con «DD2» debajo (dibujo de Gemini, 1024×1024, marco redondeado sobre
fondo blanco). Vuelve transparente el blanco de fuera del marco y escribe el icono de Windows y los de Android.

    python tests/herramientas/icono_dd2.py

Lee `Imagenes evolucion/iconos/icono_dd2_lavasuchus.png` y escribe assets/sprites/ui/icono.png (256),
assets/movil/icono_192.png y el icono adaptable (frente 432 con el dibujo en la zona segura, fondo 432 liso).
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path("C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion/iconos/icono_dd2_lavasuchus.png")
## Color del marco oscuro: el fondo del icono adaptable de Android.
FONDO_ANDROID = (24, 20, 26, 255)
## Lado del dibujo dentro del frente adaptable de 432 (la zona segura es el círculo de 264 de diámetro... el
## marco cuadrado se recorta un poco en las esquinas, como en todos los launchers).
LADO_FRENTE = 300


def recortado() -> Image.Image:
	img = Image.open(ORIGEN).convert("RGBA")
	pix = np.asarray(img).astype(int)
	claro = pix[..., :3].min(axis=2) > 225
	etiquetas, _ = ndimage.label(claro)
	h, w = claro.shape
	esquinas = {etiquetas[0, 0], etiquetas[0, w - 1], etiquetas[h - 1, 0], etiquetas[h - 1, w - 1]} - {0}
	fuera = np.isin(etiquetas, list(esquinas))
	fuera = ndimage.binary_dilation(fuera, iterations=2) & (pix[..., :3].min(axis=2) > 170)
	alfa = np.where(fuera, 0, 255).astype(np.uint8)
	img.putalpha(Image.fromarray(alfa))
	return img.crop(img.getbbox())


def main() -> None:
	icono = recortado()
	icono.resize((256, 256), Image.LANCZOS).save(RAIZ / "assets/sprites/ui/icono.png")
	icono.resize((192, 192), Image.LANCZOS).save(RAIZ / "assets/movil/icono_192.png")
	frente = Image.new("RGBA", (432, 432))
	pegar = (432 - LADO_FRENTE) // 2
	frente.alpha_composite(icono.resize((LADO_FRENTE, LADO_FRENTE), Image.LANCZOS), (pegar, pegar))
	frente.save(RAIZ / "assets/movil/icono_frente_432.png")
	Image.new("RGBA", (432, 432), FONDO_ANDROID).save(RAIZ / "assets/movil/icono_fondo_432.png")


if __name__ == "__main__":
	main()
