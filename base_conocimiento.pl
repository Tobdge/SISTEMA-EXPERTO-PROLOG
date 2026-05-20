:- module(base_conocimiento,
    [ metodologias/1,
      peso/3,
      peso_maximo/2,
      hecho_tamaño/2,
      hecho_requisitos/2,
      hecho_cliente/2,
      hecho_doc/2,
      hecho_entrega/2,
      hecho_exp/2
    ]).

:- use_module(library(lists)).

% Base de conocimiento: pesos por metodología y criterio.
% peso(Metodologia, Criterio, Peso).

metodologias([scrum, kanban, xp, cascada]).

peso(scrum,    requisitos_cambiantes,      25).
peso(scrum,    cliente_activo,             20).
peso(scrum,    equipo_pequeño,             15).
peso(scrum,    entrega_rapida,             20).
peso(scrum,    equipo_experimentado,       10).
peso(scrum,    documentacion_baja,         10).

peso(kanban,   requisitos_cambiantes,      30).
peso(kanban,   entrega_rapida,             15).
peso(kanban,   cliente_activo,             10).
peso(kanban,   equipo_grande,              20).
peso(kanban,   documentacion_baja,         15).
peso(kanban,   equipo_experimentado,       10).

peso(xp,       equipo_experimentado,       30).
peso(xp,       requisitos_cambiantes,      25).
peso(xp,       cliente_activo,             25).
peso(xp,       equipo_pequeño,             10).
peso(xp,       entrega_rapida,             10).

peso(cascada,  requisitos_estables,        35).
peso(cascada,  documentacion_alta,         30).
peso(cascada,  cliente_inactivo,           15).
peso(cascada,  equipo_grande,              10).
peso(cascada,  equipo_experimentado,       10).

peso_maximo(Metodologia, Max) :-
    findall(Peso, peso(Metodologia, _, Peso), Pesos),
    sumlist(Pesos, Max).

% Traduccion de parametros de entrada a hechos internos.

hecho_tamaño(pequeño, equipo_pequeño).
hecho_tamaño(mediano, equipo_mediano).
hecho_tamaño(grande,  equipo_grande).

hecho_requisitos(si, requisitos_cambiantes).
hecho_requisitos(no, requisitos_estables).

hecho_cliente(si, cliente_activo).
hecho_cliente(no, cliente_inactivo).

hecho_doc(alta,  documentacion_alta).
hecho_doc(media, documentacion_media).
hecho_doc(baja,  documentacion_baja).

hecho_entrega(si, entrega_rapida).
hecho_entrega(no, entrega_larga).

hecho_exp(si, equipo_experimentado).
hecho_exp(no, equipo_novato).
