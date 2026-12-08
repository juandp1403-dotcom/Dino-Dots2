"""Convierte los recortes de referencia en los sprites de combate de Dino-dots 2 (pixel art).

Uso (desde la raíz de Dino-Dots2, después de recortar_referencias.py):
    python herramientas/sprites_dinos.py

Entrada:
    arte/referencias/<dino>.png                  recortes de las hojas del autor (Gemini)
    Juego Dino-dots/assets/sprites/dinos/*.png   sprites de Dino-dots 1 (las formas base)
Salida:
    arte/dinos/<dino>.png    un sprite por dino, mirando a la izquierda, como en Dino-dots 1
    arte/dinos_vista.png     hoja para revisar: cada línea evolutiva junta, ampliada ×3

Reglas del autor:
  1. Que se parezcan lo más posible a las referencias, en el estilo del juego.
  2. Las preevoluciones miden un 25 % menos que su evolución final (en lado: base = 0.75 × final).
  3. Se mantienen los diseños de las imágenes de Gemini.

El tamaño se mide como la raíz del área visible (los píxeles opacos), para que las alas,
colas o llamas no cuenten igual que el cuerpo.
"""
import math
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from referencias import reducida, recortada

RAIZ = Path(__file__).resolve().parents[1]
DD1 = Path("C:/Users/ASUS/Documents/Juego Dino-dots/assets/sprites/dinos")
REF = RAIZ / "arte" / "referencias"
SALIDA = RAIZ / "arte" / "dinos"

# Tamaño máximo de la evolución final, en raíz del área visible, y su caja máxima en combate
FINAL_MAX = 66
CAJA_FINAL = (112, 96)
CAJA_LEGENDARIO = (124, 104)
BASE = 0.75   # regla 2

# línea: (base, final, tamaño de la final si la línea es nueva)
LINEAS = [
	("t_rey", "t_doom", None), ("veloraz", "uthabite", None), ("carnivex", "carnopress", None),
	("dracobeast", "pyrobeast", None), ("mozza", "deprax", None), ("ictiorey", "shastatitan", None),
	("dunkletipus", "xiphaudax", None), ("spirokraken", "gigactopus", None), ("trice", "styleaf", None),
	("parasiphon", "lambeaurorus", None), ("brontopress", "diploquake", None), ("estegostrius", "mirambique", None),
	("saberbeast", "meganflow", None), ("mamuthus", "tundruthus", None), ("arctodus", "angusurus", None),
	("pterocatcher", "quetzalodon", 62), ("phorusrhacos", "titanis", 64), ("hieratorei", "argelenken", 66),
	("voltardilla", "fulgopetauro", 54), ("criolophus", "glacitaurus", 62), ("pachydomo", "stygiferro", 62),
	("minmetal", "ankylomaza", 66), ("truenolobo", "aenoborus", 60), ("manglespino", "deltaspino", 66),
	("ferroboa", "tormentoboa", 64),
]
SOLOS = {"elasmodraco": 62}
LEGENDARIOS = {"yutyrano": 74, "lavasuchus": 74, "silvatherium": 74, "gigantopitlan": 74}
MIRAN_A_LA_DERECHA = ["aenoborus", "deltaspino", "diploquake", "manglespino", "silvatherium", "truenolobo",
	"voltardilla", "yutyrano"]
# Huecos de fondo blanco encerrados (entre tentáculos…) que el recorte no alcanzó
CON_HUECOS = ["gigactopus"]
# Resplandor borroso alrededor del cuerpo (aura eléctrica) que en pixel art queda como una mancha
SIN_RESPLANDOR = ["truenolobo", "tormentoboa"]   # a Voltardilla no: su cola esponjada se perdía con el aura


def area(img: np.ndarray) -> float:
	return math.sqrt((img[:, :, 3] > 0).sum())


