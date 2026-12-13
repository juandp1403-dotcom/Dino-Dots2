"""El icono de la Leña de la tribu (objeto clave): el haz de troncos atado con cuerda del autor, el mismo
de las cinemáticas (assets/sprites_hd/cinematica/dd2_troncos.png, de arte/intro, objetos.jpg).

    python tests/herramientas/icono_lena_dd2.py

Salidas:
- assets/sprites_hd/ui/objetos/lena_tribu.png: el icono de la mochila, 64×64 reales (16×16 en el juego).
- assets/sprites/ui/objetos/lena_tribu.png: el mismo a 16×16 (por si falta el HD).
"""
from pathlib import Path

import numpy as np
from PIL import Image

from redes_hd import guardar

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = RAIZ / "assets" / "sprites_hd" / "cinematica" / "dd2_troncos.png"
## Aire alrededor del haz, en fracción del lado (que no toque el borde de la fila).
MARGEN = 0.04


def cuadrado(rgba: np.ndarray) -> np.ndarray:
    filas = np.where(rgba[..., 3].max(axis=1) > 0.05)[0]
    columnas = np.where(rgba[..., 3].max(axis=0) > 0.05)[0]
    recorte = rgba[filas[0]:filas[-1] + 1, columnas[0]:columnas[-1] + 1]
    alto, ancho = recorte.shape[:2]
    lado = int(round(max(alto, ancho) * (1.0 + 2.0 * MARGEN)))
    cuadro = np.zeros((lado, lado, 4))
    y = (lado - alto) // 2 + int(lado * MARGEN * 0.5)  # un poco abajo: el haz se apoya en la fila
    x = (lado - ancho) // 2
    cuadro[y:y + alto, x:x + ancho] = recorte
    return cuadro


def main() -> None:
    haz = cuadrado(np.array(Image.open(ORIGEN).convert("RGBA")).astype(np.float64) / 255.0)
    guardar(haz, 64, RAIZ / "assets" / "sprites_hd" / "ui" / "objetos" / "lena_tribu.png")
    guardar(haz, 16, RAIZ / "assets" / "sprites" / "ui" / "objetos" / "lena_tribu.png")


if __name__ == "__main__":
    main()
