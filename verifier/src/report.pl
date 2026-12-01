:- module(report, [report_line/3]).
:- encoding(utf8).
/** <module> Plain-English output

Turns a classify/2 result into one tab-separated line:

  WORD <TAB> native|foreign|invalid <TAB> details
*/

%! report_line(+Word, +Result, -Line:string) is det.
report_line(Word, Result, Line) :-
    describe(Result, Class, Details),
    format(string(Line), "~w\t~w\t~w", [Word, Class, Details]).

describe(native(_, Syllables), native, Details) :-
    syllables_text(Syllables, Text),
    format(string(Details), "/~w/", [Text]).
describe(foreign(Markers), foreign, Details) :-
    atomic_list_concat(Markers, ', ', M),
    format(string(Details), "foreign letters: ~w", [M]).
describe(invalid(Reasons), invalid, Details) :-
    maplist(reason_text, Reasons, Texts),
    atomic_list_concat(Texts, '; ', Details).

syllables_text(Syllables, Text) :-
    maplist(syllable_text, Syllables, Parts),
    atomic_list_concat(Parts, '.', Text).
syllable_text(syl(Onset, V, Coda), Text) :-
    append([Onset, [V], Coda], Ps),
    atomic_list_concat(Ps, Text).

ipa(Ps, Text) :- atomic_list_concat(Ps, Joined), format(string(Text), "/~w/", [Joined]).

reason_text(unknown_characters(Cs), T) :-
    atomic_list_concat(Cs, ' ', L),
    format(string(T), "unknown characters: ~w", [L]).
reason_text(mixed_letters(Foreign, NativeOnly), T) :-
    atomic_list_concat(Foreign, ' ', F), atomic_list_concat(NativeOnly, ' ', N),
    format(string(T), "mixes foreign letters (~w) with native-only letters (~w)", [F, N]).
reason_text(unreadable_spelling(Rest), T) :-
    format(string(T), "no native spelling unit matches at \"~w\"", [Rest]).
reason_text(ambiguous_spelling(Readings), T) :-
    maplist(ipa, Readings, Rs), atomic_list_concat(Rs, ' or ', L),
    format(string(T), "ambiguous spelling, valid readings: ~w (the spec says there should be one)", [L]).
reason_text(reading(Ps, Violations), T) :-
    ipa(Ps, R),
    maplist(violation_text, Violations, Vs), atomic_list_concat(Vs, ', ', V),
    format(string(T), "read as ~w: ~w", [R, V]).

violation_text(no_vowel, "no vowel").
violation_text(too_many_consonants(Cs), T) :-
    ipa(Cs, R), format(string(T), "more than two consonants in a row ~w", [R]).
violation_text(not_a_cluster(C1, C2), T) :-
    ipa([C1, C2], R), format(string(T), "~w is not an allowed cluster", [R]).
violation_text(cluster_not_word_initial(C1, C2), T) :-
    ipa([C1, C2], R), format(string(T), "~w cannot start a word", [R]).
violation_text(bad_word_ending(Cs), T) :-
    ipa(Cs, R), format(string(T), "ends in ~w, but only a vowel or /h/ can end a word", [R]).
violation_text(glottal_stop_not_between_vowels, "/ʔ/ must stand alone between two vowels").
violation_text(too_many_vowels(Vs), T) :-
    ipa(Vs, R), format(string(T), "more than two vowels in a row ~w", [R]).
