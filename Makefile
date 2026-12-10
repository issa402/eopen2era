.PHONY: fmt fmt-check init validate test check

TF_DIR := terraform

fmt:
	terraform -chdir=$(TF_DIR) fmt -recursive

fmt-check:
	terraform -chdir=$(TF_DIR) fmt -check -recursive

init:
	terraform -chdir=$(TF_DIR) init -backend=false

validate: init
	terraform -chdir=$(TF_DIR) validate

test: init
	terraform -chdir=$(TF_DIR) test

check: fmt-check validate test
