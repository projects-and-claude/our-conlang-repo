# Conlang specification (working draft, unnamed)

## 0. Background

The language is being drafted and nothing here is final. Early on it was sketched informally as a naturalistic language, *a priori* at its core, meaning that most of its vocabulary is invented or derived from invented roots. Its grammar is mostly isolating, with room to add inflection later, and the default word order is subject-verb-object (verb-subject-object may be adopted later). Simple extra roles (such as instrument or beneficiary) are expressed by chains of verbs, each with its own object, and a few complex roles may be marked by infixes inside nouns. New words are derived from roots, probably with suffixes. These are working notes, not rules, and only the phonology and orthography below are specified so far.

## 1. Phonology

### 1.1 Consonants

| Class | Phonemes | Spelling |
|---|---|---|
| Stops | /pʰ p tʰ t kʰ k/ | ⟨pɦ p tɦ t kɦ k⟩ |
| Fricatives | /s θ ɧ h/ | ⟨s ɦs sɦ ɦ⟩ |
| Nasals | /m n ŋ/ | ⟨m n ŋ⟩ |
| Clicks | /ʘ ǃ/ | ⟨ʘ ʘn⟩ |
| Laterals | /l ǂ/ | ⟨l ʘl⟩ |
| Glottal stop | /ʔ/ | ⟨'q⟩ |

The glottal stop is rare and occurs only between two vowels. It is an independent phoneme that occurs naturally; it is not a product of any phonetic process, and it has nothing to do with vowel hiatus.

### 1.2 Vowels

| Series | Phonemes |
|---|---|
| Front | /i e ɛ a/ |
| Back | /u o ɔ ɑ/ |

Spelling is the same as the phoneme symbol: ⟨i e ɛ a u o ɔ ɑ⟩.

### 1.3 Long vowel sounds

There are no phonemic long vowels. A sequence of two identical vowels, /VV/, is pronounced as one long vowel sound [Vː], but it is still two vowels, both phonemically and phonotactically, and it counts as two syllables. This can also happen across a word boundary. "Long vowel sound" is the name for such a pair of identical vowels.

### 1.4 Phonotactics

- **Syllable shape:** (C)(C)V(h). The only possible coda is /h/.
- **Vowel sequences:** two consecutive vowels are allowed. Each vowel is its own syllable.
- **Repair:** when a word's structure or phonotactics would otherwise be invalid, /ɑ/ is inserted.
- **Consonant clusters:** only the clusters below are allowed.

| Where allowed | Cluster | Spelling |
|---|---|---|
| Everywhere | /pʰɧ/ | ⟨pɦsɦ⟩ |
| Everywhere | /tʰθ/ | ⟨tɦɦs⟩ |
| Everywhere | /kʰs/ | ⟨kɦs⟩ |
| Not word-initial | /θs/ | ⟨ɦss⟩ |
| Not word-initial | /sɧ/ | ⟨ssɦ⟩ |
| Not word-initial | /ɧh/ | ⟨xɦ⟩ |
| Not word-initial | /nl/, /ŋl/ | ⟨nl⟩, ⟨ŋl⟩ |
| Not word-initial | /hm/, /hn/, /hŋ/ | ⟨ɦm⟩, ⟨ɦn⟩, ⟨ɦŋ⟩ |

### 1.5 Stress

Not yet decided: it falls on either the first or the second syllable. If it falls on one vowel of a long vowel sound, the whole long vowel sound is pronounced stressed.

## 2. Orthography

- **Native letters:** ⟨p t k m n ŋ s l ɦ ʘ i e ɛ a u o ɔ ɑ⟩, plus the digraphs and special spellings in section 1.
- **Aspiration:** a stop followed by ⟨ɦ⟩ is aspirated (⟨pɦ tɦ kɦ⟩).
- **Digraphs:** ⟨ɦs⟩ is /θ/, ⟨sɦ⟩ is /ɧ/, ⟨ʘn⟩ is /ǃ/, ⟨ʘl⟩ is /ǂ/, and ⟨'q⟩ is /ʔ/. Each is a single sound.
- **The letter ⟨ɦ⟩** is /h/ on its own, and otherwise it is part of a digraph or cluster spelling. Because the cluster list in 1.4 is closed, a spelling such as ⟨kɦs⟩ has only one valid reading (/kʰs/).
- **Silent letters:** ⟨h⟩ and ⟨q⟩ are silent, except that ⟨q⟩ after an apostrophe, ⟨'q⟩, is /ʔ/. An apostrophe has no meaning outside ⟨'q⟩ and is not /ʔ/.
- **Foreign letters:** ⟨b c d f ɡ j r v w x y z⟩ appear only in foreign words whose spelling is kept unchanged. ⟨x⟩ is otherwise found only in the cluster spelling ⟨xɦ⟩.

## 3. Borrowed words

The core vocabulary, including all basic words, is invented or derived from invented roots. Specialized vocabulary that would be unlikely to develop with that exact meaning in the language, but is handy to have, is borrowed. This is typically multi-language specialist words and names whose specific meaning is tied to their form (for example *metalcore*).

Most borrowings are adapted to the language's phonology and phonotactics, and their spelling is adjusted to match, so they do not use ⟨b c d f ɡ j r v w x y z⟩. Only words that are tightly bound to a spelling used unchanged worldwide keep their original written form.

When a borrowed word does not fit the word structure or phonotactics, /ɑ/ is inserted (see 1.4).

| Source | Pronunciation | Spelling | Notes |
|---|---|---|---|
| automaton | /ɑ.otʰotʰonu/ | ⟨ɑotɦotɦonu⟩ | Adapted to the language's phonology and spelling |
| metalcore | /mɛtʰah kʰɔ/ | ⟨metalcore⟩ | Spelling kept unchanged |

## 4. Not yet specified

Morphology, syntax, vocabulary and the numbers, pronouns and particles are not specified yet.

## 5. Open points

- Two vowels of a long vowel sound and word-internal changes such as infixing (to be revisited later).
