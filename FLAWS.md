# Project review: flaws found

Reviewed 2026-12-09. Everything in the spec, code, tests, CI and docs was read. `make test` passes (34 tests). Items marked **(verified)** were reproduced by running the tools.

Per `CLAUDE.md`, nothing in `docs/spec.md` was changed. The spec issues below are questions for you to decide.

---

## A. The spec (`docs/spec.md`): contradictions and gaps

1. **The /ɑ/ repair contradicts the spec's own example.** §1.4 and §3 say /ɑ/ is inserted to repair a word. But *automaton* → /ɑ.otʰotʰonu/ gets a final **/u/**, not /ɑ/. Using the repair rule, the word would end in *…tʰonɑ*.
2. **The *metalcore* pronunciation breaks the phonotactics.** /mɛtʰah kʰɔ/ contains a space, so it looks like two words. Across that boundary it has /h.kʰ/, and /hkʰ/ is not on the cluster list. The source mapping is also unexplained: ⟨l⟩→/h/, final ⟨re⟩ dropped, /t/ aspirated.
3. **The repair rule doesn't say where /ɑ/ goes.** It could go before, after or between consonants. You can't apply the rule as written.
4. **/ǂ/ is listed under "Laterals", but it is the palatal click.** The lateral click is /ǁ/. Either the symbol or the class is wrong. ⟨ʘl⟩ suggests you meant the lateral click, /ǁ/.
5. **The "silent letters" ⟨h⟩ and ⟨q⟩ (§2) have no defined place.** §2's native letter list doesn't include them, and they aren't foreign letters either. So a native word can't contain them, and "silent" has no effect. The verifier treats them as foreign. This is assumption 1 in ARCHITECTURE.md, and it's undocumented in the spec.
6. **/ɧh/ has two valid spellings.** §1.4 gives ⟨xɦ⟩, but ⟨sɦ⟩+⟨ɦ⟩ spells the same sounds. **(verified)** `asɦɦa` → native /a.ɧha/. §2 says each spelling has exactly one reading, which holds. But the reverse doesn't: one sound sequence has two spellings. So either ⟨xɦ⟩ is unnecessary, or ⟨sɦɦ⟩ should be banned.
7. **The ⟨x⟩ rules make little sense.** In §2, ⟨x⟩ is a foreign letter and also part of the native spelling ⟨xɦ⟩. The spec never says why /ɧh/ needs its own spelling.
8. **The foreign letter list uses IPA ⟨ɡ⟩ (U+0261), not ASCII ⟨g⟩.** Words "kept unchanged worldwide" are written with ASCII g. The verifier quietly accepts both (assumption 2).
9. **Names can't be borrowed unchanged.** §3 says names are borrowed, but nothing allows capital letters, hyphens or digits. **(verified)** `JavaScript` → invalid (unknown characters J S).
10. **A foreign word with no foreign letter can't be kept unchanged.** **(verified)** `ah` and `aq` count as foreign, but a word like *salt* or *metal* is invalid. Whether a word may keep its spelling depends on the letters it happens to contain, not on §3's rule ("tightly bound to a spelling").
11. **"Two consecutive vowels are allowed" is ambiguous.** It doesn't say whether that means *at most* two. The verifier assumes it does (assumption 5).
12. **The status of clusters inside a word is unclear.** The coda can only be /h/, so /θs/, /sɧ/, /nl/, /ŋl/ and /ɧh/ inside a word must be onsets. Yet they're banned at the start of a word. The spec should say whether this is intended (onsets that occur only inside words) or whether these are really splits between syllables.
13. **A coda /h/ can only come before /m n ŋ/, a vowel, or the end of the word.** This follows from the closed cluster list, so /ah.ta/ is invalid. This is a big restriction that the spec doesn't state.
14. **Unfinished text.** §5's only bullet isn't a sentence. §0 mentions infixes and verb chains, but nothing in §4 points back to them.
15. **The table header "Long vowel sounds" (§1.3) is confusing.** The spec says there are no long vowels, then names identical vowel pairs "long vowel sounds". This is fine, but a reader can easily misread it.

## B. Verifier code

