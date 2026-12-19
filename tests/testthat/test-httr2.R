test_that("treasury returns the parsed entries with the feed's update time", {
  httr2::local_mocked_responses(list(mock_feed(c("2022-01-03", "2022-01-04"))))
  expect_identical(
    tr_yield_curve("202201"),
    data.table(
      date = as.Date(c("2022-01-03", "2022-01-04")),
      maturity = "1 month",
      rate = 0.04,
      updated_at = as.POSIXct("2026-11-24 09:00:00", tz = "UTC")
    )
  )
})

test_that("treasury queries by year, by month, or everything", {
  seen = new.env()
  httr2::local_mocked_responses(function(req) {
    seen$urls = c(seen$urls, req$url)
    mock_feed()
  })
  expect_null(tr_yield_curve(2022L))
  expect_null(tr_yield_curve("202201"))
  expect_null(tr_yield_curve())
  expect_identical(
    lapply(seen$urls, \(url) httr2::url_parse(url)$query),
    list(
      list(data = "daily_treasury_yield_curve", field_tdr_date_value = "2022"),
      list(data = "daily_treasury_yield_curve", field_tdr_date_value_month = "202201"),
      list(data = "daily_treasury_yield_curve", field_tdr_date_value = "all")
    )
  )
})

test_that("treasury follows pages until one is empty", {
  httr2::local_mocked_responses(list(
    mock_feed("2022-01-03"),
    mock_feed("2022-01-04"),
    mock_feed()
  ))
  expect_identical(tr_yield_curve()$date, as.Date(c("2022-01-03", "2022-01-04")))
})

test_that("treasury surfaces HTTP errors", {
  httr2::local_mocked_responses(list(httr2::response(404L)))
  expect_error(tr_yield_curve("202201"), class = "httr2_http_404")
})

test_that("tr_process_response combines paginated responses without losing over-allocation", {
  resps = list(mock_feed("2022-02-01"), mock_feed("2022-02-02"))
  dt = tr_process_response(resps, parse_yield_curve)
  expect_identical(dt$date, as.Date(c("2022-02-01", "2022-02-02")))
  expect_no_warning(dt[, updated_at := NA])
})
