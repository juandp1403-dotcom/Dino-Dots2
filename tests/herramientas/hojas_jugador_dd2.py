"""Hojas de caminar del protagonista de Dino-dots 2 y fondo de la pantalla de elegir personaje, desde las imágenes
del autor en `arte/jugador/` (fondo magenta).

    python tests/herramientas/hojas_jugador_dd2.py [--vista carpeta]

- `jugador_caminar.jpg`, `jugadora_caminar.jpg`: 3 columnas (quieto, paso izquierdo, paso derecho) × 4 filas (abajo,
  arriba, izquierda, derecha) → `assets/sprites/personajes/jugador.png` y `jugadora.png`, hojas de 3×4 cuadros de
  24×32 como las de Dino-dots 1. Cada cuadro se reduce por mayoría de color (nítido) con contorno de 1 px; en cada
  fila los cuadros conservan su posición relativa (los pies no bailan).
- `fondo_elegir.jpg` → `assets/sprites/ui/personaje_fondo_dd2.png` (240×112).

Personajes de la tundra (hojas de Gemini en la carpeta de imágenes del autor, mismo formato):
    python tests/herramientas/hojas_jugador_dd2.py --tundra [--vista carpeta]
Gemini llena cada celda igual sea niño o adulto: la estatura de cada uno en el mapa está en `TUNDRA`.

Personajes del bosque (carpeta `Pj bosque/caminar`), igual:
    python tests/herramientas/hojas_jugador_dd2.py --bosque [--vista carpeta]
    python tests/herramientas/hojas_jugador_dd2.py --ladera [--vista carpeta]
    python tests/herramientas/hojas_jugador_dd2.py --rio [--vista carpeta]   (las que ya estén en `Pj rio/caminar`)
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fondos_intro import reducir  # noqa: E402
from retratos_dd2 import a_mayoria, contorno  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / "arte" / "jugador"
PERSONAJES = RAIZ / "assets" / "sprites" / "personajes"
CUADRO = (24, 32)
ALTO_FIGURA = 29


## Hojas con hilos de uno o dos píxeles (el sedal de la caña) que la apertura del recorte borraría.
CON_HILOS: set[str] = {"pescador_del_muelle", "caudal", "tejedor_de_redes"}
## Hojas con palos muy finos que se quedaron rosados del fondo: lo muy magenta se quita y lo poco, se vuelve madera.
SIN_ROSADO: set[str] = {"cazador_de_huesos", "guardian_de_la_lava"}


def con_hilos(figura: np.ndarray, pix: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Devuelve a la figura lo fino que no es magenta y va pegado a ella (sedales, cuerdas) y le quita el rosado
    que le dejó el fondo: esos píxeles pasan a gris con su misma luz."""
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    crudo = ~((r - g > 60) & (b - g > 60))
    etiquetas, _ = ndimage.label(crudo, structure=np.ones((3, 3)))
    pegadas = np.unique(etiquetas[figura & crudo])
    hilos = np.isin(etiquetas, pegadas[pegadas > 0]) & ~figura
    pix = pix.copy()
    rosado = hilos & (r - g > 15) & (b - g > 15)
    gris = ((r + g + b) // 3)[rosado]
    pix[rosado] = np.stack([gris, gris, gris], axis=-1)
    return figura | hilos, pix


def celdas(ruta: Path) -> tuple[np.ndarray, list[list[tuple]]]:
    """La hoja sin el magenta y, por celda de la cuadrícula 3×4, la caja de su figura (todas las manchas de la celda)."""
    pix = np.asarray(Image.open(ruta).convert("RGB")).astype(int)
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    figura = ndimage.binary_opening(~((r - g > 100) & (b - g > 100)), iterations=2)
    if ruta.stem.removesuffix("_caminar") in CON_HILOS:
        figura, pix = con_hilos(figura, pix)
    if ruta.stem.removesuffix("_caminar") in SIN_ROSADO:
        rosado = figura & (r - g > 20) & (b - g > 20)
        figura = figura & ~(rosado & (b - g > 50))
        pix = pix.copy()
        quedan = rosado & figura
        pix[..., 2] = np.where(quedan, (g * 0.6).astype(int), b)
    etiquetas, cuantas = ndimage.label(figura)
    alto, ancho = figura.shape
    cajas: list[list] = [[None] * 3 for _ in range(4)]
    for i, caja in enumerate(ndimage.find_objects(etiquetas)):
        if (etiquetas[caja] == i + 1).sum() < 400:
            continue
        fila = min(3, int((caja[0].start + caja[0].stop) / 2 / (alto / 4)))
        columna = min(2, int((caja[1].start + caja[1].stop) / 2 / (ancho / 3)))
        y0, y1, x0, x1 = caja[0].start, caja[0].stop, caja[1].start, caja[1].stop
        if cajas[fila][columna]:
            a = cajas[fila][columna]
            y0, y1, x0, x1 = min(y0, a[0]), max(y1, a[1]), min(x0, a[2]), max(x1, a[3])
        cajas[fila][columna] = (y0, y1, x0, x1)
    rgba = np.dstack([pix, np.where(figura, 255, 0)]).astype(np.uint8)
    return rgba, cajas


CARPETA_TUNDRA = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Pj tundra" / "caminar"
## Alto en el mapa (px) de la figura de frente quieta, con lo que lleve encima de la cabeza (lanza, cayado, corona).
## El protagonista (15–16 años) mide ALTO_FIGURA; los adultos le sacan cabeza y media o dos píxeles, los ancianos se
## encogen un poco y los niños se quedan por los dos tercios.
TUNDRA: dict[str, int] = {
    # Jóvenes como el protagonista.
    "rival_chico": 29, "rival_chica": 29, "chispa": 25, "hollin": 27,
    # Adultos.
    "madre": 31, "tipo_raro": 31, "harry_tundra": 32, "nevra": 32, "brasa": 32, "pastor_de_mamuts": 32,
    "guardian_del_glaciar": 32, "cazadora_de_paso": 31, "vecino_de_la_salida": 32, "cazador": 32,
    "pescadora_del_hielo": 31, "guerrero_del_hielo": 32, "guerrera_del_hielo": 31, "explorador": 32,
    # Ancianos (Farmsworth es bajito y encorvado).
    "farmsworth": 27, "rufina_tundra": 28, "viejo_pescador": 29, "vecina_tejedora": 28,
    # Niños.
    "nina_del_hielo": 21, "nino_con_mocos": 20, "nino_de_la_tribu": 22,
}


CARPETA_BOSQUE = CARPETA_TUNDRA.parent.parent / "Pj bosque" / "caminar"
BOSQUE: dict[str, int] = {
    "olmo": 31, "bellota": 29, "raiz_hombre": 29, "raiz_mujer": 29, "vecino_de_la_hamaca": 28,
    "recolectora": 29, "musico": 27, "abuelo_de_las_plantas": 25, "nina_con_parasiphon": 21,
    "rufina_bosque": 28, "harry_bosque": 32, "guerrero_del_bosque": 32, "guerrera_del_bosque": 31,
    "cazador_del_bosque": 32,
    # Bosque Hondo (Hito 12): el Explorador con su mochila enorme y la Niña del bosque, de unos 10 años.
    "explorador_del_bosque": 31, "nina_del_bosque": 24,
}
## Hoja → hojas que la usan mientras no tengan la suya (ahora ninguna).
COPIAS_BOSQUE: dict[str, list[str]] = {}

## Refugio del Risco (Hito 11). Rufina y Harry usan sus hojas del bosque (misma ropa en bosque y ladera).
CARPETA_LADERA = CARPETA_TUNDRA.parent.parent / "Pj ladera" / "caminar"
LADERA: dict[str, int] = {
    # Aira es menuda; Terrón, bajo y ancho; la tejedora, anciana encorvada; el niño lleva la corona de plumas.
    "aira": 29, "terron": 28, "terraza_hombre": 31, "terraza_mujer": 30, "vigia_del_risco": 30,
    "nino_con_plumas": 22, "tejedora_de_cuerdas": 26, "guerrero_del_cielo": 33, "guerrera_del_cielo": 31,
    "pastor_de_cabras": 33,
}


## Ríos (Hito 13). Rufina y Harry con su ropa de río: falda de juncos y chaleco rojo; capa verde de hojas enceradas.
CARPETA_RIO = CARPETA_TUNDRA.parent.parent / "Pj rio" / "caminar"
RIO: dict[str, int] = {
    # El Abuelo Remo va encorvado sobre su remo; Don Cambalache es bajito y redondo; la niña salta de balsa en balsa.
    "pescador_del_muelle": 32, "vendedora_de_pescado": 30, "nina_de_las_balsas": 23, "abuelo_remo": 27,
    "don_cambalache": 28, "rufina_rio": 28, "harry_rio": 32,
    # Los líderes de los ríos: Caudal, el más alto del río; Centella, de la estatura de Harry sin el bastón.
    "caudal": 33, "centella": 31,
    # Aldea Tres Ríos, Río Grande y el Pantano. El Tejedor va encorvado; los Estruendo son jóvenes, Bombo grandote.
    "tejedor_de_redes": 29, "remera": 30, "vecina_perdida": 30, "cazador_de_luciernagas": 31, "nino_de_la_aldea": 22,
    "bombo": 31, "platillo": 29, "cascabel": 27, "matraca": 26, "guerrero_del_rio": 32, "guerrera_del_rio": 30,
    "guerrero_de_la_tormenta": 32, "chaman_de_la_tormenta": 31,
    # Los del Pantano: Pandero es alta; la guerrera de la Tormenta, como la del río.
    "pandero": 32, "guerrera_de_la_tormenta": 30,
}


## Desierto (Hito 19). La gente es ruda; el Nómada es alto. El Cazador de las dunas es de Gemini (2026-12-19).
CARPETA_DESIERTO = CARPETA_TUNDRA.parent.parent / "Pj desierto" / "caminar"
DESIERTO: dict[str, int] = {
    "nomada": 33, "mujer_sin_dino": 29, "cazador_de_las_dunas": 31,
    # Oasis Hueso (Hito 20): la Abuela Arena es diminuta; Polvo, bajito; Grava, grandote; Ocre, ancha y fuerte.
    "rufina_desierto": 28, "harry_desierto": 32, "abuela_arena": 23, "aguadora": 29, "nino_del_oasis": 22,
    "polvo": 26, "grava": 33, "ocre": 31, "guerrero_de_la_arena": 32, "guerrera_de_la_arena": 30,
    # Cañón de los Huesos (Hito 21): Espina, alta y flaca; Cardo, un chico; la Cazadora de huesos, fuerte.
    "salitre": 30, "cardo": 27, "espina": 33, "cazadora_de_huesos": 31, "cazador_de_huesos": 32,
    # Forja de Obsidiana (Hito 22): el Aprendiz es un muchacho; Óxido y el Herrero, grandes.
    "herrero": 32, "aprendiz": 28, "oxido": 32, "guerrero_de_la_forja": 32, "guerrera_de_la_forja": 30,
}


## Volcanes (Hito 23 en adelante). Gente presumida con poca ropa; el Bañista y el Guardián, fornidos.
CARPETA_VOLCAN = CARPETA_TUNDRA.parent.parent / "Pj volcan" / "caminar"
VOLCAN: dict[str, int] = {
    # Campos de Ceniza (Hito 23). El Guardián de la lava es de Gemini (2026-12-19).
    "banista": 32, "excursionista": 29, "guardian_de_la_lava": 32,
    # Termas del Vapor (Hito 25): Rufina y Harry bajo sus toldos, la gente de las pozas, Lumbre y los Vapores.
    "rufina_volcan": 28, "harry_volcan": 32, "vecino_arrugado": 29, "senora_del_espejo": 30, "lumbre": 33,
    "bruma": 31, "toalla": 34, "rodaja": 29,
    # Risco de las Fumarolas (Hito 26): el Domador, el Vigía, la Bañista del risco y Céfira.
    "domador_del_viento": 31, "vigia_fumarolas": 32, "banista_risco": 30, "cefira": 30,
    # Ciudad Ceniza (Hito 27): la gente de la plaza y los guerreros de la Lava.
    "joven_presumido": 30, "abuelo_hamaca": 28, "nina_de_las_pozas": 23, "guerrero_de_la_lava": 33,
    "guerrera_de_la_lava": 31,
    # Subida a Tova (Hito 29): Ceniza Vieja, la sabia, menuda y encorvada.
    "ceniza_vieja": 26,
}

## Santuarios de los legendarios (Hito 24). Diseños y hojas de Gemini (2026-12-20).
CARPETA_SANTUARIOS = CARPETA_TUNDRA.parent.parent / "Pj santuarios" / "caminar"
SANTUARIOS: dict[str, int] = {
    # Nevisca es un anciano bajito (a 25 parecía un enano, dijo el autor); los guardianes de la pirámide, fornidos.
    "abuelo_nevisca": 28, "guardian_jaguar": 32, "guardian_aguila": 30, "madre_musgo": 33, "tonalli": 32,
    # Los recolectores del Bosque encantado.
    "recolector": 30, "recolectora_de_savia": 30,
}


## Pueblo Espejismo (Hito 31 en adelante): ancianos sabios con gemas; hojas de Gemini (2026-12-14).
CARPETA_ESPEJISMO = CARPETA_TUNDRA.parent.parent / "Pj espejismo" / "caminar"
ESPEJISMO: dict[str, int] = {
    "anciano_de_las_gemas": 33, "anciana_tejedora": 27, "pulidor": 30, "nina_de_la_cueva": 23,
    "guardiana_del_camino_alto": 32, "rufina_espejismo": 28, "harry_espejismo": 32,
    "jugador_espejismo": 30, "jugadora_espejismo": 30, "madre_espejismo": 31, "sekita": 32,
    # Camino alto (Hito 32): los Guardianes de las gemas, de Gemini (2026-12-20).
    "guardian_de_las_gemas": 33, "guardiana_de_las_gemas": 31,
}


## Personajes cuyo rojo es fino y se pierde al reducir (las franjas del abrigo de Rufina): se refuerza.
REFORZAR_ROJO = {"rufina_tundra"}
PARTE_ROJA = 0.16


def reforzar_rojo(trozo: np.ndarray, figura: np.ndarray) -> np.ndarray:
    """Cada píxel cuya zona tiene al menos PARTE_ROJA de rojo se vuelve rojo (el rojo medio de esa zona)."""
    rgb = trozo[..., :3].astype(int)
    rojo = (rgb[..., 0] > 120) & (rgb[..., 0] - rgb[..., 1] > 70) & (rgb[..., 0] - rgb[..., 2] > 60) & (trozo[..., 3] > 0)
    alto, ancho = figura.shape[:2]
    fy, fx = trozo.shape[0] / alto, trozo.shape[1] / ancho
    salida = figura.copy()
    for j in range(alto):
        for i in range(ancho):
            if figura[j, i, 3] == 0:
                continue
            zona = rojo[int(j * fy):max(int(j * fy) + 1, int((j + 1) * fy)), int(i * fx):max(int(i * fx) + 1, int((i + 1) * fx))]
            if zona.mean() >= PARTE_ROJA:
                ys, xs = np.nonzero(zona)
                salida[j, i, :3] = rgb[int(j * fy) + ys, int(i * fx) + xs].mean(axis=0)
    return salida


def hoja(ruta: Path, alto_figura: int = ALTO_FIGURA, rojo: bool = False) -> Image.Image:
    rgba, cajas = celdas(ruta)
    alto_hoja, ancho_hoja = rgba.shape[:2]
    # Un solo factor para toda la hoja: la figura de frente, quieta, mide `alto_figura`, y ninguna pasa del cuadro.
    frente = cajas[0][0]
    ancho_max = max(c[3] - c[2] for fila in cajas for c in fila)
    factor = max((frente[1] - frente[0]) / alto_figura, ancho_max / CUADRO[0])
    salida = Image.new("RGBA", (CUADRO[0] * 3, CUADRO[1] * 4))
    for fila in range(4):
        quieto = cajas[fila][0]
        celda_x = ancho_hoja / 3
        centro_quieto = (quieto[2] + quieto[3]) / 2 - 0 * celda_x
        pies = max(c[1] for c in cajas[fila])
        for columna in range(3):
            y0, y1, x0, x1 = cajas[fila][columna]
            trozo = rgba[y0:y1, x0:x1]
            alto = max(1, round((y1 - y0) / factor))
            reducida = a_mayoria(trozo, alto)
            if rojo:
                filas = np.nonzero(trozo[..., 3].any(1))[0]
                columnas = np.nonzero(trozo[..., 3].any(0))[0]
                reducida = reforzar_rojo(trozo[filas[0]:filas[-1] + 1, columnas[0]:columnas[-1] + 1], reducida)
            figura = Image.fromarray(contorno(reducida))
            # Posición relativa a la figura quieta de su fila (desplazada a su celda en la hoja del autor).
            centro = (x0 + x1) / 2 - columna * celda_x
            x = round(CUADRO[0] / 2 + (centro - centro_quieto) / factor - figura.width / 2)
            y = round(CUADRO[1] - 1 - (pies - y1) / factor - figura.height)
            x = min(max(0, x), CUADRO[0] - figura.width)
            y = min(max(0, y), CUADRO[1] - figura.height)
            salida.alpha_composite(figura, (columna * CUADRO[0] + x, fila * CUADRO[1] + y))
    return salida


def tundra(vista: Path | None, carpeta: Path = CARPETA_TUNDRA, altos: dict | None = None,
           copias: dict | None = None, nombre_vista: str = "hojas_tundra_x3.png") -> None:
    hechas = []
    for nombre, alto in (TUNDRA if altos is None else altos).items():
        imagen = hoja(carpeta / f"{nombre}_caminar.png", alto, nombre in REFORZAR_ROJO)
        for destino in [nombre, *(copias or {}).get(nombre, [])]:
            imagen.save(PERSONAJES / f"{destino}.png")
        hechas.append((nombre, imagen))
    if vista:
        por_fila = 6
        filas = (len(hechas) + por_fila - 1) // por_fila
        mosaico = Image.new("RGBA", (por_fila * 78, filas * 134), (40, 52, 80, 255))
        for i, (_, imagen) in enumerate(hechas):
            mosaico.alpha_composite(imagen, ((i % por_fila) * 78 + 3, (i // por_fila) * 134 + 3))
        mosaico.resize((mosaico.width * 3, mosaico.height * 3), Image.Resampling.NEAREST).save(vista / nombre_vista)
    print("Listo:", ", ".join(n for n, _ in hechas))


def main() -> None:
    vista = None
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
    if "--tundra" in sys.argv:
        tundra(vista)
        return
    if "--bosque" in sys.argv:
        tundra(vista, CARPETA_BOSQUE, BOSQUE, COPIAS_BOSQUE, "hojas_bosque_x3.png")
        return
    if "--rio" in sys.argv:
        hechos = {n: a for n, a in RIO.items() if (CARPETA_RIO / f"{n}_caminar.png").exists()}
        tundra(vista, CARPETA_RIO, hechos, {}, "hojas_rio_x3.png")
        return
    if "--desierto" in sys.argv:
        hechos = {n: a for n, a in DESIERTO.items() if (CARPETA_DESIERTO / f"{n}_caminar.png").exists()}
        tundra(vista, CARPETA_DESIERTO, hechos, {}, "hojas_desierto_x3.png")
        return
    if "--volcan" in sys.argv:
        hechos = {n: a for n, a in VOLCAN.items() if (CARPETA_VOLCAN / f"{n}_caminar.png").exists()}
        tundra(vista, CARPETA_VOLCAN, hechos, {}, "hojas_volcan_x3.png")
        return
    if "--santuarios" in sys.argv:
        hechos = {n: a for n, a in SANTUARIOS.items() if (CARPETA_SANTUARIOS / f"{n}_caminar.png").exists()}
        tundra(vista, CARPETA_SANTUARIOS, hechos, {}, "hojas_santuarios_x3.png")
        return
    if "--espejismo" in sys.argv:
        hechos = {n: a for n, a in ESPEJISMO.items() if (CARPETA_ESPEJISMO / f"{n}_caminar.png").exists()}
        tundra(vista, CARPETA_ESPEJISMO, hechos, {}, "hojas_espejismo_x3.png")
        return
    if "--ladera" in sys.argv:
        tundra(vista, CARPETA_LADERA, LADERA, {}, "hojas_ladera_x3.png")
        return
    for nombre in ("jugador", "jugadora"):
        imagen = hoja(FUENTE / f"{nombre}_caminar.jpg")
        imagen.save(PERSONAJES / f"{nombre}.png")
        if vista:
            imagen.resize((imagen.width * 5, imagen.height * 5), Image.Resampling.NEAREST).save(vista / f"{nombre}.png")
    fondo = reducir(Image.open(FUENTE / "fondo_elegir.jpg"), (240, 112), 64)
    fondo.save(RAIZ / "assets" / "sprites" / "ui" / "personaje_fondo_dd2.png")
    if vista:
        fondo.resize((720, 336), Image.Resampling.NEAREST).save(vista / "fondo_elegir.png")
    print("Listo: jugador.png, jugadora.png, personaje_fondo_dd2.png")


if __name__ == "__main__":
    main()
