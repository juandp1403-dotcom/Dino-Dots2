"""Dibuja las piezas de las animaciones de ataque (scripts/combate/animacion_ataque.gd).

Uso (desde la raíz del proyecto):  python tests/herramientas/pintar_ataques.py [--dd2]
(--dd2: solo las piezas nuevas de Dino-dots 2, sin volver a pintar las de la primera parte)
Salida: assets/sprites/ui/ataques/<pieza>.png. Las que tienen varios cuadros van en fila:
el número de cuadros está en AnimacionAtaque.CUADROS.
"""
import math
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

SALIDA = Path(__file__).resolve().parents[2] / "assets/sprites/ui/ataques"
G = 8   # las formas se dibujan 8 veces más grandes y se reducen a píxeles exactos

ACERO = ("#22303E", "#7C98AC", "#B4CCDA", "#F0FAFF")
MARFIL = ("#4A3420", "#C8AC7C", "#EAD8AE", "#FFF8E4")
AGUA = ("#163E7C", "#2E7CC8", "#62B8EE", "#E4FAFF")
FUEGO = ("#8C1C12", "#E04A1C", "#FF9C2A", "#FFF09C")
LAVA = ("#5A100C", "#C42C14", "#FF7A1E", "#FFE070")
ALMA = ("#3A1C6E", "#7844C8", "#B488F4", "#F6ECFF")
PELO = ("#0E0C10", "#2E2B31", "#4B4740", "#6C665A")
TRONCO = ("#2E1A10", "#6A4228", "#925E3A", "#BE8A5A")
PULPO = ("#24123E", "#5A2C96", "#8450C4", "#C49CF0")
PLACA = ("#7A2410", "#D8581C", "#F88E2C", "#FFD06A")
OTONO = ("#6A2410", "#C85418", "#F09030", "#FFD878")
HOJA = ("#163E22", "#2E8234", "#62B844", "#D0F484")
TINTA = ("#08040E", "#1C1030", "#3A2260", "#6E4CA8")
BLANCO = ("#6A6488", "#D8D4F0", "#FFFFFF", "#FFFFFF")
# Dino-dots 2 (Hito 4): los tipos nuevos (colores de tipos.md).
HIELO = ("#1E4A6E", "#5EA8D8", "#A8E0F4", "#F4FEFF")
RAYO = ("#6A4A08", "#E8B818", "#FFE860", "#FFFFE0")
VIENTO = ("#4A5680", "#A8B8E8", "#D8E4FF", "#FFFFFF")
DRAGON = ("#1E0E48", "#5A3FA0", "#9070E0", "#E0D0FF")
VENENO = ("#2A0E3A", "#7A2C9A", "#B85CD0", "#F0B8FF")
ORO = ("#5A3A08", "#C08A18", "#F0C840", "#FFF4B0")
LODO = ("#2E2010", "#6A5030", "#9A7848", "#C8A878")
PIEDRA = ("#3A3428", "#7C7260", "#ABA08A", "#DCD4C0")
OBSIDIANA = ("#0C0A12", "#2C2838", "#4E4860", "#8A82A8")
PIEL = ("#4A2414", "#9A5A34", "#C8885A", "#ECC090")


def rgb(c):
	return tuple(int(c[i:i + 2], 16) for i in (1, 3, 5))


def mascara(w, h, dibujar):
	img = Image.new("L", (w * G, h * G))
	d = ImageDraw.Draw(img)
	dibujar(d)
	return np.array(img.resize((w, h), Image.BOX)) > 120


def movida(m, dx, dy):
	s = np.zeros_like(m)
	h, w = m.shape
	s[max(0, dy):min(h, h + dy), max(0, dx):min(w, w + dx)] = m[max(0, -dy):min(h, h - dy), max(0, -dx):min(w, w - dx)]
	return s


def sombreada(m, tonos, brillo=1):
	"""Contorno oscuro, sombra abajo a la derecha y luz arriba a la izquierda."""
	dentro = m & movida(m, 1, 0) & movida(m, -1, 0) & movida(m, 0, 1) & movida(m, 0, -1)
	luz = dentro & ~movida(dentro, 1, 1)
	sombra = dentro & ~movida(dentro, -1, -1)
	img = np.zeros(m.shape + (4,), np.uint8)
	for zona, tono in ((m, 0), (dentro, 2), (sombra, 1)) + (((luz, 3),) if brillo else ()):
		img[zona] = rgb(tonos[tono]) + (255,)
	return img


def ovalo(d, x, y, rx, ry, relleno=255):
	d.ellipse([(x - rx) * G, (y - ry) * G, (x + rx) * G, (y + ry) * G], fill=relleno)


def poli(d, puntos, relleno=255):
	d.polygon([(x * G, y * G) for x, y in puntos], fill=relleno)


def guardar(nombre, *cuadros):
	img = np.concatenate(cuadros, 1)
	Image.fromarray(img).save(SALIDA / (nombre + ".png"))
	print("%-16s %d×%d  %d cuadro(s)" % (nombre, cuadros[0].shape[1], cuadros[0].shape[0], len(cuadros)))


def curva(puntos, ancho):
	"""Cinta que sigue los puntos, con el ancho que da la función (0 a 1)."""
	izq, der = [], []
	for i, (x, y) in enumerate(puntos):
		a, b = puntos[max(0, i - 1)], puntos[min(len(puntos) - 1, i + 1)]
		l = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
		nx, ny, r = -(b[1] - a[1]) / l, (b[0] - a[0]) / l, ancho(i / (len(puntos) - 1))
		izq.append((x + nx * r, y + ny * r))
		der.append((x - nx * r, y - ny * r))
	return izq + der[::-1]


