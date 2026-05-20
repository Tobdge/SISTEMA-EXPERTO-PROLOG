:- initialization(run, main).

run :-
    consult('tests/test_metodologias.pl'),
    (   run_tests
    ->  halt(0)
    ;   halt(1)
    ).
