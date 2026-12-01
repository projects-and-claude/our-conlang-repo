# Notes for Claude

- `docs/spec.md` is the source of truth. It is a working draft: don't silently "fix" it. Raise contradictions with the user.
- Verifier: SWI-Prolog, modules in `verifier/src/`, plunit tests in `verifier/tests/`. Every `.pl` file starts with `:- encoding(utf8).` (the spelling uses ɦ ʘ ŋ ɑ …).
- Cite the spec section in a comment for each rule you implement, and add tests for valid and invalid cases.
- Run `make test` before committing.
