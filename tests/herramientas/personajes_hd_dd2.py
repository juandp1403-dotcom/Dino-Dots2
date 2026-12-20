"""Personajes en alta resolución para las cinemáticas y el combate (como los dinos: 4 píxeles reales por píxel del juego).

    python tests/herramientas/personajes_hd_dd2.py [retratos|figuras|gente|hojas|rio|desierto ...] [--vista carpeta]

En el mapa la gente sigue siendo chibi de 240×160 (`assets/sprites/personajes/<hoja>.png`). En las cinemáticas
y en el combate se dibuja la versión de `assets/sprites_hd/`, con la misma ruta y el mismo tamaño en el juego
(TexturaHD la carga en su lugar). Cada una sale de la misma fuente que la normal, pero se reduce mucho menos:
Lanczos con el alfa premultiplicado y el borde duro (alfa 0 o 255), sin paleta corta ni contorno añadido.

- `retratos`: retratos de combate (`personajes/retratos/<nombre>`), del mismo alto en el juego que los de
  `retratos_dd2.py`: el protagonista y `NPC_TUNDRA` desde `arte/referencias/personajes/tundra/<nombre>.png`;
  `NUEVOS_TUNDRA` desde sus diseños de Gemini (fondo magenta).
- `figuras`: la gente de Dino-dots 1 de la cinemática inicial (`cinematica/dd2_fig_<nombre>`), de la hoja
  `arte/intro/personajes.jpg`, recortada como en `recortar_hojas_intro.py`.
- `gente`: la gente de Dino-dots 2 de la cinemática inicial (`cinematica/dd2_gente_<nombre>`), de sus referencias.
- `hojas`: hojas de caminar (3×4 cuadros de 24×32) de los personajes cuando salen en una cinemática, colocadas
  cuadro a cuadro igual que las de `hojas_jugador_dd2.py`.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import dinos_hd_dd2 as hd  # noqa: E402
import hojas_jugador_dd2 as hojas  # noqa: E402
import recortar_hojas_intro as intro  # noqa: E402
import retratos_dd2 as retratos  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
NORMAL = RAIZ / "assets" / "sprites"
SALIDA = RAIZ / "assets" / "sprites_hd"
E = hd.ESCALA
REFERENCIAS = RAIZ / "arte" / "referencias" / "personajes" / "tundra"
## La gente de Dino-dots 2 en la escena 5 de la cinemática inicial: alto en el juego.
GENTE = {"jugador": 30, "jugadora": 30, "pastor_de_mamuts": 30, "cazadora_de_paso": 30, "vecina_tejedora": 30}


def limpia(rgba: np.ndarray) -> np.ndarray:
    """Sin motas sueltas ni hilos finos del borde (restos de vaho o del fondo) y recortada a la figura."""
    figura = ndimage.binary_opening(rgba[..., 3] >= 128, structure=np.ones((3, 3)), iterations=2)
    etiquetas, _ = ndimage.label(figura, structure=np.ones((3, 3)))
    tamanos = np.bincount(etiquetas.ravel())
    tamanos[0] = 0
    figura = tamanos[etiquetas] >= max(40, tamanos.max() * 0.01)
    ys, xs = np.nonzero(figura)
    salida = rgba.copy()
    salida[..., 3] = np.where(figura, 255, 0)
    salida[~figura, :3] = 0
    return salida[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def a_alto(rgba: np.ndarray, alto: int) -> np.ndarray:
    """La figura con `alto` píxeles del juego (alto × E reales), ancho y alto múltiplos de E."""
    figura = limpia(rgba)
    return hd.a_multiplo(hd.escalar(figura, alto * E / figura.shape[0]))


def guardar(imagen: np.ndarray, relativa: str, vistos: list) -> None:
    ruta = SALIDA / relativa
    ruta.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(imagen).save(ruta)
    vistos.append((relativa, imagen))
    print("%s: %d×%d (en el juego %d×%d)" % (relativa, imagen.shape[1], imagen.shape[0], imagen.shape[1] // E, imagen.shape[0] // E))


def leer_referencia(ruta: Path) -> np.ndarray:
    if ruta.stem in retratos.CON_DAMERO:
        return retratos.sin_damero(ruta)
    imagen = Image.open(ruta)
    if imagen.mode == "RGBA" and (np.asarray(imagen)[..., 3] < 128).mean() > 0.05:
        return np.asarray(imagen.convert("RGBA"))
    return retratos.sin_magenta(ruta)


## Vaho (respiración visible) que lleva contorno oscuro para que no se pierda contra fondos claros:
## retrato → zona del vaho en el HD (x0, y0, x1, y1), a la izquierda de la boca.
VAHO = {"nevra": (0, 64, 46, 110)}
COLOR_BORDE_VAHO = (24, 22, 30, 255)
GROSOR_BORDE_VAHO = 3


def borde_al_vaho(rgba: np.ndarray, zona: tuple[int, int, int, int]) -> np.ndarray:
    """Una línea oscura por fuera del vaho: lo blanco azulado (azul > rojo) de `zona`, no el pelo gris."""
    x0, y0, x1, y1 = zona
    # El vaho llega al filo izquierdo: margen para que la línea también lo cierre por ese lado (múltiplo de E).
    rgba = np.pad(rgba, ((0, 0), (E, 0), (0, 0)))
    x0, x1 = x0 + E, x1 + E
    pix = rgba.astype(int)
    vaho = np.zeros(rgba.shape[:2], bool)
    caja = pix[y0:y1, x0:x1]
    vaho[y0:y1, x0:x1] = (caja[..., 3] > 0) & (caja[..., 2] - caja[..., 0] >= 4) & (caja[..., :3].mean(-1) > 150)
    vaho = ndimage.binary_closing(vaho, iterations=2) & (rgba[..., 3] > 0)
    borde = ndimage.binary_dilation(vaho, iterations=GROSOR_BORDE_VAHO) & (rgba[..., 3] == 0)
    salida = rgba.copy()
    salida[borde] = COLOR_BORDE_VAHO
    return salida


def hacer_retratos(vistos: list) -> None:
    fuentes = {n: REFERENCIAS / f"{n}.png" for n in ["jugador", "jugadora"]}
    fuentes.update({n: retratos.fuente_tundra(n) for n in retratos.NPC_TUNDRA})
    fuentes.update({n: retratos.DISENOS / f"{n}.png" for n in retratos.NUEVOS_TUNDRA})
    for nombre, ruta in fuentes.items():
        relativa = f"personajes/retratos/{nombre}.png"
        alto = Image.open(NORMAL / relativa).height
        retrato = a_alto(leer_referencia(ruta), alto)
        if nombre in VAHO:
            retrato = borde_al_vaho(retrato, VAHO[nombre])
        guardar(retrato, relativa, vistos)


def hacer_figuras(vistos: list) -> None:
    pix = np.asarray(Image.open(intro.FUENTE / "personajes.jpg").convert("RGB"))
    etiquetas, orden = intro.manchas(pix.astype(float))
    destinos = intro.HOJAS["personajes.jpg"]
    if len(orden) != len(destinos):
        raise SystemExit(f"personajes.jpg: {len(orden)} piezas, se esperaban {len(destinos)}")
    for (etiqueta, caja), (_, nombre, factor) in zip(orden, destinos):
        mascara = etiquetas[caja] == etiqueta
        rgba = np.dstack([pix[caja], np.where(mascara, 255, 0)]).astype(np.uint8)
        alto = Image.open(NORMAL / "cinematica" / f"{nombre}.png").height
        guardar(a_alto(rgba, alto), f"cinematica/{nombre}.png", vistos)


def hacer_gente(vistos: list) -> None:
    for nombre, alto in GENTE.items():
        guardar(a_alto(leer_referencia(REFERENCIAS / f"{nombre}.png"), alto), f"cinematica/dd2_gente_{nombre}.png", vistos)


def hoja_hd(ruta: Path, alto_figura: int) -> np.ndarray:
    """Como `hojas_jugador_dd2.hoja`, a E veces: mismo factor para toda la hoja, mismos pies y misma posición."""
    rgba, cajas = hojas.celdas(ruta)
    ancho_hoja = rgba.shape[1]
    cuadro = (hojas.CUADRO[0] * E, hojas.CUADRO[1] * E)
    frente = cajas[0][0]
    ancho_max = max(c[3] - c[2] for fila in cajas for c in fila)
    factor = max((frente[1] - frente[0]) / (alto_figura * E), ancho_max / cuadro[0])
    salida = Image.new("RGBA", (cuadro[0] * 3, cuadro[1] * 4))
    celda_x = ancho_hoja / 3
    for fila in range(4):
        quieto = cajas[fila][0]
        centro_quieto = (quieto[2] + quieto[3]) / 2
        pies = max(c[1] for c in cajas[fila])
        for columna in range(3):
            y0, y1, x0, x1 = cajas[fila][columna]
            figura = Image.fromarray(hd.escalar(rgba[y0:y1, x0:x1], 1.0 / factor))
            centro = (x0 + x1) / 2 - columna * celda_x
            x = round(cuadro[0] / 2 + (centro - centro_quieto) / factor - figura.width / 2)
            y = round((hojas.CUADRO[1] - 1) * E - (pies - y1) / factor - figura.height)
            x = min(max(0, x), cuadro[0] - figura.width)
            y = min(max(0, y), cuadro[1] - figura.height)
            salida.alpha_composite(figura, (columna * cuadro[0] + x, fila * cuadro[1] + y))
    return np.asarray(salida)


def fuentes_rio() -> dict:
    """Las hojas de los ríos que ya estén hechas (se van añadiendo personaje a personaje)."""
    return {n: (hojas.CARPETA_RIO / f"{n}_caminar.png", alto) for n, alto in hojas.RIO.items()
            if (hojas.CARPETA_RIO / f"{n}_caminar.png").exists()}


def fuentes_desierto() -> dict:
    return {n: (hojas.CARPETA_DESIERTO / f"{n}_caminar.png", alto) for n, alto in hojas.DESIERTO.items()
            if (hojas.CARPETA_DESIERTO / f"{n}_caminar.png").exists()}


def fuentes_volcan() -> dict:
    return {n: (hojas.CARPETA_VOLCAN / f"{n}_caminar.png", alto) for n, alto in hojas.VOLCAN.items()
            if (hojas.CARPETA_VOLCAN / f"{n}_caminar.png").exists()}


def fuentes_santuarios() -> dict:
    return {n: (hojas.CARPETA_SANTUARIOS / f"{n}_caminar.png", alto) for n, alto in hojas.SANTUARIOS.items()
            if (hojas.CARPETA_SANTUARIOS / f"{n}_caminar.png").exists()}


def fuentes_espejismo() -> dict:
    return {n: (hojas.CARPETA_ESPEJISMO / f"{n}_caminar.png", alto) for n, alto in hojas.ESPEJISMO.items()
            if (hojas.CARPETA_ESPEJISMO / f"{n}_caminar.png").exists()}


def hacer_hojas_espejismo(vistos: list) -> None:
    for nombre, (ruta, alto) in fuentes_espejismo().items():
        guardar(hoja_hd(ruta, alto), f"personajes/{nombre}.png", vistos)


def hacer_hojas_santuarios(vistos: list) -> None:
    for nombre, (ruta, alto) in fuentes_santuarios().items():
        guardar(hoja_hd(ruta, alto), f"personajes/{nombre}.png", vistos)


def hacer_hojas_volcan(vistos: list) -> None:
    for nombre, (ruta, alto) in fuentes_volcan().items():
        guardar(hoja_hd(ruta, alto), f"personajes/{nombre}.png", vistos)


def hacer_hojas_desierto(vistos: list) -> None:
    for nombre, (ruta, alto) in fuentes_desierto().items():
        guardar(hoja_hd(ruta, alto), f"personajes/{nombre}.png", vistos)


def hacer_hojas_rio(vistos: list) -> None:
    for nombre, (ruta, alto) in fuentes_rio().items():
        guardar(hoja_hd(ruta, alto), f"personajes/{nombre}.png", vistos)


def hacer_hojas(vistos: list) -> None:
    fuentes = {n: (hojas.CARPETA_TUNDRA / f"{n}_caminar.png", alto) for n, alto in hojas.TUNDRA.items()}
    fuentes.update({n: (hojas.CARPETA_BOSQUE / f"{n}_caminar.png", alto) for n, alto in hojas.BOSQUE.items()})
    fuentes.update({n: (hojas.CARPETA_LADERA / f"{n}_caminar.png", alto) for n, alto in hojas.LADERA.items()})
    fuentes.update(fuentes_rio())
    fuentes.update(fuentes_desierto())
    fuentes.update(fuentes_volcan())
    fuentes.update(fuentes_santuarios())
    fuentes.update(fuentes_espejismo())
    for nombre in ("jugador", "jugadora"):
        fuentes[nombre] = (hojas.FUENTE / f"{nombre}_caminar.jpg", hojas.ALTO_FIGURA)
    for nombre, (ruta, alto) in fuentes.items():
        imagen = hoja_hd(ruta, alto)
        for destino in [nombre, *hojas.COPIAS_BOSQUE.get(nombre, [])]:
            guardar(imagen, f"personajes/{destino}.png", vistos)


def main() -> None:
    argumentos = sys.argv[1:]
    vista = None
    if "--vista" in argumentos:
        i = argumentos.index("--vista")
        vista = Path(argumentos[i + 1])
        del argumentos[i:i + 2]
    partes = {"retratos": hacer_retratos, "figuras": hacer_figuras, "gente": hacer_gente, "hojas": hacer_hojas, "rio": hacer_hojas_rio,
              "desierto": hacer_hojas_desierto, "volcan": hacer_hojas_volcan,
              "santuarios": hacer_hojas_santuarios, "espejismo": hacer_hojas_espejismo}
    vistos: list = []
    for parte in argumentos or list(partes):
        partes[parte](vistos)
    if vista and vistos:
        ancho = sum(imagen.shape[1] + 12 for _, imagen in vistos[:12])
        alto = max(imagen.shape[0] for _, imagen in vistos[:12])
        mosaico = Image.new("RGBA", (ancho, alto), (40, 52, 80, 255))
        x = 0
        for _, imagen in vistos[:12]:
            mosaico.alpha_composite(Image.fromarray(imagen), (x, alto - imagen.shape[0]))
            x += imagen.shape[1] + 12
        mosaico.save(vista / "personajes_hd.png")


if __name__ == "__main__":
    main()
