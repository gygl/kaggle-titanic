clean_titanic <- function(d_raw) {
  d_clean <- d_raw$train |>
    bind_rows(d_raw$test) |>
    clean_names() |>
    mutate(
      passenger_id = as.factor(passenger_id),
      pclass = factor(pclass, levels = c(3, 2, 1), ordered = TRUE),
      title = as.factor(purrr::map_chr(stringr::str_split(name, ",|\\."), 2)),
      title = forcats::fct_lump_min(title, min = 10, other_level = "Oth."),
      sex = as.factor(sex),
      age = as.numeric(age),
      sib_sp = as.integer(sib_sp),
      parch = as.integer(parch),
      family_size = sib_sp + parch,
      fare = as.numeric(fare),
      cabin = purrr::map_chr(cabin, ~ stringr::str_sub(.x, 1, 1)),
      cabin = case_when(
        cabin == "A" ~ 1,
        cabin == "B" ~ 2,
        cabin == "C" ~ 3,
        cabin == "D" ~ 4,
        cabin == "E" ~ 5,
        cabin == "F" ~ 6,
        cabin == "G" ~ 7,
        cabin == "T" ~ 8,
        TRUE ~ 0
      ),
      embarked = ifelse(is.na(embarked), "S", embarked),
      embarked = factor(embarked)
    ) |>
    relocate(passenger_id, name, ticket, cabin, sib_sp, parch)

  list(
    train = d_clean |> filter(!is.na(survived)),
    test = d_clean |> filter(is.na(survived)) |> select(-survived)
  )
}
