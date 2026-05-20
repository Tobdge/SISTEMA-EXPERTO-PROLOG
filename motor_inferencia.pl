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

% Llena la memoria de trabajo con los hechos de una consulta.
cargar_hechos(Tamaño, Req, Cliente, Doc, Entrega, Exp) :-
    retractall(hecho(_)),
    hecho_tamaño(Tamaño,   H1), assertz(hecho(H1)),
    hecho_requisitos(Req,  H2), assertz(hecho(H2)),
    hecho_cliente(Cliente, H3), assertz(hecho(H3)),
    hecho_doc(Doc,         H4), assertz(hecho(H4)),
    hecho_entrega(Entrega, H5), assertz(hecho(H5)),
    hecho_exp(Exp,         H6), assertz(hecho(H6)).

% Calcula el porcentaje de compatibilidad para una metodología.
compatibilidad(Metodologia, Porcentaje, HechosMatch) :-
    findall(C-P, (peso(Metodologia, C, P), hecho(C)), Matches),
    pairs_keys(Matches, HechosMatch),
    pairs_values(Matches, PesosMatch),
    sumlist(PesosMatch, Suma),
    peso_maximo(Metodologia, Max),
    Porcentaje is round((Suma / Max) * 100).

calcular_entrada(Metodologia, Metodologia-Porcentaje-Razones) :-
    compatibilidad(Metodologia, Porcentaje, Razones).

% Devuelve los resultados en el orden base y la mejor metodología.
todas_compatibilidades(Tamaño, Req, Cliente, Doc, Entrega, Exp, Resultados, Mejor) :-
    recomendar(Tamaño, Req, Cliente, Doc, Entrega, Exp, ResultadosOrdenados, Mejor),
    metodologias(Metodologias),
    findall(M-P-Rs,
        (member(M, Metodologias), member(M-P-Rs, ResultadosOrdenados)),
        Resultados).

% Devuelve resultados ordenados descendentemente por porcentaje.
recomendar(Tamaño, Req, Cliente, Doc, Entrega, Exp, Resultados, Mejor) :-
    cargar_hechos(Tamaño, Req, Cliente, Doc, Entrega, Exp),
    metodologias(Metodologias),
    maplist(calcular_entrada, Metodologias, Pares),
    maplist([M-P-Rs, P-M-Rs]>>true, Pares, Invertidos),
    msort(Invertidos, SortedAsc),
    reverse(SortedAsc, [MaxP-Mejor-_|_]),
    maplist([P-M-Rs, M-P-Rs]>>true, SortedAsc, SortedDesc0),
    reverse(SortedDesc0, Resultados),
    _ = MaxP.