def sin_huecos(img: np.ndarray) -> np.ndarray:
	"""Quita las zonas casi blancas y encerradas de más de 40 píxeles."""
	rgb = img[:, :, :3].astype(int)
	blanco = (rgb.min(2) >= 222) & (rgb.max(2) - rgb.min(2) <= 20) & (img[:, :, 3] > 0)
	etiquetas, n = ndimage.label(blanco)
	salida = img.copy()
	for i in range(1, n + 1):
		zona = etiquetas == i
		if zona.sum() > 40:
			salida[zona, 3] = 0
	return salida


def a_pixel_art(nombre: str, lado: float) -> np.ndarray:
	"""Reduce el recorte de referencia hasta que su área visible mida `lado` (raíz del área)."""
	img = np.asarray(Image.open(REF / f"{nombre}.png").convert("RGBA")).copy()
	if nombre in CON_HUECOS:
		img = sin_huecos(img)
	if nombre in SIN_RESPLANDOR:
		img = sin_resplandor(img)
	img[:, :, 3] = np.where(img[:, :, 3] > 127, 255, 0)
	factor = lado / area(img)
	# primero una reducción suave hasta 4 veces el tamaño final, para que `reducida` sea rápida
	previo = min(1.0, factor * 4)
	if previo < 1:
		im = Image.fromarray(img, "RGBA")
		w, h = round(im.width * previo), round(im.height * previo)
		color = im.convert("RGB").resize((w, h), Image.BOX)
		alfa = im.getchannel("A").resize((w, h), Image.BOX).point(lambda v: 255 if v > 127 else 0)
		img = np.dstack([np.asarray(color), np.asarray(alfa)]).astype(np.uint8)
		factor = lado / area(img)
	salida = reducida(img, factor)
	salida = limpia(salida)
	salida = contorno(salida)
	if nombre in MIRAN_A_LA_DERECHA:
		salida = salida[:, ::-1]
	return np.asarray(recortada(salida))


def sin_resplandor(img: np.ndarray) -> np.ndarray:
	"""Quita el aura clara y poco saturada que se alcanza desde fuera, sin pasar por el contorno."""
	rgb = img[:, :, :3].astype(int)
	luz = rgb @ np.array([0.3, 0.6, 0.1])
	sat = rgb.max(2) - rgb.min(2)
	aura = (img[:, :, 3] > 0) & (luz > 118) & (sat < 110)
	fuera = img[:, :, 3] == 0
	alcanzado = fuera.copy()
	for _ in range(400):
		crece = ndimage.binary_dilation(alcanzado) & aura & ~alcanzado
		if not crece.any():
			break
		alcanzado |= crece
	salida = img.copy()
	salida[alcanzado & ~fuera, 3] = 0
	return salida


def contorno(img: np.ndarray) -> np.ndarray:
	"""Contorno oscuro de un píxel, como en Dino-dots 1: el borde de la silueta se oscurece
	(conservando su tono) si todavía no es oscuro."""
	visible = img[:, :, 3] > 0
	borde = visible & ~ndimage.binary_erosion(visible, structure=np.ones((3, 3)))
	rgb = img[:, :, :3].astype(float)
	luz = rgb @ np.array([0.3, 0.6, 0.1])
	claro = borde & (luz > 55)
	salida = img.copy()
	salida[claro, :3] = np.clip(rgb[claro] * 0.32, 0, 255).astype(np.uint8)
	return salida


def limpia(img: np.ndarray) -> np.ndarray:
	"""Borra píxeles sueltos y piezas pequeñas separadas del cuerpo (chispas de un píxel)."""
	visible = img[:, :, 3] > 0
	etiquetas, n = ndimage.label(visible, structure=np.ones((3, 3)))
	if n > 1:
		tamanos = ndimage.sum(visible, etiquetas, range(1, n + 1))
		for i, t in enumerate(tamanos, start=1):
			if t < 4:
				img[etiquetas == i, 3] = 0
	return img


