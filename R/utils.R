now_clean <- function() {
  string <- make_clean_names(lubridate::now())
  substr(
    string,
    2,
    nchar(string)
  )
}

# Functions to explore the data -------------------------------------------

## length of unique values
l_un <- function(vec) {
  length(unique(na.omit(vec)))
}

## print unique values (with max print threshold)
p_un <- function(vec, max_print = 10) {
  len_vec <- l_un(vec)
  if (len_vec > max_print) {
    prnt_vec <- c(
      sort(unique(vec))[1:min(max_print, len_vec)],
      sprintf("+ %d more elements", len_vec - max_print)
    )
  } else {
    prnt_vec <- sort(unique(vec))
  }

  prnt_vec
}

## tabulate with max threshold for number of classes
tabyl_max_clss <- function(vec, max_clss = 10) {
  len_vec <- l_un(vec)
  if (len_vec < max_clss) {
    tabyl(vec)
  } else {
    sprintf("Too much classes (%d)", len_vec)
  }
}

## inspect unique values
insp_un <- function(vec, max_print = 10, max_clss = 10) {
  type <- typeof(vec)
  vec <- na.omit(vec)

  if (type == "double") {
    prnt <- sprintf(
      "mean %s, SD %s, median %s, (min %s, p25 %s, p75 %s, max %s)",
      prnt_num(mean(vec)),
      prnt_num(sd(vec)),
      prnt_num(median(vec)),
      prnt_num(min(vec)),
      prnt_num(quantile(vec, .25)),
      prnt_num(quantile(vec, .75)),
      prnt_num(max(vec))
    )
  } else {
    prnt <- list(p_un(vec, max_print), tabyl_max_clss(vec, max_clss))
  }

  list(class = class(vec), len_un = l_un(vec), prnt_un = prnt)
}

## print number in nice format
prnt_num <- function(vec_num) {
  map_chr(
    vec_num,
    ~ format(round(.x, 3), trim = TRUE, scientific = FALSE)
  )
}
