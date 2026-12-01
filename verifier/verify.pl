#!/usr/bin/env swipl
/*  Command line.

    verifier/verify.pl WORD...          check the given words
    verifier/verify.pl --file FILE      check every word in FILE

    Prints one line per word:  WORD <TAB> native|foreign|invalid <TAB> details
    Exit code: 0 if no word is invalid, 1 if any is, 2 on wrong usage.
*/
:- encoding(utf8).
:- use_module(src/classify).
:- use_module(src/report).
:- initialization(main, main).

main(Args) :-
    set_stream(user_output, encoding(utf8)),
    (   words_from_args(Args, Words), Words \== []
    ->  maplist(check_word, Words, Results),
        (   memberchk(invalid, Results) -> halt(1) ; halt(0) )
    ;   format(user_error, "usage: verify.pl WORD... | verify.pl --file FILE~n", []),
        halt(2)
    ).

words_from_args(['--file', File], Words) :- !,
    read_file_to_string(File, Text, [encoding(utf8)]),
    split_words(Text, Words).
words_from_args(Args, Words) :-
    maplist(atom_string, Args, Words).

split_words(Text, Words) :-
    split_string(Text, " \t\n\r", " \t\n\r", Parts),
    exclude(==(""), Parts, Words).

check_word(Word, Class) :-
    classify(Word, Result),
    functor(Result, Class, _),
    report_line(Word, Result, Line),
    writeln(Line).
