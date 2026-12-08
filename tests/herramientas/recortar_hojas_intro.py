"""Recorta las hojas del autor (fondo magenta) de `arte/intro/` en sprites del juego.

    python tests/herramientas/recortar_hojas_intro.py [--vista carpeta]

- `objetos.jpg`    → `cinematica/dd2_refugio_1..5`, `dd2_troncos`, `dd2_piedra`, `dd2_pez`, `dd2_hoguera_0..3`
- `personajes.jpg` → `cinematica/dd2_fig_<nombre>` (personajes de Dino-dots 1 con detalle de cinemática)
- `ui.jpg`         → `ui/marco_barra`, `ui/marco_panel`, `ui/marco_chico`, `ui/cursor_hueso`, y con la barra,
                     `ui/barra_cinematica` (236×38, la franja de los subtítulos de la cinemática), y con el panel
                     chico, `ui/panel.png` (24×24, el panel de nueve partes de todo el juego en `tema_dino.tres`)
                     y `ui/tabla.png` (la tabla de madera de las cajas de estado del combate)

Cada pieza se separa por manchas (lo que no es magenta), se reduce promediando solo sus píxeles (el magenta no
se mezcla en los bordes) y se ajusta a una paleta corta sin trama.
"""

import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / "arte" / "intro"
CINE = RAIZ / "assets" / "sprites" / "cinematica"
UI = RAIZ / "assets" / "sprites" / "ui"

# Hoja → [(carpeta, nombre, cuántos píxeles de la hoja son un píxel del juego)], en orden de lectura
# (fila de arriba de izquierda a derecha, después la de abajo).
HOJAS = {
    "objetos.jpg": [(CINE, "dd2_refugio_%d" % i, 6.5) for i in range(1, 6)] + [
        (CINE, "dd2_troncos", 8.0), (CINE, "dd2_piedra", 16.0), (CINE, "dd2_pez", 21.0),
        (CINE, "dd2_hoguera_0", 15.0), (CINE, "dd2_hoguera_1", 15.0), (CINE, "dd2_hoguera_2", 15.0),
        (CINE, "dd2_hoguera_3", 15.0)],
    "personajes.jpg": [(CINE, "dd2_fig_" + n, 16.0) for n in (
        "sekita", "hombre", "mujer", "arthur", "rosendo", "steller", "josefina", "alfi", "lucia",
        "hombre_rodillas", "sekita_montado", "arthur_empuja", "rosendo_empuja", "josefina_recibe",
        "alfi_camina", "lucia_camina")],
    # (en la hoja de UI, el panel chico y el cursor quedan en una fila y el panel grande con las piezas sueltas en otra)
    "ui.jpg": [(UI, "marco_barra", 11.0), (UI, "marco_chico", 14.0), (UI, "cursor_hueso", 14.0),
               (UI, "marco_panel", 9.5), (None, "", 1.0), (None, "", 1.0)],
}


def manchas(pix: np.ndarray) -> tuple[np.ndarray, list]:
    r, g, b = pix[..., 0], pix[..., 1], pix[..., 2]
    fondo = (r - g > 100) & (b - g > 100)
    figura = ndimage.binary_opening(~fondo, iterations=2)
    etiquetas, cuantas = ndimage.label(figura)
    cajas = ndimage.find_objects(etiquetas)
    tamanos = ndimage.sum(figura, etiquetas, range(1, cuantas + 1))
    piezas = [(i + 1, caja) for i, (caja, tam) in enumerate(zip(cajas, tamanos)) if tam > 800]
    # Orden de lectura: por filas (las que se solapan en altura van juntas), de izquierda a derecha.
    piezas.sort(key=lambda p: (p[1][0].start + p[1][0].stop) / 2)
    filas: list[list] = []
    for pieza in piezas:
        centro = (pieza[1][0].start + pieza[1][0].stop) / 2
        if filas and centro < filas[-1][0][1][0].stop:
            filas[-1].append(pieza)
        else:
            filas.append([pieza])
    orden = [p for fila in filas for p in sorted(fila, key=lambda p: p[1][1].start)]
    return etiquetas, orden


