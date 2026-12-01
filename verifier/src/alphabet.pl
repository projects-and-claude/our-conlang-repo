:- module(alphabet, [native_letter/1, foreign_letter/1, known_char/1]).
:- encoding(utf8).
/** <module> Letter inventory (docs/spec.md, section 2)
*/

%! native_letter(?Char) is nondet.
native_letter(C) :- member(C, [p,t,k,m,n,'ŋ',s,l,'ɦ','ʘ',i,e,'ɛ',a,u,o,'ɔ','ɑ']).

%! foreign_letter(?Char) is nondet.
%  Letters kept only in unchanged foreign spellings; h, q and x also
%  occur natively in special spellings (silent h, 'q, xɦ).
foreign_letter(C) :- member(C, [b,c,d,f,'ɡ',j,r,v,w,x,y,z,h,q]).

%! known_char(?Char) is semidet.
known_char(C) :- native_letter(C), !.
known_char(C) :- foreign_letter(C), !.
known_char('\'').
