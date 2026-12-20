"""Recorta las hojas de cráneos del autor (fondo magenta, 4 columnas) en iconos HD de 80×80.

Uso: python tests/herramientas/craneos_dd2.py
Hoja 1 (3 filas) y hoja 2 (2 filas) en Imagenes evolucion/iconos/craneos_N.png.
"""
# El cráneo de paquicefalosaurio (Pachydomo, Stygiferro) va suelto: iconos/craneo_paquicefalo.png (Gemini), recortado
# igual a 80×80 en assets/sprites/ui/craneos/paquicefalo.png.
import os
from PIL import Image

CARPETA = os.path.expanduser("~/Pictures/Imagenes Dino-dots/Imagenes evolucion/iconos")
SALIDA = "assets/sprites/ui/craneos"
LADO = 80
HOJAS = {
	"craneos_1.png": ["teropodo", "ceratopsido", "brontosaurio", "acuatico",
			"pez", "ave", "felino", "oso",
			"mamut", "pulpo", "anquilosaurio", "diplodocus"],
	"craneos_2.png": ["cocodrilo", "komodo", "entelodonte", "gigantopiteco",
			"macrauquenia", "roedor", "serpiente", "lobo"],
}


def es_fondo(p):
	r, g, b = p[:3]
	return b > g + 20   # el magenta y el borde mezclado con él; el hueso y la cuerda tienen menos azul que verde


def recortar(hoja, nombres):
	im = Image.open(os.path.join(CARPETA, hoja)).convert("RGBA")
	filas = len(nombres) // 4
	w, h = im.size[0] / 4, im.size[1] / filas
	datos = im.load()
	for y in range(im.size[1]):
		for x in range(im.size[0]):
			if es_fondo(datos[x, y]):
				datos[x, y] = (0, 0, 0, 0)
	for i, nombre in enumerate(nombres):
		c = im.crop((round(i % 4 * w), round(i // 4 * h), round((i % 4 + 1) * w), round((i // 4 + 1) * h)))
		c = c.crop(c.getbbox())
		lado = max(c.size)
		cuadro = Image.new("RGBA", (lado, lado))
		cuadro.paste(c, ((lado - c.size[0]) // 2, (lado - c.size[1]) // 2))
		cuadro.resize((LADO, LADO), Image.LANCZOS).save(os.path.join(SALIDA, nombre + ".png"))
		print(nombre)


for hoja, nombres in HOJAS.items():
	if os.path.exists(os.path.join(CARPETA, hoja)):
		recortar(hoja, nombres)
	else:
		print("falta", hoja)
