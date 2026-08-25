use extendr_api::error::{Error, Result};
use extendr_api::prelude::*;
use sceua::{minimize, Config, OptimizationResult, TerminationReason};
use std::cell::RefCell;
use std::rc::Rc;

#[allow(clippy::too_many_arguments)]
#[extendr]
fn sceua_minimize(
    fun: Robj,
    lower: Vec<f64>,
    upper: Vec<f64>,
    max_evaluations: i32,
    kstop: i32,
    pcento: f64,
    seed: i32,
    complexes: i32,
    points_per_complex: Option<i32>,
    simplex_size: Option<i32>,
    evolution_steps: Option<i32>,
    min_complexes: Option<i32>,
    include_initial: bool,
    initial_point: Option<Vec<f64>>,
    parameter_epsilon: f64,
) -> Result<Robj> {
    let rfun = fun
        .as_function()
        .ok_or_else(|| Error::Other("`fn` must be an R function.".into()))?;

    let call_error: Rc<RefCell<Option<Error>>> = Rc::new(RefCell::new(None));
    let call_error_clone = call_error.clone();
    let mut objective = move |x: &[f64]| -> f64 {
        // Call positionally so objectives like `function(par) ...` work.
        let x_robj = Robj::from(x.to_vec());
        match rfun.call(pairlist!(x_robj)) {
            Ok(value) => match scalar_objective_value(&value) {
                Some(v) => v,
                None => {
                    store_call_error(
                        &call_error_clone,
                        Error::Other("`fn` must return a single numeric value.".into()),
                    );
                    f64::NAN
                }
            },
            Err(error) => {
                store_call_error(&call_error_clone, error);
                f64::NAN
            }
        }
    };

    let config = Config {
        max_evaluations: to_usize(max_evaluations, "max_evaluations")?,
        kstop: to_usize(kstop, "kstop")?,
        pcento,
        seed: i64::from(seed),
        complexes: to_usize(complexes, "complexes")?,
        points_per_complex: optional_usize(points_per_complex, "points_per_complex")?,
        simplex_size: optional_usize(simplex_size, "simplex_size")?,
        evolution_steps: optional_usize(evolution_steps, "evolution_steps")?,
        min_complexes: optional_usize(min_complexes, "min_complexes")?,
        include_initial,
        initial_point,
        parameter_epsilon,
    };

    let result = minimize(&mut objective, &lower, &upper, config);
    // Prefer the original R callback error over a generic non-finite-objective
    // failure produced after the callback returned NaN as a sentinel.
    if let Some(error) = call_error.borrow_mut().take() {
        return Err(error);
    }
    let result = result.map_err(|error| Error::Other(error.to_string()))?;

    Ok(result_to_robj(result))
}

fn store_call_error(slot: &Rc<RefCell<Option<Error>>>, error: Error) {
    if slot.borrow().is_none() {
        *slot.borrow_mut() = Some(error);
    }
}

fn to_usize(value: i32, name: &str) -> Result<usize> {
    usize::try_from(value).map_err(|_| {
        Error::Other(format!(
            "`{name}` must be a non-negative integer, got {value}."
        ))
    })
}

fn optional_usize(value: Option<i32>, name: &str) -> Result<Option<usize>> {
    value.map(|v| to_usize(v, name)).transpose()
}

fn scalar_objective_value(value: &Robj) -> Option<f64> {
    if let Some(v) = value.as_real() {
        return Some(v);
    }
    value.as_integer().map(f64::from)
}

fn result_to_robj(result: OptimizationResult) -> Robj {
    let loop_index: Vec<i32> = result
        .history
        .iter()
        .map(|entry| entry.loop_index as i32)
        .collect();
    let evaluations: Vec<i32> = result
        .history
        .iter()
        .map(|entry| entry.evaluations as i32)
        .collect();
    let complexes: Vec<i32> = result
        .history
        .iter()
        .map(|entry| entry.complexes as i32)
        .collect();
    let best_f: Vec<f64> = result.history.iter().map(|entry| entry.best_f).collect();
    let worst_f: Vec<f64> = result.history.iter().map(|entry| entry.worst_f).collect();
    let geometric_range: Vec<f64> = result
        .history
        .iter()
        .map(|entry| entry.geometric_range)
        .collect();
    let best_x: Vec<Robj> = result
        .history
        .iter()
        .map(|entry| Robj::from(entry.best_x.clone()))
        .collect();

    let termination = match result.termination {
        TerminationReason::MaxEvaluations => "max_evaluations",
        TerminationReason::ObjectiveConvergence => "objective_convergence",
        TerminationReason::ParameterConvergence => "parameter_convergence",
    };

    list!(
        par = result.best_x,
        value = result.best_f,
        counts = result.evaluations as i32,
        iterations = result.loops as i32,
        termination = termination,
        history = list!(
            loop_index = loop_index,
            evaluations = evaluations,
            complexes = complexes,
            best_f = best_f,
            worst_f = worst_f,
            geometric_range = geometric_range,
            best_x = List::from_values(best_x)
        )
    )
    .into()
}

extendr_module! {
    mod sceua;
    fn sceua_minimize;
}