def tajo(tonos, parte):
	"""Corte en diagonal que se va abriendo (parte de 0 a 1)."""
	n = 24
	pts = [(33 - 29 * t - 4 * math.sin(t * math.pi), 3 + 29 * t - 4 * math.sin(t * math.pi)) for t in (i / n * parte for i in range(n + 1))]
	return sombreada(mascara(36, 36, lambda d: poli(d, curva(pts, lambda t: 2.9 * math.sin(math.pi * min(0.96, 0.04 + t * 0.92)) + 0.5))), tonos)


def barrido(tonos, parte):
	"""Media luna que barre de arriba abajo."""
	n = 30
	pts = [(8 + 36 * math.cos(a), 30 + 27 * math.sin(a)) for a in (-1.25 + 2.5 * parte * i / n for i in range(n + 1))]
	return sombreada(mascara(50, 60, lambda d: poli(d, curva(pts, lambda t: 0.6 + 6.5 * t * (1 if t < 0.85 else (1 - t) / 0.15)))), tonos)


def mandibula(tonos):
	def d_(d):
		ovalo(d, 24, 3, 23, 8)
		for i in range(5):
			x = 6 + i * 9
			largo = 18 - abs(i - 2) * 2.4
			poli(d, [(x - 4.6, 7), (x + 4.6, 7), (x + 0.6, 7 + largo), (x - 0.6, 7 + largo)])
	m = mascara(48, 26, d_)
	img = sombreada(m, MARFIL)
	encia = mascara(48, 26, lambda d: ovalo(d, 24, 1, 22, 8)) & m
	img[encia] = sombreada(encia, tonos)[encia]
	return img


def mandibula_oso():
	"""Media boca del oso: colmillos enormes delante y muelas que trituran."""
	def dientes(d):
		for x, ancho, largo in ((6, 3.5, 7), (15, 5, 17), (26, 3, 6), (34, 3, 6), (45, 5, 17), (54, 3.5, 7)):
			poli(d, [(x - ancho, 15), (x + ancho, 15), (x + 0.7, 16 + largo), (x - 0.7, 16 + largo)])
	m = mascara(60, 35, dientes)
	img = sombreada(m, MARFIL)
	labio = mascara(60, 35, lambda d: (ovalo(d, 30, 10, 29, 9.5), [poli(d, [(x - 3, 15), (x + 3, 15), (x + 1, 21)]) for x in (3.5, 22, 30, 38, 56.5)]))
	img[labio] = sombreada(labio, PELO)[labio]
	encia = mascara(60, 35, lambda d: ovalo(d, 30, 15, 22, 3.4))
	img[encia] = sombreada(encia, ("#4A1018", "#A83444", "#D05C68", "#F0949C"))[encia]
	return img


def femur(roto):
	"""Hueso grande; roto, solo su mitad izquierda, astillada."""
	def d_(d):
		poli(d, [(7, 6), (43, 6), (43, 13), (7, 13)])
		for x in (6, 44):
			for y in (5, 13.5):
				ovalo(d, x, y, 5, 4.6)
		if roto:
			poli(d, [(24, 0), (50, 0), (50, 19), (22, 19), (26, 15), (20, 12), (27, 9), (21, 6)], 0)
	return sombreada(mascara(50, 19, d_), ("#5A6470", "#A8B4C0", "#DCE6EC", "#FFFFFF"))


