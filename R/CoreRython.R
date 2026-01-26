#' Translate Python code to R code
#'
#' @param python_code A character string of Python code.
#' @return A character string of translated R code.
translate_python_to_r <- function(python_code) {
  replacements <- list(
    "import numpy as np" = "library(Matrix)",
    "import pandas as pd" = "library(data.table)",
    "import matplotlib.pyplot as plt" = "library(ggplot2)",
    "import seaborn as sns" = "library(ggplot2)",
    "True" = "TRUE",
    "False" = "FALSE",
    "None" = "NULL",
    " and " = " && ",
    " or " = " || "
  )

  # Replace predefined patterns
  for (pattern in names(replacements)) {
    python_code <- gsub(pattern, replacements[[pattern]], python_code)
  }

  # Translate np.array to R array
  python_code <- gsub("np\\.array\\(\\[(.+?)\\]\\)", "array(c(\\1))", python_code)

  # Translate list literals to R vectors
  python_code <- gsub("\\[(.+?)\\]", "c(\\1)", python_code)

  # Translate len() to length()
  python_code <- gsub("len\\((.+?)\\)", "length(\\1)", python_code)

  # Translate range() to seq/seq_len()
  python_code <- gsub("range\\(([^,]+),\\s*([^\\)]+)\\)", "seq(\\1, \\2 - 1)", python_code)
  python_code <- gsub("range\\(([^\\)]+)\\)", "seq_len(\\1)", python_code)

  # Translate for-loops
  python_code <- gsub("for (\\w+) in (.+):", "for (\\1 in \\2) {", python_code)

  # Translate if/elif/else
  python_code <- gsub("^\\s*if (.+):", "if (\\1) {", python_code)
  python_code <- gsub("^\\s*elif (.+):", "else if (\\1) {", python_code)
  python_code <- gsub("^\\s*else:", "else {", python_code)

  # Translate assignments (= to <-)
  python_code <- gsub("(\\w+) = (.+)", "\\1 <- \\2", python_code)

  # Translate function definitions
  python_code <- gsub("def (\\w+)\\((.*?)\\):", "\\1 <- function(\\2) {", python_code)

  # Translate return statements
  python_code <- gsub("^\\s*return\\s+(.*)", "return(\\1)", python_code)

  # Replace tabs with spaces for cleaner formatting
  python_code <- gsub("\t", "  ", python_code)

  return(python_code)
}
