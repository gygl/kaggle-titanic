collect_all_model_metrics <- function(list_tun_models) {
  map_df(
    list_tun_models,
    ~ .x$tun_results |>
      collect_metrics() |>
      mutate(model_name = .x$model_name)
  ) |>
    relocate(
      model_name,
      .metric,
      .estimator,
      mean,
      n,
      std_err,
      .config
    ) |>
    arrange(desc(mean))
}