def colmillos():
	"""Los dos colmillos del mamut: salen de la cabeza (izquierda), bajan y se curvan hacia arriba."""
	img = np.zeros((46, 64, 4), np.uint8)
	for dx, dy, tonos in ((9, -5, ("#3A2818", "#8C7450", "#B89C6C", "#DCC490")), (0, 0, MARFIL)):
		pts = []
		for i in range(31):
			t = i / 30
			p = [(3, 12), (8, 46), (50, 50), (51, 8)]
			c = ((1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3)
			pts.append((sum(a * q[0] for a, q in zip(c, p)) + dx, sum(a * q[1] for a, q in zip(c, p)) + dy))
		m = mascara(64, 46, lambda d: poli(d, curva(pts, lambda t: 4.9 * (1 - t) ** 0.6 + 0.4)))
		img[m] = sombreada(m, tonos)[m]
	return img


def mancha(k):
	"""Tinta pegada al rival, que chorrea."""
	def d_(d):
		for x, y, r in ((28, 20, 13), (15, 16, 7), (42, 17, 8), (21, 29, 8), (37, 28, 8), (8, 8, 3), (50, 7, 3.4), (30, 4, 3)):
			ovalo(d, x, y, r, r * 0.9)
		for x, largo in ((16, 8), (23, 13), (31, 10), (39, 15)):
			poli(d, [(x - 2, 26), (x + 2, 26), (x + 1.4, 34 + largo * k * 0.5), (x - 1.4, 34 + largo * k * 0.5)])
			ovalo(d, x, 34 + largo * k * 0.5, 2.3, 2.6)
	return sombreada(mascara(56, 50, d_), TINTA)


def llama(tonos, s, k=0):
	def d_(d):
		ovalo(d, s / 2, s * 0.66, s * 0.36, s * 0.3)
		poli(d, [(s * 0.14, s * 0.62), (s * (0.5 + 0.1 * k), 0.5), (s * 0.86, s * 0.62)])
		poli(d, [(s * 0.1, s * 0.3), (s * 0.14, s * 0.66), (s * 0.4, s * 0.5)])
	m = mascara(s, s, d_)
	img = sombreada(m, tonos, 0)
	nucleo = mascara(s, s, lambda d: ovalo(d, s / 2, s * 0.72, s * 0.17, s * 0.17))
	img[nucleo & m] = rgb(tonos[3]) + (255,)
	return img


def alma(k):
	img = llama(ALMA, 17, k)
	for x in (6, 10):
		img[10:13, x] = rgb(ALMA[0]) + (255,)
	img[14, 8] = rgb(ALMA[0]) + (255,)
	return img


def explosion(tonos, t):
	s = 56
	rng = np.random.default_rng(4)
	angulos = [(i + rng.uniform(-0.3, 0.3)) / 13 * 2 * math.pi for i in range(13)]
	largos = rng.uniform(0.75, 1.15, 13)
	r = 8 + 17 * min(1, t * 1.5)

	def nube(radio, escala):
		return mascara(s, s, lambda d: [ovalo(d, s / 2 + math.cos(a) * radio * l, s / 2 + math.sin(a) * radio * l, escala * l, escala * l) for a, l in zip(angulos, largos)] + [ovalo(d, s / 2, s / 2, radio, radio)])
	fuera = nube(r * 0.75, 4 + r * 0.22)
	img = sombreada(fuera, tonos, 0)
	if t < 0.75:
		img[nube(r * 0.5, 2 + r * 0.2) & fuera] = rgb(tonos[3]) + (255,)
	if t > 0.45:   # se abre por dentro
		img[nube(r * (t - 0.4) * 1.15, r * 0.2)] = 0
	return img


def aro(tonos, r):
	s = 64
	m = mascara(s, s, lambda d: (ovalo(d, s / 2, s / 2, r, r), ovalo(d, s / 2, s / 2, r - 3.6, r - 3.6, 0)))
	return sombreada(m, tonos, 0)


def columna(tonos, alto, k):
	w, h = 40, 84

	def d_(d):
		y0 = h - alto
		pts = [(20 - 10 - 0.9 * math.sin(y * 0.22 + k) - (y / h) ** 4 * 4, y) for y in range(int(y0) + 5, h + 1)]
		poli(d, pts + [(40 - x, y) for x, y in pts[::-1]])
		for i, (dx, r) in enumerate(((-11, 5.5), (-4, 7), (5, 7), (12, 5))):
			ovalo(d, 20 + dx, y0 + 7 + 2 * math.sin(k * 2 + i * 2), r, r - 1)
	m = mascara(w, h, d_)
	img = sombreada(m, tonos)
	for x in (14, 19, 25):   # chorros claros que suben
		for y in range(h):
			if m[y, x] and (y + x * 5 + int(k * 5)) % 13 < 7 and img[y, x, 3] and tuple(img[y, x, :3]) == rgb(tonos[2]):
				img[y, x] = rgb(tonos[3]) + (255,)
	return img


def ola(k):
	w, h = 92, 78

	def d_(d):
		poli(d, [(0, h), (4, 52), (16, 30), (34, 13), (54, 5), (72, 8), (84, 20), (87, 33), (78, 27), (68, 26), (62, 34), (62, 48), (70, 62), (84, h)])
		for i, (x, y) in enumerate(((54, 6), (66, 7), (77, 13), (85, 23), (86, 33), (78, 29))):
			ovalo(d, x, y + math.sin(k + i), 4.6, 4.2)
	m = mascara(w, h, d_)
	img = sombreada(m, AGUA)
	espuma = mascara(w, h, lambda d: [ovalo(d, x, y + math.sin(k + i), 4, 3.4) for i, (x, y) in enumerate(((54, 6), (66, 7), (77, 13), (85, 23), (86, 33), (78, 29)))]) & m
	img[espuma] = rgb(AGUA[3]) + (255,)
	for j in range(4):   # líneas de agua que suben por la espalda de la ola
		for i in range(60):
			t = i / 60
			x, y = int(10 + j * 12 + t * 34), int(h - 4 - t * (58 - j * 7) + 3 * math.sin(t * 5 + k))
			if 0 <= x < w and 0 <= y < h and m[y, x] and (i + int(k * 4)) % 12 < 8:
				img[y, x] = rgb(AGUA[3] if j % 2 else AGUA[1]) + (255,)
	return img


def cuchilla():
	m = mascara(52, 46, lambda d: poli(d, [(3, 2), (49, 2), (49, 22), (3, 44)]))
	img = sombreada(m, ACERO)
	for x in range(5, 48):   # el filo
		y = int(44 - (x - 3) * 22 / 46)
		for k in range(2, 6):
			if m[y - k, x]:
				img[y - k, x] = rgb(ACERO[3]) + (255,)
	img[6:9, 8:44] = rgb(ACERO[1]) + (255,)
	return img


def sable():
	pts = [(6 + 13 * math.sin(t * 1.5), 2 + 46 * t) for t in (i / 20 for i in range(21))]
	return sombreada(mascara(24, 50, lambda d: poli(d, curva(pts, lambda t: 5.2 * (1 - t) ** 0.7 + 0.5))), MARFIL)


def placa():
	return sombreada(mascara(17, 19, lambda d: poli(d, [(8.5, 0.5), (16, 9), (12.5, 18.5), (4.5, 18.5), (1, 9)])), PLACA)


def hueso():
	def d_(d):
		poli(d, [(4, 3.6), (14, 3.6), (14, 6.4), (4, 6.4)])
		for x in (3.2, 14.8):
			for y in (3, 7):
				ovalo(d, x, y, 2.7, 2.5)
	return sombreada(mascara(18, 10, d_), MARFIL)


def zarpa():
	"""El brazo del oso, que llega desde la izquierda: pelo revuelto, cuatro dedos y sus garras."""
	dedos = ((38, 10, -5), (42, 18, -1), (42, 26, 4), (37, 33, 8))

	def brazo(d):
		ovalo(d, 8, 22, 16, 11)
		ovalo(d, 25, 21.5, 14, 14)
		for i in range(7):   # mechones
			x = 1 + i * 4
			y = 11.5 - 2 * math.sin(i * 0.7)
			poli(d, [(x - 2, y + 4), (x - 3, y - 2), (x + 4, y + 4)])
			poli(d, [(x - 2, 40 - y), (x - 3, 46 - y), (x + 4, 40 - y)])
	img = np.zeros((44, 58, 4), np.uint8)
	for x, y, cae in dedos:   # garras curvas
		m = mascara(58, 44, lambda d: poli(d, [(x, y - 3.4), (x + 8, y - 2.6 + cae * 0.2), (x + 14, y + 3 + cae * 0.5), (x + 6, y + 2.6), (x, y + 3)]))
		img[m] = sombreada(m, MARFIL)[m]
	for x, y, _ in dedos:
		m = mascara(58, 44, lambda d: ovalo(d, x - 2, y, 7, 4.8))
		img[m] = sombreada(m, PELO)[m]
	m = mascara(58, 44, brazo)
	img[m] = sombreada(m, PELO)[m]
	azar = np.random.default_rng(4)
	for _ in range(34):   # pelo
		x, y = int(azar.integers(3, 34)), int(azar.integers(11, 33))
		if m[y, x] and m[y + 1, x + 2]:
			tono = rgb(PELO[int(azar.choice((1, 1, 3)))]) + (255,)
			img[y, x:x + 2] = tono
			img[y + 1, x + 2] = tono
	return img


def lazo():
	"""Tentáculo que rodea: la mitad de atrás no se ve."""
	pts = [(32 + 29 * math.cos(a), 5 + 9 * math.sin(a)) for a in (math.pi * i / 24 for i in range(25))]
	img = sombreada(mascara(64, 20, lambda d: poli(d, curva(pts, lambda t: 3.7))), PULPO)
	return ventosas(img, pts[3:-2:4], 0)


def ventosas(img, puntos, dx):
	for x, y in puntos:
		x, y = int(x + dx), int(y)
		if img[y, x, 3]:
			img[y:y + 2, x:x + 2][img[y:y + 2, x:x + 2, 3] > 0] = rgb(PULPO[3]) + (255,)
	return img


def tentaculo(k):
	pts = [(13 + (3 + 5 * t) * math.sin(t * 4.2 + k), 55 - 52 * t) for t in (i / 24 for i in range(25))]
	return ventosas(sombreada(mascara(26, 56, lambda d: poli(d, curva(pts, lambda t: 5.2 * (1 - t) + 1.4))), PULPO), pts[2:-6:4], 0)


def trompa():
	pts = [(2 + 40 * t, 24 - 17 * math.sin(t * 2.5)) for t in (i / 24 for i in range(25))]
	img = sombreada(mascara(50, 34, lambda d: (poli(d, curva(pts, lambda t: 7.5 - 3.2 * t)), ovalo(d, 42, 14.5, 5.5, 5.5))), TRONCO)
	for x, y in pts[3:-3:3]:
		for k in range(-3, 3):
			if img[int(y) + k, int(x), 3] and tuple(img[int(y) + k, int(x), :3]) != rgb(TRONCO[0]):
				img[int(y) + k, int(x)] = rgb(TRONCO[1]) + (255,)
	return img


def burbuja(s):
	m = mascara(s, s, lambda d: ovalo(d, s / 2, s / 2, s / 2 - 0.6, s / 2 - 0.6))
	img = sombreada(m, AGUA)
	img[int(s * 0.25):int(s * 0.25) + max(1, s // 7), int(s * 0.28):int(s * 0.28) + max(2, s // 5)] = (255, 255, 255, 255)
	return img


def polvo(t):
	return sombreada(mascara(18, 14, lambda d: [ovalo(d, x, y, r * (1 - t * 0.5), r * (1 - t * 0.5)) for x, y, r in ((5, 9, 4.2), (10, 6, 5), (14, 10, 3.6))]), ("#6E5238", "#B08C62", "#D4B48A", "#F0DCBA"))


def brillo(r):
	m = mascara(13, 13, lambda d: (poli(d, [(6.5, 6.5 - r), (7.9, 5.1), (6.5 + r, 6.5), (7.9, 7.9), (6.5, 6.5 + r), (5.1, 7.9), (6.5 - r, 6.5), (5.1, 5.1)])))
	img = np.zeros((13, 13, 4), np.uint8)
	img[m] = rgb("#FFF4A0") + (255,)
	img[5:8, 5:8][m[5:8, 5:8]] = 255
	return img


def rayo():
	"""Rayo de sol: franjas con transparencia."""
	img = np.zeros((86, 30, 4), np.uint8)
	for y in range(86):
		a, b = 11 - y * 8 / 86, 17 + y * 11 / 86
		for x in range(30):
			if a <= x <= b:
				img[y, x] = rgb("#FFF6B0") + (150 if a + 3 <= x <= b - 3 else 80,)
	return img


def aurora(k):
	"""Cortina de luces del norte."""
	w, h = 240, 62
	img = np.zeros((h, w, 4), np.uint8)
	tonos = [rgb(c) for c in ("#6CF0B4", "#48D8C0", "#58A8E8", "#9478E8", "#D070D0")]
	for x in range(w):
		base = 40 + 9 * math.sin(x * 0.045 + k) + 5 * math.sin(x * 0.11 - k * 1.4)
		largo = 30 + 8 * math.sin(x * 0.21 + k * 2)
		for y in range(h):
			t = (base - y) / largo
			if 0 <= t < 1:
				img[y, x] = tonos[int(t * 5)] + (int((1 - t) * 5 + 1) * 34 if (x // 3 + int(k * 2)) % 4 else int((1 - t) * 5 + 1) * 22,)
	return img


def meneo():
	"""Raya de movimiento."""
	m = mascara(8, 26, lambda d: (ovalo(d, -5, 13, 12, 13), ovalo(d, -7, 13, 12, 13, 0)))
	img = np.zeros((26, 8, 4), np.uint8)
	img[m] = 255
	return img


def mira():
	def d_(d):
		ovalo(d, 20, 20, 16, 16)
		ovalo(d, 20, 20, 13, 13, 0)
		for p in ([(18.5, 0), (21.5, 0), (21.5, 10), (18.5, 10)], [(18.5, 30), (21.5, 30), (21.5, 40), (18.5, 40)]):
			poli(d, p)
			poli(d, [(y, x) for x, y in p])
	m = mascara(40, 40, d_)
	img = np.zeros((40, 40, 4), np.uint8)
	img[m] = rgb("#E0301E") + (255,)
	return img


# ------------------------------------------------------------------ Dino-dots 2 (Hito 4)

def carambano():
	"""Estaca de hielo que cae de punta."""
	return sombreada(mascara(12, 28, lambda d: poli(d, [(1, 0.5), (11, 0.5), (8, 12), (6, 27.5), (4, 12)])), HIELO)


def copo(k):
	"""Copo de nieve de seis brazos (k gira un poco)."""
	def d_(d):
		for i in range(6):
			a = i * math.pi / 3 + k * 0.5
			x, y = 6.5 + math.cos(a) * 6, 6.5 + math.sin(a) * 6
			poli(d, curva([(6.5, 6.5), (x, y)], lambda t: 0.75))
	m = mascara(13, 13, d_)
	img = np.zeros((13, 13, 4), np.uint8)
	img[m] = rgb(HIELO[3]) + (255,)
	img[movida(m, 1, 1) & ~m] = rgb(HIELO[1]) + (200,)
	return img


def cristal():
	"""Bloque de hielo en el que queda atrapado el rival (Avalancha, Criocontrol)."""
	def d_(d):
		for x, y, w, h in ((4, 22, 11, 34), (14, 10, 13, 46), (26, 18, 11, 38), (34, 30, 9, 26)):
			poli(d, [(x, y + h), (x, y + 5), (x + w / 2, y), (x + w, y + 5), (x + w, y + h)])
	m = mascara(46, 58, d_)
	img = sombreada(m, HIELO)
	img[..., 3][m] = 200
	return img


def relampago(k):
	"""Rayo en zigzag que cae del cielo."""
	azar = np.random.default_rng(7 + k)
	puntos = [(13 + azar.uniform(-9, 9), y) for y in range(0, 92, 10)]
	puntos[0] = (13, 0)

	def d_(d):
		poli(d, curva(puntos, lambda t: 2.6 - 1.2 * t))
		for i in (3, 6):   # ramas
			x, y = puntos[i]
			poli(d, curva([(x, y), (x + (8 if i == 3 else -8), y + 9), (x + (5 if i == 3 else -6), y + 17)], lambda t: 1.3 - t))
	m = mascara(26, 92, d_)
	img = sombreada(m, RAYO, 0)
	nucleo = mascara(26, 92, lambda d: poli(d, curva(puntos, lambda t: 1.0)))
	img[nucleo & m] = rgb(RAYO[3]) + (255,)
	return img


def chispa(k):
	"""Chispa eléctrica pequeña."""
	m = mascara(11, 11, lambda d: [poli(d, curva([(5.5, 5.5), (5.5 + math.cos(a) * 5, 5.5 + math.sin(a) * 5)], lambda t: 1.1 - t)) for a in ((0.3 + k + i * math.pi / 2) for i in range(4))])
	img = np.zeros((11, 11, 4), np.uint8)
	img[m] = rgb(RAYO[2]) + (255,)
	img[4:7, 4:7] = rgb(RAYO[3]) + (255,)
	return img


def pluma():
	pts = [(1 + 14 * t, 6 - 3 * math.sin(t * 2.6)) for t in (i / 12 for i in range(13))]
	m = mascara(17, 10, lambda d: poli(d, curva(pts, lambda t: 3.6 * math.sin(math.pi * min(0.95, 0.12 + t)) + 0.3)))
	img = sombreada(m, VIENTO)
	for x, y in pts[1:-1]:   # el cañón
		img[int(y), int(x)] = rgb(VIENTO[0]) + (255,)
	return img


def corriente(tonos, k):
	"""Línea de viento curvada."""
	pts = [(1 + 34 * t, 7 + 4 * math.sin(t * 5 + k)) for t in (i / 20 for i in range(21))]
	m = mascara(36, 14, lambda d: poli(d, curva(pts, lambda t: 1.6 * math.sin(math.pi * t) + 0.3)))
	img = np.zeros((14, 36, 4), np.uint8)
	img[m] = rgb(tonos[2]) + (220,)
	return img


def remolino(tonos, k):
	"""Torbellino que gira (Ciclón, Tornado dragón)."""
	w, h = 52, 76
	img = np.zeros((h, w, 4), np.uint8)
	for y in range(h):
		r = 5 + 20 * (y / h) ** 0.8
		for j in range(3):
			fase_ = (y * 0.32 + k * 2.1 + j * 2.1)
			x = w / 2 + math.cos(fase_) * r
			delante = math.sin(fase_) > 0
			for dx in range(-2, 3):
				xi = int(x + dx)
				if 0 <= xi < w:
					img[h - 1 - y, xi] = rgb(tonos[3 if delante else 1]) + (230 if delante else 150,)
	return img


def puno(tonos):
	"""Puño cerrado visto de lado."""
	def d_(d):
		ovalo(d, 12, 12, 10, 9)
		for i in range(4):
			ovalo(d, 19, 5 + i * 4.6, 4, 2.6)
		poli(d, [(0, 7), (6, 6), (6, 18), (0, 17)])
	img = sombreada(mascara(24, 22, d_), tonos)
	for i in range(1, 4):   # nudillos
		img[4 + int(i * 4.6), 16:22][img[4 + int(i * 4.6), 16:22, 3] > 0] = rgb(tonos[0]) + (255,)
	return img


def escudo(tonos):
	def d_(d):
		poli(d, [(2, 3), (17, 0.5), (32, 3), (32, 20), (17, 39), (2, 20)])
	m = mascara(34, 40, d_)
	img = sombreada(m, tonos)
	borde = m & ~movida(mascara(34, 40, lambda d: poli(d, [(6, 7), (17, 5), (28, 7), (28, 19), (17, 33), (6, 19)])), 0, 0)
	img[borde & ~movida(~m, 0, 0)] = rgb(tonos[1]) + (255,)
	img[m & ~(m & movida(m, 1, 0) & movida(m, -1, 0) & movida(m, 0, 1) & movida(m, 0, -1))] = rgb(tonos[0]) + (255,)
	return img


def gota(tonos):
	m = mascara(9, 12, lambda d: (ovalo(d, 4.5, 7.6, 3.8, 3.8), poli(d, [(4.5, 0.3), (7.6, 6.5), (1.4, 6.5)])))
	return sombreada(m, tonos)


def roca(tonos, w=26, h=22):
	m = mascara(w, h, lambda d: poli(d, [(2, h * 0.3), (w * 0.3, 1), (w * 0.8, 2), (w - 1, h * 0.45), (w * 0.85, h - 1), (w * 0.2, h - 1.5), (1, h * 0.7)]))
	img = sombreada(m, tonos)
	for x0, y0, x1, y1 in ((w * 0.3, h * 0.3, w * 0.55, h * 0.55), (w * 0.6, h * 0.2, w * 0.7, h * 0.6)):   # grietas
		for t in np.linspace(0, 1, 12):
			x, y = int(x0 + (x1 - x0) * t), int(y0 + (y1 - y0) * t)
			if m[y, x]:
				img[y, x] = rgb(tonos[0]) + (255,)
	return img


def maza():
	"""La maza de hueso de la cola del anquilosaurio."""
	def d_(d):
		poli(d, [(0, 12), (12, 11), (12, 17), (0, 16)])
		ovalo(d, 20, 14, 10, 8)
		for x, y in ((12, 8), (20, 5), (28, 8), (12, 20), (20, 23), (28, 20)):
			ovalo(d, x, y, 3, 3)
	return sombreada(mascara(32, 28, d_), PIEDRA)


def nota(k):
	"""Nota musical (Serenata)."""
	def d_(d):
		ovalo(d, 4, 11, 3.4, 2.6)
		poli(d, [(6.4, 11), (7.6, 11), (7.6, 1), (6.4, 1)])
		poli(d, curva([(7, 1), (10, 3 + k), (11, 6 + k)], lambda t: 1.2 - t * 0.6))
	m = mascara(13, 15, d_)
	img = np.zeros((15, 13, 4), np.uint8)
	img[m] = rgb(("#5A3FA0", "#2E7CC8", "#C84A80")[int(k) % 3]) + (255,)
	return img


def cuerno():
	"""Cuerno que sale del suelo (Cornada subterránea)."""
	pts = [(8 + 6 * math.sin(t * 1.4), 46 - 44 * t) for t in (i / 16 for i in range(17))]
	return sombreada(mascara(22, 48, lambda d: poli(d, curva(pts, lambda t: 7 * (1 - t) ** 0.8 + 0.4))), MARFIL)


def fauce_lava():
	"""Media fauce de cocodrilo de fuego, de pie (Emboscada de magma): sale de la lava con la bisagra abajo y
	los dientes hacia dentro (a la derecha). La otra mitad es la misma reflejada. Obsidiana con grietas de
	lava, como las escamas de Lavasuchus."""
	w, h = 28, 72
	# El hocico se estrecha hacia la punta y acaba en el bulto de la nariz.
	cuerpo = [(1.5, 71), (1, 58), (3, 42), (6, 26), (8.5, 14), (9.5, 8), (16.5, 6), (16.5, 71)]
	def d_(d):
		poli(d, cuerpo)
		for i, y in enumerate(range(16, 70, 6)):   # escudos del lomo
			ovalo(d, 8.4 - (y - 16) * 0.13, y, 2.0, 2.4)
		ovalo(d, 12.2, 6.2, 5.2, 4.8)   # el bulto de la nariz
	m = mascara(w, h, d_)
	img = sombreada(m, OBSIDIANA)
	grietas = mascara(w, h, lambda d: [poli(d, curva(pts, lambda t: 0.6)) for pts in (
		[(5, 66), (8, 60), (6, 53), (10, 46)], [(9, 40), (12, 34), (10, 28)], [(11.5, 23), (13.5, 17)],
		[(13.5, 64), (12.5, 55)], [(14, 45), (13, 39)])]) & m
	img[grietas] = rgb(LAVA[2]) + (255,)
	img[grietas & ~movida(grietas, 0, 1)] = rgb(LAVA[3]) + (255,)
	nariz = mascara(w, h, lambda d: ovalo(d, 12, 4.6, 1.4, 1.1)) & m
	img[nariz] = rgb(OBSIDIANA[0]) + (255,)
	ojo = mascara(w, h, lambda d: ovalo(d, 6.5, 62, 1.8, 1.5)) & m
	img[ojo] = rgb("#FFD040") + (255,)
	img[mascara(w, h, lambda d: ovalo(d, 6.5, 62, 0.5, 1.2)) & ojo] = rgb(OBSIDIANA[0]) + (255,)
	encia = mascara(w, h, lambda d: poli(d, [(15, 8), (17.5, 8), (17.5, 71), (15.5, 71)]))
	img[encia] = rgb(LAVA[1]) + (255,)
	img[encia & ~movida(encia, -1, 0)] = rgb(LAVA[2]) + (255,)
	# Dientes cónicos hacia dentro, de distinto largo, como los de un cocodrilo.
	for y, largo in zip(range(11, 70, 5), (4, 6, 4, 7, 5, 8, 5, 7, 6, 8, 5, 6)):
		diente = mascara(w, h, lambda d: poli(d, [(16.5, y - 1.8), (16.5, y + 1.8), (17 + largo, y + 0.9)]))
		img[diente] = rgb(MARFIL[3]) + (255,)
		img[diente & ~movida(diente, 0, 1)] = rgb(MARFIL[2]) + (255,)
		img[diente & ~movida(diente, 0, -1)] = rgb(MARFIL[1]) + (255,)
	return img


def charco_lava(k):
	"""Charco de lava que burbujea donde se hundió el dino (tres cuadros)."""
	w, h = 48, 14
	m = mascara(w, h, lambda d: ovalo(d, 24, 7, 23, 6.4))
	img = sombreada(m, LAVA, 0)
	centro = mascara(w, h, lambda d: ovalo(d, 24, 7.4, 17, 3.8))
	img[centro] = rgb(LAVA[2]) + (255,)
	for x, y, r in ((12 + 4 * k, 7, 1.6), (27 - 3 * k, 6, 2.2 - 0.6 * k), (35 + 2 * k, 8, 1.2 + 0.5 * k), (20, 8.5, 0.9 * k)):
		if r > 0.3:
			b = mascara(w, h, lambda d: ovalo(d, x, y, r + 0.6, r * 0.8 + 0.4)) & m
			img[b] = rgb(LAVA[3]) + (255,)
	return img


def pintar_dd2():
	guardar("fauce_lava", fauce_lava())
	guardar("charco_lava", *[charco_lava(k) for k in (0, 1, 2)])
	for nombre, tonos in (("tajo_hielo", HIELO), ("tajo_rayo", RAYO), ("tajo_hierro", ACERO), ("tajo_oro", ORO), ("tajo_dragon", DRAGON)):
		guardar(nombre, *[tajo(tonos, p) for p in (0.35, 0.7, 1)])
	for nombre, tonos in (("barrido_hierro", ACERO), ("barrido_viento", VIENTO), ("barrido_hielo", HIELO), ("barrido_rayo", RAYO)):
		guardar(nombre, *[barrido(tonos, p) for p in (0.4, 0.7, 1)])
	for nombre, tonos in (("mandibula_hielo", HIELO), ("mandibula_lava", LAVA), ("mandibula_hierro", ACERO)):
		guardar(nombre, mandibula(tonos))
	for nombre, tonos in (("explosion_hielo", HIELO), ("explosion_rayo", RAYO), ("explosion_dragon", DRAGON), ("explosion_veneno", VENENO), ("explosion_lodo", LODO), ("explosion_hierro", ACERO)):
		guardar(nombre, *[explosion(tonos, t) for t in (0, 0.25, 0.5, 0.75, 1)])
	for nombre, tonos in (("aro_hielo", HIELO), ("aro_dragon", DRAGON), ("aro_rayo", RAYO), ("aro_viento", VIENTO)):
		guardar(nombre, *[aro(tonos, r) for r in (9, 15, 22, 30)])
	for nombre, tonos in (("columna_hielo", HIELO), ("columna_lodo", LODO)):
		guardar(nombre, *[columna(tonos, a, k) for a, k in ((28, 0), (56, 1.3), (80, 2.6), (80, 4.1))])
	guardar("fuego_dragon", *[llama(DRAGON, 15, k) for k in (-1, 1)])
	guardar("bola_dragon", *[llama(DRAGON, 26, k) for k in (-1, 1)])
	guardar("carambano", carambano())
	guardar("copo", *[copo(k) for k in (0, 1)])
	guardar("cristal", cristal())
	guardar("relampago", *[relampago(k) for k in (0, 1)])
	guardar("chispa", *[chispa(k) for k in (0, 0.8)])
	guardar("pluma", pluma())
	guardar("corriente", *[corriente(VIENTO, k) for k in (0, 2)])
	guardar("remolino", *[remolino(VIENTO, k) for k in (0, 1, 2)])
	guardar("remolino_dragon", *[remolino(DRAGON, k) for k in (0, 1, 2)])
	guardar("puno", puno(PIEL))
	guardar("puno_pelo", puno(PELO))
	for nombre, tonos in (("escudo", ACERO), ("escudo_hoja", HOJA), ("escudo_obsidiana", OBSIDIANA)):
		guardar(nombre, escudo(tonos))
	guardar("gota_veneno", gota(VENENO))
	guardar("gota_lodo", gota(LODO))
	guardar("roca", roca(PIEDRA))
	guardar("bloque", roca(PIEDRA, 40, 34))
	guardar("maza", maza())
	guardar("nota", *[nota(k) for k in (0, 1, 2)])
	guardar("cuerno", cuerno())
	guardar("lodo", sombreada(mascara(15, 15, lambda d: ovalo(d, 7.5, 7.5, 6.8, 6.2)), LODO))
	guardar("ola_lodo", *[recolor(ola(k), AGUA, LODO) for k in (0, 2, 4)])
	guardar("ola_hielo", *[recolor(ola(k), AGUA, HIELO) for k in (0, 2, 4)])


def recolor(img, de, a):
	"""Cambia una paleta por otra en una pieza ya pintada."""
	salida = img.copy()
	for c_de, c_a in zip(de, a):
		igual = np.all(img[..., :3] == rgb(c_de), axis=-1) & (img[..., 3] > 0)
		salida[igual, :3] = rgb(c_a)
	return salida


if __name__ == "__main__":
	SALIDA.mkdir(parents=True, exist_ok=True)
	import sys
	if "--dd2" in sys.argv:
		pintar_dd2()
		sys.exit()
	for nombre, tonos in (("tajo", BLANCO), ("tajo_lava", LAVA), ("tajo_tierra", MARFIL)):
		guardar(nombre, *[tajo(tonos, p) for p in (0.35, 0.7, 1)])
	for nombre, tonos in (("barrido", BLANCO), ("barrido_agua", AGUA), ("barrido_hoja", HOJA)):
		guardar(nombre, *[barrido(tonos, p) for p in (0.4, 0.7, 1)])
	for nombre, tonos in (("mandibula", ("#4A1018", "#A83444", "#D05C68", "#F0949C")), ("mandibula_fuego", FUEGO), ("mandibula_tierra", TRONCO)):
		guardar(nombre, mandibula(tonos))
	guardar("fuego", *[llama(FUEGO, 15, k) for k in (-1, 1)])
	guardar("bola", *[llama(FUEGO, 26, k) for k in (-1, 1)])
	guardar("alma", *[alma(k) for k in (-1, 1)])
	for nombre, tonos in (("explosion", FUEGO), ("explosion_alma", ALMA), ("explosion_agua", AGUA), ("explosion_tinta", TINTA), ("explosion_polvo", ("#6E5238", "#B08C62", "#D4B48A", "#F6E6C8"))):
		guardar(nombre, *[explosion(tonos, t) for t in (0, 0.25, 0.5, 0.75, 1)])
	for nombre, tonos in (("aro", FUEGO), ("aro_tierra", TRONCO), ("aro_blanco", BLANCO)):
		guardar(nombre, *[aro(tonos, r) for r in (9, 15, 22, 30)])
	for nombre, tonos in (("columna", AGUA), ("columna_lava", LAVA)):
		guardar(nombre, *[columna(tonos, a, k) for a, k in ((28, 0), (56, 1.3), (80, 2.6), (80, 4.1))])
	guardar("ola", *[ola(k) for k in (0, 2, 4)])
	guardar("cuchilla", cuchilla())
	guardar("sable", sable())
	guardar("placa", placa())
	guardar("hueso", hueso())
	guardar("zarpa", zarpa())
	guardar("mandibula_oso", mandibula_oso())
	guardar("femur", femur(False))
	guardar("femur_roto", femur(True))
	guardar("colmillos", colmillos())
	guardar("mancha", *[mancha(k) for k in (0, 1, 2)])
	guardar("tinta", sombreada(mascara(15, 15, lambda d: ovalo(d, 7.5, 7.5, 6.8, 6.2)), TINTA))
	guardar("lazo", lazo())
	guardar("tentaculo", *[tentaculo(k) for k in (0, 1.5, 3)])
	guardar("trompa", trompa())
	guardar("burbuja", burbuja(9))
	guardar("esfera", burbuja(17))
	guardar("chorro", burbuja(13))
	guardar("polvo", *[polvo(t) for t in (0, 0.5, 1)])
	guardar("brillo", *[brillo(r) for r in (3, 6)])
	guardar("rayo", rayo())
	guardar("aurora", *[aurora(k) for k in (0, 0.8, 1.6)])
	guardar("meneo", meneo())
	guardar("mira", mira())
	guardar("lava", llama(LAVA, 13))
	for nombre, tonos in (("hoja", HOJA), ("hoja_otono", OTONO)):
		guardar(nombre, sombreada(mascara(14, 10, lambda d: poli(d, curva([(0.6 + 12.8 * t, 8 - 5 * math.sin(t * 1.9)) for t in (i / 12 for i in range(13))], lambda t: 3.4 * math.sin(math.pi * t) + 0.3))), tonos))
	pintar_dd2()
