# Verifier: architecture and code walkthrough

This document describes the verifier as it stands now. It is a skeleton that makes **one check**: every character in the text must be a letter from the spec's inventory (`docs/spec.md`, section 2). It does not check phonotactics, morphology or syntax yet.

## 1. Overview

```
            ┌──────────────┐
 FILE ────▶ │  verify.pl   │  command line: reads the file, prints the result, sets the exit code
            └──────┬───────┘
                   │ verify_text/2
            ┌──────▼───────┐
            │ verifier.pl  │  pipeline: text → words → checks on each word → list of errors
            └──────┬───────┘
                   │ known_char/1
            ┌──────▼───────┐
            │ alphabet.pl  │  data: which characters exist (spec §2)
            └──────────────┘
```

There are three layers, and each one depends only on the layer below it:

| Layer | File | Role |
|---|---|---|
| Interface | `verifier/verify.pl` | Handles input and output and exit codes. Contains no language logic. |
| Logic | `verifier/src/verifier.pl` | Splits the text into words and runs the checks. |
| Data | `verifier/src/alphabet.pl` | Holds the facts taken from the spec. |

Supporting files:

| File | Role |
|---|---|
| `verifier/tests/test_verifier.pl` | plunit tests |
| `verifier/examples/valid.txt` | A sample valid text |
| `Makefile` | `make test` and `make verify FILE=…` |
| `.github/workflows/test.yml` | CI: installs SWI-Prolog, runs the tests, then verifies the sample text |

Keeping the layers apart means new rules go into `verifier.pl` (or new modules beside it), and the command line never has to change.

## 2. `src/alphabet.pl`: the letter inventory

```prolog
:- module(alphabet, [native_letter/1, foreign_letter/1, known_char/1]).
:- encoding(utf8).
```

- The file is a **module** that exports three predicates. Other files see only these three.
- `:- encoding(utf8).` tells SWI-Prolog to read the file as UTF-8. Without it, letters like `ɦ`, `ʘ` and `ŋ` are misread ("Illegal multibyte Sequence"). Every `.pl` file in the repo starts with this line.

```prolog
native_letter(C) :- member(C, [p,t,k,m,n,'ŋ',s,l,'ɦ','ʘ',i,e,'ɛ',a,u,o,'ɔ','ɑ']).
```

- These are the 18 native letters from spec §2.
- Each character is a one-character Prolog **atom**. Non-ASCII ones are quoted (`'ŋ'`) so the parser treats them as atoms.
- Digraphs such as ⟨pɦ⟩, ⟨ɦs⟩ and ⟨ʘn⟩ are not listed. They are made of letters that are already in the list, and this check only looks at single characters.

```prolog
foreign_letter(C) :- member(C, [b,c,d,f,'ɡ',j,r,v,w,x,y,z,h,q]).
```

- These are the foreign letters from spec §2, plus ⟨h⟩ and ⟨q⟩. The spec calls those two silent letters, and ⟨q⟩ also appears in ⟨'q⟩. They have to be accepted somewhere, so they are listed here.
- ⟨x⟩ is both foreign and part of the native spelling ⟨xɦ⟩. Here it is simply allowed.

```prolog
known_char(C) :- native_letter(C), !.
known_char(C) :- foreign_letter(C), !.
known_char('\'').
```

