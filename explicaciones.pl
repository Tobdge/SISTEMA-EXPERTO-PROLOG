:- module(explicaciones,
    [ traza_json/9
    ]).

:- use_module(library(lists)).
:- use_module(base_conocimiento).
:- use_module(motor_inferencia).

% Construye la traza que se muestra en la interfaz como codigo Prolog.
traza_json(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, Resultados, Mejor, Traza) :-
    findall(H, hecho(H), Hechos),
    hechos_code(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, Hechos, HechosCode),
    explicacion_natural(Mejor, Resultados, ExplicacionCode),
    regla_compatibilidad_code(ReglaCode),
    evaluacion_code(Resultados, EvalCode),
    seleccion_code(Resultados, Mejor, SeleccionCode),
    componentes_code(Mejor, ComponentesCode),
    Traza = [
        _{titulo: "1. Entrada y hechos observados", codigo: HechosCode},
        _{titulo: "2. Explicación del resultado", codigo: ExplicacionCode},
        _{titulo: "3. Regla de compatibilidad ejecutada", codigo: ReglaCode},
        _{titulo: "4. Evaluación de pesos", codigo: EvalCode},
        _{titulo: "5. Selección y componentes compatibles", codigo: SeleccionCode},
        _{titulo: "6. Combinación recomendada", codigo: ComponentesCode}
    ].

hechos_code(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, Hechos, Code) :-
    maplist(assert_line, Hechos, AssertLines),
    atomics_to_string(AssertLines, "\n", AssertCode),
    format(string(Code),
"handle_recomendar(Request).
http_parameters(Request, [
    presupuesto(~q),
    uso(~q),
    resolucion(~q),
    multitarea(~q),
    almacenamiento(~q),
    actualizacion(~q)
]).

cargar_hechos(~q, ~q, ~q, ~q, ~q, ~q).
retractall(hecho(_)).
~s",
        [Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion,
         Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, AssertCode]).

assert_line(Hecho, Line) :-
    format(string(Line), "assertz(hecho(~q)).", [Hecho]).

explicacion_natural(Mejor, Resultados, Code) :-
    member(Mejor-Porcentaje-Razones, Resultados),
    maplist(criterio_texto, Razones, Textos),
    atomics_to_string(Textos, "\n- ", ListaRazones),
    format(string(Code),
"He determinado que la mejor configuración es ~q con ~w% de compatibilidad porque observé:
- ~s",
        [Mejor, Porcentaje, ListaRazones]).

criterio_texto(presupuesto_bajo,       "presupuesto bajo").
criterio_texto(presupuesto_medio,      "presupuesto medio").
criterio_texto(presupuesto_alto,       "presupuesto alto").
criterio_texto(uso_oficina,            "uso principal de oficina").
criterio_texto(uso_gaming,             "uso principal para gaming").
criterio_texto(uso_diseno,             "uso principal para diseño").
criterio_texto(resolucion_1080p,       "resolución objetivo 1080p").
criterio_texto(resolucion_1440p,       "resolución objetivo 1440p").
criterio_texto(resolucion_4k,          "resolución objetivo 4K").
criterio_texto(multitarea_ligera,      "multitarea ligera").
criterio_texto(multitarea_media,       "multitarea media").
criterio_texto(multitarea_alta,        "multitarea alta").
criterio_texto(almacenamiento_basico,  "almacenamiento básico suficiente").
criterio_texto(almacenamiento_rapido,  "necesidad de almacenamiento rápido").
criterio_texto(actualizacion_si,       "interés en actualizar componentes después").
criterio_texto(actualizacion_no,       "no se prioriza actualización futura").
criterio_texto(Criterio, Criterio).

regla_compatibilidad_code(
"compatibilidad(Configuracion, Porcentaje, HechosMatch) :-
    findall(C-P, (peso(Configuracion, C, P), hecho(C)), Matches),
    pairs_keys(Matches, HechosMatch),
    pairs_values(Matches, PesosMatch),
    sumlist(PesosMatch, Suma),
    peso_maximo(Configuracion, Max),
    Porcentaje is round((Suma / Max) * 100).").

evaluacion_code(Resultados, Code) :-
    findall(Line, (member(C-_-_, Resultados), configuracion_eval_code(C, Line)), Lines),
    atomics_to_string(Lines, "\n\n", Code).

configuracion_eval_code(C, Code) :-
    findall(Criterio-Peso, (peso(C, Criterio, Peso), hecho(Criterio)), Matches),
    pairs_keys(Matches, HechosMatch),
    pairs_values(Matches, PesosMatch),
    sumlist(PesosMatch, Suma),
    peso_maximo(C, Max),
    Porcentaje is round((Suma / Max) * 100),
    prolog_term_string(Matches, MatchesCode),
    prolog_term_string(HechosMatch, HechosCode),
    prolog_term_string(PesosMatch, PesosCode),
    format(string(Code),
"compatibilidad(~q, Porcentaje, HechosMatch).
findall(C-P, (peso(~q, C, P), hecho(C)), Matches).
Matches = ~s.
HechosMatch = ~s.
PesosMatch = ~s.
Suma = ~w.
Max = ~w.
Porcentaje = round((~w / ~w) * 100) = ~w.",
        [C, C, MatchesCode, HechosCode, PesosCode, Suma, Max, Suma, Max, Porcentaje]).

seleccion_code(Resultados, Mejor, Code) :-
    maplist([C-P-Rs, P-C-Rs]>>true, Resultados, Invertidos),
    msort(Invertidos, SortedAsc),
    reverse(SortedAsc, [MaxP-Mejor-_|_]),
    prolog_term_string(Invertidos, InvertidosCode),
    prolog_term_string(SortedAsc, SortedCode),
    format(string(Code),
"maplist([C-P-Rs, P-C-Rs]>>true, Pares, Invertidos).
Invertidos = ~s.

msort(Invertidos, SortedAsc).
SortedAsc = ~s.

reverse(SortedAsc, [MaxP-Mejor-_|_]).
MaxP = ~w.
Mejor = ~q.",
        [InvertidosCode, SortedCode, MaxP, Mejor]).

componentes_code(Configuracion, Code) :-
    findall(Tipo-Valor, componente(Configuracion, Tipo, Valor), Componentes),
    prolog_term_string(Componentes, ComponentesCode),
    format(string(Code),
"componente(~q, procesador, Procesador).
componente(~q, ram, RAM).
componente(~q, gpu, GPU).
componente(~q, placa_base, PlacaBase).

Componentes = ~s.",
        [Configuracion, Configuracion, Configuracion, Configuracion, ComponentesCode]).

prolog_term_string(Term, String) :-
    with_output_to(string(String), write_term(Term, [quoted(true), numbervars(true)])).
