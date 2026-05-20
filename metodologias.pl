:- module(metodologias,
    [ recomendar/8,
      todas_compatibilidades/8,
      compatibilidad/3,
      cargar_hechos/6
    ]).

% Archivo de compatibilidad para cargas antiguas.
% La arquitectura real esta separada en:
% - base_conocimiento.pl
% - motor_inferencia.pl
% - explicaciones.pl
% - server.pl

:- reexport(motor_inferencia,
    [ recomendar/8,
      todas_compatibilidades/8,
      compatibilidad/3,
      cargar_hechos/6
    ]).
