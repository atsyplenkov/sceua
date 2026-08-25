# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.2] - 2026-08-25

### Fixed

- Call R objective functions positionally so objectives like `function(par) ...`
  work regardless of argument name.
- Prefer the original R objective error over a generic non-finite failure when
  a callback stops or returns an invalid value.
- Reject non-scalar and non-numeric objective results with a clear error.
- Validate bound ordering, initial points within bounds, and control arguments
  in `sceua()` before calling into Rust.
- Keep `Cargo.lock` when vendoring so `rextendr::vendor_crates()` can run
  `cargo vendor --locked` against the committed dependency set.

### Changed

- Point the package URL at https://anatolii.nz/sceua/.
- Silence competitor output in the benchmarks vignette with `sink()` instead of
  `capture.output()`.

## [0.1.1] - 2026-07-01

### Changed

- Lower the CRAN-facing Rust requirement to the verified MSRV, Rust 1.81.

## [0.1.0] - 2026-06-21

### Added

- Initial Rust implementation of the SCE-UA global optimiser.
- `minimize(f, lower, upper, config)` entry point with configurable population
  geometry, convergence criteria, and initial point.
- Deterministic, Fortran-compatible RAN1 random number generator for reproducible
  results.
- `OptimizationResult` with per-loop history and termination reason.
- Seven Duan test functions (`duan_test_func`) for benchmarking and validation.