- A character is "known" if it is a native letter, a foreign letter, or an apostrophe (needed for ⟨'q⟩).
- The cuts (`!`) stop the search after the first match, so a known character succeeds once and leaves no choice points.

## 3. `src/verifier.pl`: the pipeline

```prolog
:- module(verifier, [verify_text/2, verify_word/1]).
:- use_module(alphabet).
```

This module exports the two public predicates and imports the inventory.

### 3.1 `verify_text/2`: from text to errors

```prolog
verify_text(Text, Errors) :-
    split_string(Text, " \t\n\r", " \t\n\r", Parts0),
    exclude(==(""), Parts0, Words),
    findall(error(W, R), (member(W, Words), word_error(W, R)), Errors).
```

The predicate works in three steps:

1. **Split into words.** `split_string/4` splits the text at spaces, tabs and newlines, and also strips those characters from the ends of each piece.
2. **Drop empty pieces.** Repeated whitespace (for example `"a  b"`) produces empty strings, and `exclude(==(""), …)` removes them.
3. **Collect errors.** `findall/3` gathers an `error(Word, Reason)` term for every word that has an error. An empty list means the text is valid.

The predicate is **det**: it always succeeds exactly once, and the answer is the error list. It never fails. Returning a list rather than failing lets the command line report every problem in the text, not just the first one.

### 3.2 `verify_word/1`: checking one word

```prolog
verify_word(W) :- \+ word_error(W, _).
```

A word is valid if no error can be found for it. This is **semidet**: it succeeds or fails, without reporting why. The tests use it.

### 3.3 `word_error/2`: the rules (not exported)

```prolog
word_error(W, unknown_char(C)) :-
    string_chars(W, Cs),
    member(C, Cs),
    \+ known_char(C), !.
```

- `string_chars/2` turns the word into a list of one-character atoms. These atoms have the same form as the ones in `alphabet.pl`.
- `member/2` goes through the characters, and `\+ known_char(C)` keeps only unknown ones.
- The cut means **only the first unknown character in each word is reported**.

**How to add a rule:** add another `word_error/2` clause with a new reason term. For example:

```prolog
word_error(W, bad_cluster(Cl)) :- ...   % spec §1.4
```

`verify_text/2` picks up the new clause automatically through `findall`, so nothing else needs to change. Text-level rules (syntax, for later) would need a separate `text_error/2` step in `verify_text/2`.

## 4. `verify.pl`: the command line

```prolog
:- encoding(utf8).
:- use_module(src/verifier).
:- initialization(main, main).
```

- `use_module(src/verifier)` is resolved relative to `verify.pl`'s own folder, so the command works from any directory.
- `initialization(main, main)` runs `main/1` with the command-line arguments as a list, after the file has loaded. It halts when `main/1` finishes, and exits with an error status if `main/1` throws an exception.

```prolog
main([File]) :- !,
    read_file_to_string(File, Text, [encoding(utf8)]),
    verify_text(Text, Errors),
    (   Errors == []
    ->  format("OK~n")
    ;   forall(member(E, Errors), format(user_error, "~q~n", [E])),
        halt(1)
    ).
main(_) :-
    format(user_error, "usage: swipl verifier/verify.pl FILE~n", []),
    halt(2).
```

- With exactly one argument, it reads the file as UTF-8, verifies it, and reports the result.
- With any other number of arguments, it prints the usage message.

| Result | Output | Exit code |
|---|---|---|
| Valid text | `OK` on stdout | 0 |
| Invalid text | One `error(...)` term per line on stderr (`~q` prints them quoted, so they can be read back into Prolog) | 1 |
| Wrong arguments | Usage message on stderr | 2 |

## 5. Tests: `tests/test_verifier.pl`

The tests use SWI-Prolog's built-in **plunit** library.

| Test | What it checks |
|---|---|
| `native_word` | ⟨ɑotɦotɦonu⟩ is accepted. |
| `foreign_kept` | ⟨metalcore⟩ is accepted, because foreign letters are allowed. |
| `unknown_char` (`[fail]`) | `abc1` is rejected, because of the digit. |
| `text_errors` | The text `"ɑotɦotɦonu ab#"` produces exactly `[error("ab#", unknown_char('#'))]`. |

`make test` runs `swipl -g run_tests -t halt verifier/tests/test_verifier.pl`. If any test fails, the command exits with a non-zero status, and CI reports the failure.

## 6. Known limitations and quirks

1. **⟨ɡ⟩ is the IPA letter (U+0261), not the ASCII `g`.** I copied this from the spec. A foreign word typed with a normal keyboard `g` is currently **rejected**. Please decide which one you want.
2. **Any mix of allowed letters passes.** Phonotactics, digraphs and clusters (§1.4) aren't checked yet, so for example `zzzz` is accepted.
3. **Punctuation and capital letters are rejected.** Only whitespace separates words, so `ɑotɦotɦonu,` fails on the comma. This waits on your answer about punctuation.
4. **A lone apostrophe is accepted** anywhere. The spec says it means nothing outside ⟨'q⟩, but the verifier doesn't check that yet.
5. **Only the first bad character in each word is reported.**
6. **The modes are documented loosely.** `known_char/1` is documented as `?Char`, but it is only meant to be called with a bound character.

## 7. Planned next step: phonotactics

The plan is to split each word into **phonemes** (graphemes → phonemes), and then check the result with a DCG (definite clause grammar) for the syllable shape (C)(C)V(h) and the closed list of clusters. This would be a new module, `src/phonology.pl`, connected through new `word_error/2` clauses. Before that, the questions above (punctuation, how to mark foreign words, ⟨ɡ⟩ vs `g`) need answers.
