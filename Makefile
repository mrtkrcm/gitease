# Makefile for GitEase

.PHONY: setup build test test-coverage lint lint-fix format format-check quality clean

setup:
	@echo "Installing tools..."
	brew install swiftlint swiftformat pre-commit
	pre-commit install

build:
	swift build

test:
	swift test

test-coverage:
	swift test --enable-code-coverage

lint:
	swiftlint

lint-fix:
	swiftlint --fix

format:
	swiftformat .

format-check:
	swiftformat --lint .

quality: format-check lint test

clean:
	rm -rf .build
	rm -rf .swiftpm
