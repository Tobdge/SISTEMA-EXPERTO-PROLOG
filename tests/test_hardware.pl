:- begin_tests(sistema_experto_hardware).

:- use_module('../base_conocimiento').
:- use_module('../motor_inferencia').

test(base_conocimiento_tiene_minimo_de_reglas) :-
    findall(C-Criterio-Peso, peso(C, Criterio, Peso), Reglas),
    length(Reglas, Total),
    assertion(Total >= 30).

test(caso_gaming_1080p_recomienda_configuracion_gaming) :-
    recomendar(medio, gaming, '1080p', media, rapido, si, Resultados, Mejor),
    assertion(Mejor == gaming_1080p),
    assertion(member(gaming_1080p-100-_, Resultados)),
    componente(Mejor, procesador, 'AMD Ryzen 5 5600'),
    componente(Mejor, gpu, 'NVIDIA GeForce RTX 4060 8 GB').

test(caso_diseno_4k_recomienda_workstation) :-
    recomendar(alto, diseno, '4k', alta, rapido, si, Resultados, Mejor),
    assertion(Mejor == workstation_4k),
    assertion(member(workstation_4k-100-_, Resultados)),
    componente(Mejor, ram, '64 GB DDR5'),
    componente(Mejor, placa_base, 'X670E').

test(caso_oficina_bajo_presupuesto_recomienda_oficina_basica) :-
    recomendar(bajo, oficina, '1080p', ligera, basico, no, Resultados, Mejor),
    assertion(Mejor == oficina_basica),
    assertion(member(oficina_basica-100-_, Resultados)),
    componente(Mejor, gpu, 'Gráficos integrados Intel UHD 730').

test(carga_de_hechos_limpia_consulta_anterior) :-
    cargar_hechos(medio, gaming, '1080p', media, rapido, si),
    findall(H1, hecho(H1), HechosGaming),
    assertion(member(uso_gaming, HechosGaming)),
    cargar_hechos(bajo, oficina, '1080p', ligera, basico, no),
    findall(H2, hecho(H2), HechosOficina),
    assertion(member(uso_oficina, HechosOficina)),
    assertion(\+ member(uso_gaming, HechosOficina)).

test(compatibilidad_desglosa_hechos_coincidentes) :-
    cargar_hechos(alto, diseno, '4k', alta, rapido, si),
    compatibilidad(workstation_4k, Porcentaje, HechosMatch),
    assertion(Porcentaje == 100),
    assertion(HechosMatch == [
        presupuesto_alto,
        uso_diseno,
        resolucion_4k,
        multitarea_alta,
        almacenamiento_rapido,
        actualizacion_si
    ]).

:- end_tests(sistema_experto_hardware).
