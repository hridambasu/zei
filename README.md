# Zei

[![CI](https://github.com/hridambasu/zei/actions/workflows/ci.yml/badge.svg)](https://github.com/hridambasu/zei/actions/workflows/ci.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
![Rust](https://img.shields.io/badge/rust-1.97-orange.svg)

Zei is a Rust library for building and verifying **confidential and anonymous
transactions** on a public ledger. It hides amounts, asset types and senders
behind zero-knowledge proofs, while optional tracing policies still let an
authorized auditor see what they are entitled to see.

The library was originally developed by the [Findora](https://findora.org)
Foundation. This repository is a maintained, self-contained snapshot that builds
on current stable Rust from a fresh clone.

> **Note:** this is research-grade cryptography. It has not been independently
> audited, and the parameter generation used by the tests is not a trusted setup.
> Do not use it to protect real value.

## Features

**Transfers**

- **Confidential UTXO transfers (`xfr`)**: multi-input, multi-output transfers
  whose amounts and/or asset types are hidden in Pedersen commitments and
  proven in range with Bulletproofs. Notes can be verified one at a time or in
  batches.
- **Asset mixing**: several asset types in one confidential transfer, based on
  the Cloak protocol over R1CS.
- **Anonymous transfers (`anon_xfr`)**: sender-anonymous transfers proven with
  a TurboPLONK circuit over BLS12-381/Jubjub. Each input proves membership in a
  3-ary Merkle tree of records using the Rescue hash.
- **Tracing policies**: asset tracers can decrypt amounts, asset types and
  identity attributes from ciphertexts, which are proven to be well formed.

**Building blocks**

- Pointcheval–Sanders anonymous credentials, with confidential attribute reveal
- Group signatures, and BLS signatures with aggregation and batch verification
- Schnorr and Ed25519 signatures, plus multisignatures
- ElGamal encryption in the exponent, and hybrid encryption (X25519 + AES-CTR)
- Sigma protocols: Chaum–Pedersen, Pedersen–ElGamal equality, discrete-log proofs
- A solvency proof circuit (assets ≥ liabilities) over Bulletproofs R1CS
- PLONK/TurboPLONK proving system with a KZG polynomial commitment scheme
- Rescue and MiMC hash functions, and binary and k-ary Merkle trees

## Workspace layout

| Crate | Path | Description |
|-------|------|-------------|
| `zei` | [`zei_api/`](zei_api) | Public API: confidential and anonymous transfers, credentials, signatures, solvency, parameter setup |
| `crypto` | [`crypto/`](crypto) | Cryptographic primitives, sigma protocols and Bulletproofs circuits |
| `poly-iops` | [`poly-iops/`](poly-iops) | PLONK/TurboPLONK proof system and KZG polynomial commitments |
| `algebra` | [`algebra/`](algebra) | Group and field abstractions over Ristretto, BLS12-381 and Jubjub |
| `utils` | [`utils/`](utils) | Errors, serialization and shared helpers |
| `bench-utils` | [`bench-utils/`](bench-utils) | Benchmark harnesses for transfer notes |
| `bulletproofs` | [`vendor/bulletproofs/`](vendor/bulletproofs) | Vendored Bulletproofs with batch verification ([details](vendor/bulletproofs/README.md)) |

There is a protocol outline in [`zei_api/PROTOCOL.md`](zei_api/PROTOCOL.md).

![crate dependencies](doc/dependencies.png)

## Getting started

You need Rust 1.97 or newer. [`rust-toolchain.toml`](rust-toolchain.toml) pins
1.97.0 so that builds and lints are reproducible, and
[rustup](https://rustup.rs) installs it automatically.

```bash
git clone https://github.com/hridambasu/zei.git
cd zei
cargo build --workspace --release
```

### Tests

```bash
cargo test --workspace --release
```

Run the tests in `--release` mode, since proof generation is slow in debug builds.
The first run generates public parameters and caches them under `zei_api/data/`.
If tests fail after you change the circuits, delete the `*.bin` files there and
run them again.

### Benchmarks

The benchmarks use [Criterion](https://github.com/bheisler/criterion.rs) and
cover transfer-note creation and verification, with and without tracing:

```bash
cargo bench --workspace                                          # everything
cargo bench --bench xfr_note_idtracking_noassettracking_singleasset_time
cargo bench --bench xfr_note_batch_time                          # batch verification
```

Swap `_time` for `_cycles` to measure CPU cycles. Reports are written to
`target/criterion/report/index.html`.

### Generating parameters

The `gen-params` binary writes prover and verifier parameters to disk:

```bash
cargo run --release --bin gen-params -- --help
# 1 payer, 1 payee, Merkle depth 41 (matches anon_xfr::merkle_tree::TREE_DEPTH), 256 BP generators
cargo run --release --bin gen-params -- user 1 1 41 256 user_params.bin
```

### Development

```bash
make fmt        # format the workspace crates
make lint       # clippy
make test       # release-mode test suite
make doc        # build and open the API docs
```

## What's different from upstream

Compared with the last Findora snapshot, this repository:

- **Builds from a fresh clone.** Findora's Bulletproofs fork and the `ruc` git
  dependency are no longer publicly reachable. Bulletproofs is now vendored with
  its batch-verification extensions, `ruc` comes from crates.io, and
  `Cargo.lock` is committed.
- **Compiles on current stable Rust.** Dependencies that no longer build on modern
  compilers are updated, and crate-wide `#![deny(warnings)]` is removed so that
  new compiler lints don't break the build.
- **Connects the Merkle tree to the anonymous-transfer prover.**
  `MerkleTree::get_mt_leaf_info` now returns authentication paths in the
  root-to-leaf order the TurboPLONK circuit expects. A new end-to-end test proves
  and verifies a transfer whose input membership comes from a real tree.
- **Fixes CRS sizing.** `UserParams::new_max_degree_poly_com` now actually rounds
  the requested size up to a power of two, as its documentation says.
- **Replaces private infrastructure with GitHub Actions CI** (rustfmt, clippy,
  build and test).

## Using Zei as a dependency

```toml
[dependencies]
zei = { git = "https://github.com/hridambasu/zei" }
```

The default `u64_backend` feature uses 128-bit integer arithmetic. For 32-bit
targets, build with `--no-default-features --features "std,u32_backend"`. On CPUs
with AVX2, `--no-default-features --features "std,avx2_backend"` together with
`RUSTFLAGS="-C target_cpu=native"` turns on the faster SIMD backend.

## Acknowledgements

Zei was designed and written by the Findora Foundation and its contributors. The
range and R1CS proofs build on
[dalek-cryptography/bulletproofs](https://github.com/dalek-cryptography/bulletproofs),
and asset mixing follows the Cloak protocol from Interstellar.

## License

Licensed under the [Apache License, Version 2.0](LICENSE); see [NOTICE](NOTICE).
The vendored Bulletproofs crate is MIT licensed.
