# Conlang (working title)

This repository holds two things:

1. **The language documents**, in [`docs/`](docs/). Start with [`docs/spec.md`](docs/spec.md).
2. **A verifier** written in SWI-Prolog, in [`verifier/`](verifier/), which checks whether a text written in the language is valid.

## Layout

```
docs/spec.md                 language specification (working draft)
verifier/verify.pl           command-line entry point
verifier/src/alphabet.pl     letter inventory (spec §2)
verifier/src/verifier.pl     verification pipeline
verifier/tests/              plunit tests
verifier/examples/           sample texts
verifier/ARCHITECTURE.md     how the verifier works
```

## Using the verifier

You need [SWI-Prolog](https://www.swi-prolog.org/) 9 or later.

```bash
make test                               # run the tests
make verify FILE=verifier/examples/valid.txt
```

`verify.pl` prints `OK` and exits 0 for a valid text. Otherwise it prints one `error(Word, Reason)` per problem and exits 1.

## Status

The verifier checks only that every character is in the spec's letter inventory. Phonotactics (spec §1.4) comes next. Morphology and syntax will follow once the spec defines them.

Every rule the verifier enforces should point to a section of `docs/spec.md`, and each one needs tests.
