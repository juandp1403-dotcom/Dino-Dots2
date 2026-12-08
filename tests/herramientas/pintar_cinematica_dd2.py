"""Pinta el brillo del cráter de Tova y reduce la gente de Dino-dots 2 de la escena 5 de la cinemática inicial.
Los paisajes salen de las imágenes del autor con `fondos_intro.py`, y los objetos, los personajes de Dino-dots 1 y la
interfaz, de sus hojas con `recortar_hojas_intro.py`.

Uso (desde la raíz del proyecto):  python tests/herramientas/pintar_cinematica_dd2.py
Salida en assets/sprites/cinematica/: dd2_brillo_tova.png y dd2_gente_<nombre>.png
"""
import math
import sys
from pathlib import Path
import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / "assets/sprites/cinematica"
REFERENCIAS = RAIZ / "arte/referencias/personajes"
sys.path.insert(0, str(RAIZ / "herramientas"))
ALTO = 160


def hexa(c: str) -> tuple:
	c = c.lstrip("#")
	return tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))


def rampa(*colores: str) -> list:
	return [hexa(c) for c in colores]


# ------------------------------------------------------------------ paletas (guía, sección 4)
# Cada rampa va de la sombra más honda a la luz; las sombras tiran a morado y las luces a amarillo.
CIELO_ROJO = rampa("#160d12", "#3a1d22", "#5e2228", "#7a2a2a", "#a8402c", "#d8622e", "#f0943c")
CIELO_CENIZA = rampa("#2a2428", "#3e363a", "#554c4e", "#6e6669", "#8a8284", "#a89a90", "#c8a888")
CIELO_TORMENTA = rampa("#07060e", "#0e0c1a", "#161428", "#201c36", "#2c2644", "#3a3052")
CIELO_INVIERNO = rampa("#161a24", "#1f2532", "#2a3140", "#363e4e", "#454d5c", "#58606c")
ROCA_VOLCAN = rampa("#120a10", "#24161c", "#3a2428", "#553430", "#744638", "#966048")
ROCA_LEJOS = rampa("#2a1418", "#3e1c20", "#542428", "#6c2e2c", "#86403a")
ROCA_NEGRA = rampa("#08070c", "#121018", "#1c1a24", "#2a2632", "#3a3442", "#4e4656")
LAVA = rampa("#7a2a2a", "#c23a22", "#e2512b", "#ff8a3a", "#ffcf5a", "#fff2b0")
CENIZA = rampa("#2a2428", "#4a4246", "#6e6669", "#9a9496", "#c8c2c0")
TIERRA_GRIS = rampa("#1e1a1e", "#2e282a", "#423a38", "#585048", "#706656", "#8a7e68")
NIEVE_GRIS = rampa("#2a2e38", "#3e4450", "#5a606a", "#7c828a", "#a2a6aa", "#c6c8c8")
BOSQUE_OSCURO = rampa("#0e1810", "#162418", "#203222", "#2c4228", "#3c5630")
HUESO = rampa("#6a5a44", "#a08e6c", "#d0c09a", "#efe3c4")
MADERA = rampa("#2c1b10", "#4a2e18", "#6a4426", "#8a5e36", "#a87a4a")
PIEDRA = rampa("#2a2630", "#3e3a42", "#58525a", "#746c70", "#948a88", "#b4a89e")
AGUA_HUMO = rampa("#1a2a34", "#24404c", "#346070", "#4e8494", "#7ab0b8")


# ------------------------------------------------------------------ lienzo

class Lienzo:
	"""Imagen RGBA en numpy, con las piezas de pintar."""

	def __init__(self, ancho: int, alto: int = ALTO):
		self.a = np.zeros((alto, ancho, 4), np.uint8)
		self.w, self.h = ancho, alto

	def px(self, x: int, y: int, c: tuple, alfa: int = 255) -> None:
		if 0 <= x < self.w and 0 <= y < self.h:
			self.a[y, x] = (*c[:3], alfa)

	def hay(self, x: int, y: int) -> bool:
		return 0 <= x < self.w and 0 <= y < self.h and self.a[y, x, 3] > 0

	def color(self, x: int, y: int) -> tuple:
		return tuple(int(v) for v in self.a[y, x, :3])

	def rect(self, x0: int, y0: int, x1: int, y1: int, c: tuple) -> None:
		x0, y0, x1, y1 = max(0, x0), max(0, y0), min(self.w, x1), min(self.h, y1)
		if x1 > x0 and y1 > y0:
			self.a[y0:y1, x0:x1] = (*c[:3], 255)

	def imagen(self) -> Image.Image:
		return Image.fromarray(self.a, "RGBA")

	def poner(self, otra: "Lienzo", x: int, y: int) -> None:
		img = self.imagen()
		img.alpha_composite(otra.imagen(), (x, y))
		self.a = np.array(img)

	def guardar(self, nombre: str) -> Image.Image:
		img = self.imagen()
		img.save(SALIDA / ("dd2_%s.png" % nombre))
		return img


def tova_crater_brillo() -> Lienzo:
	"""El resplandor de la erupción en el cráter de Tova: se enciende encima de la capa."""
	l = Lienzo(60, 14)
	for x in range(60):
		for y in range(14):
			d = math.hypot((x - 30) / 30, (y - 14) / 14)
			if d < 1:
				l.px(x, y, LAVA[min(5, 1 + round((1 - d) * 4.5))])
	return l


def gente_dd2() -> dict:
	"""La gente de Dino-dots 2 para la escena 5, reducida de las hojas del autor (un color real por píxel)."""
	from referencias import reducida, recortada
	salida = {}
	for nombre in ["jugador", "jugadora", "pastor_de_mamuts", "cazadora_de_paso", "vecina_tejedora"]:
		ruta = REFERENCIAS / "tundra" / ("%s.png" % nombre)
		if not ruta.exists():
			print("falta", ruta)
			continue
		img = np.array(Image.open(ruta).convert("RGBA"))
		img[img[:, :, 3] < 128] = 0
		factor = 30 / img.shape[0]
		salida["gente_" + nombre] = recortada(reducida(img, factor))
	return salida


# ------------------------------------------------------------------ vista para revisar


def main() -> None:
	SALIDA.mkdir(parents=True, exist_ok=True)
	piezas = {"brillo_tova": tova_crater_brillo()}
	for nombre, l in piezas.items():
		l.guardar(nombre)
	for nombre, img in gente_dd2().items():
		img.save(SALIDA / ("dd2_%s.png" % nombre))
	print("Listo:", SALIDA)


if __name__ == "__main__":
	main()
