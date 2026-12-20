"""Retratos del protagonista de Dino-dots 2 (chico y chica) para la pantalla de elegir personaje.

    python tests/herramientas/retratos_dd2.py

Las referencias del autor (`arte/referencias/personajes/tundra/jugador.png` y `jugadora.png`) son pixel art ampliado
(cada píxel mide unos 8 px). Primero se recuperan sus píxeles exactos (`referencias.nativa`, ~130 px de alto) y
después se llevan al tamaño de la pantalla por mayoría de color (no promediando, que emborrona), con contorno oscuro
de 1 px en todo el borde, como pide la guía de pixel art.

Salida en assets/sprites/personajes/retratos/jugador.png y jugadora.png (88 px de alto).

También hace los retratos de combate de los personajes de la tundra que tienen referencia (`NPC_TUNDRA`):
    python tests/herramientas/retratos_dd2.py --tundra [--vista carpeta]
"""

import sys
from collections import Counter
from pathlib import Path

import numpy as np
from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / "herramientas"))
from referencias import _cuadricula  # noqa: E402

FUENTE = RAIZ / "arte" / "referencias" / "personajes" / "tundra"
SALIDA = RAIZ / "assets" / "sprites" / "personajes" / "retratos"
ALTO = 88
CELDA = 8.0


def nativa_rgba(ruta: Path, rgba: np.ndarray | None = None) -> np.ndarray:
    """Un píxel por celda de la cuadrícula del autor, con su transparencia (o la de `rgba`, si se da)."""
    a = (rgba if rgba is not None else np.asarray(Image.open(ruta).convert("RGBA"))).astype(float)
    centros = []
    for eje, largo in ((0, a.shape[0]), (1, a.shape[1])):
        periodo, inicio = _cuadricula(a[..., :3], eje, CELDA)
        centros.append([c for c in (inicio + (k + 0.5) * periodo for k in range(-1, int(largo / periodo) + 1))
                        if 1 < c < largo - 2])
    r = 2
    salida = np.zeros((len(centros[0]), len(centros[1]), 4), np.uint8)
    for j, y in enumerate(centros[0]):
        for i, x in enumerate(centros[1]):
            celda = a[max(0, int(y) - r):int(y) + r + 1, max(0, int(x) - r):int(x) + r + 1].reshape(-1, 4)
            salida[j, i] = np.median(celda, axis=0)
    salida[..., 3] = np.where(salida[..., 3] > 127, 255, 0)
    return salida


