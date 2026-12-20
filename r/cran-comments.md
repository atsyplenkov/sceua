## Update from 0.1.1

Version 0.1.2 calls objective functions positionally, preserves R errors
raised by the objective and validates inputs before optimization. The
exported function signature is unchanged. The CRAN package index listed
no reverse dependencies on 2026-12-20.

## R CMD check results

Linux x86_64, R 4.6.2, `R CMD check --as-cran`: 0 errors | 0 warnings |
1 note. CRAN incoming feasibility passed using the cloud.r-project.org
mirror. All 30 assertions passed with tinytest.

The compilation flags NOTE concerns `-Werror=format-security`, `-Wformat`,
`-Wp,-D_FORTIFY_SOURCE=3`, `-march=x86-64` and `-mno-omit-leaf-frame-pointer`.
All five flags come from the system R installation (`R CMD config CFLAGS`).

## Dependencies

The test suite now uses tinytest in place of testthat. This reduces the
dependencies needed to run the tests. Runtime dependencies are unchanged.

The source tarball includes all 11 third-party Rust crates. The Copyright
field in DESCRIPTION points to `inst/COPYRIGHTS` for authors and license
notices. Installation uses `cargo build -j 2 --offline`.

Offline installation succeeded with Cargo and rustc 1.95.0, with both
tools at 1.81.0, and with Cargo 1.71.1 and rustc 1.81.0. The minimum
rustc version is 1.81.
