% CumbreBot: base de conocimiento académica. Requiere SWI-Prolog y PySwip.
% Los datos no son condiciones actuales ni reemplazan la información oficial.
:- encoding(utf8).

% montana(identificador, nombre, región).
montana(ojos, 'Ojos del Salado', 'Catamarca / Chile').
montana(incahuasi, 'Incahuasi', 'Catamarca / Chile').
montana(san_francisco, 'San Francisco', 'Catamarca / Chile').
montana(nacimiento, 'Nacimiento', 'Catamarca').
montana(walter_penck, 'Walter Penck', 'Región de los Seismiles').
montana(pissis, 'Monte Pissis', 'Catamarca / La Rioja').
montana(tres_cruces, 'Nevado Tres Cruces', 'Argentina / Chile').
montana(muerto, 'El Muerto', 'Región de los Seismiles').
montana(llullaillaco, 'Llullaillaco', 'Salta / Chile').
montana(socompa, 'Socompa', 'Salta / Chile').
montana(lanin, 'Volcán Lanín', 'Neuquén / Chile').
montana(fitz_roy, 'Fitz Roy', 'Patagonia').
montana(torre_egger, 'Torre Egger', 'Patagonia').

% Las rutas registradas no implican condiciones actuales ni acceso garantizado.
% ruta(Montaña, ID, nombre, referencia, categoría).
ruta(ojos, normal_chile, 'Normal desde Chile', 'https://www.andeshandbook.org/montanismo/ruta/8/normal', alta_montana).
ruta(ojos, polaca, 'Polaca', 'https://www.andeshandbook.org/details/general/400', alta_montana).
ruta(incahuasi, col, 'Del Col desde Argentina', 'https://www.andeshandbook.org/montanismo/cerro/142/incahuasi', alta_montana).
ruta(incahuasi, arqueologica, 'Arqueológica', 'https://www.andeshandbook.org/montanismo/cerro/142/incahuasi', alta_montana).
ruta(llullaillaco, norte_chile, 'Normal cara norte desde Chile', 'https://www.andeshandbook.org/details/general/48', alta_montana).
ruta(socompa, normal, 'Normal', 'https://www.andeshandbook.org/montanismo/cerro/866/socompa', alta_montana).
ruta(muerto, normal, 'Normal', 'https://www.andeshandbook.org/montanismo/ruta/422/normal', alta_montana).
ruta(lanin, normal, 'Normal (verificar acceso y requisitos)', 'https://www.argentina.gob.ar/parquesnacionales/regionpatagonia/parque-nacional-lanin/actividades', alta_montana).

ruta(san_francisco, norte, 'Normal - Cara Norte', 'https://www.andeshandbook.org/montanismo/ruta/545/normal-cara_norte', alta_montana).
ruta(pissis, norte, 'Normal por nevero norte', 'https://www.andeshandbook.org/montanismo/ruta/176/normal_por_nevero_norte', alta_montana).
ruta(tres_cruces, glaciar_sur, 'Glaciar Sur (cumbre sur)', 'https://www.andeshandbook.org/montanismo/ruta/222/glaciar_sur', tecnica).
ruta(fitz_roy, supercanaleta, 'Supercanaleta', 'https://www.camptocamp.org/routes/480873/es/fitz-roy-supercanaleta', tecnica).

ruta(torre_egger, titanic, 'Titanic', 'https://publications.americanalpineclub.org/articles/13201214302', tecnica).
ruta(torre_egger, badlands, 'Badlands', 'https://www.pataclimb.com/climbingareas/chalten/torregroup/egger/badlands.html', tecnica).
ruta(fitz_roy, franco_argentina, 'Franco-Argentina', 'https://www.camptocamp.org/routes/480873/es/fitz-roy-supercanaleta', tecnica).

% Siempre se permite consultar condiciones sin suponer una ruta conocida.
ruta(M, pendiente, 'Otra ruta / ruta sin verificar', '', sin_verificar) :- montana(M, _, _).

