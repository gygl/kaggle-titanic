get_xgboost_workflow <- function(train_recipe, n_trees, stop_iter) {
  workflow() |>
    add_model(
      boost_tree(
        mode = "classification",
        engine = "xgboost",
        mtry = tune(),
        trees = n_trees,
        min_n = tune(),
        tree_depth = tune(),
        learn_rate = tune(),
        loss_reduction = tune(),
        sample_size = tune(),
        stop_iter = 20
      )
    ) |>
    add_recipe(train_recipe)
}

get_xgboost_param <- function(learn_rate_list, train_data, grid_size) {
  parameters(
    tree_depth(),
    learn_rate(range = c(-4, -.5), trans = transform_log10()),
    loss_reduction(),
    sample_prop(),
    mtry(),
    min_n()
  ) |>
    finalize(train_data) |>
    grid_space_filling(
      size = grid_size
    )
}

tune_xgboost <- function(
  xgboost_workflow,
  train_folds,
  xgboost_param
) {
  tune_grid(
    xgboost_workflow,
    resample = train_folds,
    grid = xgboost_param,
    metrics = metric_set(roc_auc),
    control = control_grid(save_pred = TRUE)
  )
}
