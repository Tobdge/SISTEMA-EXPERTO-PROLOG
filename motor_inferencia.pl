:- module(motor_inferencia,
    [ cargar_hechos/6,
      compatibilidad/3,
      calcular_entrada/2,
      todas_compatibilidades/8,
      recomendar/8,
      hecho/1
    ]).

:- use_module(library(lists)).
:- use_module(base_conocimiento).

:- dynamic hecho/1.

% Llena la memoria de trabajo con los hechos de una consulta de hardware.
cargar_hechos(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion) :-
    retractall(hecho(_)),
    hecho_presupuesto(Presupuesto,       H1), assertz(hecho(H1)),
    hecho_uso(Uso,                       H2), assertz(hecho(H2)),
    hecho_resolucion(Resolucion,         H3), assertz(hecho(H3)),
    hecho_multitarea(Multitarea,         H4), assertz(hecho(H4)),
    hecho_almacenamiento(Almacenamiento, H5), assertz(hecho(H5)),
    hecho_actualizacion(Actualizacion,   H6), assertz(hecho(H6)).

% Calcula el porcentaje de compatibilidad para una configuracion.
compatibilidad(Configuracion, Porcentaje, HechosMatch) :-
    findall(C-P, (peso(Configuracion, C, P), hecho(C)), Matches),
    pairs_keys(Matches, HechosMatch),
    pairs_values(Matches, PesosMatch),
    sumlist(PesosMatch, Suma),
    peso_maximo(Configuracion, Max),
    Porcentaje is round((Suma / Max) * 100).

calcular_entrada(Configuracion, Configuracion-Porcentaje-Razones) :-
    compatibilidad(Configuracion, Porcentaje, Razones).

% Devuelve resultados en el orden base y la mejor configuracion.
todas_compatibilidades(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, Resultados, Mejor) :-
    recomendar(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, ResultadosOrdenados, Mejor),
    configuraciones(Configuraciones),
    findall(C-P-Rs,
        (member(C, Configuraciones), member(C-P-Rs, ResultadosOrdenados)),
        Resultados).

% Devuelve resultados ordenados descendentemente por porcentaje.
recomendar(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, Resultados, Mejor) :-
    cargar_hechos(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion),
    configuraciones(Configuraciones),
    maplist(calcular_entrada, Configuraciones, Pares),
    maplist([C-P-Rs, P-C-Rs]>>true, Pares, Invertidos),
    msort(Invertidos, SortedAsc),
    reverse(SortedAsc, [MaxP-Mejor-_|_]),
    maplist([P-C-Rs, C-P-Rs]>>true, SortedAsc, SortedDesc0),
    reverse(SortedDesc0, Resultados),
    _ = MaxP.
