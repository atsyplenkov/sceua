sphere <- function(x) sum(x^2)
lower <- c(-5, -5)
upper <- c(5, 5)

# Convergence and positional objective arguments
fit_sphere <- function(fn) {
  set.seed(1969)
  sceua(
    fn,
    lower,
    upper,
    max_evaluations = 5000L,
    kstop = 5L,
    pcento = 1e-8,
    complexes = 5L
  )
}

result <- fit_sphere(sphere)
expect_inherits(result, "sceua")
expect_equal(length(result$par), 2L)
expect_true(result$value < 1e-6)
expect_true(result$counts > 0)
expect_true(result$iterations > 0)
reasons <- c(
  "objective_convergence",
  "parameter_convergence",
  "max_evaluations"
)
expect_true(result$termination %in% reasons)
expect_true(is.data.frame(result$history))

positional <- fit_sphere(function(par) sum(par^2))
expect_true(positional$value < 1e-6)

# Extra arguments reach the objective
set.seed(1969)
target <- c(1, 2)
shifted <- sceua(
  function(x, target) sum((x - target)^2),
  lower,
  upper,
  target = target,
  max_evaluations = 5000L
)
expect_true(sum((shifted$par - target)^2) < 1e-2)

# Objective errors and invalid return values
evaluate <- function(fn) {
  sceua(fn, c(-1, -1), c(1, 1), max_evaluations = 10L)
}

failure <- simpleError("objective exploded")
expect_error(
  evaluate(function(x) stop(failure)),
  "^objective exploded$",
  class = "simpleError"
)
expect_error(evaluate(function(x) c(sum(x^2), 1)), "single numeric value")
expect_error(evaluate(function(x) "not numeric"), "single numeric value")
expect_error(
  sceua(function(x) Inf, 0, 1),
  "non-finite value",
  class = "extendr_error"
)

# Bounds, controls and initial point validation
expect_error(sceua(sphere, -5, upper), "same length")
expect_error(sceua(sphere, c(1, -5), c(0, 5)), "strictly greater")

fit <- function(...) sceua(sphere, c(-1, -1), c(1, 1), ...)
expect_error(fit(complexes = -1L), "complexes")
expect_error(fit(max_evaluations = 1.5), "max_evaluations")
expect_error(fit(kstop = c(1L, 2L)), "kstop")
expect_error(fit(pcento = NA_real_), "pcento")
expect_error(fit(points_per_complex = 1.25), "points_per_complex")
expect_error(fit(initial = c(2, 0), max_evaluations = 10L), "within")

# The supplied optimum is evaluated even with a small budget
start_search <- function(...) {
  set.seed(1969)
  sceua(
    sphere,
    lower,
    upper,
    max_evaluations = 2L,
    complexes = 2L,
    points_per_complex = 5L,
    simplex_size = 3L,
    evolution_steps = 1L,
    ...
  )
}

optimum <- c(0, 0)
without_initial <- start_search()
with_initial <- start_search(initial = optimum)
expect_equal(with_initial$value, 0)
expect_equal(with_initial$par, optimum)
expect_true(without_initial$value > with_initial$value)

# Reproducibility under R's RNG
run_sceua <- function(seed) {
  set.seed(seed)
  sceua(sphere, lower, upper, max_evaluations = 500L)
}

first <- run_sceua(42)
second <- run_sceua(42)
third <- run_sceua(1234)
expect_equal(first$par, second$par)
expect_equal(first$value, second$value)
expect_equal(first$history, second$history)
expect_false(isTRUE(all.equal(first$par, third$par)))
expect_false(isTRUE(all.equal(first$value, third$value)))
expect_false(isTRUE(all.equal(first$history, third$history)))
