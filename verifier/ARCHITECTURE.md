# Verifier: architecture and code

## 1. What it does

```
WORD ──▶ verifier ──▶ native | foreign | invalid
```

| Result | Meaning | Details shown |
|---|---|---|
| `native` | Valid native spelling with exactly one valid reading (spec §1, §2) | Pronunciation with syllables, e.g. `/ɑ.ɧhɑ/` |
| `foreign` | Foreign word kept in its original spelling (spec §2, §3) | The foreign letters found, e.g. `c, r` |
| `invalid` | Neither of the above | The reasons, in plain English |

Examples:

| Word | Result | Why |
|---|---|---|
| ⟨ɑxɦɑ⟩ | native `/ɑ.ɧhɑ/` | ⟨xɦ⟩ is the native spelling of the cluster /ɧh/ |
| ⟨x⟩ | foreign | A plain ⟨x⟩ is a foreign letter |
| ⟨ɑxɑ⟩ | invalid | A plain ⟨x⟩ mixed with the native-only letter ⟨ɑ⟩ |
| ⟨xɦɑ⟩ | invalid | /ɧh/ cannot start a word |
| ⟨metalcore⟩ | foreign | Contains c and r |

## 2. Using it

```bash
verifier/verify WORD...            # one line per word
verifier/verify --file FILE        # every word in a file
make check WORDS="ɑxɦɑ x"          # the same thing, through make
make test                          # run the tests
```

Each word gets one line, `WORD <TAB> class <TAB> details`. The exit code is 0 if no word is invalid, 1 if any word is, and 2 on wrong usage.

`verifier/verify` is a small shell wrapper around `verify.pl`. It sets a UTF-8 locale, because SWI-Prolog crashes on non-ASCII command-line arguments without one.

From Prolog, the entry point is `classify/2`:

```prolog
?- use_module(verifier/src/classify).
?- classify("aɦma", R).
R = native([a,h,m,a], [syl([],a,[h]), syl([m],a,[])]).
```

## 3. Modules

```
                 verify (shell) ─▶ verify.pl            command line
                                      │
                         ┌────────────┴────────────┐
                    classify.pl                report.pl
              native / foreign / invalid       result → English
                 │            │
        orthography.pl   phonology.pl
     spelling → phonemes   rules + syllables
                 │            │
                 └─────┬──────┘
                  inventory.pl
         every fact from the spec, and nothing else
```

Each layer uses only the layers below it.

| File | Answers the question | Spec |
|---|---|---|
| `src/inventory.pl` | Which sounds, letters, spellings and clusters exist? | §1.1–1.4, §2 |
| `src/orthography.pl` | Which phonemes can this spelling stand for? | §2 |
| `src/phonology.pl` | Is this phoneme sequence allowed? Where are the syllables? | §1.4 |
| `src/classify.pl` | Is this word native, foreign or invalid? | §2, §3 |
| `src/report.pl` | How do I say the result in English? | — |
| `verify.pl` | How do I run it from the command line? | — |

### 3.1 `inventory.pl`: the facts

This module is the only place where the spec's data lives. Future modules (morphology, syntax) should ask this one, not copy lists.

| Predicate | Example | Meaning |
|---|---|---|
| `consonant(P, Class)` | `consonant('kʰ', stop)` | 18 consonants with their class |
| `vowel(P, Series)` | `vowel('ɑ', back)` | 8 vowels with their series |
| `phoneme(P)` | | Any consonant or vowel |
| `cluster(C1, C2, Where)` | `cluster('θ', s, not_initial)` | The closed list of clusters. `Where` is `anywhere` or `not_initial`. |
| `grapheme(Spelling, Phonemes)` | `grapheme('ɦs', ['θ'])` | Native spelling units |
| `native_letter(C)`, `foreign_letter(C)`, `known_char(C)` | | Letter sets |

- Phonemes are IPA atoms: `'pʰ'`, `'θ'`, `'ɑ'`.
- Cluster spellings are not listed as units, because they are their parts written one after another: ⟨kɦs⟩ = ⟨kɦ⟩ + ⟨s⟩, and ⟨ɦss⟩ = ⟨ɦs⟩ + ⟨s⟩.
- The exception is ⟨xɦ⟩ = /ɧh/. Its ⟨x⟩ has no meaning of its own, so ⟨xɦ⟩ is listed as a unit.

### 3.2 `orthography.pl`: spelling to phonemes

`spelling_reading(Word, Phonemes)` cuts the word into spelling units in **every possible way**, giving one reading per way on backtracking.

For example, ⟨ɑɦsɑ⟩ has two readings: /ɑθɑ/ (with ⟨ɦs⟩) and /ɑhsɑ/ (with ⟨ɦ⟩ + ⟨s⟩).

The module does not choose between them. Spec §2 says the closed cluster list leaves only one valid reading, so choosing is left to phonology: /hs/ is not a cluster, so only /ɑθɑ/ survives. This keeps spelling and phonology separate.

