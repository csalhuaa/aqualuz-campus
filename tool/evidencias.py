"""Ejecuta las comprobaciones automáticas y guarda sus salidas en docs/evidencias.

Uso, desde la carpeta del proyecto (requiere Flutter, Firebase CLI y Java):
    python tool/evidencias.py
"""
import datetime
import pathlib
import re
import shutil
import subprocess
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent
DESTINO = RAIZ / 'docs' / 'evidencias'

COMPROBACIONES = [
    ('analisis.txt', ['flutter', 'analyze']),
    ('pruebas-app.txt', ['flutter', 'test', '--reporter', 'expanded', '--concurrency=1']),
    (
        'pruebas-reglas.txt',
        [
            'firebase', 'emulators:exec', '--only', 'auth,firestore',
            'python tool/probar_reglas.py',
        ],
    ),
]


def limpiar(texto):
    """Quita las rutas propias del equipo y los códigos de color."""
    texto = re.sub(chr(27) + r"\[[0-9;]*m", "", texto)
    for ruta in (str(RAIZ), RAIZ.as_posix()):
        texto = texto.replace(ruta + '\\', '').replace(ruta + '/', '')
        texto = texto.replace(ruta, '.')
    return texto


def main():
    DESTINO.mkdir(parents=True, exist_ok=True)
    fallas = 0
    for archivo, comando in COMPROBACIONES:
        ejecutable = shutil.which(comando[0])
        if ejecutable is None:
            print(f'No se encontró {comando[0]}')
            fallas += 1
            continue
        resultado = subprocess.run(
            [ejecutable, *comando[1:]],
            cwd=RAIZ,
            capture_output=True,
            text=True,
            encoding='utf-8',
            errors='replace',
        )
        fecha = datetime.datetime.now().strftime('%d/%m/%Y %H:%M')
        orden = ' '.join(comando)
        salida = limpiar(resultado.stdout + resultado.stderr).strip()
        (DESTINO / archivo).write_text(
            f'Ejecutado: {fecha}\nOrden: {orden}\n'
            f'Código de salida: {resultado.returncode}\n\n{salida}\n',
            encoding='utf-8',
        )
        print(f'{archivo}: salida {resultado.returncode}')
        fallas += resultado.returncode != 0
    sys.exit(1 if fallas else 0)


if __name__ == '__main__':
    main()
