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

## Modelos para el informe
- Autómata: `DFA` en Python. Desde `menu` se puede elegir `montana`, `fisico`, `mochila`, `checklist` o `salir`. En las cuatro consultas, `calcular` vuelve al mismo estado y `volver` vuelve al menú. `salir` es estado terminal. La disponibilidad de información es una precondición adicional (primero generar un plan). Las entradas inválidas conservan el estado; para formalizar un DFA total, agregar estado sumidero para secuencias inválidas o definir los errores como bucles según la interfaz.
- Motor experto: `requiere/6`, `alerta/6`; los hechos de ruta, duración y condiciones determinan recomendaciones.
- Máquina de Turing: `delta/5`, `paso/4`, `mover/5`, `maquina/2`. Lenguaje 1+, alfabeto de entrada {0,1}, cinta {0,1,x,b}, estados q0, q1, qa, qr. q0 lee el primer 1 y escribe x; q1 hace lo mismo con cada 1 restante. Un 0 rechaza; blanco en q1 acepta; blanco en q0 rechaza. Tiempo O(n), espacio O(n) para representación de cinta. Verifica marcas, no seguridad real.
- Selección combinatoria: `subconjunto/4` genera 2^n subconjuntos de n extras, `mejor_opcional/4` filtra y ordena por utilidad y menor volumen. La versión de decisión general de mochila 0/1 pregunta si existe un subconjunto con volumen <= C y utilidad >= U; es NP-completa (reducción desde mochila y certificado verificable). La versión implementada maximiza utilidad. Enumerar cuesta O(2^n) nodos; copiar soluciones y ordenar puede llevar O(n*2^n + n*2^n) comparaciones/operaciones con claves numéricas de tamaño acotado y listas compartidas o copiadas según implementación; almacenamiento hasta O(n*2^n). El tamaño real varía con la búsqueda, claves y representación. No descarta equipo obligatorio.
- Volumen: los valores del catálogo son didácticos y editables; suma O(k) para k elementos. El agua total usa días x volumen diario planificado + reserva; el agua transportada usa el mayor tramo sin recarga. No prescribe una tasa de consumo. La suma de volumen no certifica ajuste real.