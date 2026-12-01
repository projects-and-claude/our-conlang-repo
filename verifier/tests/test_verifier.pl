:- encoding(utf8).
:- use_module('../src/verifier').
:- use_module(library(plunit)).

:- begin_tests(alphabet).
test(native_word)     :- verify_word("ɑotɦotɦonu").
test(foreign_kept)    :- verify_word("metalcore").
test(unknown_char, [fail]) :- verify_word("abc1").
test(text_errors) :- verify_text("ɑotɦotɦonu ab#", [error("ab#", unknown_char('#'))]).
:- end_tests(alphabet).
