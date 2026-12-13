"""Genera la letra chica de Dino-dots (formato BMFont: .fnt + .png), para los textos secundarios: notas de la
Dinorecorder, huesos de tipo, ayudas de teclas. Antes se encogía la letra normal al 75 %, y una letra pixel a
escala no entera se deforma (en pantalla completa ×6 cada píxel salía de 4 o 5 píxeles reales).

Uso (desde la raíz del proyecto):  python tests/herramientas/generar_fuente_chica.py
Salida: assets/fuentes/dino_pixel_chica.fnt y assets/fuentes/dino_pixel_chica.png

Cada glifo es una cuadrícula de 10 filas:
  filas 0-1  acentos de mayúsculas (una marca de 1 píxel en la fila 0, con aire debajo)
  filas 2-7  mayúsculas, números y signos (línea base al final de la fila 7)
  filas 2-3  astas de las minúsculas (b, d, h…) y sus acentos
  filas 4-7  altura de las minúsculas
  filas 8-9  descendentes (g, j, p, q, y, coma)
Los glifos de 6 filas van en las filas 2-7; los de 7, en 2-8; los de 8, en 2-9.
"""
from pathlib import Path
from PIL import Image

ALTO = 10
BASE = 8
ALTO_LINEA = 9   # los descendentes (filas 8-9) solo tocan la fila 0 de la siguiente: acentos de mayúscula
ESPACIADO = 1
ESPACIO = 2

G: dict[str, list[str]] = {}


def g(car: str, *filas: str) -> None:
    G[car] = list(filas)


def m(car: str, *filas: str) -> None:
    """Minúscula sin astas (4 filas, la altura x) o con descendente (6 filas: 4 + 2)."""
    vacia = "." * len(filas[0])
    G[car] = [vacia, vacia] + list(filas) + [vacia] * (6 - len(filas))


