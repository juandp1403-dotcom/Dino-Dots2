"""Objetos de los mapas de Dino-dots 2 por los que se pasa por detrás y por delante (antorchas, hamacas, palmeras…):
recortados del propio dibujo del mapa, para ponerlos entre la gente (nodo Entidades, ordenado por Y). Solo bloquea
su base: quien está más arriba que ella queda detrás del objeto y quien está más abajo, delante.

    python tests/herramientas/objetos_mapa_dd2.py [mapa ...] [--vista carpeta]

Cada objeto es (x0, y0, x1, y1, siluetas[, "hojas"]) en casillas del mapa: el rectángulo (x1 e y1 excluidos) y los
polígonos que forman su silueta. Con "fuego", del primer polígono se quita el suelo que se ve alrededor de la llama.
Con "hojas", se suma lo verde del primer polígono (las palmas), y ese polígono solo
acota dónde buscarlo. En generar_niveles.gd van en "objetos", en el mismo orden: [Rect2i, y de la base en píxeles].
Entrada: assets/sprites_hd/mapas/<mapa>.png y assets/sprites/mapas/<mapa>.png.
Salida:  <mapa>_objetos.png en las dos carpetas (RGBA): los recortes uno al lado del otro, alineados arriba.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

RAIZ = Path(__file__).resolve().parents[2]
HD = RAIZ / "assets" / "sprites_hd" / "mapas"
NORMAL = RAIZ / "assets" / "sprites" / "mapas"
CASILLA_HD = 64
ESCALA = 4

## mapa → objetos. Deben coincidir (rectángulos y orden) con "objetos" de generar_niveles.gd.
OBJETOS: dict[str, list[tuple]] = {
    "ciudad_ceniza": [
        # Las dos antorchas de la plaza: llama y cuenco, y las tres patas.
        (12, 14, 14, 16, [
            [(12.47, 14.83), (12.59, 14.67), (12.64, 14.55), (12.72, 14.39), (12.86, 14.18), (12.9, 14.07), (12.98, 14.2),
             (13.11, 14.44), (13.13, 14.66), (13.21, 14.67), (13.29, 14.8), (13.21, 15.11), (13.08, 15.26), (12.69, 15.26), (12.57, 15.14)],
            [(12.67, 15.2), (12.43, 15.71), (12.57, 15.75), (12.8, 15.24)],
            [(12.81, 15.2), (12.81, 15.96), (12.96, 15.96), (12.96, 15.2)],
            [(13.0, 15.22), (13.22, 15.75), (13.34, 15.69), (13.16, 15.16)]], "fuego"),
        (16, 14, 18, 16, [
            [(16.69, 14.8), (16.78, 14.66), (16.86, 14.54), (16.94, 14.4), (17.05, 14.12), (17.12, 14.12), (17.3, 14.41),
             (17.38, 14.61), (17.43, 14.66), (17.52, 14.8), (17.43, 15.09), (17.28, 15.22), (16.94, 15.22), (16.78, 15.09)],
            [(16.88, 15.15), (16.66, 15.71), (16.79, 15.74), (17.02, 15.2)],
            [(17.02, 15.18), (17.02, 15.95), (17.18, 15.95), (17.18, 15.18)],
            [(17.2, 15.2), (17.42, 15.74), (17.54, 15.69), (17.36, 15.14)]], "fuego"),
        # La fogata de Rufina: la llama y el corro de piedras.
        (9, 12, 12, 14, [
            [(10.28, 12.22), (10.15, 12.6), (10.05, 12.8), (10.0, 13.1), (10.64, 13.1), (10.62, 12.87), (10.45, 12.5)],
            [(9.49, 13.55), (9.59, 13.24), (9.83, 13.08), (10.79, 13.08), (11.05, 13.29), (11.16, 13.55), (10.97, 13.86),
             (10.48, 13.99), (10.01, 13.98), (9.65, 13.78)]], "fuego"),
        # La hamaca del abuelo: los postes, la cuerda con la ropa tendida y la tela.
        (8, 14, 10, 17, [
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
        (20, 15, 23, 18, [
            [(20.1, 15.97), (20.19, 15.92), (20.28, 15.97), (20.36, 16.33), (20.55, 17.24), (20.33, 17.28), (20.16, 16.4)],
            [(20.3, 16.16), (20.69, 16.3), (21.0, 16.3), (21.36, 16.14), (21.62, 15.95), (21.98, 15.4), (22.04, 15.47), (21.84, 16.07),
             (21.63, 16.46), (21.36, 16.69), (21.0, 16.76), (20.69, 16.69), (20.44, 16.48)],
            [(21.98, 15.35), (22.05, 15.4), (21.9, 16.71), (21.73, 16.64)]]),
        # Las tres palmeras: las palmas (lo verde) y el tronco.
        (9, 14, 13, 18, [
            [(9.7, 14.6), (12.1, 14.6), (12.1, 16.6), (9.7, 16.6)],
            [(10.83, 15.9), (11.0, 15.9), (10.94, 16.5), (10.86, 17.2), (10.88, 17.85), (10.6, 17.85), (10.6, 17.1), (10.68, 16.5)]], "hojas"),
        (18, 14, 21, 18, [
            [(18.2, 14.45), (19.9, 14.45), (20.2, 15.35), (19.95, 16.1), (18.2, 16.15)],
            [(19.24, 15.45), (19.42, 15.45), (19.6, 16.05), (19.78, 16.97), (19.53, 16.99), (19.42, 16.2)]], "hojas"),
        (19, 13, 22, 17, [
            [(19.35, 13.03), (21.65, 13.03), (21.65, 14.35), (21.25, 14.98), (19.9, 14.98), (19.35, 14.45)],
            [(20.44, 14.25), (20.62, 14.25), (20.76, 15.0), (20.84, 15.7), (20.82, 16.12), (20.54, 16.14), (20.57, 15.3)]], "hojas"),
    ],
}


def silueta(objeto: tuple, hd: np.ndarray) -> np.ndarray:
    x0, y0, x1, y1, siluetas = objeto[:5]
    modo = objeto[5] if len(objeto) > 5 else ""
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


def generar(mapa: str, vista: Path | None) -> None:
    hd = np.asarray(Image.open(HD / f"{mapa}.png").convert("RGB"))
    normal = np.asarray(Image.open(NORMAL / f"{mapa}.png").convert("RGB"))
    objetos = OBJETOS[mapa]
    ancho = sum(o[2] - o[0] for o in objetos)
    alto = max(o[3] - o[1] for o in objetos)
    hoja_hd = np.zeros((alto * CASILLA_HD, ancho * CASILLA_HD, 4), dtype=np.uint8)
    casilla = CASILLA_HD // ESCALA
    hoja = np.zeros((alto * casilla, ancho * casilla, 4), dtype=np.uint8)
    x = 0
    for objeto in objetos:
        x0, y0, x1, y1 = objeto[:4]
        alfa = silueta(objeto, hd)
        a, h = x1 - x0, y1 - y0
        hoja_hd[:h * CASILLA_HD, x * CASILLA_HD:(x + a) * CASILLA_HD] = np.dstack(
            [hd[y0 * CASILLA_HD:y1 * CASILLA_HD, x0 * CASILLA_HD:x1 * CASILLA_HD], alfa * 255])
        chica = alfa.reshape(h * casilla, ESCALA, a * casilla, ESCALA).mean(axis=(1, 3)) >= 0.5
        hoja[:h * casilla, x * casilla:(x + a) * casilla] = np.dstack(
            [normal[y0 * casilla:y1 * casilla, x0 * casilla:x1 * casilla], chica * 255])
        x += a
    Image.fromarray(hoja_hd, "RGBA").save(HD / f"{mapa}_objetos.png")
    Image.fromarray(hoja, "RGBA").save(NORMAL / f"{mapa}_objetos.png")
    print(f"{mapa}: {len(objetos)} objetos")
    if vista is not None:
        fondo = Image.new("RGBA", (hoja_hd.shape[1], hoja_hd.shape[0]), (255, 0, 255, 255))
        fondo.alpha_composite(Image.open(HD / f"{mapa}_objetos.png"))
        fondo.convert("RGB").save(vista / f"{mapa}_objetos_vista.png")


def main() -> None:
    argumentos = sys.argv[1:]
    vista = None
    if "--vista" in argumentos:
        i = argumentos.index("--vista")
        vista = Path(argumentos[i + 1])
        del argumentos[i:i + 2]
    for mapa in argumentos or list(OBJETOS):
        generar(mapa, vista)


if __name__ == "__main__":
    main()
