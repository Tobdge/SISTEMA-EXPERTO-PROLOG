:- initialization(run, main).

run :-
    consult('tests/test_hardware.pl'),
    (   run_tests
    ->  halt(0)
    ;   halt(1)
    ).
