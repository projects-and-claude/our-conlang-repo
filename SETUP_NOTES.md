# Repo setup: summary

I set up the repo and pushed it to `claude/funny-cray-ee6spr`. The tests pass with SWI-Prolog 9.0.4.

## What's in it

- **`docs/spec.md`**: your spec, copied over unchanged. Future language documents also go in `docs/`.
- **`verifier/`**: a working skeleton of the SWI-Prolog verifier.
  - `src/alphabet.pl` holds the letter inventory from spec §2.
  - `src/verifier.pl` is the pipeline. It takes a text, splits it into words and runs the checks on each word.
  - `verify.pl` is the command-line entry point. It prints `OK` and exits 0 for a valid text. Otherwise it lists each error and exits 1.
  - `tests/` has plunit tests, and `examples/` has a sample text.
- **`Makefile`**: `make test` runs the tests, and `make verify FILE=…` checks a file.
- **`.github/workflows/test.yml`**: CI that runs the tests on every push and pull request.
- **Housekeeping files**:
  - `.gitattributes` makes GitHub treat `.pl` files as Prolog rather than Perl, and fixes line endings to LF.
  - `.editorconfig` sets UTF-8 encoding.
  - `.gitignore` is also included.
- **`README.md`** and **`CLAUDE.md`** document the conventions. One of them: every `.pl` file must start with `:- encoding(utf8).`, because SWI-Prolog misreads letters like ɦ and ʘ without it.

## What the verifier checks today

So far it only checks that every character in the text is in the spec's letter inventory. The next step is the phonotactics in §1.4.

## Open questions before going further

These questions decide what counts as a "valid text":

1. **Punctuation and capital letters:** are they allowed, and which ones?
2. **Foreign words that keep their original spelling** (for example ⟨metalcore⟩) don't follow the language's phonotactics. How should the verifier recognise them? Options are a list of allowed words in a file, or a marker in the text.
3. **Stress (§1.5)** isn't written in the spelling, so the verifier can't check it. I'm assuming it stays out of scope.