def reducir(pix: np.ndarray, mascara: np.ndarray, factor: float, colores: int = 32) -> Image.Image:
    alto, ancho = mascara.shape
    destino = (max(1, round(ancho / factor)), max(1, round(alto / factor)))
    peso = Image.fromarray((mascara * 255).astype(np.uint8))
    cubre = np.asarray(peso.resize(destino, Image.Resampling.BOX)).astype(float) / 255.0
    canales = []
    for c in range(3):
        capa = Image.fromarray((pix[..., c] * mascara).astype(np.float32), mode="F")
        canales.append(np.asarray(capa.resize(destino, Image.Resampling.BOX)))
    rgb = np.stack(canales, axis=-1) / np.maximum(cubre[..., None], 1e-6)
    rgb = np.clip(rgb, 0, 255).astype(np.uint8)
    paleta = Image.fromarray(rgb).quantize(colores, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
    salida = np.asarray(paleta.convert("RGBA")).copy()
    salida[..., 3] = np.where(cubre > 0.5, 255, 0)
    return Image.fromarray(salida)


def barra_cinematica() -> None:
    """La barra de subtítulos a su medida: se quitan filas y se repiten columnas del medio (sin estirar los huesos)."""
    barra = np.asarray(Image.open(UI / "marco_barra.png").convert("RGBA"))
    alto = np.concatenate([barra[:20], barra[20:26], barra[-12:]])
    medio = alto[:, 40:150]
    relleno = np.concatenate([medio, medio], axis=1)[:, :236 - 26 - 16]
    Image.fromarray(np.concatenate([alto[:, :26], relleno, alto[:, -16:]], axis=1)).save(UI / "barra_cinematica.png")


def panel_nueve_partes() -> None:
    """El panel de todo el juego: las esquinas son los nudos del marco chico (la de arriba a la izquierda, la de la
    derecha en espejo, sin el hueso), los bordes son tramos de madera y el centro, pergamino. 9 + 6 + 9 = 24 px."""
    m = np.asarray(Image.open(UI / "marco_chico.png").convert("RGBA"))
    ancho, alto = m.shape[1], m.shape[0]
    der = np.concatenate([m[12:15, ancho - 9:]] * 2)   # tramo liso, sin amarres (se estira)
    centro = np.tile(m[11:12, 18:19], (6, 6, 1))
    arriba = np.concatenate([m[0:9, ancho - 9:][:, ::-1], m[0:9, 20:26], m[0:9, ancho - 9:]], axis=1)
    medio = np.concatenate([der[:, ::-1], centro, der], axis=1)
    abajo = np.concatenate([m[alto - 9:, 0:9], m[alto - 9:, 14:20], m[alto - 9:, ancho - 9:]], axis=1)
    Image.fromarray(np.concatenate([arriba, medio, abajo])).save(UI / "panel.png")


def tabla_combate() -> None:
    """La tabla de madera de las cajas de estado del combate (interfaz.md 3): tablones con veta, borde oscuro, luz
    arriba y, en las esquinas, los nudos del panel. 24×24, nueve partes con 9 px de margen."""
    lado = 24
    madera = np.zeros((lado, lado, 4), np.uint8)
    tonos = [(0x8e, 0x5b, 0x34), (0x84, 0x53, 0x2f), (0x8e, 0x5b, 0x34), (0x96, 0x62, 0x39)]
    for y in range(lado):
        tono = tonos[(y // 3) % len(tonos)]
        madera[y, :, :3] = tono
        madera[y, :, 3] = 255
        if y % 6 == 5:   # junta entre tablones
            madera[y, :, :3] = (0x5e, 0x3a, 0x1f)
    madera[2:-2, 2:-2][1::6, 3::7, :3] = (0x6e, 0x44, 0x25)   # vetas
    madera[1, 1:-1, :3] = (0xb8, 0x84, 0x52)                    # luz de arriba
    madera[1:-1, 1, :3] = (0xa8, 0x76, 0x46)
    madera[-2, 1:-1, :3] = (0x5e, 0x3a, 0x1f)                    # sombra de abajo
    madera[1:-1, -2, :3] = (0x5e, 0x3a, 0x1f)
    madera[0, :, :3] = madera[-1, :, :3] = (0x2b, 0x1a, 0x0e)   # contorno
    madera[:, 0, :3] = madera[:, -1, :3] = (0x2b, 0x1a, 0x0e)
    panel = np.asarray(Image.open(UI / "panel.png").convert("RGBA"))
    imagen = Image.fromarray(madera)
    nudo = Image.fromarray(panel[:7, :7])
    for x, y, espejo in ((0, 0, False), (lado - 7, 0, True), (0, lado - 7, False), (lado - 7, lado - 7, True)):
        pieza = nudo.transpose(Image.Transpose.FLIP_LEFT_RIGHT) if espejo else nudo
        if y:
            pieza = pieza.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
        imagen.alpha_composite(pieza, (x, y))
    imagen.save(UI / "tabla.png")


def main() -> None:
    vista = None
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        vista.mkdir(parents=True, exist_ok=True)
    for hoja, destinos in HOJAS.items():
        pix = np.asarray(Image.open(FUENTE / hoja).convert("RGB")).astype(float)
        etiquetas, orden = manchas(pix)
        if len(orden) != len(destinos):
            raise SystemExit(f"{hoja}: {len(orden)} piezas, se esperaban {len(destinos)}")
        for (etiqueta, caja), (carpeta, nombre, factor) in zip(orden, destinos):
            if carpeta is None:
                continue
            imagen = reducir(pix[caja], etiquetas[caja] == etiqueta, factor)
            imagen.save(carpeta / f"{nombre}.png")
            if vista:
                imagen.resize((imagen.width * 4, imagen.height * 4), Image.Resampling.NEAREST).save(vista / f"{nombre}.png")
            print(f"{nombre}: {imagen.width}×{imagen.height}")
    barra_cinematica()
    panel_nueve_partes()
    tabla_combate()


if __name__ == "__main__":
    main()
