---
name: conlang-verify
description: Check whether words are valid in the conlang (native, foreign or invalid). Use whenever you write, coin, borrow, spell or review words in the language, or when the user asks if a word is valid.
---

# Checking conlang words

Run the verifier on one or more words (quote words containing an apostrophe):

```bash
verifier/verify WORD...
verifier/verify --file FILE
```

If `swipl` is missing, install it first: `apt-get install -y swi-prolog-nox`.

Each word gets one tab-separated line:

```
ɑxɦɑ	native	/ɑ.ɧhɑ/
metalcore	foreign	foreign letters: c, r
ɑxɑ	invalid	mixes foreign letters (x) with native-only letters (ɑ); ...
```

- `native`: valid native spelling. The details show its pronunciation, with syllables split by dots.
- `foreign`: a foreign word kept in its original spelling (spec §3). These words are allowed only for specialist terms and names.
- `invalid`: the reasons say what's wrong. Fix the word and run the verifier again.

The exit code is 0 when no word is invalid, and 1 otherwise.

Rules:
- Check every new word you propose before showing it to the user, and say which ones you checked.
- Don't contradict the verifier. If you think it's wrong, say so, and point to the section of `docs/spec.md`.
- When coining native words, use only native spelling. If a word fails phonotactics, the spec repairs it by inserting /ɑ/ (§1.4).
