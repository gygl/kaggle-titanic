read_titanic <- function(dir = "./data/raw") {
  train <- readr::read_csv(file.path(dir, "train.csv")) |>
    mutate(Survived = as.factor(as.numeric(Survived))) |>
    relocate(Survived)

  test <- readr::read_csv(file.path(dir, "test.csv"))

  list(
    train = train,
    test = test
  )
}
