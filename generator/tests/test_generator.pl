:- encoding(utf8).
:- use_module('../src/generator').
:- use_module('../../verifier/src/classify').
:- use_module(library(plunit)).
:- use_module(library(random)).

:- begin_tests(spell).
test(simple)        :- spell(['ɑ', 'tʰ', o], "ɑtɦo").
test(xh_cluster)    :- spell(['ɑ', 'ɧ', h, 'ɑ'], "ɑxɦɑ").
test(khs_cluster)   :- spell(['kʰ', s, 'ɑ'], "kɦsɑ").
test(glottal_stop)  :- spell([a, 'ʔ', a], "a'qa").
test(clicks)        :- spell(['ǃ', 'ɑ', 'ǂ', 'ɑ'], "ʘnɑʘlɑ").
:- end_tests(spell).

:- begin_tests(generate).
test(all_native) :-
    set_random(seed(42)),
    forall(between(1, 500, _),
           ( random_between(1, 4, N),
             generate_word(N, W, _),
             classify(W, native(_, _)) )).
test(syllable_count) :-
    forall(between(1, 50, _),
           ( generate_word(3, _, native(_, S)), length(S, 3) )).
test(repeatable) :-
    set_random(seed(5)), generate_word(2, A, _),
    set_random(seed(5)), generate_word(2, B, _),
    A == B.
:- end_tests(generate).
