treasury_user_agent = function() {
  sprintf("treasury/%s", utils::packageVersion("treasury"))
}

treasury = function(data, date, parse, clean = identity) {
  resps = tr_make_request(data, date)
  dt = tr_process_response(resps, parse)
  if (is.null(dt)) {
    return()
  }
  dt = clean(dt)
  dt[, updated_at := tr_updated(resps)]
  dt[]
}

tr_updated = function(resps) {
  xml_updated(resp_body_xml(resps[[1L]]))
}

tr_make_request = function(data, date) {
  if (!is.null(date)) {
    date = as.character(date)
    if (length(date) != 1L || !grepl("^\\d{4}(\\d{2})?$", date)) {
      stop("`date` must be a single value in format yyyy or yyyymm", call. = FALSE)
    }
    if (nchar(date) == 6L) {
      month = as.integer(substr(date, 5L, 6L))
      if (month < 1L || month > 12L) {
        stop("`date` must have a month between 01 and 12", call. = FALSE)
      }
    }
  } else {
    date = "all"
  }

  monthly = nchar(date) == 6L
  req = request(
    "https://home.treasury.gov/resource-center/data-chart-center/interest-rates/pages/xml" # nolint
  ) |>
    req_user_agent(treasury_user_agent()) |>
    req_url_query(
      data = data,
      field_tdr_date_value = if (!monthly) date,
      field_tdr_date_value_month = if (monthly) date
    ) |>
    req_retry(max_tries = 3L, retry_on_failure = TRUE) |>
    req_tr_cache()

  if (date == "all") {
    req_perform_iterative(
      req,
      iterate_with_offset("page", start = 0L, resp_complete = is_complete),
      max_reqs = Inf
    )
  } else {
    list(req_perform(req))
  }
}

tr_process_response = function(resps, fn) {
  dt = rbindlist(lapply(resps, tr_parse_response, fn))
  if (nrow(dt) == 0L) NULL else dt
}

tr_entries = function(resp) {
  resp |>
    resp_body_xml() |>
    xml2::xml_find_all(".//m:properties")
}

is_complete = function(resp) {
  length(tr_entries(resp)) == 0L
}

tr_parse_response = function(resp, fn) {
  entries = tr_entries(resp)
  if (length(entries) == 0L) {
    return()
  }
  rbindlist(lapply(entries, fn))
}
