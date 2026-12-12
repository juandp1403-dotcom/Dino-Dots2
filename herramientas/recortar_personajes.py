"""Recorta cada personaje de las hojas del autor (Gemini) y le quita el fondo.

Uso (desde la raíz de Dino-Dots2):
    python herramientas/recortar_personajes.py "C:/Users/ASUS/Pictures/Imagenes Dino-dots/Imagenes evolucion"

Las hojas están en las carpetas `Pj <zona>` y tienen hasta 4 personajes en fila, sobre fondo gris,
blanco o de cuadros. El nombre de cada hoja dice quién sale, de izquierda a derecha.
Salida:
    arte/referencias/personajes/<zona>/<personaje>.png   recorte a resolución original, con transparencia
    arte/personajes_vista.png                           hoja para revisar todos los recortes
Las imágenes originales NO se copian al repositorio (arte/referencias está en .gitignore).
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from recortar_referencias import fondo_de
from referencias import limpiar_chroma_y_alfa

RAIZ = Path(__file__).resolve().parents[1]
SALIDA = RAIZ / "arte" / "referencias" / "personajes"

# carpeta -> {hoja (sin extensión): personajes de izquierda a derecha}
HOJAS = {
	"tundra": {
		"Nevra, Brasa, Chispa y Hollin": ["nevra", "brasa", "chispa", "hollin"],
		"Harry, Tipo raro, Madre y Farmsworth": ["harry_tundra", "tipo_raro", "madre", "farmsworth"],
		"Viejo pescador, Pastor de mamuts, Nina del Hielo y Guardian del glaciar": ["viejo_pescador", "pastor_de_mamuts", "nina_del_hielo", "guardian_del_glaciar"],
		"Vecina tejedora, Nino con mocos, Vecino de la salida y Cazadora de paso": ["vecina_tejedora", "nino_con_mocos", "vecino_de_la_salida", "cazadora_de_paso"],
		"Jugador, Jugadora, Rival y Rufina": ["jugador", "jugadora", "rival_chico", "rufina_tundra"],
	},
	"bosque": {
		"Vigia del risco, Nino con plumas, Tejedora de cuerdas y Recolectora": ["vigia_del_risco", "nino_con_plumas", "tejedora_de_cuerdas", "recolectora"],
		"Olmo, Aira, Bellota y Terron": ["olmo", "aira", "bellota", "terron"],
		"Raices y Terrazas": ["raiz_hombre", "raiz_mujer", "terraza_hombre", "terraza_mujer"],
		"Vecino en la hamaca, Nina con Parasiphon, Abuelo de las plantas y Musico": ["vecino_en_la_hamaca", "nina_con_parasiphon", "abuelo_de_las_plantas", "musico"],
	},
	"rio": {
		"Tejedor de redes, Remera, Vecina perdida y Cazador de luciernagas": ["tejedor_de_redes", "remera", "vecina_perdida", "cazador_de_luciernagas"],
		"Abuelo Remo, Don Cambalache, Caudal y Centella": ["abuelo_remo", "don_cambalache", "caudal", "centella"],
		"Bombo, Platillo, Cascabel y Matraca": ["bombo", "platillo", "cascabel", "matraca"],
		"Pescador del muelle, Vendedora de pescado, Nina de las balsas y Nino de la aldea": ["pescador_del_muelle", "vendedora_de_pescado", "nina_de_las_balsas", "nino_de_la_aldea"],
	},
	"desierto": {
		"Cazadora de huesos, Herrero, Aprendiz y Abuela Arena": ["cazadora_de_huesos", "herrero", "aprendiz", "abuela_arena"],
		"Ocre, Oxido, Espina y Polvo": ["ocre", "oxido", "espina", "polvo"],
		"Grava, Salitre, Cardo y Tonalli": ["grava", "salitre", "cardo", "tonalli"],
		"Nomada, Mujer sin dino, Aguadora y Nino del oasis": ["nomada", "mujer_sin_dino", "aguadora", "nino_del_oasis"],
	},
	"volcan": {
		"Joven presumido, Abuelo en la hamaca, Nina de las pozas y Greda": ["joven_presumido", "abuelo_en_la_hamaca", "nina_de_las_pozas", "greda"],
		"Cefira, Lumbre, Bruma y Ceniza Vieja": ["cefira", "lumbre", "bruma", "ceniza_vieja"],
		"Toalla y Rodaja": ["toalla", "rodaja"],
		"Banista, Excursionista, Vecino arrugado y Senora del espejo": ["banista", "excursionista", "vecino_arrugado", "senora_del_espejo"],
	},
	"espejismo": {
		"Anciano de las gemas, Anciana tejedora, Pulidor y Nina de la cueva": ["anciano_de_las_gemas", "anciana_tejedora", "pulidor", "nina_de_la_cueva"],
		"Guardiana del camino alto, Sekita, Jugador y Madre de Espejismo": ["guardiana_del_camino_alto", "sekita", "jugador_espejismo", "madre_espejismo"],
	},
}


def fondo(a: np.ndarray) -> np.ndarray:
	"""Fondo de la hoja. Si el borde es de un solo color (el gris liso de casi todas las hojas), es fondo
	lo que se parece a ese color y toca el borde: así el blanco de las barbas y las toallas no se pierde.
	Si el borde tiene cuadros o degradado, se usa el método de los dinos (`fondo_de`)."""
	borde = np.concatenate([a[0], a[-1], a[:, 0], a[:, -1]]).astype(float)
	color = np.median(borde, axis=0)
	if np.abs(borde - color).sum(1).mean() > 18:
		return fondo_de(a)
	f = a.astype(float)
	luz, luz_fondo = f.max(2), color.max()
	gris = (f.max(2) - f.min(2) <= 22) & (luz >= luz_fondo - 55) & (luz <= luz_fondo + 6)
	# el gris del lienzo y la sombra suave que rodea a cada personaje; el blanco (más claro) no entra
	parecido = (np.abs(f - color).sum(2) < 40) | gris
	etiquetas, _ = ndimage.label(parecido)
	tocan = np.unique(np.concatenate([etiquetas[0], etiquetas[-1], etiquetas[:, 0], etiquetas[:, -1]]))
	return np.isin(etiquetas, tocan[tocan > 0])


def separar(visible: np.ndarray, n: int) -> list:
	"""Máscaras de los n personajes: las n piezas más grandes, ordenadas de izquierda a derecha.
	Las piezas pequeñas cercanas (un bastón suelto, humo, chispas) se suman al personaje más cercano."""
	etiquetas, total = ndimage.label(visible, structure=np.ones((3, 3)))
	tamanos = ndimage.sum(visible, etiquetas, range(1, total + 1))
	orden = np.argsort(tamanos)[::-1]
	grandes = sorted((i + 1 for i in orden[:n]), key=lambda g: ndimage.center_of_mass(visible, etiquetas, g)[1])
	asignada = np.zeros_like(etiquetas)
	for g in grandes:
		asignada[etiquetas == g] = g
	dist, (iy, ix) = ndimage.distance_transform_edt(asignada == 0, return_indices=True)
	cercana = asignada[iy, ix]
	for i in orden[n:]:
		if tamanos[i] < 40:
			continue
		pieza = etiquetas == i + 1
		ys, xs = np.where(pieza)
		if dist[ys, xs].min() > 50:
			continue
		asignada[pieza] = np.bincount(cercana[pieza]).argmax()
	return [asignada == g for g in grandes]


def main(carpeta: Path) -> None:
	hechos = []
	for zona, hojas in HOJAS.items():
		destino = SALIDA / zona
		destino.mkdir(parents=True, exist_ok=True)
		for hoja, nombres in hojas.items():
			ruta = next(p for p in (carpeta / f"Pj {zona}").iterdir() if p.stem == hoja)
			a = np.asarray(Image.open(ruta).convert("RGB"))
			visible = ~fondo(a)
			for m, nombre in zip(separar(visible, len(nombres)), nombres):
				ys, xs = np.where(m)
				y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
				rgba = np.dstack([a[y0:y1, x0:x1], m[y0:y1, x0:x1] * 255]).astype(np.uint8)
				rgba = limpiar_chroma_y_alfa(rgba)
				Image.fromarray(rgba, "RGBA").save(destino / f"{nombre}.png", format="PNG")
				hechos.append((zona, nombre, rgba))
				print(f"{zona:10s} {nombre:28s} {x1 - x0}x{y1 - y0}")
	vista(hechos)


def vista(hechos: list) -> None:
	"""Todos los recortes en una hoja, sobre magenta para ver bien los bordes."""
	T, por_fila = 150, 10
	filas = (len(hechos) + por_fila - 1) // por_fila
	hoja = Image.new("RGB", (por_fila * T, filas * (T + 14)), (190, 60, 190))
	d = ImageDraw.Draw(hoja)
	for i, (zona, nombre, rgba) in enumerate(hechos):
		im = Image.fromarray(rgba, "RGBA")
		escala = min((T - 6) / max(1, im.width), (T - 6) / max(1, im.height), 1.0)
		if escala < 1.0:
			im = im.resize((max(1, round(im.width * escala)), max(1, round(im.height * escala))), Image.NEAREST)
		x, y = (i % por_fila) * T, (i // por_fila) * (T + 14)
		hoja.paste(im, (x + 3, y + T - 3 - im.height), im)
		d.text((x + 2, y + T), nombre[:22], fill="white")
	hoja.save(RAIZ / "arte" / "personajes_vista.png", format="PNG")


if __name__ == "__main__":
	if len(sys.argv) < 2:
		print(__doc__)
		sys.exit(1)
	main(Path(sys.argv[1]))
