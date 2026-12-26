test_that("user observation downloads stop at the smaller of the limit and total", {
  total <- 3L
  pages <- integer()
  local_mocked_bindings(
    has_internet = function() TRUE,
    http_error = function(...) FALSE,
    GET = function(url, path, query) {
      if (grepl("json$", path)) {
        return(list(headers = list("x-total-entries" = as.character(total))))
      }
      page <- as.integer(sub(".*&page=", "", query))
      pages <<- c(pages, page)
      ids <- seq_len(total)
      ids <- ids[ceiling(ids / 200) == page]
      paste(c("id,name", sprintf("%s,bird", ids)), collapse = "\n")
    },
    content = function(x, ...) x
  )

  small <- get_inat_obs_user("example", maxresults = 500)
  expect_equal(small$id, 1:3)
  expect_equal(pages, 1L)

  total <- 1200L
  pages <- integer()
  limited <- get_inat_obs_user("example", maxresults = 201)
  expect_equal(limited$id, 1:201)
  expect_equal(pages, 1:2)

  expect_equal(nrow(get_inat_obs_user("example", maxresults = 0)), 0)
  total <- 0L
  expect_error(get_inat_obs_user("example"), "zero results")
  total <- NULL
  expect_error(get_inat_obs_user("example"), "observation count")
})
