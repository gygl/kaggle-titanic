get_log_reg_workflow <- function(train_recipe) {
  workflow() |>
    add_model(logistic_reg(penalty = tune(), mixture = 1, engine = "glmnet")) |>
    add_recipe(train_recipe)
}

tune_log_reg <- function(
  log_reg_workflow,
  train_folds,
  penalty
) {
  tune_grid(
    log_reg_workflow,
    train_folds,
    grid = penalty,
    control = control_grid(save_pred = TRUE),
    metrics = metric_set(roc_auc)
  )
}
