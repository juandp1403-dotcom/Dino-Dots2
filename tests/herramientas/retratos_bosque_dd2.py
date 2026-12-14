"""Retratos de combate de la gente del bosque que lucha, desde los diseños del autor
(`arte/referencias/personajes/bosque/`, de `referencias_bosque_dd2.py`; los guerreros, de su diseño de Gemini): 88 px de alto en el juego.

    python tests/herramientas/retratos_bosque_dd2.py [--ladera]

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


def main() -> None:
    todos = {**LUCHAN, **LUCHAN_LADERA}
    if "--ladera" in sys.argv:
        todos = LUCHAN_LADERA
    for hoja, alto in todos.items():
        if hoja in CON_DISENO | CON_DISENO_LADERA:
            carpeta_diseno = DISENOS_LADERA if hoja in CON_DISENO_LADERA else DISENOS
            fig = limpia(sin_magenta(carpeta_diseno / f"{hoja}.png"))
        else:
            fig = limpia(np.asarray(Image.open(REFERENCIAS / f"{hoja}.png").convert("RGBA")))
        normal = contorno(paleta_corta(a_mayoria(fig, alto)))
        grande = hd.a_multiplo(hd.escalar(fig, alto * hd.ESCALA / fig.shape[0]))
        for carpeta, imagen in (("sprites", normal), ("sprites_hd", grande)):
            ruta = RAIZ / "assets" / carpeta / "personajes" / "retratos" / f"{hoja}.png"
            Image.fromarray(imagen).save(ruta)
        print(hoja, normal.shape[1], "×", normal.shape[0], "| HD", grande.shape[1], "×", grande.shape[0])


if __name__ == "__main__":
    main()
