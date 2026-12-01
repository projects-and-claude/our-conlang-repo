# Conlang (working title)

This repository holds two things:

1. **The language documents**, in [`docs/`](docs/). Start with [`docs/spec.md`](docs/spec.md).
2. **A verifier** written in SWI-Prolog, in [`verifier/`](verifier/). It classifies each word as **native**, **foreign** or **invalid**.

## Quick start

You need [SWI-Prolog](https://www.swi-prolog.org/) 9 or later (on Debian/Ubuntu: `apt-get install swi-prolog-nox`).

```bash
verifier/verify ɑxɦɑ x ɑxɑ metalcore
```

```
ɑxɦɑ	native	/ɑ.ɧhɑ/
x	foreign	foreign letters: x
ɑxɑ	invalid	mixes foreign letters (x) with native-only letters (ɑ); no native spelling unit matches at "xɑ"
metalcore	foreign	foreign letters: c, r
```

`make test` runs the tests.

## Layout

```
docs/spec.md                          language specification (working draft)
verifier/verify                       command line (shell wrapper)
verifier/src/                         Prolog modules
verifier/tests/                       plunit tests
verifier/examples/                    sample word lists
verifier/ARCHITECTURE.md              how the verifier works
.claude/skills/conlang-verify/        teaches Claude Code to use the verifier
USING_WITH_CLAUDE.md                  how to let Claude use the verifier
```
