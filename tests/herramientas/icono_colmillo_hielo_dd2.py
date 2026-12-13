"""El icono del Colmillo de hielo (trofeo de la tribu del Hielo, objetos.md): un colmillo de mamut curvo,
blanco y azul hielo, con una tira de cuero atada en la base y una cuenta azul colgando.

Provisional: no hay dibujo del autor. Se dibuja píxel a píxel en una cuadrícula de 32×32 (escarcha,
brillo y contorno a mano) y se amplía sin mezclar a 64×64 (HD, 16×16 en el juego).

    python tests/herramientas/icono_colmillo_hielo_dd2.py [--vista carpeta]

Salidas:
- assets/sprites_hd/ui/objetos/colmillo_hielo.png  (64×64 reales)
- assets/sprites/ui/objetos/colmillo_hielo.png     (16×16)
"""
import math
import sys
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
L = 32
CENTRO = (25.0, 24.0)
RADIO = 16.5

CONTORNO = (28, 42, 74, 255)
SOMBRA = (108, 150, 196, 255)
MEDIO = (178, 214, 240, 255)
CLARO = (226, 242, 252, 255)
BRILLO = (255, 255, 255, 255)
CUERO_OSCURO = (74, 42, 26, 255)
CUERO = (132, 82, 46, 255)
CUERO_CLARO = (176, 120, 70, 255)
CUENTA = (40, 110, 200, 255)
CUENTA_BRILLO = (150, 210, 255, 255)


def dentro(x: float, y: float) -> float:
    """Distancia al centro del colmillo normalizada (0 en la línea central, 1 en el borde); > 1 fuera.
    El colmillo sigue un arco de circunferencia y adelgaza hacia la punta."""
    cx, cy, radio = CENTRO[0], CENTRO[1], RADIO
    angulo = math.atan2(y - cy, x - cx)
    # El arco va de abajo a la izquierda (base, ~180°) hasta arriba a la derecha (punta, ~-80°).
    inicio, fin = math.radians(166), math.radians(272)
    a = angulo % (2 * math.pi)
    if not inicio <= a <= fin:
        return 9.0
    t = (a - inicio) / (fin - inicio)  # 0 en la base, 1 en la punta
    grosor = 4.4 * (1.0 - t) ** 0.8 + 0.4
    d = math.hypot(x - cx, y - cy) - radio
    return abs(d) / grosor if grosor > 0 else 9.0


def dibujar() -> Image.Image:
    img = Image.new("RGBA", (L, L))
    p = img.load()
    cuerpo = set()
    for y in range(L):
        for x in range(L):
            if dentro(x + 0.5, y + 0.5) <= 1.0:
                cuerpo.add((x, y))
    for x, y in cuerpo:
        d = math.hypot(x + 0.5 - CENTRO[0], y + 0.5 - CENTRO[1]) - RADIO  # < 0: lado de dentro (sombra), > 0: fuera (luz)
        n = dentro(x + 0.5, y + 0.5)
        if d < 0 and n > 0.45:
            color = SOMBRA
        elif d > 0 and n > 0.4:
            color = CLARO
        else:
            color = MEDIO
        p[x, y] = color
    # Brillo: una línea fina por el lado de fuera, en la mitad del colmillo.
    for x, y in cuerpo:
        d = math.hypot(x + 0.5 - CENTRO[0], y + 0.5 - CENTRO[1]) - RADIO
        a = math.degrees(math.atan2(y + 0.5 - CENTRO[1], x + 0.5 - CENTRO[0])) % 360
        if 192 <= a <= 248 and 1.0 <= d <= 2.3:
            p[x, y] = BRILLO
    # Escarcha: motas blancas sueltas.
    for x, y in [(10, 12), (14, 8), (19, 5), (8, 17)]:
        if (x, y) in cuerpo:
            p[x, y] = BRILLO
    # Contorno.
    for y in range(L):
        for x in range(L):
            if (x, y) in cuerpo:
                continue
            if any((x + dx, y + dy) in cuerpo for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                p[x, y] = CONTORNO
    # Tira de cuero atada en la base (dos vueltas) y la cuenta que cuelga.
    for fila, color in ((21, CUERO_CLARO), (22, CUERO), (24, CUERO_CLARO), (25, CUERO)):
        for x in range(L):
            if (x, fila) in cuerpo:
                p[x, fila] = color
    for x in range(L):
        for fila in (20, 23, 26):
            if (x, fila) in cuerpo and p[x, fila] not in (CONTORNO,):
                if (x, fila - 1) in cuerpo and p[x, fila - 1] in (CUERO, CUERO_CLARO) or \
                        (x, fila + 1) in cuerpo and p[x, fila + 1] in (CUERO, CUERO_CLARO):
                    p[x, fila] = CUERO_OSCURO
    # El cordón que cuelga y la cuenta azul.
    base_x = max(x for x, y in cuerpo if y == 25) + 1
    for x, y in [(base_x, 25), (base_x + 1, 26), (base_x + 1, 27)]:
        p[x, y] = CUERO_OSCURO
    for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
        p[base_x + 1 + dx, 28 + dy] = CUENTA
    p[base_x + 1, 28] = CUENTA_BRILLO
    for x, y in [(base_x + 1, 30), (base_x + 2, 30), (base_x + 3, 28), (base_x + 3, 29), (base_x, 28), (base_x, 29)]:
        if 0 <= x < L and 0 <= y < L and p[x, y][3] == 0:
            p[x, y] = CONTORNO
    return img


def main() -> None:
    img = dibujar()
    hd = img.resize((64, 64), Image.Resampling.NEAREST)
    normal = img.resize((16, 16), Image.Resampling.BOX)
    for ruta, imagen in ((RAIZ / "assets" / "sprites_hd" / "ui" / "objetos" / "colmillo_hielo.png", hd),
                         (RAIZ / "assets" / "sprites" / "ui" / "objetos" / "colmillo_hielo.png", normal)):
        ruta.parent.mkdir(parents=True, exist_ok=True)
        imagen.save(ruta)
        print(ruta.relative_to(RAIZ), imagen.size)
    if "--vista" in sys.argv:
        vista = Path(sys.argv[sys.argv.index("--vista") + 1])
        fondo = Image.new("RGBA", (L, L), (60, 44, 30, 255))
        fondo.alpha_composite(img)
        fondo.resize((L * 10, L * 10), Image.Resampling.NEAREST).save(vista / "colmillo_hielo.png")


if __name__ == "__main__":
    main()
