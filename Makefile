CRATES := -p algebra -p bench-utils -p crypto -p poly-iops -p utils -p zei

.PHONY: all build release test test-all lint fmt fmt-check bench doc

all: fmt-check lint test

build:
	cargo build --workspace

release:
	cargo build --workspace --release

test:
	cargo test --workspace --release

# Also runs the slow tests marked #[ignore]
test-all:
	cargo test --workspace --release -- --include-ignored

lint:
	cargo clippy --workspace --all-targets

fmt:
	cargo fmt $(CRATES)

fmt-check:
	cargo fmt $(CRATES) -- --check

bench:
	cargo bench --workspace

doc:
	cargo doc --workspace --no-deps --open
