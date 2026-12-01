:- module(verifier, [verify_text/2, verify_word/1]).
:- encoding(utf8).
/** <module> Conlang text verifier

Pipeline: text -> words -> per-word checks. Only the letter-inventory
check exists so far; phonotactics (docs/spec.md 1.4) goes here next.
*/
:- use_module(alphabet).

%! verify_text(+Text:string, -Errors:list) is det.
%  Errors is a list of error(Word, Reason) terms; [] means the text is valid.
verify_text(Text, Errors) :-
    split_string(Text, " \t\n\r", " \t\n\r", Parts0),
    exclude(==(""), Parts0, Words),
    findall(error(W, R), (member(W, Words), word_error(W, R)), Errors).

%! verify_word(+Word:string) is semidet.
verify_word(W) :- \+ word_error(W, _).

word_error(W, unknown_char(C)) :-
    string_chars(W, Cs),
    member(C, Cs),
    \+ known_char(C), !.
