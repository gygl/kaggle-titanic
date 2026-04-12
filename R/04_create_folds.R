create_train_fold <- function(train_data, seed = 1111111) {
  set.seed(seed)
  rsample::vfold_cv(train_data, v = 10, repeats = 5)
}
