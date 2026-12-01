:- encoding(utf8).
:- use_module('../src/classify').
:- use_module('../src/phonology').
:- use_module(library(plunit)).

class(Word, Class) :- classify(Word, R), functor(R, Class, _).
reading(Word, Phonemes) :- classify(Word, native(Phonemes, _)).

:- begin_tests(native).
test(spec_example)     :- reading("ɑotɦotɦonu", ['ɑ',o,'tʰ',o,'tʰ',o,n,u]).
test(digraph_theta)    :- reading("ɑɦsɑ", ['ɑ','θ','ɑ']).
test(cluster_khs)      :- reading("kɦsɑ", ['kʰ',s,'ɑ']).
test(cluster_xh)       :- reading("ɑxɦɑ", ['ɑ','ɧ',h,'ɑ']).
test(clicks)           :- reading("ʘnɑʘlɑ", ['ǃ','ɑ','ǂ','ɑ']).
test(glottal_stop)     :- reading("a'qa", [a,'ʔ',a]).
test(coda_h)           :- class("ɑɦ", native).
test(h_cluster)        :- class("aɦma", native).
test(long_vowel)       :- class("tɦɑɑ", native).
test(syllables)        :- classify("aɦma", native(_, S)), S == [syl([],a,[h]), syl([m],a,[])].
:- end_tests(native).

:- begin_tests(foreign).
test(spec_example)     :- classify("metalcore", foreign([c,r])).
test(bare_x)           :- classify("x", foreign([x])).
test(plain_h)          :- class("hello", foreign).
:- end_tests(foreign).

:- begin_tests(invalid).
test(x_with_native)    :- class("ɑxɑ", invalid).
test(xh_initial)       :- class("xɦɑ", invalid).
test(not_initial)      :- class("ɦssɑ", invalid).
test(bad_cluster)      :- class("ɑɦkɑ", invalid).
test(three_vowels)     :- class("aaa", invalid).
test(no_vowel)         :- class("kɦsɦ", invalid).
test(bad_ending)       :- class("ɑsɦ", invalid).
test(glottal_initial)  :- class("'qa", invalid).
test(only_native_letters_but_bad) :- class("salt", invalid).
test(unknown_char)     :- classify("abc1", invalid([unknown_characters(['1'])])).
test(capital)          :- class("Ɑ", invalid).
:- end_tests(invalid).

:- begin_tests(phonology).
test(no_violations)    :- violations([s,'ɑ'], []).
test(cluster_rule)     :- violations(['ɑ',h,k,'ɑ'], [not_a_cluster(h,k)]).
:- end_tests(phonology).
