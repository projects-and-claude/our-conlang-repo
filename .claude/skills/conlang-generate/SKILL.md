---
name: conlang-generate
description: Generate random native words for the conlang. Use when the user asks for new word candidates, names or roots, or when you need raw material to coin a word.
---

# Generating native words

```bash
generator/generate --count 20 --syllables 2-3
```

Options:
- `--count N`: how many words (default 10).
- `--syllables MIN-MAX` or `--syllables N`: syllables per word (default 1-3).
- `--seed S`: repeatable output.

Each word is printed on one line as `SPELLING <TAB> /pronunciation/`.

Every generated word has already passed the verifier, so you don't need to check it again. If you edit a word afterwards, check the edited version with `verifier/verify`.

If `swipl` is missing: `apt-get install -y swi-prolog-nox`.
