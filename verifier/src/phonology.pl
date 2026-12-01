:- module(phonology, [violations/2, syllabify/2]).
:- encoding(utf8).
/** <module> Phonotactics (spec 1.4)

A list of phonemes is valid when violations/2 returns []. The word is
split into runs of consonants and runs of vowels, and each run is
checked against the rules below. A valid word can then be split into
syllables of the shape (C)(C)V(h) with syllabify/2.
*/
:- use_module(inventory).

%! violations(+Phonemes:list, -Violations:list) is det.
violations(Phonemes, Violations) :-
    findall(V, violation(Phonemes, V), Violations).

violation(Ps, no_vowel) :-
    \+ ( member(P, Ps), vowel(P, _) ).
violation(Ps, Violation) :-
    runs(Ps, Runs),
    nth_run(Runs, Position, Run),
    run_violation(Position, Run, Violation).

% --- Rules for one run. Position is initial, medial or final. ---

% At most two consonants in a row.
run_violation(_, consonants(Cs), too_many_consonants(Cs)) :-
    length(Cs, N), N > 2.
% Two consonants in a row must be a listed cluster.
run_violation(_, consonants([C1, C2]), not_a_cluster(C1, C2)) :-
    \+ cluster(C1, C2, _).
% Some clusters cannot start a word.
run_violation(initial, consonants([C1, C2]), cluster_not_word_initial(C1, C2)) :-
    cluster(C1, C2, not_initial).
% The only possible coda is /h/, so a word ends in a vowel or a vowel + /h/.
run_violation(final, consonants(Cs), bad_word_ending(Cs)) :-
    Cs \== [h].
% The glottal stop occurs only alone, between two vowels.
run_violation(Position, consonants(Cs), glottal_stop_not_between_vowels) :-
    memberchk('ʔ', Cs),
    \+ ( Position == medial, Cs == ['ʔ'] ).
% At most two vowels in a row.
run_violation(_, vowels(Vs), too_many_vowels(Vs)) :-
    length(Vs, N), N > 2.

% --- Splitting into runs ---

%! runs(+Phonemes, -Runs) is det.
%  runs([s,'ɑ',h,m,'ɑ'], [consonants([s]), vowels(['ɑ']),
%                         consonants([h,m]), vowels(['ɑ'])]).
runs([], []).
runs([P|Ps], [Run|Runs]) :-
    kind(P, Kind),
    take_kind(Kind, [P|Ps], Same, Rest),
    Run =.. [Kind, Same],
    runs(Rest, Runs).

kind(P, Kind) :-
    (   vowel(P, _) -> Kind = vowels ; Kind = consonants ).

take_kind(Kind, [P|Ps], [P|Same], Rest) :-
    kind(P, Kind), !,
    take_kind(Kind, Ps, Same, Rest).
take_kind(_, Rest, [], Rest).

%! nth_run(+Runs, -Position, -Run) is nondet.
nth_run(Runs, Position, Run) :-
    nth1(I, Runs, Run),
    length(Runs, N),
    (   I =:= 1 -> Position = initial
    ;   I =:= N -> Position = final
    ;   Position = medial
    ).

% --- Syllables ---

%! syllabify(+Phonemes:list, -Syllables:list) is semidet.
%  Each syllable is syl(Onset, Vowel, Coda). Onsets are as long as
%  possible. Use only on words without violations.
syllabify(Phonemes, Syllables) :-
    once(phrase(syllables(Syllables), Phonemes)).

syllables([S|Ss]) --> syllable(S), more_syllables(Ss).
more_syllables([])  --> [].
more_syllables(Ss)  --> syllables(Ss).

syllable(syl(Onset, V, Coda)) --> onset(Onset), [V], { vowel(V, _) }, coda(Coda).

onset([C1, C2]) --> [C1, C2], { C1 \== h, cluster(C1, C2, _) }.
onset([C])      --> [C], { consonant(C, _) }.
onset([])       --> [].

coda([])  --> [].
coda([h]) --> [h].
