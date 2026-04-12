make_pred_test_data <- function(final_model, test_data) {
  final_model |>
    predict(new_data = test_data, type = "class") |>
    bind_cols(
      final_model |> predict(new_data = test_data, type = "prob")
    ) |>
    bind_cols(test_data |> select(passenger_id)) |>
    select(PassengerId = passenger_id, everything()) |>
    relocate(PassengerId)
}

write_pred_to_csv <- function(pred_test, pred_csv_name) {
  path_pred_csv <- paste0(
    "/Users/lucie/R-projects/kaggle-titanic/predictions/",
    now_clean(),
    "_",
    pred_csv_name
  )
  pred_test |>
    select(PassengerId, Survived = .pred_class) |>
    write_csv(file = path_pred_csv)
  return(path_pred_csv)
}
