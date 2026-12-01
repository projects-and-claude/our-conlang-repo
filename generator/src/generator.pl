:- module(generator, [generate_word/3, spell/2]).
:- encoding(utf8).
/** <module> Native word generator

Builds random native words in three steps:

  1. build   random syllables (C)(C)V(h) from the inventory's sounds
  2. spell   phonemes -> native spelling
  3. check   run the verifier's classify/2; keep the word only if it is
             native with the same phonemes, otherwise try again

All sounds, clusters and spellings come from the verifier's
inventory.pl, so the generator and the verifier share one source of
truth. Step 3 means the generator can never output a word the verifier
would reject.
*/
:- use_module('../../verifier/src/inventory').
:- use_module('../../verifier/src/classify').
:- use_module(library(random)).

% ---------------------------------------------------------------
% Tuning: how often each shape appears (weights, not percentages)
% ---------------------------------------------------------------

onset_weight(none,    15).
onset_weight(single,  70).
onset_weight(cluster, 15).

coda_weight(none, 85).
coda_weight(h,    15).

%  The glottal stop is rare (spec 1.1), so it is picked less often.
consonant_weight('ʔ', 1) :- !.
consonant_weight(_,  10).

% ---------------------------------------------------------------
% Main predicate
% ---------------------------------------------------------------

%! generate_word(+Syllables:integer, -Spelling:string, -Result) is det.
%  Result is the verifier's native(Phonemes, Syllables) term.
generate_word(NSyllables, Spelling, Result) :-
    between(1, 1000, _),                     % retry up to 1000 times
    build(NSyllables, Phonemes),
    spell(Phonemes, Spelling),
    classify(Spelling, Result),
    Result = native(Phonemes, _),            % round trip must match
    !.

% --- Step 1: build phonemes ---

build(N, Phonemes) :-
    length(Syllables, N),
    maplist(random_syllable, Syllables),
    append(Syllables, Phonemes).

random_syllable(Phonemes) :-
    weighted(onset_weight, OnsetType),
    onset(OnsetType, Onset),
    findall(V, vowel(V, _), Vowels),
    random_member(Vowel, Vowels),
    weighted(coda_weight, CodaType),
    coda(CodaType, Coda),
    append([Onset, [Vowel], Coda], Phonemes).

onset(none,    []).
onset(single,  [C]) :-
    findall(W-P, ( consonant(P, _), consonant_weight(P, W) ), Pairs),
    weighted_pick(Pairs, C).
onset(cluster, [C1, C2]) :-
    findall(C1-C2, ( cluster(C1, C2, _), C1 \== h ), Clusters),
    random_member(C1-C2, Clusters).

coda(none, []).
coda(h,    [h]).

% --- Step 2: spell phonemes ---

%! spell(+Phonemes:list, -Spelling:string) is det.
%  /ɧh/ is spelled ⟨xɦ⟩ (spec 1.4); every other phoneme has exactly
%  one single-phoneme spelling unit in the inventory.
spell(Phonemes, Spelling) :-
    spell_units(Phonemes, Units),
    atomic_list_concat(Units, Atom),
    atom_string(Atom, Spelling).

spell_units([], []).
spell_units(['ɧ', h|Ps], ['xɦ'|Us]) :- !, spell_units(Ps, Us).
spell_units([P|Ps], [U|Us]) :-
    once(grapheme(U, [P])),
    spell_units(Ps, Us).

% --- Weighted random choice ---

weighted(WeightPred, Choice) :-
    findall(W-X, call(WeightPred, X, W), Pairs),
    weighted_pick(Pairs, Choice).

weighted_pick(Pairs, Choice) :-
    foldl([W-_, S0, S]>>(S is S0 + W), Pairs, 0, Total),
    random_between(1, Total, R),
    pick(Pairs, R, Choice).

pick([W-X|_], R, X) :- R =< W, !.
pick([W-_|Pairs], R, X) :- R1 is R - W, pick(Pairs, R1, X).
