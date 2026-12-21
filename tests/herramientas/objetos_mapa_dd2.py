"""Objetos de los mapas de Dino-dots 2 por los que se pasa por detrás y por delante (carpas, árboles, rocas,
antorchas, hamacas, toldos…): recortados del propio dibujo del mapa, para ponerlos entre la gente (nodo Entidades,
ordenado por Y). Solo bloquea su base: quien está más arriba que ella queda detrás del objeto y quien está más
abajo, delante. Los muros de tierra no son objetos: bloquean siempre y se suben por su escalera.

    python tests/herramientas/objetos_mapa_dd2.py [mapa ...] [--vista carpeta]      (necesita opencv-python-headless)

Hay dos listas, siempre en casillas del mapa:
- OBJETOS (aquí): (x0, y0, x1, y1, base, siluetas[, modo]), con la silueta exacta. Con "fuego", del primer polígono se
  quita el suelo que se ve alrededor de la llama. Con "hojas", se suma lo verde del primer polígono (las palmas).
- OBJETOS_AUTO (objetos_mapas_datos.py): (base, siluetas, banda[, modo]), con el contorno aproximado; GrabCut lo ajusta
  al dibujo dentro de la banda (en casillas; una para todo o una por polígono). Modos: "claroN" quita lo más claro que
  N, "grisN" lo que tenga menos color que N (el suelo entre las hojas de una palmera) y "oscuroN" se queda solo con lo
  más oscuro que N (los árboles secos).
La base es la Y (en casillas) por la que se ordena: por debajo de la fila de detrás y por encima de la fila de la puerta.
Entrada: assets/sprites_hd/mapas/<mapa>.png y assets/sprites/mapas/<mapa>.png.
Salida:  <mapa>_objetos.png en las dos carpetas (RGBA), los recortes uno al lado del otro, alineados arriba; y
         objetos_mapas.json, [x, y, ancho, alto, base en píxeles] de cada uno, que lee generar_niveles.gd.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

from objetos_mapas_datos import OBJETOS_AUTO

RAIZ = Path(__file__).resolve().parents[2]
HD = RAIZ / "assets" / "sprites_hd" / "mapas"
NORMAL = RAIZ / "assets" / "sprites" / "mapas"
CASILLA_HD = 64
ESCALA = 4

## Otros dibujos del mismo mapa (los pone NivelDD2.cambiar_dibujo) → los objetos que en ellos ya no están (desde 1).
VERSIONES = {
    "oasis_hueso": {"oasis_hueso_agua": []},
    "forja_obsidiana": {"forja_obsidiana_fuego": []},
    "pantano_relampago": {"pantano_relampago_luz": []},
    "canon_huesos": {"canon_huesos_abierto": [3]},   # la cuerda de plumas, por el suelo
}
POSICIONES = Path(__file__).resolve().parent / "objetos_mapas.json"

## mapa → objetos con la silueta exacta.
OBJETOS: dict[str, list[tuple]] = {
    "ciudad_ceniza": [
        # Las dos antorchas de la plaza: llama y cuenco, y las tres patas.
        (12, 14, 14, 16, 247 / 16, [
            [(12.47, 14.83), (12.59, 14.67), (12.64, 14.55), (12.72, 14.39), (12.86, 14.18), (12.9, 14.07), (12.98, 14.2),
             (13.11, 14.44), (13.13, 14.66), (13.21, 14.67), (13.29, 14.8), (13.21, 15.11), (13.08, 15.26), (12.69, 15.26), (12.57, 15.14)],
            [(12.67, 15.2), (12.43, 15.71), (12.57, 15.75), (12.8, 15.24)],
            [(12.81, 15.2), (12.81, 15.96), (12.96, 15.96), (12.96, 15.2)],
            [(13.0, 15.22), (13.22, 15.75), (13.34, 15.69), (13.16, 15.16)]], "fuego"),
        (16, 14, 18, 16, 247 / 16, [
            [(16.69, 14.8), (16.78, 14.66), (16.86, 14.54), (16.94, 14.4), (17.05, 14.12), (17.12, 14.12), (17.3, 14.41),
             (17.38, 14.61), (17.43, 14.66), (17.52, 14.8), (17.43, 15.09), (17.28, 15.22), (16.94, 15.22), (16.78, 15.09)],
            [(16.88, 15.15), (16.66, 15.71), (16.79, 15.74), (17.02, 15.2)],
            [(17.02, 15.18), (17.02, 15.95), (17.18, 15.95), (17.18, 15.18)],
            [(17.2, 15.2), (17.42, 15.74), (17.54, 15.69), (17.36, 15.14)]], "fuego"),
        # La fogata de Rufina: la llama y el corro de piedras.
        (9, 12, 12, 14, 214 / 16, [
            [(10.28, 12.22), (10.15, 12.6), (10.05, 12.8), (10.0, 13.1), (10.64, 13.1), (10.62, 12.87), (10.45, 12.5)],
            [(9.49, 13.55), (9.59, 13.24), (9.83, 13.08), (10.79, 13.08), (11.05, 13.29), (11.16, 13.55), (10.97, 13.86),
             (10.48, 13.99), (10.01, 13.98), (9.65, 13.78)]], "fuego"),
        # La hamaca del abuelo: los postes, la cuerda con la ropa tendida y la tela.
        (8, 14, 10, 17, 263 / 16, [
            [(8.01, 14.47), (8.1, 14.41), (8.19, 14.47), (8.19, 15.93), (8.01, 15.93)],
            [(9.53, 15.12), (9.62, 15.07), (9.72, 15.12), (9.61, 16.68), (9.43, 16.68)],
            [(8.18, 14.6), (8.45, 14.82), (8.71, 14.86), (9.12, 15.08), (9.54, 15.17), (9.54, 15.28), (9.12, 15.19), (8.71, 14.98),
             (8.45, 14.95), (8.18, 14.71)],
            [(8.53, 14.9), (8.69, 14.9), (8.68, 15.35), (8.53, 15.35)],
            [(8.81, 15.03), (8.96, 15.05), (8.98, 15.52), (8.83, 15.52)],
            [(9.09, 15.1), (9.36, 15.15), (9.33, 15.58), (9.1, 15.58)],
            [(8.04, 15.06), (8.24, 15.17), (8.4, 15.43), (8.71, 15.66), (9.13, 15.82), (9.33, 15.84), (9.5, 15.5), (9.56, 15.6),
             (9.39, 15.95), (9.13, 16.18), (8.71, 16.18), (8.4, 15.97), (8.19, 15.6)]]),
        # La hamaca de la casa de abajo a la derecha.
        (20, 15, 23, 18, 279 / 16, [
            [(20.1, 15.97), (20.19, 15.92), (20.28, 15.97), (20.36, 16.33), (20.55, 17.24), (20.33, 17.28), (20.16, 16.4)],
            [(20.3, 16.16), (20.69, 16.3), (21.0, 16.3), (21.36, 16.14), (21.62, 15.95), (21.98, 15.4), (22.04, 15.47), (21.84, 16.07),
             (21.63, 16.46), (21.36, 16.69), (21.0, 16.76), (20.69, 16.69), (20.44, 16.48)],
            [(21.98, 15.35), (22.05, 15.4), (21.9, 16.71), (21.73, 16.64)]]),
        # Las tres palmeras: las palmas (lo verde) y el tronco.
        (9, 14, 13, 18, 279 / 16, [
            [(9.7, 14.6), (12.1, 14.6), (12.1, 16.6), (9.7, 16.6)],
            [(10.83, 15.9), (11.0, 15.9), (10.94, 16.5), (10.86, 17.2), (10.88, 17.85), (10.6, 17.85), (10.6, 17.1), (10.68, 16.5)]], "hojas"),
        (18, 14, 21, 18, 263 / 16, [
            [(18.2, 14.45), (19.9, 14.45), (20.2, 15.35), (19.95, 16.1), (18.2, 16.15)],
            [(19.24, 15.45), (19.42, 15.45), (19.6, 16.05), (19.78, 16.97), (19.53, 16.99), (19.42, 16.2)]], "hojas"),
        (19, 13, 22, 17, 255 / 16, [
            [(19.35, 13.03), (21.65, 13.03), (21.65, 14.35), (21.25, 14.98), (19.9, 14.98), (19.35, 14.45)],
            [(20.44, 14.25), (20.62, 14.25), (20.76, 15.0), (20.84, 15.7), (20.82, 16.12), (20.54, 16.14), (20.57, 15.3)]], "hojas"),
    ],
}


def silueta(objeto: tuple, hd: np.ndarray) -> np.ndarray:
    x0, y0, x1, y1, _, siluetas = objeto[:6]
    modo = objeto[6] if len(objeto) > 6 else ""
    # Se dibuja al doble y se reduce: el borde sale limpio.
    tamano = ((x1 - x0) * CASILLA_HD, (y1 - y0) * CASILLA_HD)

    def pintar(poligonos: list) -> np.ndarray:
        lienzo = Image.new("L", (tamano[0] * 2, tamano[1] * 2), 0)
        for puntos in poligonos:
            ImageDraw.Draw(lienzo).polygon([((x - x0) * CASILLA_HD * 2, (y - y0) * CASILLA_HD * 2) for x, y in puntos], fill=255)
        return np.asarray(lienzo.resize(tamano, Image.BOX)) >= 128

    if not modo:
        return pintar(siluetas)
    pix = hd[y0 * CASILLA_HD:y1 * CASILLA_HD, x0 * CASILLA_HD:x1 * CASILLA_HD].astype(int)
    r, g, b = pix[:, :, 0], pix[:, :, 1], pix[:, :, 2]
    if modo == "fuego":
        brillo = pix.max(axis=2)
        suelo = (brillo > 110) & (brillo - pix.min(axis=2) < brillo * 0.62)
        llama = pintar(siluetas[:1]) & ~ndimage.binary_opening(suelo, iterations=1)
        return ndimage.binary_fill_holes(ndimage.binary_opening(llama, iterations=1)) | pintar(siluetas[1:])
    verde = (g - b > 22) & (g - r > 6) & pintar(siluetas[:1])
    partes, n = ndimage.label(ndimage.binary_closing(verde, iterations=2))
    tamanos = ndimage.sum(np.ones_like(partes), partes, range(1, n + 1))
    palmas = np.isin(partes, [i + 1 for i, t in enumerate(tamanos) if t >= 150])
    # El contorno oscuro de cada palma: lo casi negro pegado al verde.
    contorno = ndimage.binary_dilation(palmas, iterations=3) & (pix.max(axis=2) < 62)
    return palmas | contorno | pintar(siluetas[1:])


def rectangulo(siluetas: list) -> tuple[int, int, int, int]:
    xs = [p[0] for s in siluetas for p in s]
    ys = [p[1] for s in siluetas for p in s]
    return (max(0, int(np.floor(min(xs) - 0.12))), max(0, int(np.floor(min(ys) - 0.12))),
            int(np.ceil(max(xs) + 0.12)), int(np.ceil(max(ys) + 0.12)))


def pintar_en(siluetas: list, r: tuple, casilla: int) -> np.ndarray:
    lienzo = Image.new("L", ((r[2] - r[0]) * casilla, (r[3] - r[1]) * casilla), 0)
    for s in siluetas:
        ImageDraw.Draw(lienzo).polygon([((x - r[0]) * casilla, (y - r[1]) * casilla) for x, y in s], fill=255)
    return np.asarray(lienzo) > 0


def ajustar(siluetas: list, hd: np.ndarray, banda: float, r: tuple) -> np.ndarray:
    """La silueta aproximada, ajustada al borde del dibujo (GrabCut a media resolución, solo dentro de la banda)."""
    import cv2
    casilla = CASILLA_HD // 2
    alto, ancho = hd.shape[0] // CASILLA_HD, hd.shape[1] // CASILLA_HD
    g = (max(0, r[0] - 1), max(0, r[1] - 1), min(ancho, r[2] + 1), min(alto, r[3] + 1))
    img = cv2.resize(hd[g[1] * CASILLA_HD:g[3] * CASILLA_HD, g[0] * CASILLA_HD:g[2] * CASILLA_HD], None, fx=0.5, fy=0.5,
                     interpolation=cv2.INTER_AREA)
    forma = pintar_en(siluetas, g, casilla).astype(np.uint8)
    n = max(1, int(banda * casilla))
    disco = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * n + 1, 2 * n + 1))
    marcas = np.where(forma > 0, cv2.GC_PR_FGD, cv2.GC_PR_BGD).astype(np.uint8)
    marcas[cv2.erode(forma, disco) > 0] = cv2.GC_FGD
    marcas[cv2.dilate(forma, disco) == 0] = cv2.GC_BGD
    ys, xs = np.where(cv2.dilate(forma, np.ones((49, 49), np.uint8)) > 0)
    a, b, c, d = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    parte = marcas[a:b, c:d].copy()
    cv2.setRNGSeed(1)
    cv2.grabCut(img[a:b, c:d].copy(), parte, None, np.zeros((1, 65)), np.zeros((1, 65)), 3, cv2.GC_INIT_WITH_MASK)
    dentro = np.zeros_like(forma)
    dentro[a:b, c:d] = np.isin(parte, (cv2.GC_FGD, cv2.GC_PR_FGD))
    dentro = cv2.morphologyEx(dentro, cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8))
    grande = cv2.resize(dentro * 255, None, fx=2, fy=2, interpolation=cv2.INTER_LINEAR) > 127
    y, x = (r[1] - g[1]) * CASILLA_HD, (r[0] - g[0]) * CASILLA_HD
    return grande[y:y + (r[3] - r[1]) * CASILLA_HD, x:x + (r[2] - r[0]) * CASILLA_HD]


def quitar_sueltos(mascara: np.ndarray, minimo: int) -> np.ndarray:
    partes, n = ndimage.label(mascara, np.ones((3, 3)))
    tamanos = ndimage.sum(mascara, partes, range(1, n + 1))
    return np.isin(partes, [i + 1 for i, t in enumerate(tamanos) if t >= minimo])


def silueta_auto(objeto: tuple, hd: np.ndarray) -> tuple[tuple, np.ndarray]:
    _, siluetas, banda = objeto[:3]
    modo = objeto[3] if len(objeto) > 3 else ""
    r = rectangulo(siluetas)
    r = (r[0], r[1], min(r[2], hd.shape[1] // CASILLA_HD), min(r[3], hd.shape[0] // CASILLA_HD))
    pix = hd[r[1] * CASILLA_HD:r[3] * CASILLA_HD, r[0] * CASILLA_HD:r[2] * CASILLA_HD].astype(int)
    if modo.startswith("oscuro"):
        trazo = pintar_en(siluetas, r, CASILLA_HD) & (pix.max(axis=2) < int(modo[6:]))
        alfa = ndimage.binary_dilation(quitar_sueltos(ndimage.binary_closing(trazo, iterations=2), 250), iterations=1)
    elif isinstance(banda, list):
        alfa = np.zeros(pix.shape[:2], dtype=bool)
        for s, b in zip(siluetas, banda):
            alfa |= ajustar([s], hd, b, r)
    else:
        alfa = ajustar(siluetas, hd, banda, r)
    suelo = None
    if modo.startswith("claro"):
        suelo = pix.max(axis=2) > int(modo[5:])
    elif modo.startswith("gris"):
        suelo = pix.max(axis=2) - pix.min(axis=2) < int(modo[4:])
    if suelo is not None:
        alfa = quitar_sueltos(alfa & ~ndimage.binary_opening(suelo, iterations=2), 200)
    # El rectángulo, ajustado a lo que de verdad se ve.
    alfa = quitar_sueltos(alfa, 40)
    ys, xs = np.where(alfa)
    a, b, c, d = ys.min() // CASILLA_HD, ys.max() // CASILLA_HD + 1, xs.min() // CASILLA_HD, xs.max() // CASILLA_HD + 1
    return (r[0] + int(c), r[1] + int(a), r[0] + int(d), r[1] + int(b)), alfa[a * CASILLA_HD:b * CASILLA_HD, c * CASILLA_HD:d * CASILLA_HD]


def generar(mapa: str, vista: Path | None) -> list[list[int]]:
    hd = np.asarray(Image.open(HD / f"{mapa}.png").convert("RGB"))
    recortes = [(o[:4], silueta(o, hd), o[4]) for o in OBJETOS.get(mapa, [])]
    recortes += [(*silueta_auto(o, hd), o[0]) for o in OBJETOS_AUTO.get(mapa, [])]
    guardar(mapa, recortes, vista)
    for version, faltan in VERSIONES.get(mapa, {}).items():
        guardar(version, [(r, alfa & (i + 1 not in faltan), b) for i, (r, alfa, b) in enumerate(recortes)], vista)
    print(f"{mapa}: {len(recortes)} objetos")
    return [[r[0], r[1], r[2] - r[0], r[3] - r[1], round(base * CASILLA_HD / ESCALA)] for r, _, base in recortes]


def guardar(mapa: str, recortes: list, vista: Path | None) -> None:
    """La hoja <mapa>_objetos.png, con los recortes sacados del dibujo de ese mapa (o de esa versión)."""
    hd = np.asarray(Image.open(HD / f"{mapa}.png").convert("RGB"))
    normal = np.asarray(Image.open(NORMAL / f"{mapa}.png").convert("RGB"))
    ancho = sum(r[2] - r[0] for r, _, _ in recortes)
    alto = max(r[3] - r[1] for r, _, _ in recortes)
    hoja_hd = np.zeros((alto * CASILLA_HD, ancho * CASILLA_HD, 4), dtype=np.uint8)
    casilla = CASILLA_HD // ESCALA
    hoja = np.zeros((alto * casilla, ancho * casilla, 4), dtype=np.uint8)
    x = 0
    for (x0, y0, x1, y1), alfa, _ in recortes:
        a, h = x1 - x0, y1 - y0
        hoja_hd[:h * CASILLA_HD, x * CASILLA_HD:(x + a) * CASILLA_HD] = np.dstack(
            [hd[y0 * CASILLA_HD:y1 * CASILLA_HD, x0 * CASILLA_HD:x1 * CASILLA_HD], alfa * 255])
        chica = alfa.reshape(h * casilla, ESCALA, a * casilla, ESCALA).mean(axis=(1, 3)) >= 0.5
        hoja[:h * casilla, x * casilla:(x + a) * casilla] = np.dstack(
            [normal[y0 * casilla:y1 * casilla, x0 * casilla:x1 * casilla], chica * 255])
        x += a
    # Lo transparente, sin color: el archivo pesa mucho menos.
    hoja_hd[hoja_hd[:, :, 3] == 0] = 0
    hoja[hoja[:, :, 3] == 0] = 0
    Image.fromarray(hoja_hd, "RGBA").save(HD / f"{mapa}_objetos.png", optimize=True)
    Image.fromarray(hoja, "RGBA").save(NORMAL / f"{mapa}_objetos.png", optimize=True)
    if vista is not None:
        fondo = Image.new("RGBA", (hoja_hd.shape[1], hoja_hd.shape[0]), (255, 0, 255, 255))
        fondo.alpha_composite(Image.fromarray(hoja_hd, "RGBA"))
        fondo.convert("RGB").save(vista / f"{mapa}_objetos_vista.png")


def main() -> None:
    argumentos = sys.argv[1:]
    vista = None
    if "--vista" in argumentos:
        i = argumentos.index("--vista")
        vista = Path(argumentos[i + 1])
        del argumentos[i:i + 2]
    posiciones = json.loads(POSICIONES.read_text("utf-8")) if POSICIONES.exists() else {}
    for mapa in argumentos or sorted({*OBJETOS, *OBJETOS_AUTO}):
        posiciones[mapa] = generar(mapa, vista)
    POSICIONES.write_text("{\n" + ",\n".join(f'"{m}": {json.dumps(p)}' for m, p in sorted(posiciones.items())) + "\n}\n", "utf-8")


if __name__ == "__main__":
    main()
