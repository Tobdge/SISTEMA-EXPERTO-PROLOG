:- module(base_conocimiento,
    [ configuraciones/1,
      componente/3,
      peso/3,
      peso_maximo/2,
      hecho_presupuesto/2,
      hecho_uso/2,
      hecho_resolucion/2,
      hecho_multitarea/2,
      hecho_almacenamiento/2,
      hecho_actualizacion/2
    ]).

:- use_module(library(lists)).

% Base de conocimiento del asesor de hardware.
% Cada peso indica que una configuracion gana puntos cuando el hecho
% observado en la consulta coincide con sus condiciones ideales.

configuraciones([
    oficina_basica,
    oficina_productiva,
    gaming_1080p,
    gaming_1440p,
    diseno_creativo,
    workstation_4k
]).

% Componentes recomendados por configuracion.
% componente(Configuracion, Tipo, Valor).

componente(oficina_basica, procesador, 'Intel Core i3-13100').
componente(oficina_basica, ram,        '16 GB DDR4').
componente(oficina_basica, gpu,        'Gráficos integrados Intel UHD 730').
componente(oficina_basica, placa_base, 'B760M DDR4').

componente(oficina_productiva, procesador, 'AMD Ryzen 5 5600G').
componente(oficina_productiva, ram,        '16 GB DDR4').
componente(oficina_productiva, gpu,        'Gráficos integrados Radeon Vega').
componente(oficina_productiva, placa_base, 'B550M').

componente(gaming_1080p, procesador, 'AMD Ryzen 5 5600').
componente(gaming_1080p, ram,        '16 GB DDR4 3200 MHz').
componente(gaming_1080p, gpu,        'NVIDIA GeForce RTX 4060 8 GB').
componente(gaming_1080p, placa_base, 'B550M').

componente(gaming_1440p, procesador, 'AMD Ryzen 5 7600').
componente(gaming_1440p, ram,        '32 GB DDR5 5600 MHz').
componente(gaming_1440p, gpu,        'NVIDIA GeForce RTX 4070 Super 12 GB').
componente(gaming_1440p, placa_base, 'B650').

componente(diseno_creativo, procesador, 'Intel Core i7-13700').
componente(diseno_creativo, ram,        '32 GB DDR5').
componente(diseno_creativo, gpu,        'NVIDIA GeForce RTX 4060 Ti 16 GB').
componente(diseno_creativo, placa_base, 'B760 DDR5').

componente(workstation_4k, procesador, 'AMD Ryzen 9 7900X').
componente(workstation_4k, ram,        '64 GB DDR5').
componente(workstation_4k, gpu,        'NVIDIA GeForce RTX 4080 Super 16 GB').
componente(workstation_4k, placa_base, 'X670E').

% Reglas de ponderacion.
% peso(Configuracion, Criterio, Peso).

peso(oficina_basica, presupuesto_bajo,        30).
peso(oficina_basica, uso_oficina,             30).
peso(oficina_basica, resolucion_1080p,        10).
peso(oficina_basica, multitarea_ligera,       15).
peso(oficina_basica, almacenamiento_basico,   10).
peso(oficina_basica, actualizacion_no,         5).

peso(oficina_productiva, presupuesto_medio,        20).
peso(oficina_productiva, uso_oficina,              25).
peso(oficina_productiva, resolucion_1080p,         10).
peso(oficina_productiva, multitarea_media,         20).
peso(oficina_productiva, almacenamiento_rapido,    15).
peso(oficina_productiva, actualizacion_si,         10).

peso(gaming_1080p, presupuesto_medio,        20).
peso(gaming_1080p, uso_gaming,               30).
peso(gaming_1080p, resolucion_1080p,         20).
peso(gaming_1080p, multitarea_media,         10).
peso(gaming_1080p, almacenamiento_rapido,    10).
peso(gaming_1080p, actualizacion_si,         10).

peso(gaming_1440p, presupuesto_alto,         20).
peso(gaming_1440p, uso_gaming,               30).
peso(gaming_1440p, resolucion_1440p,         20).
peso(gaming_1440p, multitarea_alta,          10).
peso(gaming_1440p, almacenamiento_rapido,    10).
peso(gaming_1440p, actualizacion_si,         10).

peso(diseno_creativo, presupuesto_alto,       15).
peso(diseno_creativo, uso_diseno,             30).
peso(diseno_creativo, resolucion_1440p,       15).
peso(diseno_creativo, resolucion_4k,          10).
peso(diseno_creativo, multitarea_alta,        20).
peso(diseno_creativo, almacenamiento_rapido,  10).

peso(workstation_4k, presupuesto_alto,        15).
peso(workstation_4k, uso_diseno,              25).
peso(workstation_4k, resolucion_4k,           25).
peso(workstation_4k, multitarea_alta,         20).
peso(workstation_4k, almacenamiento_rapido,   10).
peso(workstation_4k, actualizacion_si,         5).

peso_maximo(Configuracion, Max) :-
    findall(Peso, peso(Configuracion, _, Peso), Pesos),
    sumlist(Pesos, Max).

% Traduccion de parametros de entrada a hechos internos.

hecho_presupuesto(bajo,  presupuesto_bajo).
hecho_presupuesto(medio, presupuesto_medio).
hecho_presupuesto(alto,  presupuesto_alto).

hecho_uso(oficina, uso_oficina).
hecho_uso(gaming,  uso_gaming).
hecho_uso(diseno,  uso_diseno).

hecho_resolucion('1080p', resolucion_1080p).
hecho_resolucion('1440p', resolucion_1440p).
hecho_resolucion('4k',    resolucion_4k).

hecho_multitarea(ligera, multitarea_ligera).
hecho_multitarea(media,  multitarea_media).
hecho_multitarea(alta,   multitarea_alta).

hecho_almacenamiento(basico, almacenamiento_basico).
hecho_almacenamiento(rapido, almacenamiento_rapido).

hecho_actualizacion(si, actualizacion_si).
hecho_actualizacion(no, actualizacion_no).
