"""Mapas de Dino-dots 2: los dibujos de Gemini pasados al tamaño del juego.

    python tests/herramientas/mapas_dd2.py [nombre ...] [--vista carpeta]

Cada mapa se usa a 480×320 (30×20 casillas de 16 px, la cámara sigue al jugador). A ese tamaño las
proporciones son las de Dino-dots 1: el personaje (24×32) mide unas 2 casillas, un pino unas 3 y una
puerta es más alta que él. Si el dibujo se redujera a una sola pantalla de 240×160, las puertas y
las tiendas quedarían más pequeñas que el personaje.

Los interiores (casas, cuevas, tiendas) van como en Dino-dots 1: una sola pantalla de 240×160
(15×10 casillas), fija, con el jugador moviéndose encima. Un exterior grande puede ir a 720×480 (45×30 casillas) si se anota en TAMANOS: el dibujo de Gemini
debe tener entonces más cosas pintadas a la misma escala, no cosas más grandes. Más grande que eso no:
una zona amplia se parte en varios mapas unidos por salidas (como glaciar_1, _2 y _3).

- Entrada: `~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Mapas <zona>/<nombre>.png` (proporción 3:2).
- Salida:  `assets/sprites/mapas/<nombre>.png` (480×320, o el tamaño de TAMANOS).
- Fondos de combate (`combate_<nombre>.png` en la misma carpeta) → `assets/sprites/ui/combate_<nombre>.png`
  (240×160, una sola pantalla; las plataformas van pintadas donde las espera PantallaCombate).
- Con `--vista`, guarda además `<nombre>_cuadricula.png` (el doble de grande, con la cuadrícula
  numerada) para escribir las colisiones en `generar_niveles.gd`.

Dos maneras de leer el dibujo:
- **Pixel art de píxel grande (la buena, como Dino-dots 1)**: si existe `<nombre>_pixel.png`, Gemini
  dibujó la pantalla con píxeles gordos y fijos (unos 10 px de imagen por píxel de juego en un
  interior, unos 5 en un mapa de 480×320). Se busca el tamaño y la fase de esa cuadrícula y se toma
  un color por celda: salen los píxeles que dibujó, sin mezclar nada.
- **Ilustración fina (la vieja)**: cada píxel nuevo toma el color que más cubre su zona. Pierde
  detalle: es solo para el arte que aún no se ha rehecho.
En los dos casos el resultado se ajusta a una paleta corta sin tramado.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance

RAIZ = Path(__file__).resolve().parents[2]
UI = RAIZ / "assets" / "sprites" / "ui"
TAMANO_COMBATE = (240, 160)
COMBATES = {"combate_tundra": "Mapas tundra", "combate_barranco": "Mapas tundra", "combate_colmillo": "Mapas tundra",
            "combate_glaciar": "Mapas tundra", "combate_bosque": "Mapas bosque", "combate_olmo": "Mapas bosque",
            "combate_risco": "Mapas bosque", "combate_aira": "Mapas bosque",
            "combate_hondo": "Mapas bosque", "combate_rio": "Mapas rios", "combate_caudal": "Mapas rios",
            "combate_pantano": "Mapas rios", "combate_centella": "Mapas rios",
            "combate_dunas": "Mapas desierto", "combate_ocre": "Mapas desierto",
            "combate_canon": "Mapas desierto", "combate_oxido": "Mapas desierto",
            "combate_ceniza": "Mapas volcanes", "combate_cumbre": "Mapas santuarios",
            "combate_encantado": "Mapas santuarios", "combate_piramide": "Mapas santuarios",
            "combate_termas": "Mapas volcanes", "combate_fumarolas": "Mapas volcanes",
            "combate_lumbre": "Mapas volcanes", "combate_crater": "Mapas volcanes",
            "combate_espejismo": "Mapas espejismo", "combate_cima": "Mapas espejismo"}
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion"
SALIDA = RAIZ / "assets" / "sprites" / "mapas"
TAMANO = (480, 320)
CASILLA = 16
COLORES = 96
## Paleta del pixel art de píxel grande (Gemini usa pocos; esto solo limpia el ruido del JPEG/PNG).
COLORES_PIXEL = 64

## Mapa → carpeta de Gemini.
MAPAS = {
    "velecium": "Mapas tundra",
    "velecium_cueva": "Mapas tundra",
    "velecium_tienda": "Mapas tundra",
    "deshielo": "Mapas tundra",
    "barranco": "Mapas tundra",
    "colmillo_blanco": "Mapas tundra",
    "glaciar_1": "Mapas tundra",
    "glaciar_2": "Mapas tundra",
    "glaciar_3": "Mapas tundra",
    "raiz_afueras": "Mapas bosque",
    "aldea_raiz": "Mapas bosque",
    "gran_arbol_copa": "Mapas bosque",
    "risco_sendero": "Mapas bosque",
    "refugio_risco": "Mapas bosque",
    "risco_cima": "Mapas bosque",
    "bosque_hondo_1": "Mapas bosque",
    "bosque_hondo_2": "Mapas bosque",
    "puerto_junco": "Mapas rios",
    "aldea_tres_rios": "Mapas rios",
    "rio_grande": "Mapas rios",
    "boca_gran_lago": "Mapas rios",
    "boca_gran_lago_abierto": "Mapas rios",
    "pantano_relampago": "Mapas rios",
    "pantano_relampago_luz": "Mapas rios",
    "dunas_blancas": "Mapas desierto",
    "oasis_hueso": "Mapas desierto",
    "canon_huesos": "Mapas desierto",
    "canon_huesos_abierto": "Mapas desierto",
    "forja_obsidiana": "Mapas desierto",
    "forja_obsidiana_fuego": "Mapas desierto",
    "oasis_hueso_agua": "Mapas desierto",
    "campos_de_ceniza": "Mapas volcanes",
    "termas_del_vapor": "Mapas volcanes",
    "termas_del_vapor_abiertas": "Mapas volcanes",
    "risco_fumarolas": "Mapas volcanes",
    "ciudad_ceniza": "Mapas volcanes",
    "ciudad_ceniza_sin_cueva": "Mapas volcanes",
    "subida_tova": "Mapas volcanes",
    "crater_tova": "Mapas volcanes",
    "pueblo_espejismo": "Mapas espejismo",
    "camino_alto": "Mapas espejismo",
    "cima_de_las_gemas": "Mapas espejismo",
    # Santuarios de los legendarios (tras el 6.º líder).
    "lago_cumbre": "Mapas santuarios",
    "cima_helada": "Mapas santuarios",
    "bosque_encantado": "Mapas santuarios",
    "piramide_lago": "Mapas santuarios",
    "bosque_hondo_2_abierto": "Mapas bosque",
    # Interiores de las casas abiertas (Hito 11): el mismo dibujo sirve a varias puertas.
    "tienda_bosque": "Mapas interiores",
    "almacen_bosque": "Mapas interiores",
    "tienda_risco": "Mapas interiores",
    "cueva_risco": "Mapas interiores",
    "cueva_risco_2": "Mapas interiores",
    "tienda_rio": "Mapas interiores",
    "cabana_remo": "Mapas interiores",
    "tienda_desierto": "Mapas interiores",
    "almacen_desierto": "Mapas interiores",
}
## Mapas que no van al tamaño normal: nombre → (ancho, alto) en px, múltiplos de 16 y en 3:2.
## Interiores: 240×160 (una pantalla fija). Exteriores grandes: hasta 720×480.
TAMANOS: dict[str, tuple] = {"velecium_cueva": (240, 160), "velecium_tienda": (240, 160), "tienda_bosque": (240, 160),
                             "almacen_bosque": (240, 160), "tienda_risco": (240, 160), "cueva_risco": (240, 160),
                             "cueva_risco_2": (240, 160), "tienda_rio": (240, 160), "cabana_remo": (240, 160),
                             "tienda_desierto": (240, 160), "almacen_desierto": (240, 160),
                             # A 480×320 la choza de Nevisca quedaba del alto del jugador.
                             "lago_cumbre": (720, 480)}
## Dibujos con mucho detalle fino (líneas de 1-2 px de juego): votar por mayoría borra esas líneas y deja manchas;
## se reducen con Lanczos, un poco de nitidez y la paleta corta sin tramado (los anillos y tablones siguen nítidos).
DETALLADOS = {"combate_olmo"}


def a_mayoria(pix: np.ndarray, ancho: int, alto: int) -> np.ndarray:
    """Reduce votando: cada píxel nuevo es el color (agrupado de 16 en 16) que más cubre su zona."""
    fy, fx = pix.shape[0] / alto, pix.shape[1] / ancho
    grupos = (pix // 16).astype(np.int32)
    claves = (grupos[..., 0] << 8) | (grupos[..., 1] << 4) | grupos[..., 2]
    salida = np.zeros((alto, ancho, 3), np.uint8)
    for j in range(alto):
        y0, y1 = int(j * fy), max(int(j * fy) + 1, int((j + 1) * fy))
        for i in range(ancho):
            x0, x1 = int(i * fx), max(int(i * fx) + 1, int((i + 1) * fx))
            zona = claves[y0:y1, x0:x1].ravel()
            valores, cuentas = np.unique(zona, return_counts=True)
            ganador = valores[np.argmax(cuentas)]
            salida[j, i] = pix[y0:y1, x0:x1].reshape(-1, 3)[zona == ganador].mean(axis=0)
    return salida


def _periodo(perfil: np.ndarray, desde: float, hasta: float, paso: float) -> tuple:
    """El periodo (y su fase) que más se repite en un perfil de bordes."""
    n = np.arange(len(perfil))
    mejor = (0.0, desde, 0.0)
    for p in np.arange(desde, hasta, paso):
        c = (perfil * np.exp(-2j * np.pi * n / p)).sum()
        if abs(c) > mejor[0]:
            mejor = (abs(c), p, np.angle(c))
    return mejor[1], mejor[2]


def cuadricula_nativa(pix: np.ndarray, aprox: float) -> np.ndarray:
    """Un color por celda de la cuadrícula de pixel art del dibujo (`aprox`: tamaño esperado de la celda)."""
    a = pix.astype(float)
    centros = []
    for eje in (0, 1):
        bordes = np.abs(np.diff(a, axis=eje)).sum(2)
        perfil = bordes.mean(1 if eje == 0 else 0)
        perfil = perfil - perfil.mean()
        # Primero a grandes pasos (Gemini no siempre usa el tamaño pedido) y luego fino.
        p, _ = _periodo(perfil, aprox * 0.6, aprox * 1.6, 0.02)
        p, angulo = _periodo(perfil, p * 0.985, p * 1.015, 0.001)
        inicio = (-angulo / (2 * np.pi) * p) % p + 0.5
        largo = a.shape[eje]
        centros.append([c for c in (inicio + (k + 0.5) * p for k in range(-1, int(largo / p) + 1)) if 1 < c < largo - 2])
    r = max(1, int(aprox * 0.22))
    salida = np.zeros((len(centros[0]), len(centros[1]), 3), np.uint8)
    for j, y in enumerate(centros[0]):
        for i, x in enumerate(centros[1]):
            celda = a[max(0, int(y) - r):int(y) + r + 1, max(0, int(x) - r):int(x) + r + 1]
            salida[j, i] = np.median(celda.reshape(-1, 3), axis=0)
    return salida


def ajustar_borde(pix: np.ndarray, tamano: tuple) -> np.ndarray:
    """Recorta o repite el borde (repartido a los dos lados) hasta `tamano`, sin estirar píxeles."""
    for eje, objetivo in ((0, tamano[1]), (1, tamano[0])):
        falta = objetivo - pix.shape[eje]
        if falta > 0:
            pix = np.pad(pix, [(falta // 2, falta - falta // 2) if e == eje else (0, 0) for e in range(3)], mode="edge")
        elif falta < 0:
            inicio = -falta // 2
            pix = pix.take(range(inicio, inicio + objetivo), axis=eje)
    return pix


## Dibujos retocados después (archivo nuevo junto al del autor, que no se toca): el Lago de la Cumbre con el alud
## que tapa el sendero del sur (Gemini, 2026-12-20).
FUENTES: dict[str, str] = {"lago_cumbre": "lago_cumbre_alud"}


def reducir(nombre: str, tamano: tuple = TAMANO) -> Image.Image:
    carpeta = ORIGEN / {**MAPAS, **COMBATES}[nombre]
    pixel = carpeta / ("%s_pixel.png" % nombre)
    if pixel.exists():
        pix = np.asarray(Image.open(pixel).convert("RGB"))
        nativa = cuadricula_nativa(pix, pix.shape[1] / tamano[0])
        alto, ancho = nativa.shape[:2]
        if (ancho, alto) != tuple(tamano):
            print("  ojo: %s_pixel trae %d×%d píxeles y el juego usa %d×%d; se ajusta" % (nombre, ancho, alto, *tamano))
        if abs(ancho - tamano[0]) <= 4 and abs(alto - tamano[1]) <= 4:
            imagen = Image.fromarray(ajustar_borde(nativa, tamano))
        else:
            imagen = Image.fromarray(nativa).resize(tamano, Image.NEAREST)
        return imagen.quantize(COLORES_PIXEL, Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    ruta = carpeta / ("%s.png" % FUENTES.get(nombre, nombre))
    pix = np.asarray(Image.open(ruta).convert("RGB"))
    proporcion = pix.shape[1] / pix.shape[0]
    if abs(proporcion - 1.5) > 0.02:
        print("  ojo: %s no es 3:2 (%d×%d); se estira" % (nombre, pix.shape[1], pix.shape[0]))
    if nombre in DETALLADOS:
        fino = ImageEnhance.Sharpness(Image.fromarray(pix).resize(tamano, Image.LANCZOS)).enhance(1.6)
        return fino.quantize(COLORES, Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    reducido = Image.fromarray(a_mayoria(pix, *tamano))
    return reducido.quantize(COLORES, Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")


def cuadricula(mapa: Image.Image) -> Image.Image:
    """El mapa al doble con la cuadrícula de casillas y sus números (columna arriba, fila a la izquierda)."""
    grande = mapa.resize((mapa.width * 2, mapa.height * 2), Image.NEAREST).convert("RGBA")
    capa = Image.new("RGBA", grande.size)
    dibujo = ImageDraw.Draw(capa)
    paso = CASILLA * 2
    for x in range(0, grande.width, paso):
        dibujo.line([(x, 0), (x, grande.height)], fill=(255, 0, 0, 90))
        dibujo.text((x + 2, 1), str(x // paso), fill=(255, 255, 0, 255))
    for y in range(0, grande.height, paso):
        dibujo.line([(0, y), (grande.width, y)], fill=(255, 0, 0, 90))
        dibujo.text((1, y + 2), str(y // paso), fill=(255, 255, 0, 255))
    return Image.alpha_composite(grande, capa).convert("RGB")


def main() -> None:
    argumentos = sys.argv[1:]
    vista = None
    if "--vista" in argumentos:
        i = argumentos.index("--vista")
        vista = Path(argumentos[i + 1])
        del argumentos[i:i + 2]
    todos = {**MAPAS, **COMBATES}
    nombres = argumentos or [n for n in todos if (ORIGEN / todos[n] / ("%s.png" % n)).exists()]
    for nombre in nombres:
        if nombre in COMBATES:
            reducir(nombre, TAMANO_COMBATE).save(UI / ("%s.png" % nombre))
            print("ui/%s.png" % nombre)
            continue
        mapa = reducir(nombre, TAMANOS.get(nombre, TAMANO))
        mapa.save(SALIDA / ("%s.png" % nombre))
        print("mapas/%s.png" % nombre)
        if vista is not None:
            cuadricula(mapa).save(vista / ("%s_cuadricula.png" % nombre))


if __name__ == "__main__":
    main()
