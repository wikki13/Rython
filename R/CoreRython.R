#' Translate Python code to R code
#'
#' @param python_code A character string of Python code.
#' @return A character string of translated R code.
translate_python_to_r <- function(python_code) {
  python_code <- gsub("\t", "  ", python_code)
  lines <- strsplit(python_code, "\n", fixed = TRUE)[[1]]
  translated <- character(0)
  indent_stack <- integer(0)

  translate_line <- function(content) {
    content <- gsub("import numpy as np", "library(Matrix)", content, fixed = TRUE)
    content <- gsub("import pandas as pd", "library(data.table)", content, fixed = TRUE)
    content <- gsub("import matplotlib.pyplot as plt", "library(ggplot2)", content, fixed = TRUE)
    content <- gsub("import seaborn as sns", "library(ggplot2)", content, fixed = TRUE)

    content <- gsub("\\bTrue\\b", "TRUE", content)
    content <- gsub("\\bFalse\\b", "FALSE", content)
    content <- gsub("\\bNone\\b", "NULL", content)
    content <- gsub("\\bnot\\b", "!", content)
    content <- gsub("\\band\\b", "&&", content)
    content <- gsub("\\bor\\b", "||", content)

    content <- gsub("([[:alnum:]_\\.]+)\\s+is\\s+not\\s+None", "!is.null(\\1)", content)
    content <- gsub("([[:alnum:]_\\.]+)\\s+is\\s+None", "is.null(\\1)", content)
    content <- gsub("([[:alnum:]_\\.]+)\\s+not\\s+in\\s+([[:alnum:]_\\[\\]\\(\\)\\.,]+)", "!(\\1 %in% \\2)", content)
    content <- gsub("([[:alnum:]_\\.]+)\\s+in\\s+([[:alnum:]_\\[\\]\\(\\)\\.,]+)", "\\1 %in% \\2", content)

    content <- gsub("np\\.array\\(\\[(.+?)\\]\\)", "array(c(\\1))", content)
    content <- gsub("\\[(.+?)\\]", "c(\\1)", content)
    content <- gsub("\\{([^:]+):([^}]+)\\}", "list(\\1=\\2)", content)
    content <- gsub("(['\"])([[:alnum:]_]+)\\1\\s*=", "\\2 = ", content)
    content <- gsub("len\\((.+?)\\)", "length(\\1)", content)
    content <- gsub("range\\(([^,]+),\\s*([^,]+),\\s*([^\\)]+)\\)", "seq(\\1, \\2 - 1, by = \\3)", content)
    content <- gsub("range\\(([^,]+),\\s*([^\\)]+)\\)", "seq(\\1, \\2 - 1)", content)
    content <- gsub("range\\(([^\\)]+)\\)", "seq_len(\\1)", content)
    content <- gsub("([[:alnum:]_\\.]+)\\.append\\((.+)\\)", "\\1 <- c(\\1, \\2)", content)
    content <- gsub("([[:alnum:]_\\.]+)\\.extend\\((.+)\\)", "\\1 <- c(\\1, \\2)", content)

    content <- gsub("^def (\\w+)\\((.*?)\\):", "\\1 <- function(\\2) {", content)
    content <- gsub("^for (\\w+) in (.+):", "for (\\1 in \\2) {", content)
    content <- gsub("^while (.+):", "while (\\1) {", content)
    content <- gsub("^if (.+):", "if (\\1) {", content)
    content <- gsub("^elif (.+):", "else if (\\1) {", content)
    content <- gsub("^else:", "else {", content)

    content <- gsub("^return\\s+(.+)$", "return(\\1)", content)
    content <- gsub("^pass$", "NULL", content)
    content <- gsub("^(\\w[\\w\\.]*)\\s*=\\s*(.+)$", "\\1 <- \\2", content)

    content
  }

  for (line in lines) {
    indent <- nchar(sub("^(\\s*).*", "\\1", line, perl = TRUE))
    content <- sub("^\\s*", "", line)

    if (nchar(content) > 0) {
      while (length(indent_stack) > 0 && indent <= indent_stack[[length(indent_stack)]]) {
        close_indent <- indent_stack[[length(indent_stack)]]
        indent_stack <- indent_stack[-length(indent_stack)]
        translated <- c(translated, paste0(strrep(" ", close_indent), "}"))
      }
    }

    if (nchar(content) == 0) {
      translated <- c(translated, "")
      next
    }

    content <- translate_line(content)
    translated_line <- paste0(strrep(" ", indent), content)
    translated <- c(translated, translated_line)

    if (grepl("\\{\\s*$", content)) {
      indent_stack <- c(indent_stack, indent)
    }
  }

  while (length(indent_stack) > 0) {
    close_indent <- indent_stack[[length(indent_stack)]]
    indent_stack <- indent_stack[-length(indent_stack)]
    translated <- c(translated, paste0(strrep(" ", close_indent), "}"))
  }

  paste(translated, collapse = "\n")
}
