# Native word generator

The generator produces random **native** words, together with their pronunciation. It is separate from the verifier, but it shares the verifier's sound and spelling data, so the two always agree.

## Usage

```bash
generator/generate                           # 10 words, 1–3 syllables
generator/generate --count 20 --syllables 2-3
generator/generate --syllables 2 --seed 7    # repeatable output
make generate ARGS="--count 5"
```

Each word is printed on one line as `SPELLING <TAB> /pronunciation/`, with syllables split by dots:

```
ʘnɑliʘo	/ǃɑ.li.ʘo/
oŋlɛ	/o.ŋlɛ/
pɦsɦɔkɦɑ	/pʰɧɔ.kʰɑ/
```

| Option | Default | Meaning |
|---|---|---|
| `--count N` | 10 | Number of distinct words |
| `--syllables MIN-MAX` or `--syllables N` | `1-3` | Syllables per word |
| `--seed S` | random | The same seed always gives the same words |

## How it works

```
 inventory.pl (shared with the verifier)
      │
 1. build  ─▶  2. spell  ─▶  3. check with classify/2  ─▶  output
      ▲                            │  not native / mismatch
      └────────── retry ───────────┘
```

1. **Build:** the generator makes N syllables of the shape (C)(C)V(h).
   - The onset is empty, one consonant, or a cluster from the inventory's list. Clusters starting with /h/ are left out, because those are a coda followed by an onset, not an onset.
   - The vowel is any of the 8 vowels.
   - The coda is optionally /h/.
2. **Spell:** each phoneme gets its single spelling unit from `inventory.pl`. The cluster /ɧh/ is spelled ⟨xɦ⟩, as spec §1.4 requires.
3. **Check:** the word is passed to the verifier's `classify/2`. It is kept only if it comes back `native` with the **same phonemes**. Otherwise the generator tries again.

Step 1 doesn't need to know every rule. For example, it can put a coda /h/ before a consonant it can't follow, or make a cluster that can't start a word, and step 3 throws those words away. The rules therefore live in one place (the verifier), and **the generator can never output a word the verifier would reject**.

## Tuning

The weights at the top of `src/generator.pl` control how often each shape appears:

| Setting | Default weights |
|---|---|
| Onset | none 15, one consonant 70, cluster 15 |
| Coda | none 85, /h/ 15 |
| Consonants | /ʔ/ weight 1, all others weight 10 (the spec says the glottal stop is rare) |

Change the numbers to change the "feel" of the words. They are relative weights, not percentages.

## Files

| File | Role |
|---|---|
| `src/generator.pl` | `generate_word/3` and `spell/2` |
| `generate.pl` | Command line: options, distinct words, output |
| `generate` | Shell wrapper that sets a UTF-8 locale |
| `tests/test_generator.pl` | Checks spelling (including ⟨xɦ⟩), that 500 random words are all native, the syllable count, and that a seed repeats |

## Limitations

- **Words are random syllable strings.** They have no meaning, roots or suffixes yet. Once the spec defines morphology, a root generator and a derivation step can be added on top of this one.
- **Stress isn't shown,** because §1.5 hasn't decided it.
- **Repeats are skipped.** For very small requests (e.g. `--syllables 1` with a large `--count`), the generator may return fewer words than asked, once it keeps hitting duplicates.
