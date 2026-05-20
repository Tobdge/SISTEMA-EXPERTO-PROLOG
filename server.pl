:- module(server,
    [ iniciar_servidor/1,
      puerto_servidor/1
    ]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_cors)).
:- use_module(library(http/http_parameters)).
:- use_module(library(http/http_files)).
:- use_module(motor_inferencia).
:- use_module(explicaciones).

:- http_handler(root(recomendar), handle_recomendar, [method(get)]).
:- http_handler(root(.),          handle_static,     [prefix]).

handle_recomendar(Request) :-
    cors_enable(Request, [methods([get, options])]),
    http_parameters(Request,
        [ tamaño(   Tamaño,  [atom, default(pequeño)]),
          requisitos(Req,    [atom, default(si)]),
          cliente(   Cliente,[atom, default(si)]),
          doc(       Doc,    [atom, default(media)]),
          entrega(   Entrega,[atom, default(si)]),
          exp(       Exp,    [atom, default(si)])
        ]),
    recomendar(Tamaño, Req, Cliente, Doc, Entrega, Exp, Resultados, Mejor),
    resultados_json(Resultados, ResultadosJSON),
    traza_json(Tamaño, Req, Cliente, Doc, Entrega, Exp, Resultados, Mejor, TrazaJSON),
    atom_string(Mejor, MejorStr),
    reply_json_dict(_{
        mejor: MejorStr,
        resultados: ResultadosJSON,
        traza: TrazaJSON
    }).

resultados_json([], []).
resultados_json([M-P-Rs|T], [JSON|Rest]) :-
    atom_string(M, MStr),
    maplist(atom_string, Rs, RsStr),
    JSON = _{metodologia: MStr, porcentaje: P, razones: RsStr},
    resultados_json(T, Rest).

handle_static(Request) :-
    http_reply_from_files('.', [], Request).

iniciar_servidor(Puerto) :-
    http_server(http_dispatch, [port(Puerto)]),
    format("~nServidor iniciado en http://localhost:~w~n", [Puerto]),
    format("  Abre http://localhost:~w/index.html en tu navegador~n", [Puerto]),
    format("  Presiona Ctrl+C para detener~n~n", []),
    thread_get_message(_).

puerto_servidor(Puerto) :-
    getenv('PORT', PuertoTxt),
    catch(atom_number(PuertoTxt, Puerto), _, fail),
    !.
puerto_servidor(8090).

:- initialization((puerto_servidor(Puerto), iniciar_servidor(Puerto)), main).
