from pathlib import Path
from math import isfinite, floor, ceil
from flask import Flask, render_template, request, redirect
from pyswip import Prolog

app = Flask(__name__)
prolog = Prolog()
prolog.consult(str(Path(__file__).with_name('cumbrebot.pl')))

# Funcion para hacre las consultas
def q(consulta):
    return list(prolog.query(consulta))


def lista(atoms):
    # Solo se utiliza con identificadores internos validados o bits enteros.
    return '[' + ','.join(map(str, atoms)) + ']'


montanas = q('montana(M,Nombre,Region), altura(M,Altura,FuenteAltura)')
rutas = {m['M']: q(f"ruta({m['M']},R,Nombre,Fuente,Categoria)") for m in montanas}
condiciones = {'frio':'Frío', 'frio_intenso':'Frío intenso', 'viento':'Viento',
               'lluvia':'Lluvia', 'nieve':'Nieve', 'hielo':'Nieve dura / hielo',
               'tecnico':'Terreno técnico o glaciar'}

# Autómata finito determinista. Las entradas fuera de la tabla se rechazan. En la aplicación se informa el error y se conserva el estado.
DFA = {('menu',accion):accion for accion in ('montana','fisico','mochila','checklist','salir')}
DFA.update({(estado,'volver'):'menu' for estado in ('montana','fisico','mochila','checklist')})
DFA.update({(estado,'calcular'):estado for estado in ('montana','fisico','mochila','checklist')})
# Un único usuario local: no se necesita una base de datos ni cuentas.
estado = 'menu'
plan = None


def transicion(evento):
    global estado
    destino = DFA.get((estado,evento))
    if destino is None:
        raise ValueError('Acción inválida para el estado actual.')
    if destino in ('fisico','mochila','checklist') and plan is None:
        raise ValueError('Primero consultá una montaña y generá tu plan.')
    estado = destino


def entero(campo,minimo,maximo):
    n = int(request.form[campo])
    if not minimo <= n <= maximo: raise ValueError(f'{campo}: valor fuera de rango.')
    return n


def decimal(campo,minimo=0,maximo=1000):
    n = float(request.form[campo].replace(',','.'))
    if not isfinite(n) or not minimo <= n <= maximo: raise ValueError(f'{campo}: valor fuera de rango.')
    return n


def seleccion(campo,permitidos):
    valor = request.form.get(campo,'')
    if valor not in permitidos: raise ValueError(f'{campo}: opción inválida.')
    return valor


def preparar():
    m = seleccion('montana',rutas)
    r = seleccion('ruta',[x['R'] for x in rutas[m]])
    dias = entero('dias',1,60)
    pernocte = seleccion('pernocte',['campamento','refugio','sin_pernocte'])
    if dias > 1 and pernocte == 'sin_pernocte': raise ValueError('Para varios días indicá el tipo de pernocte.')
    cond = request.form.getlist('cond')
    if not set(cond) <= condiciones.keys(): raise ValueError('Condición desconocida.')
    if pernocte == 'campamento': cond.append('campamento')
    # La ruta y los días son argumentos de las reglas del sistema experto.
    filas = q(f'requiere({m},{r},{dias},{lista(cond)},I,Motivo), equipo(I,Nombre,V)')
    equipo = {}
    for f in filas:
        item = equipo.setdefault(f['I'],{'id':f['I'],'nombre':f['Nombre'],'volumen':f['V']/10,'motivos':[]})
        if f['Motivo'] not in item['motivos']: item['motivos'].append(f['Motivo'])
    nombre = next(x for x in montanas if x['M']==m)
    ruta = next(x for x in rutas[m] if x['R']==r)
    tecnico = bool(q(f'tecnica({m},{r})')) or 'tecnico' in cond
    return {'m':m,'r':r,'nombre':nombre['Nombre'],'region':nombre['Region'],'altura':nombre['Altura'],'fuente_altura':nombre['FuenteAltura'],'ruta':ruta,'dias':dias,
            'cond':cond,'equipo':list(equipo.values()),'tecnico':tecnico,'pernocte':pernocte}


