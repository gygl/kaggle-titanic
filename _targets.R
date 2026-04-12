library(checkmate)
library(dplyr)
library(janitor)
library(readr)
library(targets)
library(tidymodels)


conflicted::conflict_prefer("filter", "dplyr")

tar_source("R")

list(
  # Read, clean, impute -----------------------------------------------------

  tar_target(d_raw, read_titanic()),
  tar_target(d_clean, clean_titanic(d_raw)),
  tar_target(
    train_data,
    d_clean$train
  ),
  tar_target(
    test_data,
    d_clean$test
  ),

  # Folds and prepro recipe -------------------------------------------------

  tar_target(train_folds, create_train_fold(train_data)),
  tar_target(cores, parallel::detectCores()),
  tar_target(train_recipe, make_train_recipe(train_data)),

  # -------------------------------------------------------------------------

  # Define models -----------------------------------------------------------

  ## penalized log. regression ----
  tar_target(log_reg_mod_spec, define_log_reg()),
  tar_target(log_reg_mod_param_grid, get_grid_log_reg_penalty()),
  tar_target(
    log_reg_workflow,
    get_log_reg_workflow(log_reg_mod_spec, train_recipe)
  ),

  ## random forest ----
  tar_target(
    rand_forest_mod_spec,
    define_rand_forest(cores, n_trees = 5000)
  ),
  tar_target(
    rand_forest_workflow,
    get_rand_forest_workflow(rand_forest_mod_spec, train_recipe)
  ),

  ## xgboost model ----
  tar_target(xgboost_mod_spec, define_xgboost_model(n_trees = 5000)),
  tar_target(
    xgboost_workflow,
    get_xgboost_workflow(xgboost_mod_spec, train_recipe)
  ),
  tar_target(
    xgboost_params_grid,
    get_xgboost_grid(train_data, grid_size = 50)
  ),

  # Model tuning ------------------------------------------------------------

  tar_target(
    log_reg_tun_results,
    tune_log_reg(
      log_reg_workflow,
      train_folds,
      log_reg_mod_param_grid
    )
  ),
  tar_target(
    rand_forest_tun_results,
    tune_rand_forest(rand_forest_workflow, train_folds, n_grid = 25)
  ),
  tar_target(
    xgboost_tun_results,
    tune_xgboost(xgboost_workflow, xgboost_params_grid, train_folds)
  ),

  tar_target(
    list_tun_models,
    list(
      log_reg = list(
        model_name = "Penalized Logistic Regression",
        tun_results = log_reg_tun_results
      ),
      rand_forest = list(
        model_name = "Random Forest",
        tun_results = rand_forest_tun_results
      ),
      xgboost = list(
        model_name = "XGboost",
        tun_results = xgboost_tun_results
      )
    )
  ),

  # Collect metrics ---------------------------------------------------------

  tar_target(
    mod_metrics,
    collect_all_model_metrics(
      list_tun_models
    )
  ),

  # Collect best models -----------------------------------------------------

  tar_target(
    mod_bests,
    collect_best_models(
      list_tun_models
    )
  ),

  # Finalize workflow with best models --------------------------------------

  # logistic regression
  tar_target(
    log_reg_workflow_final,
    log_reg_workflow |>
      finalize_workflow(mod_bests$log_reg)
  ),

  # random forest
  tar_target(
    rand_forest_workflow_final,
    rand_forest_workflow |>
      finalize_workflow(mod_bests$rand_forest)
  ),

  # xgboost
  tar_target(
    xgboost_workflow_final,
    xgboost_workflow |>
      finalize_workflow(mod_bests$xgboost)
  ),

  # Fit final best model ----------------------------------------------------

  # logistic regression
  tar_target(
    log_reg_final_model,
    log_reg_workflow_final |>
      fit(data = train_data)
  ),

  # random forest
  tar_target(
    rand_forest_final_model,
    rand_forest_workflow_final |>
      fit(data = train_data)
  ),

  # xgboost
  tar_target(
    xgboost_final_model,
    xgboost_workflow_final |>
      fit(data = train_data)
  ),

  # Prediction on test data -------------------------------------------------

  # log reg
  tar_target(
    log_reg_pred_test,
    make_pred_test_data(log_reg_final_model, test_data)
  ),

  # rand forest
  tar_target(
    rand_forest_pred_test,
    make_pred_test_data(rand_forest_final_model, test_data)
  ),

  # xgboost
  tar_target(
    xgboost_pred_test,
    make_pred_test_data(xgboost_final_model, test_data)
  ),

  # write pred to csv -------------------------------------------------------

  tar_target(
    log_pred_to_csv,
    write_pred_to_csv(log_reg_pred_test, "log_reg_prediction.csv")
  ),

  tar_target(
    rand_forest_pred_to_csv,
    write_pred_to_csv(
      rand_forest_pred_test,
      "random_forest_prediction.csv"
    )
  ),

  tar_target(
    xgboost_pred_to_csv,
    write_pred_to_csv(xgboost_pred_test, "xgboost_prediction.csv")
  ),

  tar_target(
    submit_message,
    kaggle_comp_submit(
      c(
        log_pred_to_csv,
        rand_forest_pred_to_csv,
        xgboost_pred_to_csv
      )
    )
  ),

  tar_target(
    kaggle_table,
    kaggle_comp_sub_table()
  )
)