def a_mayoria(pix: np.ndarray, alto: int) -> np.ndarray:
    """Cada píxel nuevo toma el color que más cubre su zona (los colores se agrupan un poco para votar)."""
    filas = np.nonzero(pix[..., 3].any(1))[0]
    columnas = np.nonzero(pix[..., 3].any(0))[0]
    pix = pix[filas[0]:filas[-1] + 1, columnas[0]:columnas[-1] + 1]
    factor = pix.shape[0] / alto
    ancho = max(1, round(pix.shape[1] / factor))
    salida = np.zeros((alto, ancho, 4), np.uint8)
    for j in range(alto):
        for i in range(ancho):
            y0, y1 = int(j * factor), max(int(j * factor) + 1, int((j + 1) * factor))
            x0, x1 = int(i * factor), max(int(i * factor) + 1, int((i + 1) * factor))
            zona = pix[y0:y1, x0:x1].reshape(-1, 4)
            opacos = zona[zona[:, 3] > 0]
            if len(opacos) * 2 < len(zona):
                continue
            votos = Counter(tuple(int(v) // 12 for v in p[:3]) for p in opacos)
            ganador = votos.most_common(1)[0][0]
            elegidos = [p for p in opacos if tuple(int(v) // 12 for v in p[:3]) == ganador]
            salida[j, i, :3] = np.mean(elegidos, axis=0)[:3]
            salida[j, i, 3] = 255
    return salida


def contorno(pix: np.ndarray) -> np.ndarray:
    """El borde de la figura en un tono oscuro de su propio color (contorno de color, no negro puro)."""
    opaco = pix[..., 3] > 0
    borde = opaco & ~(np.roll(opaco, 1, 0) & np.roll(opaco, -1, 0) & np.roll(opaco, 1, 1) & np.roll(opaco, -1, 1))
    salida = pix.copy()
    for y, x in zip(*np.nonzero(borde)):
        color = pix[y, x, :3].astype(float)
        if color.sum() > 150:
            salida[y, x, :3] = (color * 0.35 + np.array([20, 12, 18])).astype(np.uint8)
    return salida


## Retratos de combate de la tundra: nombre de la referencia → alto en px (los hermanos menores de Brasa son bajos).
NPC_TUNDRA = {"rival_chico": 88, "nevra": 88, "brasa": 88, "chispa": 72, "hollin": 72, "pastor_de_mamuts": 88,
              "cazadora_de_paso": 88, "guardian_del_glaciar": 88,
              # El tipo raro lucha en Oasis Hueso (Hito 20).
              "tipo_raro": 88}


COLORES_RETRATO = 64


def paleta_corta(pix: np.ndarray, colores: int = COLORES_RETRATO) -> np.ndarray:
    """Pocos colores, sin tramado: pixel art limpio. La transparencia no cambia."""
    rgb = Image.fromarray(pix[..., :3]).quantize(colores, Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).convert("RGB")
    salida = pix.copy()
    salida[..., :3] = np.asarray(rgb)
    return salida


## Personajes nuevos de la tundra: diseños de Gemini aprobados por el autor, con fondo magenta.
DISENOS = Path.home() / "Pictures" / "Imagenes Dino-dots" / "Imagenes evolucion" / "Pj tundra" / "caminar"
## Diseños de Gemini sobre magenta con proporciones normales (no chibi) para el combate: si existe el de alguien
## de `NPC_TUNDRA`, su retrato sale de ahí y no de la referencia del autor (Chispa, niña: sigue siendo niña).
DISENOS_RETRATO = DISENOS.parent / "disenos"


def fuente_tundra(nombre: str) -> Path:
    diseno = DISENOS_RETRATO / f"{nombre}.png"
    return diseno if diseno.exists() else FUENTE / f"{nombre}.png"
NUEVOS_TUNDRA = {"rival_chica": 88, "cazador": 88, "pescadora_del_hielo": 88, "guerrero_del_hielo": 88,
                 "guerrera_del_hielo": 88, "explorador": 88, "nino_de_la_tribu": 72}


## Referencias cuya transparencia guardada se comió partes blancas de la figura (la piel de lobo y el pelo
## de Nevra se confundían con el damero gris y blanco del fondo): se rehace desde el damero (`sin_damero`).
CON_DAMERO = {"nevra"}


def sin_damero(ruta: Path) -> np.ndarray:
    """La referencia con transparencia nueva: fondo es solo el damero (grises neutros 228-242 y casi blancos
    ≥ 249) que toca el borde de la imagen; lo blanco con algo de tono (piel, pelo, vaho) es figura. Sin motas."""
    from scipy import ndimage
    pix = np.asarray(Image.open(ruta).convert("RGB")).astype(int)
    alto, bajo = pix.max(axis=-1), pix.min(axis=-1)
    damero = (alto - bajo <= 4) & (((bajo >= 228) & (alto <= 242)) | (bajo >= 249))
    etiquetas, _ = ndimage.label(damero)
    borde = np.unique(np.concatenate([etiquetas[0], etiquetas[-1], etiquetas[:, 0], etiquetas[:, -1]]))
    figura = ~np.isin(etiquetas, borde[borde > 0])
    figura = ndimage.binary_opening(figura, iterations=1)
    etiquetas, _ = ndimage.label(figura)
    tamanos = np.bincount(etiquetas.ravel())
    tamanos[0] = 0
    figura = tamanos[etiquetas] >= 300
    return np.dstack([pix, np.where(figura, 255, 0)]).astype(np.uint8)


def sin_magenta(ruta: Path) -> np.ndarray:
    """El diseño con el fondo magenta transparente (sin las manchitas sueltas del borde)."""
    from scipy import ndimage
    pix = np.asarray(Image.open(ruta).convert("RGB")).astype(int)
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    figura = ndimage.binary_opening(~((r - g > 100) & (b - g > 100)), iterations=2)
    return np.dstack([pix, np.where(figura, 255, 0)]).astype(np.uint8)


def tundra(vista: Path | None) -> None:
    hechos = []
    fuentes = [(n, a, lambda n: sin_magenta(fuente_tundra(n)) if fuente_tundra(n).parent == DISENOS_RETRATO
                else nativa_rgba(FUENTE / f"{n}.png", sin_damero(FUENTE / f"{n}.png") if n in CON_DAMERO else None))
               for n, a in NPC_TUNDRA.items()]
    fuentes += [(n, a, lambda n: sin_magenta(DISENOS / f"{n}.png")) for n, a in NUEVOS_TUNDRA.items()]
    for nombre, alto, leer in fuentes:
        retrato = contorno(paleta_corta(a_mayoria(leer(nombre), alto)))
        Image.fromarray(retrato).save(SALIDA / f"{nombre}.png")
        print(nombre, retrato.shape[1], "×", retrato.shape[0], "colores", len(np.unique(retrato[retrato[..., 3] > 0][:, :3], axis=0)))
        hechos.append(Image.fromarray(retrato))
    if vista:
        ancho = sum(h.width + 6 for h in hechos)
        hoja = Image.new("RGBA", (ancho, 92), (30, 40, 70, 255))
        x = 0
        for h in hechos:
            hoja.alpha_composite(h, (x, 92 - h.height))
            x += h.width + 6
        hoja.resize((hoja.width * 3, hoja.height * 3), Image.Resampling.NEAREST).save(vista / "retratos_tundra_x3.png")


def main() -> None:
    if "--tundra" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1]) if "--vista" in sys.argv else None
        tundra(vista)
        return
    for nombre in ("jugador", "jugadora"):
        retrato = contorno(a_mayoria(nativa_rgba(FUENTE / f"{nombre}.png"), ALTO))
        Image.fromarray(retrato).save(SALIDA / f"{nombre}.png")
        print(nombre, retrato.shape[1], "×", retrato.shape[0])


if __name__ == "__main__":
    main()
