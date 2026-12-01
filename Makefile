SWIPL ?= swipl
export LANG := C.UTF-8

.PHONY: test check
test:
	$(SWIPL) -g run_tests -t halt verifier/tests/test_verifier.pl

# make check WORDS="ɑxɦɑ metalcore"   or   make check FILE=path/to/text.txt
check:
	verifier/verify $(if $(FILE),--file $(FILE),$(WORDS))