16. **Runtime grows exponentially with word length.** **(verified)** 24 characters (`ɑɦs`×12) took 0.4 s. 40 characters (`ɑɦs`×20) took over 20 s, and the run was killed. `sɦ`×30 didn't finish in 120 s. The cause is `spelling_reading/2`, which lists every way to cut the word. `readable_prefix/2` and `spelling_reason/3` repeat that work for every prefix. A `--file` run on real text could hang. Fix: memoise by position (tabling), or read left to right and check phonotactics as you go.
17. **The program crashes if `LC_ALL` isn't UTF-8.** **(verified)** `LC_ALL=C verifier/verify ɑ` → `FATAL ERROR … not enough stack`, exit 134. The wrappers only set `LANG`, and `LC_ALL` overrides it. `generator/generate` has the same problem.
18. **A missing `--file` gives an uncaught error, not the usage message.** **(verified)** The exit code is 2 because of the crash, not on purpose. `--file a b` is read as three words.
19. **`--file` splits only at whitespace.** Punctuation, capitals and quotes in real text all count as `invalid`. The CLI can't check prose, even though ARCHITECTURE says it can check "text".
20. **`classify/2` is documented as `det` but can fail.** In the native branch, `syllabify/2` is `semidet`. If a valid word ever fails to split into syllables, `classify` fails silently and `verify.pl` crashes. No test covers this.
21. **The `ambiguous_spelling` path has never been tested.** The claimed check of 813,615 strings has no script in the repo, so nobody can repeat it.
22. **Rules aren't cited per rule.** `CLAUDE.md` asks for a spec section in a comment for each rule. `phonology.pl` and `classify.pl` cite the spec only in module or section headers, not on each `run_violation/3` or `spelling_reason/3` clause.
23. **`inventory.pl` is supposed to hold only spec facts, but it holds assumptions too.** These are plain ⟨h⟩/⟨q⟩ as foreign and ASCII ⟨g⟩. ARCHITECTURE says it holds "every fact from the spec, and nothing else". Also, `latin_letter/1` (in `classify.pl`) is effectively an inventory fact kept outside `inventory.pl`.
24. **Error messages show raw ASCII readings.** `aɦkɦsa` reports "read as /ahkhsa/". The /h/ readings are correct, but they look like typos next to /kʰ/. The report also prints three near-identical readings, which is noisy.

## C. Tests

25. **Many rules have no test.** Untested in valid words: /θs/, /sɧ/, /nl/, /ŋl/, /hn/, /hŋ/, /pʰɧ/. There's also no test for a medial `not_initial` cluster being accepted (e.g. `aɦssa`, which works).
26. **Invalid-word tests check only the class, not the reason.** For example, `xh_initial` would still pass if the word were rejected for an unrelated reason.
27. **The test for glottal stops in clusters is missing.** /ʔ/ next to another consonant inside a word is untested.
28. **The generator's `syllable_count` test doesn't set a seed,** so it isn't deterministic.
29. **No performance or regression test** would catch item 16.

## D. Generator

30. **Generating words wastes work.** It builds word-initial clusters that are `not_initial`, and coda /h/ before consonants that can't follow it. The verifier then rejects those words. It works, but with item 16 each retry is costly, and the retries skew the word shapes away from the stated weights.
31. **`generate.pl` gets the pronunciation by splitting `report_line/3`'s text output at tabs.** This is fragile. It should format the `native(_, Syllables)` term directly.
32. **`--seed` takes effect while options are being parsed,** so its position on the command line matters in principle. Repeated options are also accepted silently.
33. **Requests for one-syllable words come back short without saying so.** **(verified)** `--syllables 1 --count 500` returns 324 words and exits 0.

## E. CI, tooling and docs

34. **CI's `! make check FILE=…invalid.txt` passes on *any* failure,** including a crash or a missing `swipl`. It also passes if only one of the six words is invalid. It should check each line's class.
35. **`make check WORDS=…` breaks on words with an apostrophe** (`a'qa`), because the shell splits the unquoted value.
36. **`USING_WITH_CLAUDE.md` is stale.** It says the skill and `CLAUDE.md` exist only on `claude/funny-cray-ee6spr`, and that the setup script "hasn't been tested yet". It also mentions only the verify skill, not the generator skill.
37. **The skill instructions conflict.** `conlang-generate` says generated words "don't need to check again". `CLAUDE.md` says "Check every word you coin or propose". `conlang-verify` tells Claude the spec repairs words with /ɑ/, but the tool doesn't apply the repair (assumption 6), and §1.4 doesn't say where the /ɑ/ goes.
38. **The skills say `apt-get install` without `sudo`.** This fails for a user who isn't root.
39. **`generated_words.md` sits at the repo root,** and neither the README nor the layout section mentions it. All 20 entries still pass the verifier **(verified)**, but nothing re-checks them, so the file goes stale whenever the spec changes.
40. **The README says SWI-Prolog 9+ is required, but nothing checks the version.** The generator uses dicts and `yall`, which older versions lack.

---

## Most important to fix first

1. Spec contradictions **1, 2, 6**. The spec's own examples break its rules.
2. **16**, the exponential runtime. Real-length words can hang the verifier.
3. **17**, the crash when `LC_ALL` isn't UTF-8, and **34**, the weak CI check.
4. **36–37**, the stale or conflicting instructions that steer Claude.
