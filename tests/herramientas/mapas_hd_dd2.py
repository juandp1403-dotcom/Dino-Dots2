"""Mapas de Dino-dots 2 en HD: el dibujo del autor a 4 píxeles reales por píxel del juego.

    python tests/herramientas/mapas_hd_dd2.py [nombre ...]

Interiores (960×640) y exteriores (1920×1280, el doble de un mapa de 480×320): el exterior reducido a
480×320 se veía con menos calidad que los personajes (que ya van en HD).

Al bajar un interior a 240×160 (mapas_dd2.py) se pierden las pinturas de las paredes, las redes de la
mesa y lo que hay en los estantes. Con la versión HD (960×640, TexturaHD), NivelDD2 dibuja el fondo
con todo su detalle sin cambiar las casillas ni las colisiones (mide lo mismo en píxeles del juego).
Entrada: ~/Pictures/Imagenes Dino-dots/Imagenes evolucion/Mapas <zona>/<nombre>.png (proporción 3:2).
Salida:  assets/sprites_hd/mapas/<nombre>.png
"""
import base64
import re
import struct
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion"
SALIDA = RAIZ / "assets" / "sprites_hd" / "mapas"
INTERIORES = {"velecium_cueva": "Mapas tundra", "velecium_tienda": "Mapas tundra", "tienda_bosque": "Mapas interiores",
              "almacen_bosque": "Mapas interiores", "tienda_risco": "Mapas interiores", "cueva_risco": "Mapas interiores",
              "cueva_risco_2": "Mapas interiores", "tienda_rio": "Mapas interiores",
              "cabana_remo": "Mapas interiores", "tienda_desierto": "Mapas interiores",
              "almacen_desierto": "Mapas interiores"}
EXTERIORES = {"velecium": "Mapas tundra", "deshielo": "Mapas tundra", "barranco": "Mapas tundra",
              "colmillo_blanco": "Mapas tundra", "glaciar_1": "Mapas tundra", "glaciar_2": "Mapas tundra",
              "glaciar_3": "Mapas tundra", "raiz_afueras": "Mapas bosque", "aldea_raiz": "Mapas bosque", "gran_arbol_copa": "Mapas bosque",
              "risco_sendero": "Mapas bosque", "refugio_risco": "Mapas bosque", "risco_cima": "Mapas bosque",
              "bosque_hondo_1": "Mapas bosque", "bosque_hondo_2": "Mapas bosque",
              "puerto_junco": "Mapas rios", "aldea_tres_rios": "Mapas rios", "rio_grande": "Mapas rios", "boca_gran_lago": "Mapas rios", "boca_gran_lago_abierto": "Mapas rios",
              "pantano_relampago": "Mapas rios",
              "pantano_relampago_luz": "Mapas rios", "dunas_blancas": "Mapas desierto",
              "oasis_hueso": "Mapas desierto", "oasis_hueso_agua": "Mapas desierto",
              "canon_huesos": "Mapas desierto", "canon_huesos_abierto": "Mapas desierto",
              "forja_obsidiana": "Mapas desierto", "forja_obsidiana_fuego": "Mapas desierto",
              "campos_de_ceniza": "Mapas volcanes", "lago_cumbre": "Mapas santuarios",
              "cima_helada": "Mapas santuarios", "bosque_encantado": "Mapas santuarios",
              "piramide_lago": "Mapas santuarios", "bosque_hondo_2_abierto": "Mapas bosque",
              "termas_del_vapor": "Mapas volcanes", "termas_del_vapor_abiertas": "Mapas volcanes",
              "risco_fumarolas": "Mapas volcanes", "ciudad_ceniza": "Mapas volcanes",
              "ciudad_ceniza_sin_cueva": "Mapas volcanes", "subida_tova": "Mapas volcanes",
              "crater_tova": "Mapas volcanes", "pueblo_espejismo": "Mapas espejismo",
              "camino_alto": "Mapas espejismo", "cima_de_las_gemas": "Mapas espejismo"}
## Dibujos retocados (archivo nuevo junto al del autor): el lago con el alud del sur (mapas_dd2.FUENTES).
FUENTES: dict[str, str] = {"lago_cumbre": "lago_cumbre_alud"}
TAMANO_HD = (960, 640)
TAMANO_HD_EXTERIOR = (1920, 1280)
## Píxeles HD por casilla (16 píxeles del juego).
CASILLA_HD = 64
## La mesa de piedra del laboratorio (velecium_tienda): el dibujo trae tres rollos de red encima, pero las tres
## redes con los iniciales las pone el nivel (velecium_tienda.gd). Gemini redibujó ese trozo con la mesa vacía
## (velecium_tienda_mesa_vacia.png, del recorte RECORTE_MESA, con la mesa en el mismo sitio) y se pega solo sobre
## la mesa y los rollos (ZONA_MESA), con el borde suave.
RECORTE_MESA = (360, 200, 610, 340)  # x0, y0, x1, y1 en píxeles HD (960×640)
MESA_VACIA = ORIGEN / "Mapas tundra" / "velecium_tienda_mesa_vacia.png"


