create_train_fold <- function(
  train_data,
  nb_partitions,
  nb_repeats,
  seed
) {
  set.seed(seed)
  vfold_cv(train_data, v = nb_partitions, repeats = nb_repeats)
}
