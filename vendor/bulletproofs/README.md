# bulletproofs (vendored)

Range proofs and R1CS constraint-system proofs over Ristretto, used by `zei`.

This is [dalek-cryptography/bulletproofs](https://github.com/dalek-cryptography/bulletproofs)
v3.0.0 (curve25519-dalek 3, merlin 2, rand 0.7) with the batch-verification
extensions from Findora's fork applied on top:

- `RangeProof::batch_verify` verifies many aggregated range proofs with a single
  multiscalar multiplication.
- `r1cs::batch_verify` does the same for R1CS proofs.

Findora's fork lived at `FindoraNetwork/bulletproofs` (branch `batch_verification`),
which is no longer publicly reachable. Its later release is on crates.io as
`noah-bulletproofs`, but that targets curve25519-dalek 4. This copy brings the same
code back to the dependency versions zei uses, so the workspace builds from a fresh
clone without private git access.

Licensed under the MIT License (see `LICENSE.txt`).
