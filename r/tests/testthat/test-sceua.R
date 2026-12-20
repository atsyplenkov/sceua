test_that("sceua converges on a two-dimensional sphere", {
  set.seed(1969)
  result <- sceua(
    fn = function(x) sum(x^2),
    lower = c(-5, -5),
    upper = c(5, 5),
    max_evaluations = 5000L,
    kstop = 5L,
    pcento = 1e-8,
    complexes = 5L
  )

  expect_s3_class(result, "sceua")
  expect_length(result$par, 2)
  expect_lt(result$value, 1e-6)
  expect_gt(result$counts, 0)
  expect_gt(result$iterations, 0)
  expect_in(
    result$termination,
    c("objective_convergence", "parameter_convergence", "max_evaluations")
  )
  expect_true(is.data.frame(result$history))
})

test_that("sceua calls objectives positionally regardless of argument name", {
  set.seed(1969)
  result <- sceua(
    fn = function(par) sum(par^2),
    lower = c(-5, -5),
    upper = c(5, 5),
    max_evaluations = 5000L,
    kstop = 5L,
    pcento = 1e-8,
    complexes = 5L
  )

  expect_lt(result$value, 1e-6)
})

test_that("sceua passes extra arguments to the objective", {
  set.seed(1969)
  fn <- function(x, target) sum((x - target)^2)

  result <- sceua(
    fn = fn,
    lower = c(-5, -5),
    upper = c(5, 5),
    target = c(1, 2),
    max_evaluations = 5000L
  )

  expect_lt(sum((result$par - c(1, 2))^2), 1e-2)
})

test_that("sceua preserves objective errors", {
  failure <- simpleError("objective exploded")
  expect_error(
    sceua(
      fn = function(x) stop(failure),
      lower = c(-1, -1),
      upper = c(1, 1),
      max_evaluations = 10L
    ),
    "^objective exploded$",
    class = "simpleError"
  )
})

test_that("sceua rejects non-scalar and non-numeric objective results", {
  expect_error(
    sceua(
      fn = function(x) c(sum(x^2), 1),
      lower = c(-1, -1),
      upper = c(1, 1),
      max_evaluations = 10L
    ),
    "single numeric value"
  )

  expect_error(
    sceua(
      fn = function(x) "not numeric",
      lower = c(-1, -1),
      upper = c(1, 1),
      max_evaluations = 10L
    ),
    "single numeric value"
  )
})

test_that("native failures reach R as conditions", {
  expect_error(
    sceua(function(x) Inf, lower = 0, upper = 1),
    "non-finite value",
    class = "extendr_error"
  )
})

test_that("sceua validates bound lengths and ordering", {
  expect_error(
    sceua(fn = function(x) sum(x^2), lower = c(-5), upper = c(5, 5)),
    "same length"
  )
  expect_error(
    sceua(fn = function(x) sum(x^2), lower = c(1, -5), upper = c(0, 5)),
    "strictly greater"
  )
})

test_that("sceua validates controls", {
  sphere <- function(x) sum(x^2)
  lower <- c(-1, -1)
  upper <- c(1, 1)

  expect_error(
    sceua(fn = sphere, lower = lower, upper = upper, complexes = -1L),
    "complexes"
  )
  expect_error(
    sceua(fn = sphere, lower = lower, upper = upper, max_evaluations = 1.5),
    "max_evaluations"
  )
  expect_error(
    sceua(fn = sphere, lower = lower, upper = upper, kstop = c(1L, 2L)),
    "kstop"
  )
  expect_error(
    sceua(fn = sphere, lower = lower, upper = upper, pcento = NA_real_),
    "pcento"
  )
  expect_error(
    sceua(fn = sphere, lower = lower, upper = upper, points_per_complex = 1.25),
    "points_per_complex"
  )
})

test_that("sceua validates initial points", {
  expect_error(
    sceua(
      fn = function(x) sum(x^2),
      lower = c(-1, -1),
      upper = c(1, 1),
      initial = c(2, 0),
      max_evaluations = 10L
    ),
    "within"
  )
})

test_that("sceua includes the supplied initial point", {
  optimum <- c(0, 0)
  set.seed(1969)
  without_initial <- sceua(
    fn = function(x) sum(x^2),
    lower = c(-5, -5),
    upper = c(5, 5),
    max_evaluations = 2L,
    complexes = 2L,
    points_per_complex = 5L,
    simplex_size = 3L,
    evolution_steps = 1L
  )

  set.seed(1969)
  with_initial <- sceua(
    fn = function(x) sum(x^2),
    lower = c(-5, -5),
    upper = c(5, 5),
    initial = optimum,
    max_evaluations = 2L,
    complexes = 2L,
    points_per_complex = 5L,
    simplex_size = 3L,
    evolution_steps = 1L
  )

  expect_equal(with_initial$value, 0)
  expect_equal(with_initial$par, optimum)
  expect_gt(without_initial$value, with_initial$value)
})

test_that("sceua inherits R's RNG state", {
  run_sceua <- function() {
    sceua(
      fn = function(x) sum(x^2),
      lower = c(-5, -5),
      upper = c(5, 5),
      max_evaluations = 500L
    )
  }

  # Test that the same seed produces the same result
  set.seed(42)
  first <- run_sceua()
  set.seed(42)
  second <- run_sceua()

  expect_equal(first$par, second$par)
  expect_equal(first$value, second$value)
  expect_equal(first$history, second$history)

  # Test that different seeds produce different results
  set.seed(1234)
  third <- run_sceua()

  expect_false(isTRUE(all.equal(first$par, third$par)))
  expect_false(isTRUE(all.equal(first$value, third$value)))
  expect_false(isTRUE(all.equal(first$history, third$history)))
})