## Lo que se reemplaza dentro del recorte: la mesa y lo que asoma de los rollos por detrás (x0, y0, x1, y1 en HD).
ZONA_MESA = (372, 226, 592, 326)


def vaciar_mesa(imagen: Image.Image) -> Image.Image:
    x0, y0, x1, y1 = RECORTE_MESA
    ancho, alto = x1 - x0, y1 - y0
    original = np.asarray(imagen.crop(RECORTE_MESA).convert("RGB")).astype(float)
    vacia = np.asarray(Image.open(MESA_VACIA).convert("RGB").resize((ancho, alto), Image.LANCZOS)).astype(float)
    zona = np.zeros((alto, ancho))
    zx0, zy0, zx1, zy1 = ZONA_MESA
    zona[zy0 - y0:zy1 - y0, zx0 - x0:zx1 - x0] = 1.0
    suave = ndimage.gaussian_filter(zona, 3.0)[..., None]
    mezcla = original * (1 - suave) + vacia * suave
    imagen = imagen.copy()
    imagen.paste(Image.fromarray(np.clip(mezcla, 0, 255).astype(np.uint8)), (x0, y0))
    return imagen


def celdas_hierba(nombre: str) -> list[tuple[int, int]]:
    """Las casillas de la capa HierbaAlta de scenes/niveles/<nombre>.tscn (formato de TileMapLayer:
    2 bytes de cabecera y 12 por celda, que empieza con x, y en int16)."""
    escena = (RAIZ / "scenes" / "niveles" / f"{nombre}.tscn").read_text(encoding="utf-8")
    hallado = re.search(r'\[node name="HierbaAlta".*?tile_map_data = PackedByteArray\("([^"]+)"\)', escena, re.S)
    if hallado is None:
        return []
    datos = base64.b64decode(hallado.group(1))
    return [struct.unpack_from("<hh", datos, 2 + i * 12) for i in range((len(datos) - 2) // 12)]


def achicar_pasto(nombre: str):
    """Gemini pinta la hierba alta en matas de 2×2 casillas, más grandes que la gente. Se deja la misma
    zona, pero cada casilla lleva la mata de su bloque de 2×2 a la mitad: una mata por casilla."""
    def retocar(imagen: Image.Image) -> Image.Image:
        original = imagen.copy()
        borde = 6  # el borde del bloque trae trozos de las matas vecinas: se deja fuera
        for x, y in celdas_hierba(nombre):
            bx, by = x // 2 * 2, y // 2 * 2
            bloque = original.crop((bx * CASILLA_HD + borde, by * CASILLA_HD + borde,
                    (bx + 2) * CASILLA_HD - borde, (by + 2) * CASILLA_HD - borde))
            mata = bloque.resize((CASILLA_HD, CASILLA_HD), Image.LANCZOS)
            if (x * 7 + y * 13) % 3 == 0:  # unas miran al otro lado: que no parezca un sello repetido
                mata = mata.transpose(Image.FLIP_LEFT_RIGHT)
            imagen.paste(mata, (x * CASILLA_HD, y * CASILLA_HD))
        return imagen
    return retocar


# El Barranco no se retoca: su hierba ya viene en matas de una casilla, más bajas que la gente.
RETOQUES = {"velecium_tienda": vaciar_mesa, "deshielo": achicar_pasto("deshielo")}


def main() -> None:
    SALIDA.mkdir(parents=True, exist_ok=True)
    mapas = INTERIORES | EXTERIORES
    for nombre in sys.argv[1:] or list(mapas):
        imagen = Image.open(ORIGEN / mapas[nombre] / f"{FUENTES.get(nombre, nombre)}.png").convert("RGB")
        tamano = TAMANO_HD_EXTERIOR if nombre in EXTERIORES else TAMANO_HD
        normal = RAIZ / "assets" / "sprites" / "mapas" / f"{nombre}.png"
        if nombre in EXTERIORES and normal.exists():   # los exteriores grandes (TAMANOS de mapas_dd2.py): ×4
            tamano = tuple(4 * lado for lado in Image.open(normal).size)
        if imagen.size != tamano:
            imagen = imagen.resize(tamano, Image.LANCZOS)
        if nombre in RETOQUES:
            imagen = RETOQUES[nombre](imagen)
        imagen.save(SALIDA / f"{nombre}.png")
        print(nombre, "->", (SALIDA / f"{nombre}.png").relative_to(RAIZ))


if __name__ == "__main__":
    main()
