collect_best_models <- function(list_tun_models) {
  map(
    list_tun_models,
    ~ .x$tun_results |>
      show_best(metric = "roc_auc", n = 1)
  )
}
