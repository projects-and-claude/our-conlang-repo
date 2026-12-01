SWIPL ?= swipl

.PHONY: test verify
test:
	$(SWIPL) -g run_tests -t halt verifier/tests/test_verifier.pl

# make verify FILE=path/to/text.txt
verify:
	$(SWIPL) verifier/verify.pl $(FILE)
