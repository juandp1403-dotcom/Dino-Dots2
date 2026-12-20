"""Hito 36: las poses de los legendarios en el mapa (Gemini, sobre magenta): Lavasuchus sumergido en la lava,
Silvatherium y Yutyrano dormidos, Gigantopitlán sentado. Quita el magenta, recorta, y guarda la pose en
assets/sprites/mapas/legendarios/<id>.png (tamaño del juego) y en sprites_hd (×4). Legendario.gd la usa si existe.

Las imágenes de Gemini se guardan (sin sobrescribir) en Imagenes evolucion/Legendarios mapa/<id>.png.
Uso:  python tests/herramientas/legendarios_mapa_dd2.py [id ...]
"""
import os
import shutil
import sys

from PIL import Image, ImageFilter

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FUENTE = os.path.join(os.path.expanduser("~"), "Pictures", "Imagenes Dino-dots", "Imagenes evolucion", "Legendarios mapa")
GEM = os.path.join(RAIZ, "_gem")
SALIDA = os.path.join(RAIZ, "assets", "sprites", "mapas", "legendarios")
SALIDA_HD = os.path.join(RAIZ, "assets", "sprites_hd", "mapas", "legendarios")
HD = 4
# Ancho en el juego (px del mapa). Lavasuchus lleva su charco de lava alrededor (borde difuminado).
ANCHOS = {"lavasuchus": 128, "silvatherium": 84, "yutyrano": 88, "gigantopitlan": 54}
DIFUMINAR = {"lavasuchus": 10}


def quitar_magenta(img: Image.Image) -> Image.Image:
	img = img.convert("RGBA")
	px = img.load()
	for y in range(img.size[1]):
		for x in range(img.size[0]):
			r, g, b, a = px[x, y]
			# Magenta: rojo y azul altos, verde bajo. Los bordes mezclados se aclaran quitando el tinte.
			m = min(r, b) - g
			if m > 90 and r > 150 and b > 150:
				px[x, y] = (0, 0, 0, 0)
			elif m > 40:
				k = (m - 40) / 50.0
				px[x, y] = (int(r - (r - g) * k * 0.8), g, int(b - (b - g) * k * 0.8), int(a * (1 - k)))
	return img


def sombra_neutra(img: Image.Image) -> Image.Image:
	"""La sombra suave que Gemini pinta sobre el magenta queda morada: abajo del dibujo, los píxeles de la familia del
	magenta (rojo ≈ azul, verde bajo) pasan a sombra negra con la misma oscuridad."""
	px = img.load()
	caja = img.getbbox()
	desde = caja[1] + int((caja[3] - caja[1]) * 0.7)
	for y in range(desde, caja[3]):
		for x in range(caja[0], caja[2]):
			r, g, b, a = px[x, y]
			if a and abs(r - b) < 30 and g < min(r, b) * 0.6 and min(r, b) > 40:
				oscuro = 1.0 - min(r, b) / 255.0
				px[x, y] = (12, 8, 16, int(a * max(0.0, min(1.0, oscuro * 1.2))))
	return img


def procesar(id_: str) -> None:
	origen = os.path.join(FUENTE, id_ + ".png")
	nuevo = os.path.join(GEM, "leg_%s.png" % id_)
	if os.path.exists(nuevo) and not os.path.exists(origen):
		os.makedirs(FUENTE, exist_ok=True)
		shutil.copyfile(nuevo, origen)
	if not os.path.exists(origen):
		print("Falta", origen)
		return
	img = sombra_neutra(quitar_magenta(Image.open(origen)))
	if id_ in DIFUMINAR:
		alfa = img.getchannel("A")
		suave = alfa.filter(ImageFilter.MinFilter(DIFUMINAR[id_] // 2 * 2 + 1)).filter(ImageFilter.GaussianBlur(DIFUMINAR[id_]))
		img.putalpha(Image.fromarray(__import__("numpy").minimum(__import__("numpy").array(alfa), __import__("numpy").array(suave))))
	img = img.crop(img.getbbox())
	ancho = ANCHOS[id_]
	alto = round(img.size[1] * ancho / img.size[0])
	os.makedirs(SALIDA, exist_ok=True)
	os.makedirs(SALIDA_HD, exist_ok=True)
	img.resize((ancho * HD, alto * HD), Image.LANCZOS).save(os.path.join(SALIDA_HD, id_ + ".png"))
	img.resize((ancho, alto), Image.LANCZOS).save(os.path.join(SALIDA, id_ + ".png"))
	print(id_, ancho, alto)


# Otros objetos de mapa de Gemini (Hito 36): el cartel de madera (NivelDD2.poner_cartel). Ancho en el juego.
OBJETOS = {"cartel_madera": 18}


def procesar_objeto(id_: str) -> None:
	origen = os.path.join(os.path.dirname(FUENTE), "objetos", id_ + ".png")
	nuevo = os.path.join(GEM, id_ + ".png")
	if os.path.exists(nuevo) and not os.path.exists(origen):
		shutil.copyfile(nuevo, origen)
	img = quitar_magenta(Image.open(origen))
	img = img.crop(img.getbbox())
	ancho = OBJETOS[id_]
	alto = round(img.size[1] * ancho / img.size[0])
	destino = os.path.join("assets", "{}", "mapas", "objetos", id_ + ".png")
	img.resize((ancho * HD, alto * HD), Image.LANCZOS).save(os.path.join(RAIZ, destino.format("sprites_hd")))
	img.resize((ancho, alto), Image.LANCZOS).save(os.path.join(RAIZ, destino.format("sprites")))
	print(id_, ancho, alto)


if __name__ == "__main__":
	for nombre in sys.argv[1:] or list(ANCHOS) + list(OBJETOS):
		procesar_objeto(nombre) if nombre in OBJETOS else procesar(nombre)
