:- module(classify, [classify/2]).
:- encoding(utf8).
/** <module> Word classification: native, foreign or invalid

This is the main entry point for other code (and for future
morphology and syntax modules).

  classify(+Word, -Result)

Result is one of:
  native(Phonemes, Syllables)  valid native spelling, with its one reading
  foreign(Markers)             foreign word kept in its original spelling;
                               Markers are the foreign letters found
  invalid(Reasons)             neither; Reasons says why
*/
:- use_module(inventory).
:- use_module(orthography).
:- use_module(phonology).

%! classify(+Word:string, -Result) is det.
classify(Word, Result) :-
    valid_readings(Word, Readings),
    (   Readings = [Phonemes]
    ->  syllabify(Phonemes, Syllables),
        Result = native(Phonemes, Syllables)
    ;   Readings = [_, _|_]
    ->  Result = invalid([ambiguous_spelling(Readings)])
    ;   foreign_word(Word, Markers)
    ->  Result = foreign(Markers)
    ;   invalid_reasons(Word, Reasons),
        Result = invalid(Reasons)
    ).

%! valid_readings(+Word, -Readings) is det.
%  All distinct phoneme readings of Word that break no phonotactic rule.
valid_readings(Word, Readings) :-
    findall(Ps, ( spelling_reading(Word, Ps), violations(Ps, []) ), Found),
    sort(Found, Readings).

% --- Foreign words (spec 2, 3) ---

%! foreign_word(+Word, -Markers) is semidet.
%  A foreign word kept in its original spelling: written only in plain
%  Latin letters (a-z, plus ɡ), with at least one foreign letter.
foreign_word(Word, Markers) :-
    string_chars(Word, Chars),
    forall(member(C, Chars), latin_letter(C)),
    foreign_markers(Chars, Markers),
    Markers \== [].

latin_letter(C) :- char_code(C, X), X >= 0'a, X =< 0'z, !.
latin_letter('ɡ').

%! foreign_markers(+Chars, -Markers) is det.
%  The foreign letters in Chars, ignoring the x of ⟨xɦ⟩ and the q of
%  ⟨'q⟩, which are native spellings.
foreign_markers(Chars, Markers) :-
    remove_native_spellings(Chars, Rest),
    findall(C, ( member(C, Rest), foreign_letter(C) ), Found),
    sort(Found, Markers).

remove_native_spellings([], []).
remove_native_spellings([x, 'ɦ'|Cs], Rest) :- !, remove_native_spellings(Cs, Rest).
remove_native_spellings(['\'', q|Cs], Rest) :- !, remove_native_spellings(Cs, Rest).
remove_native_spellings([C|Cs], [C|Rest]) :- remove_native_spellings(Cs, Rest).

% --- Why a word is invalid ---

%! invalid_reasons(+Word, -Reasons) is det.
invalid_reasons(Word, Reasons) :-
    string_chars(Word, Chars),
    findall(C, ( member(C, Chars), \+ known_char(C) ), Unknown0),
    sort(Unknown0, Unknown),
    (   Unknown \== []
    ->  Reasons = [unknown_characters(Unknown)]
    ;   findall(R, spelling_reason(Word, Chars, R), Reasons)
    ).

% Letters only used in foreign words, next to letters that never are.
spelling_reason(_, Chars, mixed_letters(Foreign, NativeOnly)) :-
    foreign_markers(Chars, Foreign),
    Foreign \== [],
    findall(C, ( member(C, Chars), \+ latin_letter(C) ), NativeOnly0),
    sort(NativeOnly0, NativeOnly),
    NativeOnly \== [].
% The spelling cannot be read as native spelling units at all.
spelling_reason(Word, _, unreadable_spelling(Rest)) :-
    \+ spelling_reading(Word, _),
    readable_prefix(Word, Rest).
% It can be read, but every reading breaks a phonotactic rule.
% Only the closest readings (fewest violations) are reported.
spelling_reason(Word, _, reading(Ps, Violations)) :-
    findall(N-(P-Vs),
            ( spelling_reading(Word, P), violations(P, Vs), length(Vs, N) ),
            Scored0),
    sort(Scored0, Scored),
    Scored = [Best-_|_],
    member(Best-(Ps-Violations), Scored).
