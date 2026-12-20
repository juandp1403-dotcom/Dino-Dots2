"""Herramienta: convierte la tabla de dinorecorder.md en data/dinorecorder.json.

Uso: python tests/herramientas/generar_dinorecorder.py
Cada fila: N.º | id | Frase | Altura | Peso | Hábitat | Dieta | Biología.
Avisa si un texto pasa del límite que cabe en la página (frase 24, hábitat y dieta 46, biología 92).
"""
import json
import pathlib

RAIZ = pathlib.Path(__file__).resolve().parents[2]
ORIGEN = RAIZ / "docs" / "diseno" / "dinorecorder.md"
DESTINO = RAIZ / "data" / "dinorecorder.json"
COLUMNAS = ["numero", "id", "frase", "altura", "peso", "habitat", "dieta", "biologia"]
LIMITES = {"frase": 24, "habitat": 46, "dieta": 46, "biologia": 92}


def main() -> None:
    datos = {}
    for linea in ORIGEN.read_text(encoding="utf-8").splitlines():
        celdas = [c.strip() for c in linea.strip().strip("|").split("|")]
        if len(celdas) != len(COLUMNAS) or not celdas[0].isdigit():
            continue
        fila = dict(zip(COLUMNAS, celdas))
        for campo, limite in LIMITES.items():
            if len(fila[campo]) > limite:
                print(f"Aviso: {fila['id']}.{campo} tiene {len(fila[campo])} caracteres (máx. {limite})")
        ident = fila.pop("id")
        fila["numero"] = int(fila["numero"])
        datos[ident] = fila
    DESTINO.write_text(json.dumps(datos, ensure_ascii=False, indent="\t") + "\n", encoding="utf-8")
    print(f"{len(datos)} dinos -> {DESTINO.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
