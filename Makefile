SWIPL ?= swipl
export LANG := C.UTF-8

.PHONY: test check generate
test:
	$(SWIPL) -g run_tests -t halt verifier/tests/test_verifier.pl
	$(SWIPL) -g run_tests -t halt generator/tests/test_generator.pl

# make check WORDS="ɑxɦɑ metalcore"   or   make check FILE=path/to/text.txt
check:
	verifier/verify $(if $(FILE),--file $(FILE),$(WORDS))

# make generate ARGS="--count 20 --syllables 2-3"
generate:
	generator/generate $(ARGS)
