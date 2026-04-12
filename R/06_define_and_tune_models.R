# Penalized Logistic Regression -------------------------------------------

define_log_reg <- function() {
  logistic_reg(penalty = tune(), mixture = 1) |>
    set_engine("glmnet")
}

get_grid_log_reg_penalty <- function() {
  tibble(penalty = 10^seq(-4, 3, length.out = 100))
}

get_log_reg_workflow <- function(log_reg_mod_spec, train_recipe) {
  workflow() |>
    add_model(log_reg_mod_spec) |>
    add_recipe(train_recipe)
}

tune_log_reg <- function(
  log_reg_workflow,
  train_folds,
  log_reg_mod_param_grid
) {
  log_reg_workflow |>
    tune_grid(
      train_folds,
      grid = log_reg_mod_param_grid,
      control = control_grid(save_pred = TRUE),
      metrics = metric_set(roc_auc)
    )
}

# Random Forest -----------------------------------------------------------

define_rand_forest <- function(cores, n_trees = 2000) {
  rand_forest(mtry = tune(), min_n = tune(), trees = n_trees) |>
    set_engine(
      "ranger",
      num.threads = cores,
      importance = "impurity"
    ) |>
    set_mode("classification")
}

get_rand_forest_workflow <- function(
  rand_forest_mod_spec,
  train_recipe
) {
  workflow() |>
    add_model(rand_forest_mod_spec) |>
    add_recipe(train_recipe)
}

tune_rand_forest <- function(
  rand_forest_workflow,
  train_folds,
  n_grid = 25
) {
  rand_forest_workflow |>
    tune_grid(
      train_folds,
      grid = n_grid,
      control = control_grid(save_pred = TRUE),
      metrics = metric_set(roc_auc)
    )
}


# XGBoost Model -----------------------------------------------------------

define_xgboost_model <- function(n_trees = 2000) {
  boost_tree(
    trees = n_trees,
    tree_depth = tune(),
    learn_rate = tune(),
    loss_reduction = tune(),
    sample_size = tune(),
    mtry = tune(),
    min_n = tune()
  ) |>
    set_engine("xgboost") |>
    set_mode("classification")
}

get_xgboost_workflow <- function(xgboost_mod_spec, train_recipe) {
  workflow() |>
    add_model(xgboost_mod_spec) |>
    add_recipe(train_recipe)
}

get_xgboost_grid <- function(train_data, grid_size = 50) {
  parameters(
    trees(),
    tree_depth(),
    learn_rate(range = c(-4, -.5), trans = transform_log10()),
    loss_reduction(),
    sample_size = sample_prop(),
    mtry(),
    min_n()
  ) |>
    finalize(train_data) |>
    grid_space_filling(
      size = grid_size # good starting point (20–50 typical)
    )
}

tune_xgboost <- function(
  xgboost_workflow,
  xgboost_params_grid,
  train_folds
) {
  tune_grid(
    xgboost_workflow,
    resample = train_folds,
    metrics = metric_set(roc_auc),
    control = control_grid(save_pred = TRUE)
  )
}
