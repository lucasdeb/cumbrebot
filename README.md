# CumbreBot
Sistema experto web local (HTML, CSS, Flask, SWI-Prolog y PySwip).

## Instalación
Dentro de la carpeta descomprimida `cumbrebot`, con Python 3.10+ y SWI-Prolog instalados:

```sh
swipl --version
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
python cumbrebot.py
```
Abrir http://127.0.0.1:5000. Para detener el servidor, Ctrl+C. No ejecutar el programa con `flask run` ni con varios hilos. El estado dura hasta cerrar el servidor; es una demo local para un usuario.