# --- Mayúsculas (6 filas) ---
g("A", ".##.", "#..#", "#..#", "####", "#..#", "#..#")
g("B", "###.", "#..#", "###.", "#..#", "#..#", "###.")
g("C", ".###", "#...", "#...", "#...", "#...", ".###")
g("D", "###.", "#..#", "#..#", "#..#", "#..#", "###.")
g("E", "####", "#...", "###.", "#...", "#...", "####")
g("F", "####", "#...", "###.", "#...", "#...", "#...")
g("G", ".###", "#...", "#.##", "#..#", "#..#", ".###")
g("H", "#..#", "#..#", "####", "#..#", "#..#", "#..#")
g("I", "###", ".#.", ".#.", ".#.", ".#.", "###")
g("J", "..##", "...#", "...#", "...#", "#..#", ".##.")
g("K", "#..#", "#.#.", "##..", "#.#.", "#..#", "#..#")
g("L", "#...", "#...", "#...", "#...", "#...", "####")
g("M", "#...#", "##.##", "#.#.#", "#...#", "#...#", "#...#")
g("N", "#..#", "##.#", "#.##", "#..#", "#..#", "#..#")
g("O", ".##.", "#..#", "#..#", "#..#", "#..#", ".##.")
g("P", "###.", "#..#", "#..#", "###.", "#...", "#...")
g("Q", ".##.", "#..#", "#..#", "#..#", "#.#.", ".#.#")
g("R", "###.", "#..#", "#..#", "###.", "#.#.", "#..#")
g("S", ".###", "#...", ".##.", "...#", "...#", "###.")
g("T", "###", ".#.", ".#.", ".#.", ".#.", ".#.")
g("U", "#..#", "#..#", "#..#", "#..#", "#..#", ".##.")
g("V", "#...#", "#...#", "#...#", ".#.#.", ".#.#.", "..#..")
g("W", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#")
g("X", "#..#", "#..#", ".##.", ".##.", "#..#", "#..#")
g("Y", "#.#", "#.#", "#.#", ".#.", ".#.", ".#.")
g("Z", "####", "...#", "..#.", ".#..", "#...", "####")

# --- Números (6 filas) ---
g("0", ".##.", "#..#", "#.##", "##.#", "#..#", ".##.")
g("1", ".#.", "##.", ".#.", ".#.", ".#.", "###")
g("2", ".##.", "#..#", "...#", "..#.", ".#..", "####")
g("3", "###.", "...#", ".##.", "...#", "...#", "###.")
g("4", "#..#", "#..#", "####", "...#", "...#", "...#")
g("5", "####", "#...", "###.", "...#", "...#", "###.")
g("6", ".##.", "#...", "###.", "#..#", "#..#", ".##.")
g("7", "####", "...#", "..#.", ".#..", ".#..", ".#..")
g("8", ".##.", "#..#", ".##.", "#..#", "#..#", ".##.")
g("9", ".##.", "#..#", "#..#", ".###", "...#", ".##.")

# --- Minúsculas ---
m("a", ".##", "#.#", "#.#", ".##")
g("b", "#..", "#..", "##.", "#.#", "#.#", "##.")
m("c", ".##", "#..", "#..", ".##")
g("d", "..#", "..#", ".##", "#.#", "#.#", ".##")
m("e", ".#.", "###", "#..", ".##")
g("f", ".##", "#..", "##.", "#..", "#..", "#..")
m("g", ".##", "#.#", "#.#", ".##", "..#", "##.")
g("h", "#..", "#..", "##.", "#.#", "#.#", "#.#")
g("i", ".", "#", ".", "#", "#", "#")
g("j", "..", ".#", "..", ".#", ".#", ".#", ".#", "#.")
g("k", "#..", "#..", "#.#", "##.", "#.#", "#.#")
g("l", "#.", "#.", "#.", "#.", "#.", ".#")
m("m", "####.", "#.#.#", "#.#.#", "#.#.#")
m("n", "##.", "#.#", "#.#", "#.#")
m("o", ".#.", "#.#", "#.#", ".#.")
m("p", "##.", "#.#", "#.#", "##.", "#..", "#..")
m("q", ".##", "#.#", "#.#", ".##", "..#", "..#")
m("r", "#.#", "##.", "#..", "#..")
m("s", ".##", "#..", "..#", "##.")
g("t", "...", ".#.", "###", ".#.", ".#.", "..#")
m("u", "#.#", "#.#", "#.#", ".##")
m("v", "#.#", "#.#", "#.#", ".#.")
m("w", "#...#", "#...#", "#.#.#", ".#.#.")
m("x", "#.#", ".#.", ".#.", "#.#")
m("y", "#.#", "#.#", "#.#", ".##", "..#", "##.")
m("z", "###", "..#", ".#.", "###")

# --- Signos (6 filas; 7 u 8 si bajan de la línea) ---
g(".", ".", ".", ".", ".", ".", "#")
g(",", "..", "..", "..", "..", "..", ".#", "#.")
g(":", ".", ".", "#", ".", ".", "#")
g(";", "..", "..", ".#", "..", "..", ".#", "#.")
g("!", "#", "#", "#", "#", ".", "#")
g("¡", "#", ".", "#", "#", "#", "#")
g("?", ".##.", "#..#", "..#.", ".#..", "....", ".#..")
g("¿", "..#.", "....", "..#.", ".#..", "#..#", ".##.")
g("'", "#", "#", ".", ".", ".", ".")
g('"', "#.#", "#.#", "...", "...", "...", "...")
g("-", "..", "..", "..", "##", "..", "..")
# Guion que no parte la línea (T‑Rey no se corta en "T-" / "Rey"): el mismo dibujo.
g("‑", "..", "..", "..", "##", "..", "..")
g("+", "...", "...", ".#.", "###", ".#.", "...")
g("=", "...", "...", "###", "...", "###", "...")
g("/", "..#", "..#", ".#.", ".#.", "#..", "#..")
g("(", ".#", "#.", "#.", "#.", "#.", ".#")
g(")", "#.", ".#", ".#", ".#", ".#", "#.")
g("[", "##", "#.", "#.", "#.", "#.", "##")
g("]", "##", ".#", ".#", ".#", ".#", "##")
g("%", "#..#", "...#", "..#.", ".#..", "#...", "#..#")
g("*", "...", "#.#", ".#.", "#.#", "...", "...")
g("<", "...", "..#", ".#.", "#..", ".#.", "..#")
g(">", "...", "#..", ".#.", "..#", ".#.", "#..")
g("_", "...", "...", "...", "...", "...", "...", "###")
g("#", ".#.#.", "#####", ".#.#.", "#####", ".#.#.", ".....")
g("&", ".#..", "#.#.", ".#..", "#.##", "#..#", ".##.")
g("…", ".....", ".....", ".....", ".....", ".....", "#.#.#")
g("×", "...", "...", "#.#", ".#.", "#.#", "...")
g("·", ".", ".", ".", "#", ".", ".")
g("½", "#...#.", "#..#..", "#.###.", ".#...#", "#...#.", "...###")
g("—", ".....", ".....", ".....", "#####", ".....", ".....")
g("▶", "#...", "##..", "###.", "##..", "#...", "....")
g("▼", ".....", ".....", "#####", ".###.", "..#..", ".....")
g("▲", ".....", "..#..", ".###.", "#####", ".....", ".....")


def a_10_filas(filas: list[str]) -> list[str]:
    vacia = "." * len(filas[0])
    assert len(filas) in (6, 7, 8), filas
    return [vacia, vacia] + filas + [vacia] * (8 - len(filas))


def con_marca(base: str, marca: dict[int, str]) -> list[str]:
    """Copia un glifo (ya en 10 filas) y pinta encima las filas de la marca."""
    filas = a_10_filas(G[base])
    ancho = len(filas[0])
    nuevas = list(filas)
    for fila, patron in marca.items():
        patron = patron.rjust(ancho, ".")[:ancho] if len(patron) < ancho else patron[:ancho]
        nuevas[fila] = "".join("#" if (p == "#" or f == "#") else "." for p, f in zip(patron, filas[fila]))
    return nuevas


GLIFOS: dict[str, list[str]] = {c: a_10_filas(f) for c, f in G.items()}
# Minúsculas acentuadas: la tilde es un píxel arriba a la derecha (fila 2), con aire hasta la letra.
for base, acentuada in zip("aeou", "áéóú"):
    GLIFOS[acentuada] = con_marca(base, {2: ".#."})
GLIFOS["í"] = ["..", "..", ".#", "..", "#.", "#.", "#.", "#.", "..", ".."]
GLIFOS["ñ"] = con_marca("n", {2: "###"})
GLIFOS["ü"] = con_marca("u", {2: "#.#"})
# Mayúsculas acentuadas: la marca en la fila 0, con la fila 1 libre.
for base, acentuada in zip("AEIOU", "ÁÉÍÓÚ"):
    ancho = len(G[base][0])
    GLIFOS[acentuada] = con_marca(base, {0: "." * (ancho // 2) + "#"})
GLIFOS["Ñ"] = con_marca("N", {0: "####"})
GLIFOS["Ü"] = con_marca("U", {0: "#..#"})


def main() -> None:
    raiz = Path(__file__).resolve().parents[2]
    salida = raiz / "assets" / "fuentes"
    ancho_atlas = 256
    x = y = 1
    posiciones: dict[str, tuple[int, int, int]] = {}
    for car, filas in GLIFOS.items():
        ancho = len(filas[0])
        assert all(len(f) == ancho for f in filas) and len(filas) == ALTO, car
        if x + ancho + 1 > ancho_atlas:
            x = 1
            y += ALTO + 1
        posiciones[car] = (x, y, ancho)
        x += ancho + 1
    alto_atlas = 1
    while alto_atlas < y + ALTO + 1:
        alto_atlas *= 2
    img = Image.new("RGBA", (ancho_atlas, alto_atlas), (0, 0, 0, 0))
    for car, (px, py, ancho) in posiciones.items():
        for fy, fila in enumerate(GLIFOS[car]):
            for fx, c in enumerate(fila):
                if c == "#":
                    img.putpixel((px + fx, py + fy), (255, 255, 255, 255))
    img.save(salida / "dino_pixel_chica.png")
    lineas = [
        'info face="DinoPixelChica" size=%d bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0' % ALTO,
        "common lineHeight=%d base=%d scaleW=%d scaleH=%d pages=1 packed=0" % (ALTO_LINEA, BASE, ancho_atlas, alto_atlas),
        'page id=0 file="dino_pixel_chica.png"',
        "chars count=%d" % (len(posiciones) + 1),
        "char id=32 x=0 y=0 width=0 height=0 xoffset=0 yoffset=0 xadvance=%d page=0 chnl=15" % ESPACIO,
    ]
    for car, (px, py, ancho) in posiciones.items():
        lineas.append("char id=%d x=%d y=%d width=%d height=%d xoffset=0 yoffset=0 xadvance=%d page=0 chnl=15"
                      % (ord(car), px, py, ancho, ALTO, ancho + ESPACIADO))
    (salida / "dino_pixel_chica.fnt").write_text("\n".join(lineas) + "\n", encoding="utf-8")
    print("Letra chica generada: %d glifos" % (len(posiciones) + 1))
    # Muestra ampliada para revisarla.
    if "--vista" in __import__("sys").argv:
        destino = Path(__import__("sys").argv[-1])
        img.resize((ancho_atlas * 6, alto_atlas * 6), Image.NEAREST).save(destino)


if __name__ == "__main__":
    main()
