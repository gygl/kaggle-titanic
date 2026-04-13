library(conflicted)
library(checkmate)
library(janitor)
library(readr)
library(targets)
library(tidymodels)
library(tidyverse)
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

  tar_target(
    train_folds,
    create_train_fold(
      train_data,
      nb_partition = 10,
      nb_repeats = 1,
      seed = 04032025
    )
  ),
  tar_target(cores, parallel::detectCores()),
  tar_target(train_recipe, make_train_recipe(train_data)),

  # Workflows --------------------------------------------------------------

  tar_target(log_reg_workflow, get_log_reg_workflow(train_recipe)),
  tar_target(
    rand_forest_workflow,
    get_rand_forest_workflow(train_recipe, n_trees = 2000, cores)
  ),
  tar_target(
    xgboost_workflow,
    get_xgboost_workflow(train_recipe, n_trees = 2000, stop_iter = 50)
  ),

  # Parameters (XGboost only) ----------------------------------------------
  # TODO: work on parameters
  tar_target(
    xgboost_param,
    get_xgboost_param(
      learn_rate_list = list(range = c(-4, -.5), trans = transform_log10()),
      train_data,
      grid_size = 25
    )
  ),
  # Model tuning ------------------------------------------------------------

  tar_target(
    log_reg_tun_results,
    tune_log_reg(
      log_reg_workflow,
      train_folds,
      penalty = tibble(penalty = 10^seq(-4, 3, length.out = 100))
    )
  ),

  tar_target(
    rand_forest_tun_results,
    tune_rand_forest(
      rand_forest_workflow,
      train_folds,
      grid_size = 25
    )
  ),

  tar_target(
    xgboost_tun_results,
    tune_xgboost(xgboost_workflow, train_folds, xgboost_param)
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
    kaggle_comp_sub_table(submit_message)
  )
)
