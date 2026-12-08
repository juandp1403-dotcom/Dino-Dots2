"""Pinta las piezas que se mueven en la cinemática inicial de Dino-dots 2 (`cinematica.md`): el refugio, los troncos,
la piedra, los peces, la hoguera y el brillo del cráter de Tova, y reduce la gente de Dino-dots 2 de la escena 5.
Los paisajes ya no se pintan aquí: salen de las imágenes del autor con `fondos_intro.py`.

Uso (desde la raíz del proyecto):  python tests/herramientas/pintar_cinematica_dd2.py
Salida en assets/sprites/cinematica/: dd2_<pieza>.png y dd2_gente_<nombre>.png
"""
import math
import random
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


def roca(l: Lienzo, cx: int, base: int, ancho: int, alto: int, colores: list, rng: random.Random, grietas: int = 2) -> None:
	"""Una roca con volumen: la silueta en el tono oscuro, encima los tonos más claros corridos hacia la luz,
	contorno del tono más hondo y un brillo de 1 px arriba a la izquierda."""
	puntos = []
	for i in range(14):
		ang = math.pi + i / 13 * math.pi
		r = 1 + rng.uniform(-0.12, 0.1)
		puntos.append((cx + math.cos(ang) * ancho / 2 * r, base + math.sin(ang) * alto * r))
	dentro = np.zeros((l.h, l.w), bool)
	from PIL import ImageDraw
	mascara = Image.new("L", (l.w, l.h), 0)
	ImageDraw.Draw(mascara).polygon(puntos + [(cx + ancho / 2, base), (cx - ancho / 2, base)], fill=1)
	dentro = np.array(mascara).astype(bool)
	ys, xs = np.nonzero(dentro)
	if len(xs) == 0:
		return
	for x, y in zip(xs, ys):
		# Distancia al centro de la luz (arriba a la izquierda): lo cercano, claro.
		dx, dy = (x - (cx - ancho * 0.22)) / (ancho * 0.6), (y - (base - alto * 0.78)) / (alto * 0.9)
		t = 1 - min(1, math.hypot(dx, dy))
		k = 1 + round(t * (len(colores) - 2.2))
		l.px(x, y, colores[max(1, min(len(colores) - 2, k))])
	for _ in range(grietas):   # grietas que bajan
		x, y = cx + rng.randint(-ancho // 4, ancho // 4), base - alto + rng.randint(2, max(3, alto // 2))
		for _k in range(rng.randint(3, max(4, alto // 2))):
			if dentro[min(l.h - 1, y), min(l.w - 1, x)]:
				l.px(x, y, colores[0])
			x += rng.choice([-1, 0, 1])
			y += 1
	for x, y in zip(xs, ys):   # contorno de 1 px, más claro en el lado de la luz
		borde = not all(0 <= x + a < l.w and 0 <= y + b < l.h and dentro[y + b, x + a] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)))
		if borde:
			luz = (x < cx and y < base - alto * 0.4)
			l.px(x, y, colores[2] if luz else colores[0])
	l.px(round(cx - ancho * 0.22), round(base - alto * 0.72), colores[-1])
	l.px(round(cx - ancho * 0.22) + 1, round(base - alto * 0.72), colores[-1])




def refugio() -> Lienzo:
	"""El refugio de piedra y troncos, completo. En el juego se descubre de abajo arriba (crece fila a fila)."""
	rng = random.Random(7)
	l = Lienzo(72, 52)
	for fila in range(5):   # cinco filas de piedras, cada una medio corrida
		y = 51 - fila * 7
		x = -3 if fila % 2 else 1
		while x < 64:
			w = rng.randint(8, 12)
			ancho_fila = 64 - fila * 3
			if 4 + fila * 1.5 <= x + w / 2 <= ancho_fila + 4 - fila * 1.5:
				roca(l, x + w // 2 + 4, y, w, 6, PIEDRA, rng, grietas=0)
			x += w
	for k in range(9):   # el tejado: troncos apoyados, en abanico
		x0 = 10 + k * 6
		for y in range(0, 18):
			x = round(x0 + (y - 9) * (k - 4) * 0.12)
			l.px(x, y, MADERA[3] if y % 5 else MADERA[1])
			l.px(x + 1, y, MADERA[2])
	for y in range(30, 52):   # la entrada, oscura
		for x in range(30, 42):
			if (x - 36) ** 2 / 36 + (y - 52) ** 2 / 400 < 1:
				l.px(x, y, ROCA_NEGRA[1])
	return l


def troncos() -> Lienzo:
	l = Lienzo(30, 10)
	for k, y in enumerate((6, 3, 0)):
		for x in range(1 + k, 29 - k):
			for j in range(4):
				l.px(x, y + j, MADERA[[1, 3, 2, 1][j]])
		l.px(1 + k, y + 1, MADERA[4]); l.px(1 + k, y + 2, HUESO[1])
	for x in (8, 20):   # cuerda que los ata
		for y in range(10):
			l.px(x, y, rampa("#c9a96b")[0] if y % 2 else rampa("#7d6238")[0])
	return l


def piedra_grande() -> Lienzo:
	l = Lienzo(16, 12)
	roca(l, 8, 11, 14, 10, PIEDRA, random.Random(3), grietas=1)
	return l


def pez() -> Lienzo:
	l = Lienzo(9, 5)
	for x, y, c in [(1, 2, 2), (2, 1, 3), (3, 1, 3), (4, 1, 3), (5, 1, 2), (2, 2, 4), (3, 2, 4), (4, 2, 3), (5, 2, 3), (6, 2, 2),
					(2, 3, 1), (3, 3, 2), (4, 3, 2), (5, 3, 1), (7, 1, 1), (7, 3, 1), (8, 0, 1), (8, 4, 1), (0, 2, 0)]:
		l.px(x, y, AGUA_HUMO[c])
	l.px(2, 2, (0x14, 0x18, 0x20))
	return l


def hoguera() -> Lienzo:
	l = Lienzo(18, 8)
	for k in range(5):
		roca(l, 2 + k * 3 + (1 if k == 2 else 0), 8, 5, 4 if k in (0, 4) else 3, PIEDRA, random.Random(k), grietas=0)
	for x in range(5, 13):
		l.px(x, 4 + (x % 2), MADERA[2])
	return l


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
	piezas = {"refugio": refugio(), "troncos": troncos(), "piedra": piedra_grande(), "pez": pez(),
			  "hoguera": hoguera(), "brillo_tova": tova_crater_brillo()}
	for nombre, l in piezas.items():
		l.guardar(nombre)
	for nombre, img in gente_dd2().items():
		img.save(SALIDA / ("dd2_%s.png" % nombre))
	print("Listo:", SALIDA)


if __name__ == "__main__":
	main()
