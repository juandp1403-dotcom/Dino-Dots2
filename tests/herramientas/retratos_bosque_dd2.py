"""Retratos de combate de la gente del bosque que lucha, desde los diseños del autor
(`arte/referencias/personajes/bosque/`, de `referencias_bosque_dd2.py`; los guerreros, de su diseño de Gemini): 88 px de alto en el juego.

    python tests/herramientas/retratos_bosque_dd2.py [--ladera | --rio | --desierto | --volcan | --santuarios | --espejismo]

- assets/sprites/personajes/retratos/<hoja>.png: por mayoría de color, paleta corta y contorno (como la tundra).
- assets/sprites_hd/personajes/retratos/<hoja>.png: ×4, Lanczos con el borde duro.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dinos_hd_dd2 as hd  # noqa: E402
from personajes_hd_dd2 import limpia  # noqa: E402
from retratos_dd2 import a_mayoria, contorno, paleta_corta, sin_magenta  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
REFERENCIAS = RAIZ / "arte" / "referencias" / "personajes" / "bosque"
ALTO = 88
## Los que no están en la hoja del autor: su diseño de Gemini (fondo magenta).
DISENOS = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Pj bosque" / "caminar"
CON_DISENO = {"guerrero_del_bosque", "guerrera_del_bosque", "cazador_del_bosque", "explorador_del_bosque", "nina_del_bosque"}
## Los que luchan en el Hito 10 (hoja → alto en px del juego).
LUCHAN = {"olmo": 88, "bellota": 88, "raiz_hombre": 88, "raiz_mujer": 88, "guerrero_del_bosque": 88,
          "guerrera_del_bosque": 88, "recolectora": 88, "cazador_del_bosque": 88,
          "explorador_del_bosque": 88, "nina_del_bosque": 80}
## Refugio del Risco (Hito 11): la gente de la hoja del autor sale de REFERENCIAS; los guerreros del Cielo y el
## pastor, de su diseño de Gemini en «Pj ladera».
DISENOS_LADERA = DISENOS.parent.parent / "Pj ladera" / "caminar"
CON_DISENO_LADERA = {"guerrero_del_cielo", "guerrera_del_cielo", "pastor_de_cabras"}
LUCHAN_LADERA = {"aira": 88, "terron": 88, "terraza_hombre": 88, "terraza_mujer": 88, "vigia_del_risco": 88,
                 "guerrero_del_cielo": 88, "guerrera_del_cielo": 88, "pastor_de_cabras": 88}

## Puerto Junco (Hito 13): del dibujo del autor en «Pj rio», recortado por referencias_rio_dd2.py.
REFERENCIAS_RIO = REFERENCIAS.parent / "rio"
## Diseños de Gemini sobre magenta de la gente de los ríos (si existe el de alguien, el retrato sale de ahí).
DISENOS_RIO = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Pj rio" / "disenos"
LUCHAN_RIO = {"pescador_del_muelle": 88, "nina_de_las_balsas": 80, "caudal": 88, "centella": 88,
              "tejedor_de_redes": 88, "remera": 88, "cazador_de_luciernagas": 88,
              "bombo": 88, "platillo": 74, "cascabel": 70, "matraca": 72, "guerrero_del_rio": 88, "guerrera_del_rio": 84,
              "guerrero_de_la_tormenta": 88, "chaman_de_la_tormenta": 88,
              "pandero": 88, "guerrera_de_la_tormenta": 84}

## Desierto (Hito 19): todos desde su diseño de Gemini sobre magenta («Pj desierto/disenos»).
DISENOS_DESIERTO = DISENOS_RIO.parent.parent / "Pj desierto" / "disenos"
LUCHAN_DESIERTO = {"nomada": 88, "cazador_de_las_dunas": 86, "polvo": 78, "grava": 88, "ocre": 86,
                   "guerrero_de_la_arena": 88, "guerrera_de_la_arena": 84,
                   "salitre": 84, "cardo": 80, "espina": 90, "cazador_de_huesos": 88,
                   "aprendiz": 82, "oxido": 88, "guerrero_de_la_forja": 88, "guerrera_de_la_forja": 84}
## Volcanes (Hito 23 en adelante): desde su diseño de Gemini sobre magenta («Pj volcan/disenos»).
DISENOS_VOLCAN = DISENOS_DESIERTO.parent.parent / "Pj volcan" / "disenos"
LUCHAN_VOLCAN = {"banista": 88, "excursionista": 84, "guardian_de_la_lava": 88, "bruma": 86, "toalla": 90, "rodaja": 82,
                 "lumbre": 88, "domador_del_viento": 86, "vigia_fumarolas": 90, "banista_risco": 84, "cefira": 86,
                 "guerrero_de_la_lava": 90, "guerrera_de_la_lava": 86}
## Santuarios (Hito 24): los guardianes de la pirámide («Pj santuarios/disenos»).
DISENOS_SANTUARIOS = DISENOS_VOLCAN.parent.parent / "Pj santuarios" / "disenos"
LUCHAN_SANTUARIOS = {"guardian_jaguar": 88, "guardian_aguila": 84, "recolector": 86, "recolectora_de_savia": 84}
## Pueblo Espejismo (Hito 32): los Guardianes de las gemas del Camino alto («Pj espejismo/disenos»).
DISENOS_ESPEJISMO = DISENOS_VOLCAN.parent.parent / "Pj espejismo" / "disenos"
LUCHAN_ESPEJISMO = {"guardian_de_las_gemas": 90, "guardiana_de_las_gemas": 86, "sekita": 90}
## Sin diseño suelto: el retrato sale de la figura de frente de su hoja de caminar (celdas de 288 px).
CAMINAR_DESIERTO = DISENOS_DESIERTO.parent / "caminar"


def diseno(ruta: Path) -> np.ndarray:
    """El diseño en RGBA: sobre magenta (Gemini) o sobre el gris de las hojas del autor."""
    if not ruta.exists():
        from scipy import ndimage
        hoja = np.asarray(Image.open(CAMINAR_DESIERTO / f"{ruta.stem}_caminar.png").convert("RGB")).astype(int)
        pix = hoja[0:288, 288:576]
        r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
        figura = ndimage.binary_opening(~((r - g > 100) & (b - g > 100)), iterations=1)
        return np.dstack([pix, np.where(figura, 255, 0)]).astype(np.uint8)
    pix = np.asarray(Image.open(ruta).convert("RGB")).astype(int)
    r, g, b = pix[2, 2]
    if r - g > 100 and b - g > 100:
        return sin_magenta(ruta)
    from referencias_rio_dd2 import recortar
    return recortar(pix)


def main() -> None:
    todos = {**LUCHAN, **LUCHAN_LADERA, **LUCHAN_RIO, **LUCHAN_DESIERTO, **LUCHAN_VOLCAN, **LUCHAN_SANTUARIOS,
             **LUCHAN_ESPEJISMO}
    if "--ladera" in sys.argv:
        todos = LUCHAN_LADERA
    if "--rio" in sys.argv:
        todos = LUCHAN_RIO
    if "--desierto" in sys.argv:
        todos = LUCHAN_DESIERTO
    if "--volcan" in sys.argv:
        todos = LUCHAN_VOLCAN
    if "--santuarios" in sys.argv:
        todos = LUCHAN_SANTUARIOS
    if "--espejismo" in sys.argv:
        todos = LUCHAN_ESPEJISMO
    for hoja, alto in todos.items():
        if hoja in LUCHAN_ESPEJISMO:
            fig = limpia(diseno(DISENOS_ESPEJISMO / f"{hoja}.png"))
        elif hoja in LUCHAN_SANTUARIOS:
            fig = limpia(diseno(DISENOS_SANTUARIOS / f"{hoja}.png"))
        elif hoja in LUCHAN_VOLCAN:
            fig = limpia(diseno(DISENOS_VOLCAN / f"{hoja}.png"))
        elif hoja in LUCHAN_DESIERTO:
            fig = limpia(diseno(DISENOS_DESIERTO / f"{hoja}.png"))
        elif hoja in LUCHAN_RIO and (DISENOS_RIO / f"{hoja}.png").exists():
            # Diseño de Gemini sobre magenta: para los que el fondo gris del autor no deja recortar bien.
            fig = limpia(sin_magenta(DISENOS_RIO / f"{hoja}.png"))
        elif hoja in CON_DISENO | CON_DISENO_LADERA:
            carpeta_diseno = DISENOS_LADERA if hoja in CON_DISENO_LADERA else DISENOS
            fig = limpia(sin_magenta(carpeta_diseno / f"{hoja}.png"))
        else:
            carpeta_ref = REFERENCIAS_RIO if hoja in LUCHAN_RIO else REFERENCIAS
            fig = limpia(np.asarray(Image.open(carpeta_ref / f"{hoja}.png").convert("RGBA")))
        normal = contorno(paleta_corta(a_mayoria(fig, alto)))
        grande = hd.a_multiplo(hd.escalar(fig, alto * hd.ESCALA / fig.shape[0]))
        for carpeta, imagen in (("sprites", normal), ("sprites_hd", grande)):
            ruta = RAIZ / "assets" / carpeta / "personajes" / "retratos" / f"{hoja}.png"
            Image.fromarray(imagen).save(ruta)
        print(hoja, normal.shape[1], "×", normal.shape[0], "| HD", grande.shape[1], "×", grande.shape[0])


if __name__ == "__main__":
    main()