`readable_prefix(Word, Rest)` finds where reading breaks down. It is used to explain invalid words, e.g. `no native spelling unit matches at "xɑ"`.

### 3.3 `phonology.pl`: the rules

`violations(Phonemes, Violations)` returns `[]` for a valid sequence.

The sequence is cut into **runs** of consonants and runs of vowels. Each run is labelled `initial`, `medial` or `final`. For example, /ɑhmɑ/ becomes `vowels([ɑ]) consonants([h,m]) vowels([ɑ])`.

Each rule is one `run_violation/3` clause:

| Rule | Violation term |
|---|---|
| The word needs a vowel | `no_vowel` |
| At most 2 consonants in a row | `too_many_consonants(Cs)` |
| 2 consonants in a row must be a listed cluster | `not_a_cluster(C1, C2)` |
| `not_initial` clusters cannot start a word | `cluster_not_word_initial(C1, C2)` |
| The only coda is /h/, so a word ends in V or Vh | `bad_word_ending(Cs)` |
| /ʔ/ stands alone between two vowels | `glottal_stop_not_between_vowels` |
| At most 2 vowels in a row | `too_many_vowels(Vs)` |

Together, these rules are equivalent to the spec's syllable shape (C)(C)V(h). Rules about runs give clearer error messages than a failed parse would.

`syllabify(Phonemes, Syllables)` is a small DCG that splits a valid word into `syl(Onset, Vowel, Coda)` terms. It makes onsets as long as possible, so /ahma/ becomes `ah.ma`, because /hm/ is a coda followed by an onset. It is used for display now, and later it can be used for stress (§1.5).

### 3.4 `classify.pl`: the decision

```
classify(Word):
  valid readings = readings that have no violations
  exactly 1     → native(Phonemes, Syllables)
  2 or more     → invalid([ambiguous_spelling(...)])   (would be a hole in the spec)
  0, but the word is a foreign spelling → foreign(Markers)
  otherwise     → invalid(Reasons)
```

A word is a **foreign spelling** if it uses only plain Latin letters a–z (plus ⟨ɡ⟩) and contains at least one foreign letter. When looking for foreign letters, the ⟨x⟩ of ⟨xɦ⟩ and the ⟨q⟩ of ⟨'q⟩ are ignored, because those are native spellings.

**Reasons for invalid words:**

| Reason | When |
|---|---|
| `unknown_characters(Cs)` | Digits, punctuation, capitals and other characters outside the inventory. When this applies, no other reason is given. |
| `mixed_letters(Foreign, NativeOnly)` | Foreign letters next to letters such as ⟨ɑ⟩ or ⟨ɦ⟩ |
| `unreadable_spelling(Rest)` | No way to cut the word into spelling units |
| `reading(Phonemes, Violations)` | The closest reading(s), meaning those with the fewest violations, and what they break |

### 3.5 `report.pl` and `verify.pl`

- `report_line/3` turns each result term into one line of English.
- `verify.pl` reads the arguments, or a file split at whitespace, prints one line per word, and sets the exit code.

## 4. Extending it

| To add… | Do this |
|---|---|
| A new sound, letter or cluster | Add a fact in `inventory.pl`. Nothing else changes. |
| A new phonotactic rule | Add a `run_violation/3` clause, plus a line in `report.pl` for its message |
| Stress (§1.5) | Work on the output of `syllabify/2` |
| Morphology | Add a new module, `morphology.pl`, that takes native words from `classify/2`. It could split roots and suffixes and handle infixes, using `inventory.pl` for sound classes. |
| Syntax | Add a new module, `syntax.pl`, working on sentences of classified words, likely a DCG. `verify.pl` would then check text rather than words. |

## 5. Tests

`tests/test_verifier.pl` has 26 plunit tests, grouped as native, foreign, invalid and phonology.

I also checked all 813,615 strings of up to 5 characters made from a representative set of letters. **None has two valid readings**, which confirms the spec's claim of one reading per spelling within that range.

CI (`.github/workflows/test.yml`) does three things:

1. Runs the tests.
2. Checks that `examples/valid.txt` passes.
3. Checks that `examples/invalid.txt` fails.

## 6. Assumptions (not settled by the spec)

1. **Plain ⟨h⟩ and ⟨q⟩ count as foreign letters.** The spec calls them silent but doesn't say where they occur. So ⟨ɑh⟩ is invalid, and the native spelling is ⟨ɑɦ⟩.
2. **ASCII `g` is accepted as a foreign letter**, next to the IPA ⟨ɡ⟩.
3. **A foreign spelling must contain a foreign letter.** A word with only native letters that breaks the rules, such as ⟨salt⟩, is invalid, not foreign.
4. **Foreign spellings may use only a–z and ⟨ɡ⟩**, with no ⟨ɛ ɔ ɑ⟩, apostrophes or capitals.
5. **"Two consecutive vowels are allowed"** is read as *at most* two.
6. **The /ɑ/ repair (§1.4) is not applied.** Words must already be spelled in their repaired form.
