impute_titanic <- function(d_clean) {
  d_clean |>
    group_by(pclass) |>
    mutate(
      age = ifelse(is.na(age), median(age, na.rm = TRUE), age)
    ) |>
    ungroup()
}
