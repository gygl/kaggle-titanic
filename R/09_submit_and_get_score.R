kaggle_comp_submit <- function(paths_to_csv) {
  submit_message <- ""
  for (i in seq_along(paths_to_csv)) {
    csv_path <- paste0("/c", paths_to_csv[i])
    message <- str_remove(basename(paths_to_csv[i]), ".csv")
    submit_message <- paste0(submit_message, "; ", message)
    system2(
      "C:/rtools45/usr/bin/bash.exe",
      args = c("bash/kgl_comp_submit.sh", csv_path, message)
    )
  }
  return(submit_message)
}

kaggle_comp_sub_table <- function(submit_message) {
  system2(
    "C:/rtools45/usr/bin/bash.exe",
    args = "bash/kgl_comp_submissions.sh"
  )
  read_csv("submissions/my_sub.csv")
}