% Clasificación preliminar del catálogo: no define dificultad clínica ni clima.
% Alturas de referencia en metros, no mediciones propias. Algunas fuentes difieren.
fuente_ign('https://www.ign.gob.ar/NuestrasActividades/Geografia/DatosArgentina/MaximasAlturas').
altura(ojos,6879,F) :- fuente_ign(F).
altura(incahuasi,6619,F) :- fuente_ign(F).
altura(san_francisco,6018,'https://www.andeshandbook.org/details/hill/683').
altura(nacimiento,6436,'https://mda.com.ar/HtMl/Menu/Cazadero.html').
altura(walter_penck,6658,'https://mda.com.ar/HtMl/Menu/Cazadero.html').
altura(pissis,6788,F) :- fuente_ign(F).
altura(tres_cruces,6749,F) :- fuente_ign(F).
altura(muerto,6488,F) :- fuente_ign(F).
altura(llullaillaco,6739,F) :- fuente_ign(F).
altura(socompa,6051,'https://www.andeshandbook.org/montanismo/cerro/866/socompa').
altura(lanin,3776,'https://www.argentina.gob.ar/viaja-por-argentina/que-hacer/ascender-el-volcan-lanin').
altura(fitz_roy,3402,'https://www.camptocamp.org/routes/480873/es/fitz-roy-supercanaleta').
altura(torre_egger,2850,'https://www.pataclimb.com/climbingareas/chalten/torregroup/egger.html').
seismil(M) :- altura(M,A,_), A >= 6000.
tecnica(M,R) :- ruta(M,R,_,_,tecnica).
tecnica(M,_) :- member(M,[fitz_roy,torre_egger]).

% equipo(ID, nombre, volumen orientativo en decilitros). Valores didácticos editables.
equipo(navegacion,'Mapa y navegación',5).
equipo(frontal,'Linterna frontal y batería',5).
equipo(botiquin,'Botiquín y medicación personal',10).
equipo(solar,'Protector solar y lentes',5).
equipo(comunicacion,'Comunicación y contingencia',10).
equipo(emergencia,'Abrigo/refugio de emergencia',15).
equipo(termica,'Primera capa térmica',10).
equipo(impermeable,'Capa impermeable y cortaviento',15).
equipo(pluma_liviana,'Campera de pluma liviana',20).
equipo(pluma_pesada,'Campera de pluma pesada',45).
equipo(guantes,'Guantes, gorro y protección facial',15).
equipo(polainas,'Polainas',10).
equipo(grampones,'Crampones (revisar compatibilidad)',20).
equipo(piolet,'Piolet (revisar necesidad y formación)',10).
equipo(botas_media,'Botas de montaña apropiadas (puestas)',0).
equipo(botas_alta,'Botas de alta montaña: revisar aislamiento (puestas)',0).
equipo(casco,'Casco: verificar según ruta',30).
equipo(tecnico,'Equipo técnico específico: definir con guía/equipo',0).
equipo(carpa,'Carpa',80).
equipo(bolsa,'Bolsa de dormir',100).
equipo(aislante,'Aislante',50).
equipo(cocina,'Cocina y combustible',30).
equipo(agua,'Agua y recipientes: medir carga real',0).
equipo(comida,'Alimentos y reserva: medir carga real',0).

base(navegacion). base(frontal). base(botiquin). base(solar). base(comunicacion). base(emergencia). base(agua). base(comida).
% requiere(Montaña,Ruta,Días,Condiciones,ID,Motivo).
requiere(_,_,_,_,I,'Equipo base') :- base(I).
requiere(M,_,_,C,termica,'Altura o frío declarado') :- (seismil(M); member(frio,C); member(frio_intenso,C)).
requiere(M,_,_,C,impermeable,'Altura o exposición climática') :- (seismil(M); member(viento,C); member(nieve,C); member(hielo,C); member(lluvia,C)).
requiere(M,_,_,C,pluma_pesada,'Considerar aislamiento para seismil o frío intenso') :- (seismil(M); member(frio_intenso,C)).
requiere(M,_,_,C,pluma_liviana,'Considerar capa aislante para frío') :- member(frio,C), \+ seismil(M), \+ member(frio_intenso,C).
requiere(M,_,_,C,guantes,'Altura o frío') :- (seismil(M); member(frio,C); member(frio_intenso,C); member(nieve,C); member(hielo,C)).
requiere(_,_,_,C,polainas,'Nieve declarada') :- member(nieve,C).
requiere(_,_,_,C,grampones,'Nieve dura o hielo declarado') :- member(hielo,C).
requiere(_,_,_,C,piolet,'Nieve dura o hielo declarado') :- member(hielo,C).
requiere(M,_,_,_,botas_alta,'Revisar calzado para gran altitud') :- seismil(M).
requiere(M,_,_,_,botas_media,'Revisar calzado para terreno y condiciones') :- \+ seismil(M).
requiere(M,R,_,C,casco,'Terreno técnico: revisar requisitos') :- (tecnica(M,R); member(tecnico,C)).
requiere(M,R,_,C,tecnico,'Equipo especializado fuera del cálculo automático') :- (tecnica(M,R); member(tecnico,C)).
requiere(_,_,D,C,I,'Pernocte en campamento') :- D > 1, member(campamento,C), member(I,[carpa,bolsa,aislante,cocina]).

