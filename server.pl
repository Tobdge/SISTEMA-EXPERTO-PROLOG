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
:- use_module(base_conocimiento).
:- use_module(motor_inferencia).
:- use_module(explicaciones).

:- http_handler(root(recomendar), handle_recomendar, [method(get)]).
:- http_handler(root(.),          handle_static,     [prefix]).

handle_recomendar(Request) :-
    cors_enable(Request, [methods([get, options])]),
    http_parameters(Request,
        [ presupuesto(    Presupuesto,    [atom, default(medio)]),
          uso(            Uso,            [atom, default(gaming)]),
          resolucion(     Resolucion,     [atom, default('1080p')]),
          multitarea(     Multitarea,     [atom, default(media)]),
          almacenamiento( Almacenamiento, [atom, default(rapido)]),
          actualizacion(  Actualizacion,  [atom, default(si)])
        ]),
    recomendar(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, Resultados, Mejor),
    resultados_json(Resultados, ResultadosJSON),
    traza_json(Presupuesto, Uso, Resolucion, Multitarea, Almacenamiento, Actualizacion, Resultados, Mejor, TrazaJSON),
    atom_string(Mejor, MejorStr),
    componentes_json(Mejor, ComponentesJSON),
    reply_json_dict(_{
        mejor: MejorStr,
        componentes: ComponentesJSON,
        resultados: ResultadosJSON,
        traza: TrazaJSON
    }).

resultados_json([], []).
resultados_json([C-P-Rs|T], [JSON|Rest]) :-
    atom_string(C, CStr),
    maplist(atom_string, Rs, RsStr),
    componentes_json(C, ComponentesJSON),
    JSON = _{configuracion: CStr, porcentaje: P, razones: RsStr, componentes: ComponentesJSON},
    resultados_json(T, Rest).

componentes_json(Configuracion, JSON) :-
    componente(Configuracion, procesador, Procesador),
    componente(Configuracion, ram, RAM),
    componente(Configuracion, gpu, GPU),
    componente(Configuracion, placa_base, PlacaBase),
    JSON = _{
        procesador: Procesador,
        ram: RAM,
        gpu: GPU,
        placa_base: PlacaBase
    }.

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