def perfil():
    fisico = seleccion('fisico',['bajo','medio','alto'])
    experiencia = seleccion('experiencia',['principiante','intermedio','avanzado'])
    formacion = seleccion('formacion',['si','no'])
    aclimatacion = entero('aclimatacion',0,60)
    avisos = [x['A'] for x in q(f"alerta({plan['m']},{plan['r']},{fisico},{experiencia},{formacion},A)")]
    if plan['tecnico'] and formacion == 'no': avisos.append('Declaraste actividad técnica sin formación específica.')
    if aclimatacion == 0: avisos.append('No informaste días previos de aclimatación. Revisar itinerario y altitudes de pernocte.')
    return {'fisico':fisico,'experiencia':experiencia,'formacion':formacion,'aclimatacion':aclimatacion,'avisos':list(dict.fromkeys(avisos))}


def mochila():
    capacidad = decimal('capacidad',1,200)
    diario = decimal('agua_diaria',0.1,30)
    tramo = entero('dias_sin_agua',1,plan['dias'])
    reserva = decimal('reserva',0,30)
    comida_diaria = decimal('comida_diaria',0.1,30)
    agua = diario*tramo+reserva
    comida = comida_diaria*plan['dias']
    # Se suman todas las cargas requeridas antes de contemplar extras.
    # Las botas puestas tienen volumen 0; el equipo técnico debe ser medido.
    otros = sum(decimal('v_'+i['id'],0,200) for i in plan['equipo'] if i['id'] not in ('agua','comida'))
    recipientes = decimal('recipientes',0,20)
    total = otros+agua+comida+recipientes
    libre = capacidad-total
    margen = floor(libre*10+1e-8)
    resultado = {'capacidad':capacidad,'agua':agua,'agua_total':diario*plan['dias']+reserva,
                 'comida':comida,'total':total,'libre':libre,'dias':plan['dias'],'tramo':tramo,'extras':[], 'utilidad':0,'extra_vol':0}
    if margen >= 0 and not plan['tecnico'] and plan['r'] != 'pendiente':
        fila = q(f'mejor_opcional({margen},S,V,U)')[0]
        nombres = {x['I']:x['N'] for x in q('opcional(I,N,_,_)')}
        resultado.update(extras=[nombres[i] for i in fila['S']],utilidad=fila['U'],extra_vol=fila['V']/10)
    return resultado


def checklist():
    verificados = set(request.form.getlist('verificado'))
    ids = [i['id'] for i in plan['equipo']]
    if not verificados <= set(ids): raise ValueError('Elemento no reconocido.')
    bits = [int(i in verificados) for i in ids]
    resultado = q(f'maquina({lista(bits)},E)')[0]['E']
    return {'bits':bits,'estado':resultado,'faltan':[i['nombre'] for i in plan['equipo'] if i['id'] not in verificados],
            'verificados':verificados}


@app.route('/', methods=['GET','POST'])
def inicio():
    global plan
    resultado = None
    error = None
    if request.method == 'POST':
        try:
            evento = request.form.get('evento','')
            transicion(evento)
            if evento == 'calcular':
                if estado == 'montana': plan = preparar()
                elif estado == 'fisico': resultado = perfil()
                elif estado == 'mochila': resultado = mochila()
                elif estado == 'checklist': resultado = checklist()
        except (ValueError, KeyError) as exc:
            error = str(exc)
    return render_template('index.html',estado=estado,plan=plan,montanas=montanas,rutas=rutas,
                           condiciones=condiciones,resultado=resultado,error=error)


if __name__ == '__main__':
    print('Abrí http://127.0.0.1:5000 en tu navegador. Ctrl+C para detener el servidor.')
    # Un solo hilo para que PySwip use el mismo intérprete de Prolog.
    app.run(host='127.0.0.1',port=5000,threaded=False,debug=False)
