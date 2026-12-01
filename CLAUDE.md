# Notes for Claude

- `docs/spec.md` is the source of truth. It is a working draft: don't silently "fix" it. Raise contradictions with the user.
- To check words, use the `conlang-verify` skill (`verifier/verify WORD...`). Check every word you coin or propose.
- Verifier code: SWI-Prolog modules in `verifier/src/`, explained in `verifier/ARCHITECTURE.md`.
  - Spec facts go only in `inventory.pl`.
  - Every `.pl` file starts with `:- encoding(utf8).`
  - Run Prolog with a UTF-8 locale (`LANG=C.UTF-8`), or it crashes on non-ASCII arguments.
- Cite the spec section in a comment for each rule, and add plunit tests in `verifier/tests/` for valid and invalid cases.
- Run `make test` before committing.
