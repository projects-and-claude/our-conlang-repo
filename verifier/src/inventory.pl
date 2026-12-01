:- module(inventory,
          [ consonant/2,          % ?Phoneme, ?Class
            vowel/2,              % ?Phoneme, ?Series
            phoneme/1,            % ?Phoneme
            cluster/3,            % ?C1, ?C2, ?Where
            grapheme/2,           % ?Spelling, ?Phonemes
            native_letter/1,      % ?Char
            foreign_letter/1,     % ?Char
            known_char/1          % +Char
          ]).
:- encoding(utf8).
/** <module> Sound and letter inventory

All facts taken from docs/spec.md live here, and only here.
Every other module asks this one. Future morphology and syntax
modules should use these predicates too, rather than repeating lists.

Phonemes are atoms written in IPA, e.g. 'pʰ', 'θ', 'ɑ'.
*/

% ---------------------------------------------------------------
% Phonemes (spec 1.1, 1.2)
% ---------------------------------------------------------------

%! consonant(?Phoneme, ?Class) is nondet.
consonant('pʰ', stop).
consonant(p,    stop).
consonant('tʰ', stop).
consonant(t,    stop).
consonant('kʰ', stop).
consonant(k,    stop).
consonant(s,    fricative).
consonant('θ',  fricative).
consonant('ɧ',  fricative).
consonant(h,    fricative).
consonant(m,    nasal).
consonant(n,    nasal).
consonant('ŋ',  nasal).
consonant('ʘ',  click).
consonant('ǃ',  click).
consonant(l,    lateral).
consonant('ǂ',  lateral).
consonant('ʔ',  glottal_stop).

%! vowel(?Phoneme, ?Series) is nondet.
vowel(i,   front).
vowel(e,   front).
vowel('ɛ', front).
vowel(a,   front).
vowel(u,   back).
vowel(o,   back).
vowel('ɔ', back).
vowel('ɑ', back).

%! phoneme(?Phoneme) is nondet.
phoneme(P) :- consonant(P, _).
phoneme(P) :- vowel(P, _).

% ---------------------------------------------------------------
% Consonant clusters (spec 1.4). Where = anywhere | not_initial.
% No other two-consonant sequence is allowed.
% ---------------------------------------------------------------

%! cluster(?C1, ?C2, ?Where) is nondet.
cluster('pʰ', 'ɧ', anywhere).
cluster('tʰ', 'θ', anywhere).
cluster('kʰ', s,   anywhere).
cluster('θ',  s,   not_initial).
cluster(s,    'ɧ', not_initial).
cluster('ɧ',  h,   not_initial).
cluster(n,    l,   not_initial).
cluster('ŋ',  l,   not_initial).
cluster(h,    m,   not_initial).
cluster(h,    n,   not_initial).
cluster(h,    'ŋ', not_initial).

% ---------------------------------------------------------------
% Spelling units of native words (spec 1.1, 2).
% Cluster spellings are just their parts written one after
% another (⟨kɦs⟩ = ⟨kɦ⟩ + ⟨s⟩), except ⟨xɦ⟩, which is listed here.
% ---------------------------------------------------------------

%! grapheme(?Spelling:atom, ?Phonemes:list) is nondet.
grapheme('pɦ', ['pʰ']).
grapheme('tɦ', ['tʰ']).
grapheme('kɦ', ['kʰ']).
grapheme(p,    [p]).
grapheme(t,    [t]).
grapheme(k,    [k]).
grapheme(s,    [s]).
grapheme('ɦs', ['θ']).
grapheme('sɦ', ['ɧ']).
grapheme('ɦ',  [h]).
grapheme(m,    [m]).
grapheme(n,    [n]).
grapheme('ŋ',  ['ŋ']).
grapheme('ʘ',  ['ʘ']).
grapheme('ʘn', ['ǃ']).
grapheme(l,    [l]).
grapheme('ʘl', ['ǂ']).
grapheme('\'q', ['ʔ']).
grapheme('xɦ', ['ɧ', h]).
grapheme(V, [V]) :- vowel(V, _).        % vowels are spelled as themselves

% ---------------------------------------------------------------
% Letters (spec 2)
% ---------------------------------------------------------------

%! native_letter(?Char) is nondet.
%  Letters that can appear in native spelling. x, ' and q appear only
%  inside ⟨xɦ⟩ and ⟨'q⟩.
native_letter(C) :-
    member(C, [p,t,k,m,n,'ŋ',s,l,'ɦ','ʘ',i,e,'ɛ',a,u,o,'ɔ','ɑ',x,'\'',q]).

%! foreign_letter(?Char) is nondet.
%  Letters whose presence (outside ⟨xɦ⟩ and ⟨'q⟩) marks a word as a
%  foreign word kept in its original spelling.
%  Assumptions, not in the spec:
%   - plain h and q count as foreign (spec 2 calls them silent letters);
%   - ASCII g is accepted next to the spec's IPA ɡ (U+0261).
foreign_letter(C) :-
    member(C, [b,c,d,f,'ɡ',g,j,r,v,w,x,y,z,h,q]).

%! known_char(+Char) is semidet.
known_char(C) :- native_letter(C), !.
known_char(C) :- foreign_letter(C).
