make_train_recipe <- function(train_data) {
  recipes::recipe(survived ~ ., data = train_data) |>
    recipes::update_role(
      passenger_id,
      name,
      ticket,
      sib_sp,
      parch,
      new_role = "ID"
    ) |>
    recipes::step_unknown(all_nominal_predictors(), new_level = "UNK") |>
    recipes::step_impute_median(all_numeric_predictors()) |>
    recipes::step_dummy(all_nominal_predictors()) |>
    recipes::step_zv(all_predictors()) |>
    bestNormalize::step_best_normalize(all_predictors())
}
