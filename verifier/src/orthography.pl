:- module(orthography, [spelling_reading/2, readable_prefix/2]).
:- encoding(utf8).
/** <module> Spelling -> phonemes

Splits a native spelling into spelling units (graphemes) and returns
the phonemes. One spelling can be split in several ways (⟨ɦs⟩ is /θ/
or /h/+/s/), so spelling_reading/2 returns every possible reading on
backtracking. The phonology module then keeps the valid ones. The
spec (section 2) says that leaves exactly one.
*/
:- use_module(inventory).

%! spelling_reading(+Word:string, -Phonemes:list) is nondet.
spelling_reading(Word, Phonemes) :-
    string_chars(Word, Chars),
    read_units(Chars, Phonemes).

read_units([], []).
read_units(Chars, Phonemes) :-
    grapheme(Spelling, Ps),
    atom_chars(Spelling, SpellingChars),
    append(SpellingChars, Rest, Chars),
    read_units(Rest, RestPs),
    append(Ps, RestPs, Phonemes).

%! readable_prefix(+Word:string, -Rest:string) is det.
%  Rest is the part of Word after the longest prefix that can be read
%  as spelling units. It points at where reading breaks down.
readable_prefix(Word, Rest) :-
    string_chars(Word, Chars),
    findall(R, (append(Prefix, R, Chars), read_units(Prefix, _)), Rests),
    shortest(Rests, RestChars),
    string_chars(Rest, RestChars).

shortest(Lists, Shortest) :-
    map_list_to_pairs(length, Lists, Pairs),
    keysort(Pairs, [_-Shortest|_]).
