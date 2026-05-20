:- module(explicaciones,
    [ traza_json/9
    ]).

:- use_module(library(lists)).
:- use_module(base_conocimiento).
:- use_module(motor_inferencia).

% Construye la traza que se muestra en la interfaz como código Prolog.
traza_json(Tamaño, Req, Cliente, Doc, Entrega, Exp, Resultados, Mejor, Traza) :-
    findall(H, hecho(H), Hechos),
    hechos_code(Tamaño, Req, Cliente, Doc, Entrega, Exp, Hechos, HechosCode),
    regla_compatibilidad_code(ReglaCode),
    evaluacion_code(Resultados, EvalCode),
    seleccion_code(Resultados, Mejor, SeleccionCode),
    Traza = [
        _{titulo: "1. Entrada y hechos", codigo: HechosCode},
        _{titulo: "2. Regla ejecutada", codigo: ReglaCode},
        _{titulo: "3. Evaluación de pesos", codigo: EvalCode},
        _{titulo: "4. Selección del resultado", codigo: SeleccionCode}
    ].

hechos_code(Tamaño, Req, Cliente, Doc, Entrega, Exp, Hechos, Code) :-
    maplist(assert_line, Hechos, AssertLines),
    atomics_to_string(AssertLines, "\n", AssertCode),
    format(string(Code),
"handle_recomendar(Request).
http_parameters(Request, [
    tamaño(~q),
    requisitos(~q),
    cliente(~q),
    doc(~q),
    entrega(~q),
    exp(~q)
]).

cargar_hechos(~q, ~q, ~q, ~q, ~q, ~q).
retractall(hecho(_)).
~s",
        [Tamaño, Req, Cliente, Doc, Entrega, Exp,
         Tamaño, Req, Cliente, Doc, Entrega, Exp, AssertCode]).

assert_line(Hecho, Line) :-
    format(string(Line), "assertz(hecho(~q)).", [Hecho]).

regla_compatibilidad_code(
"compatibilidad(Metodologia, Porcentaje, HechosMatch) :-
    findall(C-P, (peso(Metodologia, C, P), hecho(C)), Matches),
    pairs_keys(Matches, HechosMatch),
    pairs_values(Matches, PesosMatch),
    sumlist(PesosMatch, Suma),
    peso_maximo(Metodologia, Max),
    Porcentaje is round((Suma / Max) * 100).").

evaluacion_code(Resultados, Code) :-
    findall(Line, (member(M-_-_, Resultados), metodo_eval_code(M, Line)), Lines),
    atomics_to_string(Lines, "\n\n", Code).

metodo_eval_code(M, Code) :-
    findall(C-P, (peso(M, C, P), hecho(C)), Matches),
    pairs_keys(Matches, HechosMatch),
    pairs_values(Matches, PesosMatch),
    sumlist(PesosMatch, Suma),
    peso_maximo(M, Max),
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
        [M, M, MatchesCode, HechosCode, PesosCode, Suma, Max, Suma, Max, Porcentaje]).

seleccion_code(Resultados, Mejor, Code) :-
    maplist([M-P-Rs, P-M-Rs]>>true, Resultados, Invertidos),
    msort(Invertidos, SortedAsc),
    reverse(SortedAsc, [MaxP-Mejor-_|_]),
    prolog_term_string(Invertidos, InvertidosCode),
    prolog_term_string(SortedAsc, SortedCode),
    format(string(Code),
"maplist([M-P-Rs, P-M-Rs]>>true, Pares, Invertidos).
Invertidos = ~s.

msort(Invertidos, SortedAsc).
SortedAsc = ~s.

reverse(SortedAsc, [MaxP-Mejor-_|_]).
MaxP = ~w.
Mejor = ~q.",
        [InvertidosCode, SortedCode, MaxP, Mejor]).

prolog_term_string(Term, String) :-
    with_output_to(string(String), write_term(Term, [quoted(true), numbervars(true)])).
