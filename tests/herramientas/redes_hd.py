"""Las cuatro redes, recortadas de la imagen de referencia del autor (arte/ui/referencias/3.png).

    python tests/herramientas/redes_hd.py

Red básica (cuero) = red, Red resistente (madera) = red_cuero, Red potente (piedra) = red_hueso,
Red de hierro = red_metalica (los id se quedan por las partidas guardadas).
Salidas:
- assets/sprites_hd/ui/objetos/<id>.png: el icono de la mochila, 64×64 reales (16×16 en el juego).
  Los huecos de la malla quedan medio transparentes para que se lea como red sobre el pergamino.
- assets/sprites/ui/objetos/<id>.png: el mismo icono a 16×16 (por si falta el HD).
- assets/sprites_hd/ui/redes/<id>.png: la red lanzada, 128×128 reales (32×32 en el juego), con los
  huecos oscuros y opacos: se ve que algo quedó dentro.
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

RAIZ = Path(__file__).resolve().parents[2]
ORIGEN = RAIZ / "arte" / "ui" / "referencias" / "3.png"
## Cajas (x0, y0, x1, y1) de cada red en la imagen de 1536×1024.
CAJAS = {
    "red": (22, 158, 370, 528),
    "red_cuero": (406, 158, 762, 542),
    "red_hueso": (774, 154, 1136, 536),
    "red_metalica": (1167, 156, 1513, 542),
}
## Luz (máximo de RGB) por debajo de la cual un punto es hueco de la malla.
LUZ_HUECO = 60
ALFA_HUECO_ICONO = 0.6
## El bulto oscuro dentro de la red lanzada: más oscuro en el centro.
COLOR_BULTO = np.array([0.10, 0.08, 0.07])


def recorte(caja: tuple) -> np.ndarray:
    imagen = np.array(Image.open(ORIGEN).convert("RGBA").crop(caja)).astype(np.float64) / 255.0
    # Cuadrado, con la red centrada.
    alto, ancho = imagen.shape[:2]
    lado = max(alto, ancho)
    cuadro = np.zeros((lado, lado, 4))
    y, x = (lado - alto) // 2, (lado - ancho) // 2
    cuadro[y:y + alto, x:x + ancho] = imagen
    return cuadro


def con_huecos(rgba: np.ndarray, alfa_hueco: float) -> np.ndarray:
    salida = rgba.copy()
    luz = rgba[..., :3].max(axis=2) * 255.0
    # Transición suave entre hueco (oscuro) y cuerda.
    t = np.clip((luz - LUZ_HUECO) / 30.0, 0.0, 1.0)
    salida[..., 3] = rgba[..., 3] * (alfa_hueco + (1.0 - alfa_hueco) * t)
    return salida


def escalar(rgba: np.ndarray, lado: int) -> np.ndarray:
    """Lanczos con el alfa premultiplicado, sin binarizar el alfa (los huecos son medio transparentes)."""
    premul = np.dstack([rgba[..., :3] * rgba[..., 3:4], rgba[..., 3:4]]).astype(np.float32)
    canales = [np.asarray(Image.fromarray(premul[..., c], "F").resize((lado, lado), Image.LANCZOS)) for c in range(4)]
    a = np.clip(canales[3], 0.0, 1.0)
    a[a < 0.04] = 0.0
    color = np.dstack([np.clip(canales[c] / np.maximum(a, 1e-3), 0.0, 1.0) for c in range(3)])
    return (np.dstack([color, a]) * 255.0).round().astype(np.uint8)


def con_bulto(rgba: np.ndarray) -> np.ndarray:
    """La red sobre una sombra opaca con su forma (rellena), más oscura hacia el centro."""
    relleno = ndimage.binary_fill_holes(ndimage.binary_closing(rgba[..., 3] > 0.5, iterations=6))
    relleno = ndimage.binary_erosion(relleno, iterations=10)
    lado = rgba.shape[0]
    yy, xx = np.mgrid[0:lado, 0:lado] / lado - 0.5
    claro = np.clip(np.hypot(xx, yy) * 1.6, 0.0, 1.0)[..., None]
    fondo = np.zeros_like(rgba)
    fondo[..., :3] = COLOR_BULTO * (1.0 - claro) + np.array([0.27, 0.2, 0.15]) * claro
    fondo[..., 3] = ndimage.gaussian_filter(relleno.astype(float), 3.0)
    # La red encima del bulto.
    a = rgba[..., 3:4]
    salida = np.empty_like(rgba)
    salida[..., 3:4] = a + fondo[..., 3:4] * (1.0 - a)
    salida[..., :3] = (rgba[..., :3] * a + fondo[..., :3] * fondo[..., 3:4] * (1.0 - a)) / np.maximum(salida[..., 3:4], 1e-3)
    return salida


def guardar(rgba: np.ndarray, lado: int, ruta: Path) -> None:
    ruta.parent.mkdir(parents=True, exist_ok=True)
    escalada = escalar(rgba, lado)
    Image.fromarray(escalada).save(ruta)
    print(ruta.relative_to(RAIZ), escalada.shape[1], "x", escalada.shape[0])


def main() -> None:
    for ident, caja in CAJAS.items():
        red = recorte(caja)
        icono = con_huecos(red, ALFA_HUECO_ICONO)
        guardar(icono, 64, RAIZ / "assets" / "sprites_hd" / "ui" / "objetos" / f"{ident}.png")
        guardar(icono, 16, RAIZ / "assets" / "sprites" / "ui" / "objetos" / f"{ident}.png")
        guardar(con_bulto(red), 128, RAIZ / "assets" / "sprites_hd" / "ui" / "redes" / f"{ident}.png")


if __name__ == "__main__":
    main()
