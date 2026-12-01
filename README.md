# Conlang (working title)

This repository holds three things:

1. **The language documents**, in [`docs/`](docs/). Start with [`docs/spec.md`](docs/spec.md).
2. **A verifier** written in SWI-Prolog, in [`verifier/`](verifier/). It classifies each word as **native**, **foreign** or **invalid**.
3. **A native word generator**, in [`generator/`](generator/). It makes random native words and checks each one with the verifier.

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

```bash
generator/generate --count 5 --syllables 2-3
```

`make test` runs all the tests.

## Layout

```
docs/spec.md                          language specification (working draft)
verifier/verify                       command line (shell wrapper)
verifier/src/                         Prolog modules
verifier/tests/                       plunit tests
verifier/examples/                    sample word lists
verifier/ARCHITECTURE.md              how the verifier works
generator/                            native word generator (see generator/README.md)
.claude/skills/                       teach Claude Code to use the verifier and generator
USING_WITH_CLAUDE.md                  how to let Claude use the verifier and generator
```
