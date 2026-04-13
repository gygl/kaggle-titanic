get_rand_forest_workflow <- function(train_recipe, n_trees, cores) {
  workflow() |>
    add_model(
      rand_forest(
        mode = "classification",
        mtry = tune(),
        min_n = tune(),
        trees = n_trees
      ) |>
        set_engine(
          "ranger",
          num.threads = cores,
          importance = "impurity"
        )
    ) |>
    add_recipe(train_recipe)
}

tune_rand_forest <- function(
  rand_forest_workflow,
  train_folds,
  grid_size
) {
  tune_grid(
    rand_forest_workflow,
    train_folds,
    grid = grid_size,
    control = control_grid(save_pred = TRUE),
    metrics = metric_set(roc_auc)
  )
}
