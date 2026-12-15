GO ?= go

.PHONY: build test test-pg vet test-ro vet-ro test-race bench fuzz
build:
	$(GO) build ./...

# Unit tests; DB-backed tests skip without TESECORE_TEST_DATABASE_URL.
test:
	$(GO) test ./...

# Full suite against a throwaway local PostgreSQL (no Docker needed).
test-pg:
	GO=$(GO) ./scripts/test-pg.sh

vet:
	$(GO) vet ./...

# Read-only variant (what Teseo ships): drives write paths excluded.
test-ro:
	$(GO) test -tags drives_readonly ./...

vet-ro:
	$(GO) vet -tags drives_readonly ./...

test-race:
	CGO_ENABLED=1 $(GO) test -race ./...

bench:
	$(GO) test -run '^$$' -bench . -benchmem ./...

fuzz:
	$(GO) test -run '^$$' -fuzz FuzzSimilarityBounds -fuzztime=15s ./titlesim/
	$(GO) test -run '^$$' -fuzz FuzzParseNoPanic -fuzztime=15s ./episodemark/
	$(GO) test -run '^$$' -fuzz FuzzRedact -fuzztime=15s ./logx/
	$(GO) test -run '^$$' -fuzz FuzzParseName -fuzztime=15s ./mediaparse/
