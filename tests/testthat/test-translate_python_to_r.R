library(testthat)
test_that("Basic Python to R translation", {
  python_code <- "import numpy as np\nx = np.array([1, 2, 3])"
  translated <- translate_python_to_r(python_code)

  # Debugging: Print the translated result
  print(sprintf("Translated code: '%s'", translated))

  # Adjust test expectations
  expect_true(grepl("library(Matrix)", translated, fixed = TRUE))
  expect_true(grepl("x <- array\\(c\\(1, 2, 3\\)\\)", translated))
})

test_that("Translates control flow and helpers", {
  python_code <- paste(
    "values = [1, 2, 3]",
    "count = len(values)",
    "lookup = {'a': 1, 'b': 2}",
    "values.append(4)",
    "values.extend([5, 6])",
    "for i in range(1, 4):",
    "    if i == 2:",
    "        print(i)",
    "    elif i == 3:",
    "        print(i)",
    "    else:",
    "        print(0)",
    "if count is None:",
    "    print('none')",
    "if count is not None:",
    "    print('some')",
    "if 2 in values:",
    "    print('in')",
    "if 9 not in values:",
    "    print('not in')",
    "while count > 0:",
    "    count = count - 1",
    sep = "\n"
  )
  translated <- translate_python_to_r(python_code)

  expect_true(grepl("values <- c\\(1, 2, 3\\)", translated))
  expect_true(grepl("count <- length\\(values\\)", translated))
  expect_true(grepl("lookup <- list\\(a = 1, b = 2\\)", translated))
  expect_true(grepl("values <- c\\(values, 4\\)", translated))
  expect_true(grepl("values <- c\\(values, c\\(5, 6\\)\\)", translated))
  expect_true(grepl("for \\(i in seq\\(1, 4 - 1\\)\\) \\{", translated))
  expect_true(grepl("^\\s*if \\(i == 2\\) \\{", translated, perl = TRUE))
  expect_true(grepl("^\\s*else if \\(i == 3\\) \\{", translated, perl = TRUE))
  expect_true(grepl("^\\s*else \\{", translated, perl = TRUE))
  expect_true(grepl("if \\(is.null\\(count\\)\\) \\{", translated))
  expect_true(grepl("if \\(!is.null\\(count\\)\\) \\{", translated))
  expect_true(grepl("if \\(2 %in% values\\) \\{", translated))
  expect_true(grepl("if \\(!\\(9 %in% values\\)\\) \\{", translated))
  expect_true(grepl("^\\s*while \\(count > 0\\) \\{", translated, perl = TRUE))
  expect_true(grepl("^\\s*\\}$", translated, perl = TRUE))
})

test_that("Closes blocks for function definitions", {
  python_code <- paste(
    "def add_one(x):",
    "    return x + 1",
    "total = add_one(3)",
    sep = "\n"
  )
  translated <- translate_python_to_r(python_code)

  expect_true(grepl("^add_one <- function\\(x\\) \\{", translated, perl = TRUE))
  expect_true(grepl("^\\s*return\\(x \\+ 1\\)", translated, perl = TRUE))
  expect_true(grepl("^\\s*\\}$", translated, perl = TRUE))
  expect_true(grepl("^total <- add_one\\(3\\)", translated, perl = TRUE))
})
