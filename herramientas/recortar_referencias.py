"""Recorta cada dino de las hojas de referencia del autor (Gemini) y le quita el fondo.

Uso (desde la raíz de Dino-Dots2):
    python herramientas/recortar_referencias.py "C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion/Dinos"

Las hojas tienen varios dinos en fila sobre fondo blanco, gris o de cuadros. Salida:
    arte/referencias/<dino>.png   recorte a resolución original, con transparencia
Las imágenes originales NO se copian al repositorio.
"""
import sys
from collections import deque
from pathlib import Path
import numpy as np
from scipy import ndimage
from PIL import Image
from referencias import limpiar_chroma_y_alfa

RAIZ = Path(__file__).resolve().parents[1]
# Hoja (nombre ya cambiado por el de sus dinos) -> dinos de izquierda a derecha
HOJAS = {
	"Yutyrano y Lavasuchus": ["yutyrano", "lavasuchus"],
	"Silvatherium y Gigantopitlan": ["silvatherium", "gigantopitlan"],
	"Shastatitan, Xiphaudax, Gigactopus, Styleaf y Lambeaurorus": ["shastatitan", "xiphaudax", "gigactopus", "styleaf", "lambeaurorus"],
	"T-Doom, Uthabite, Carnopress, Pyrobeast y Deprax": ["t_doom", "uthabite", "carnopress", "pyrobeast", "deprax"],
	"Argelenken, Voltardilla, Fulgopetauro, Criolophus y Glacitaurus": ["argelenken", "voltardilla", "fulgopetauro", "criolophus", "glacitaurus"],
	"Pachydomo, Stygiferro, Minmetal, Ankylomaza y Elasmodraco": ["pachydomo", "stygiferro", "minmetal", "ankylomaza", "elasmodraco"],
	"Pterocatcher, Quetzalodon, Phorusrhacos, Titanis y Hieratorei": ["pterocatcher", "quetzalodon", "phorusrhacos", "titanis", "hieratorei"],
	"Diploquake, Mirambique, Meganflow, Tundruthus y Angusurus": ["diploquake", "mirambique", "meganflow", "tundruthus", "angusurus"],
	"Truenolobo, Aenoborus, Manglespino, Deltaspino, Ferroboa y Tormentoboa": ["truenolobo", "aenoborus", "manglespino", "deltaspino", "ferroboa", "tormentoboa"],
}


def fondo_de(a: np.ndarray) -> np.ndarray:
	"""Máscara del fondo: lo que se alcanza desde el borde pasando por píxeles grises y claros
	(blanco, gris del lienzo, cuadros, halos y sombras suaves). Se detiene en el contorno oscuro."""
	h, w = a.shape[:2]
	mayor, menor = a.max(2).astype(int), a.min(2).astype(int)
	borde = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]])
	luz_fondo = np.median(borde.max(1))
	sat = mayor - menor
	# gris poco saturado y no mucho más oscuro que el lienzo
	gris = (sat <= 22) & (mayor >= min(luz_fondo, 200) - 55)
	f = np.zeros((h, w), bool)
	cola = deque([(y, x) for y in range(h) for x in (0, w - 1)] + [(y, x) for x in range(w) for y in (0, h - 1)])
	while cola:
		y, x = cola.popleft()
		if not (0 <= y < h and 0 <= x < w) or f[y, x] or not gris[y, x]:
			continue
		f[y, x] = True
		cola.extend([(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)])
	return f


def main(carpeta: Path) -> None:
	salida = RAIZ / "arte" / "referencias"
	salida.mkdir(parents=True, exist_ok=True)
	for hoja, dinos in HOJAS.items():
		ruta = next(p for p in carpeta.iterdir() if p.stem == hoja)
		a = np.asarray(Image.open(ruta).convert("RGB"))
		f = fondo_de(a)
		visible = ~f
		# piezas conectadas: las n más grandes son los dinos; las pequeñas (chispas, llamas sueltas)
		# se asignan al dino más cercano
		etiquetas, total = ndimage.label(visible, structure=np.ones((3, 3)))
		tamanos = ndimage.sum(visible, etiquetas, range(1, total + 1))
		orden = np.argsort(tamanos)[::-1]
		grandes = [i + 1 for i in orden[:len(dinos)]]
		centros = {g: ndimage.center_of_mass(visible, etiquetas, g) for g in grandes}
		grandes.sort(key=lambda g: centros[g][1])
		asignada = np.zeros_like(etiquetas)
		for g in grandes:
			asignada[etiquetas == g] = g
		dist, (iy, ix) = ndimage.distance_transform_edt(asignada == 0, return_indices=True)
		cercana = asignada[iy, ix]
		for i in orden[len(dinos):]:
			pieza = etiquetas == i + 1
			if tamanos[i] < 30:
				continue
			ys, xs = np.where(pieza)
			if dist[ys, xs].min() > 60:
				continue
			asignada[pieza] = np.bincount(cercana[pieza]).argmax()
		for g, dino in zip(grandes, dinos):
			m = asignada == g
			ys, xs = np.where(m)
			y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
			rgba = np.dstack([a[y0:y1, x0:x1], m[y0:y1, x0:x1] * 255]).astype(np.uint8)
			rgba = limpiar_chroma_y_alfa(rgba)
			Image.fromarray(rgba, "RGBA").save(salida / f"{dino}.png")
			print(f"{dino:14s} {x1 - x0}x{y1 - y0}")


if __name__ == "__main__":
	if len(sys.argv) < 2:
		print(__doc__)
		sys.exit(1)
	main(Path(sys.argv[1]))
