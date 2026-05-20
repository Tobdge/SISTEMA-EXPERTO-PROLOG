:- begin_tests(sistema_experto_metodologias).

:- use_module('../base_conocimiento').
:- use_module('../motor_inferencia').

test(base_conocimiento_tiene_minimo_de_reglas) :-
    findall(M-C-P, peso(M, C, P), Reglas),
    length(Reglas, Total),
    assertion(Total >= 20).

test(caso_agil_recomienda_xp) :-
    recomendar(pequeño, si, si, baja, si, si, Resultados, Mejor),
    assertion(Mejor == xp),
    assertion(member(xp-100-_, Resultados)),
    assertion(member(scrum-100-_, Resultados)),
    assertion(member(kanban-80-_, Resultados)),
    assertion(member(cascada-10-_, Resultados)).

test(caso_documentado_recomienda_cascada) :-
    recomendar(grande, no, no, alta, no, si, Resultados, Mejor),
    assertion(Mejor == cascada),
    assertion(member(cascada-100-_, Resultados)),
    assertion(member(xp-30-_, Resultados)),
    assertion(member(kanban-30-_, Resultados)),
    assertion(member(scrum-10-_, Resultados)).

test(carga_de_hechos_limpia_consulta_anterior) :-
    cargar_hechos(pequeño, si, si, baja, si, si),
    findall(H1, hecho(H1), HechosAgiles),
    assertion(member(equipo_pequeño, HechosAgiles)),
    cargar_hechos(grande, no, no, alta, no, si),
    findall(H2, hecho(H2), HechosCascada),
    assertion(member(equipo_grande, HechosCascada)),
    assertion(\+ member(equipo_pequeño, HechosCascada)).

test(compatibilidad_desglosa_hechos_coincidentes) :-
    cargar_hechos(grande, no, no, alta, no, si),
    compatibilidad(cascada, Porcentaje, HechosMatch),
    assertion(Porcentaje == 100),
    assertion(HechosMatch == [
        requisitos_estables,
        documentacion_alta,
        cliente_inactivo,
        equipo_grande,
        equipo_experimentado
    ]).

:- end_tests(sistema_experto_metodologias).