% El perfil declarado permite señalar brechas, no certificar aptitud física.
alerta(M,_,_,_,_, 'Revisar itinerario de aclimatación para el seismil; la condición física no evita el mal de altura.') :- seismil(M).
alerta(_,_,bajo,_,_, 'Entrenamiento declarado bajo: revisar preparación física y exigencia de la ruta.').
alerta(M,_,_,principiante,_, 'Sin experiencia relevante declarada: revisar planificación con un referente calificado.') :- montana(M,_,_).
alerta(M,R,_,_,no, 'Ruta técnica: falta formación declarada; no se puede validar la preparación.') :- tecnica(M,R).
alerta(_,_,_,_,_, 'No se determina aptitud médica, aclimatación suficiente ni necesidad de oxígeno.').

% Selección combinatoria 0/1. Opcionales exclusivamente de comodidad.
% opcional(ID, etiqueta, volumen en decilitros, utilidad didáctica).
opcional(libro,'Libro',8,2).
opcional(camara,'Cámara adicional',15,5).
opcional(almohada,'Almohada de camping',18,4).
opcional(diario,'Cuaderno de viaje',5,2).
opcional(juego,'Juego de cartas',3,1).
opcional(binoculares,'Binoculares recreativos',12,3).
% Generación recursiva de TODOS los subconjuntos.
subconjunto([],[],0,0).
subconjunto([_|R],S,V,U) :- subconjunto(R,S,V,U).
subconjunto([I|R],[I|S],V,U) :- opcional(I,_,Vi,Ui), subconjunto(R,S,Vr,Ur), V is Vi+Vr, U is Ui+Ur.
% Desempate: menor volumen para igual utilidad. El conjunto vacío siempre existe.
mejor_opcional(C,S,V,U) :- C >= 0,
    findall(I,opcional(I,_,_,_),Items),
    findall(k(N,V0)-[S0,V0,U0],(subconjunto(Items,S0,V0,U0),V0 =< C,N is -U0),Pares),
    keysort(Pares,[_-[S,V,U]|_]).

% Máquina de Turing: lenguaje 1+; 1 = verificado, 0 = no verificado.
% Escribe x al verificar un elemento, avanza y acepta al llegar al blanco
% solo si leyó al menos un 1 y nunca encontró un 0.
% delta(EstadoActual, Lee, EstadoNuevo, Escribe, Movimiento).
delta(q0,1,q1,x,der).
delta(q0,0,qr,0,quieto).
delta(q0,b,qr,b,quieto).
delta(q1,1,q1,x,der).
delta(q1,0,qr,0,quieto).
delta(q1,b,qa,b,quieto).

% Cinta representada por izquierda invertida, símbolo bajo cabezal y derecha.
maquina(Cinta,Estado) :- append(Cinta,[b],Inicial), paso(q0,[],Inicial,Estado).
paso(qa,_,_,acepta).
paso(qr,_,_,rechaza).
paso(Q,Izq,[S|Der],Estado) :- delta(Q,S,Q2,S2,Mov), mover(Mov,Izq,[S2|Der],I2,D2), paso(Q2,I2,D2,Estado).
mover(der,I,[S|D],[S|I],D).
mover(quieto,I,D,I,D).