def de_dd1(nombre: str, lado: float) -> np.ndarray:
	"""Sprite de Dino-dots 1; se reduce solo si tiene que medir menos."""
	img = np.asarray(Image.open(DD1 / f"{nombre}.png").convert("RGBA"))
	actual = area(img)
	if lado >= actual - 0.5:
		return img
	return np.asarray(recortada(reducida(img, lado / actual)))


def cabe(img: np.ndarray, caja: tuple) -> float:
	"""Factor (≤ 1) para que el sprite quepa en la caja de combate."""
	h, w = img.shape[:2]
	return min(1.0, caja[0] / w, caja[1] / h)


def main() -> None:
	SALIDA.mkdir(parents=True, exist_ok=True)
	hechos = {}
	for base, final, lado_final in LINEAS:
		if lado_final is None:   # línea de Dino-dots 1: la final mide 1/0.75 de la base, con tope
			lado_final = min(area(np.asarray(Image.open(DD1 / f"{base}.png").convert("RGBA"))) / BASE, FINAL_MAX)
		f = a_pixel_art(final, lado_final)
		ajuste = cabe(f, CAJA_FINAL)
		if ajuste < 1:
			lado_final *= ajuste
			f = a_pixel_art(final, lado_final)
		lado_base = area(f) * BASE
		b = de_dd1(base, lado_base) if (DD1 / f"{base}.png").exists() else a_pixel_art(base, lado_base)
		hechos[base], hechos[final] = b, f
	for nombre, lado in SOLOS.items():
		img = a_pixel_art(nombre, lado)
		ajuste = cabe(img, CAJA_FINAL)
		hechos[nombre] = a_pixel_art(nombre, lado * ajuste) if ajuste < 1 else img
	for nombre, lado in LEGENDARIOS.items():
		img = a_pixel_art(nombre, lado)
		ajuste = cabe(img, CAJA_LEGENDARIO)
		hechos[nombre] = a_pixel_art(nombre, lado * ajuste) if ajuste < 1 else img
	for nombre, img in hechos.items():
		Image.fromarray(img, "RGBA").save(SALIDA / f"{nombre}.png")
	for base, final, _ in LINEAS:
		b, f = hechos[base], hechos[final]
		print(f"{base:13s} {b.shape[1]:3d}x{b.shape[0]:<3d} lado {area(b):5.1f}  ->  {final:13s} {f.shape[1]:3d}x{f.shape[0]:<3d} lado {area(f):5.1f}  ({area(b) / area(f):.2f})")
	for nombre in list(SOLOS) + list(LEGENDARIOS):
		img = hechos[nombre]
		print(f"{nombre:13s} {img.shape[1]:3d}x{img.shape[0]:<3d} lado {area(img):5.1f}")
	vista(hechos)


def vista(hechos: dict) -> None:
	"""Hoja de revisión: cada línea (base y final) junta, sobre un fondo claro, ampliada ×2."""
	K, por_fila = 2, 3
	celda_w, celda_h = 2 * 124 * K + 30, 104 * K + 22
	filas = [(b, f) for b, f, _ in LINEAS] + [(n, None) for n in list(SOLOS) + list(LEGENDARIOS)]
	hoja = Image.new("RGB", (por_fila * celda_w, math.ceil(len(filas) / por_fila) * celda_h), (214, 207, 190))
	d = ImageDraw.Draw(hoja)
	for i, par in enumerate(filas):
		x = (i % por_fila) * celda_w + 8
		suelo = (i // por_fila) * celda_h + 104 * K
		for nombre in par:
			if not nombre:
				continue
			im = Image.fromarray(hechos[nombre], "RGBA")
			im = im.resize((im.width * K, im.height * K), Image.NEAREST)
			hoja.paste(im, (x, suelo - im.height), im)
			d.text((x, suelo + 5), nombre, fill=(40, 30, 20))
			x += im.width + 10
	hoja.save(RAIZ / "arte" / "dinos_vista.png")


if __name__ == "__main__":
	main()
