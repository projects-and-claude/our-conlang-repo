#!/usr/bin/env swipl
% CLI: swipl verifier/verify.pl FILE   (exit 0 = valid, 1 = invalid)
:- encoding(utf8).
:- use_module(src/verifier).
:- initialization(main, main).

main([File]) :- !,
    read_file_to_string(File, Text, [encoding(utf8)]),
    verify_text(Text, Errors),
    (   Errors == []
    ->  format("OK~n")
    ;   forall(member(E, Errors), format(user_error, "~q~n", [E])),
        halt(1)
    ).
main(_) :-
    format(user_error, "usage: swipl verifier/verify.pl FILE~n", []),
    halt(2).
