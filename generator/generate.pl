#!/usr/bin/env swipl
/*  Command line for the native word generator.

    generate [--count N] [--syllables MIN-MAX] [--seed S]

    Defaults: --count 10 --syllables 1-3
    Prints one line per word:  SPELLING <TAB> /pronunciation/
    Words are distinct; --seed makes the output repeatable.
*/
:- encoding(utf8).
:- use_module(src/generator).
:- use_module('../verifier/src/report').
:- use_module(library(random)).
:- initialization(main, main).

main(Args) :-
    set_stream(user_output, encoding(utf8)),
    (   parse_options(Args, options{count:10, min:1, max:3}, Opts)
    ->  generate(Opts)
    ;   format(user_error,
               "usage: generate [--count N] [--syllables MIN-MAX] [--seed S]~n", []),
        halt(2)
    ).

% --- Options ---

parse_options([], Opts, Opts).
parse_options(['--count', N|Rest], O0, O) :-
    atom_number(N, C), integer(C), C > 0,
    parse_options(Rest, O0.put(count, C), O).
parse_options(['--syllables', Range|Rest], O0, O) :-
    syllable_range(Range, Min, Max),
    parse_options(Rest, O0.put(_{min:Min, max:Max}), O).
parse_options(['--seed', S|Rest], O0, O) :-
    atom_number(S, Seed), integer(Seed),
    set_random(seed(Seed)),
    parse_options(Rest, O0, O).

syllable_range(Range, Min, Max) :-
    (   atomic_list_concat([A, B], '-', Range)
    ->  atom_number(A, Min), atom_number(B, Max)
    ;   atom_number(Range, Min), Max = Min
    ),
    integer(Min), integer(Max), 1 =< Min, Min =< Max.

% --- Output ---

generate(Opts) :-
    generate_distinct(Opts, Opts.count, [], Words),
    forall(member(Spelling-Result, Words),
           ( report_line(Spelling, Result, Line),
             % drop the "native" column: every generated word is native
             split_string(Line, "\t", "", [W, _, Pron]),
             format("~w\t~w~n", [W, Pron]) )).

%  Stops early if it keeps producing duplicates (small word space).
generate_distinct(_, 0, Acc, Words) :- !, reverse(Acc, Words).
generate_distinct(Opts, N, Acc, Words) :-
    (   between(1, 200, _),
        random_between(Opts.min, Opts.max, NSyl),
        generate_word(NSyl, Spelling, Result),
        \+ memberchk(Spelling-_, Acc)
    ->  N1 is N - 1,
        generate_distinct(Opts, N1, [Spelling-Result|Acc], Words)
    ;   reverse(Acc, Words)
    ).
