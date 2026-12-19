#' Daily treasury par yield curve rates
#'
#' @description
#' This par yield curve, which relates the par yield on a security to its time to
#' maturity, is based on the closing market bid prices on the most recently auctioned
#' Treasury securities in the over-the-counter market. The par yields are derived from
#' input market prices, which are indicative quotations obtained by the Federal Reserve
#' Bank of New York at approximately 3:30 PM each business day.
#'
#' @param date (`character(1)` | `numeric(1)` | `NULL`)\cr
#'   Date in format yyyy or yyyymm. If `NULL`, all data is returned. Default `NULL`.
#' @returns
#' A [data.table::data.table()] containing the rates. The `updated_at` column gives the feed's
#' last update time as a `POSIXct` (UTC). If no data has been published for `date`, Treasury
#' responds with HTTP 404 and an error is raised. `NULL` is returned when the feed has no entries.
#' @source <https://home.treasury.gov/treasury-daily-interest-rate-xml-feed>
#' @family interest rate
#' @export
#' @examples
#' \dontrun{
#' # get data for a single month
#' tr_yield_curve("202201")
#' # or for the entire year
#' tr_yield_curve(2022)
#' }
tr_yield_curve = function(date = NULL) {
  treasury("daily_treasury_yield_curve", date, parse_yield_curve, clean_yield_curve)
}

parse_yield_curve = function(x) {
  values = xml2::xml_find_all(x, "./*[starts-with(name(), 'd:BC_')]")
  data.table(
    date = xml_date(x, ".//d:NEW_DATE"),
    maturity = xml2::xml_name(values),
    rate = xml2::xml_double(values)
  )
}

clean_yield_curve = function(dt) {
  clean_maturity(dt[maturity != "BC_30YEARDISPLAY"], "bc_")
}

#' Daily treasury bill rates
#'
#' @description
#' These rates are the daily secondary market quotations on the most recently auctioned Treasury
#' Bills for each maturity tranche for which Treasury currently issues new bills. The tranches
#' offered change over time, so the maturities returned depend on the requested `date`.
#'
#' @details
#' Market quotations are obtained at approximately 3:30 PM each business
#' day by the Federal Reserve Bank of New York. The Bank Discount rate is the
#' rate at which a bill is quoted in the secondary market and is based on the
#' par value, amount of the discount and a 360-day year. The Coupon Equivalent,
#' also called the Bond Equivalent, or the Investment Yield, is the bill's
#' yield based on the purchase price, discount, and a 365- or 366-day year. The
#' Coupon Equivalent can be used to compare the yield on a discount bill to the
#' yield on a nominal coupon security that pays semiannual interest with the
#' same maturity date.
#'
#' The `maturity_date` and `cusip` columns give the maturity date and CUSIP of the specific
#' bill quoted for each maturity tranche.
#'
#' @section Deprecated functions:
#' [tr_bill_rates()] has been deprecated and will be removed in a future version. Please use
#' [tr_bill_rate()] instead.
#'
#' @inherit tr_yield_curve
#' @family interest rate
#' @export
#' @examples
#' \dontrun{
#' # get data for a single month
#' tr_bill_rate("202201")
#' # or for the entire year
#' tr_bill_rate(2022)
#' }
tr_bill_rate = function(date = NULL) {
  treasury("daily_treasury_bill_rates", date, parse_bill_rate, clean_bill_rate)
}

#' @rdname tr_bill_rate
#' @export
tr_bill_rates = function(date = NULL) {
  .Deprecated("tr_bill_rate")
  tr_bill_rate(date)
}

parse_bill_rate = function(x) {
  values = xml2::xml_find_all(x, "./*[starts-with(name(), 'd:ROUND_B1_')]")
  mats = xml2::xml_find_all(x, "./*[starts-with(name(), 'd:MATURITY_DATE_')]")
  cusips = xml2::xml_find_all(x, "./*[starts-with(name(), 'd:CUSIP_')]")
  tranche = bill_tranche(xml2::xml_name(values))
  i = match(tranche, bill_tranche(xml2::xml_name(mats)))
  j = match(tranche, bill_tranche(xml2::xml_name(cusips)))
  data.table(
    date = xml_date(x, ".//d:INDEX_DATE"),
    type = xml2::xml_name(values),
    value = xml2::xml_double(values),
    maturity_date = as.Date(xml2::xml_text(mats))[i],
    cusip = xml2::xml_text(cusips)[j]
  )
}

bill_tranche = function(nm) {
  sub(".*_(\\d+WK).*", "\\1", nm)
}

clean_bill_rate = function(dt) {
  dt[, type := gsub("round_b1_", "", tolower(type), fixed = TRUE)]
  dt[, type := sub("_2$", "", type)]
  dt[, c("type", "maturity") := tstrsplit(type, "_", fixed = TRUE, keep = 1:2)]
  dt[, maturity := gsub("wk", " weeks", maturity, fixed = TRUE)]
  setcolorder(dt, c("date", "type", "maturity", "maturity_date", "cusip", "value"))
}

#' Daily treasury long-term rates
#'
#' @description
#' Treasury ceased publication of the 30-year constant maturity series on
#' February 18, 2002 and resumed that series on February 9, 2006.
#' To estimate a 30-year rate during that time frame, this series includes the
#' Treasury 20-year Constant Maturity rate and an "adjustment factor", which may be
#' added to the 20-year rate to estimate a 30-year rate during the period of time in
#' which Treasury did not issue the 30-year bonds. The adjustment factor is returned in the
#' `extrapolation_factor` column and is `NA` outside of that period.
#'
#' @inherit tr_yield_curve
#' @family interest rate
#' @export
#' @examples
#' \dontrun{
#' # get data for a single month
#' tr_long_term_rate("202212")
#' # or for the entire year
#' tr_long_term_rate(2022)
#' }
tr_long_term_rate = function(date = NULL) {
  treasury("daily_treasury_long_term_rate", date, parse_long_term_rate, clean_long_term_rate)
}

parse_long_term_rate = function(x) {
  rate_type = x |>
    xml2::xml_find_all(".//d:RATE_TYPE") |>
    xml2::xml_text()
  rate = x |>
    xml2::xml_find_all(".//d:RATE") |>
    xml2::xml_double()
  fctr = x |>
    xml2::xml_find_first(".//d:EXTRAPOLATION_FACTOR") |>
    xml2::xml_text()
  fctr[fctr == "N/A"] = NA
  data.table(
    date = xml_date(x, ".//d:QUOTE_DATE"),
    rate_type = rate_type,
    rate = rate,
    extrapolation_factor = as.numeric(fctr)
  )
}

clean_long_term_rate = function(dt) {
  dt[, rate_type := gsub("^bc_", "", tolower(rate_type))]
  dt[, rate_type := chartr("_", " ", rate_type)]
  dt[, rate_type := sub("(\\d+)year", "\\1 year", rate_type)][]
}

#' Daily treasury par real yield curve rates
#'
#' @description
#' The par real curve, which relates the par real yield on a Treasury Inflation
#' Protected Security (TIPS) to its time to maturity, is based on the closing market
#' bid prices on the most recently auctioned TIPS in the over-the-counter market.
#' The par real yields are derived from input market prices, which are indicative
#' quotations obtained by the Federal Reserve Bank of New York at approximately 3:30 PM
#' each business day. Treasury began publishing this series on January 2, 2004.
#' At that time Treasury released 1 year of historical data.
#'
#' @inherit tr_yield_curve
#' @family interest rate
#' @export
#' @examples
#' \dontrun{
#' # get data for a single month
#' tr_real_yield_curve("202201")
#' # or for the entire year
#' tr_real_yield_curve(2022)
#' }
tr_real_yield_curve = function(date = NULL) {
  treasury(
    "daily_treasury_real_yield_curve",
    date,
    parse_real_yield_curve,
    clean_real_yield_curve
  )
}

parse_real_yield_curve = function(x) {
  values = xml2::xml_find_all(x, "./*[starts-with(name(), 'd:TC_')]")
  data.table(
    date = xml_date(x, ".//d:NEW_DATE"),
    maturity = xml2::xml_name(values),
    rate = xml2::xml_double(values)
  )
}

clean_real_yield_curve = function(dt) {
  clean_maturity(dt, "tc_")
}

#' Daily treasury real long-term rate averages
#'
#' @description
#' The Long-Term Real Rate Average is the unweighted average of bid real yields
#' on all outstanding TIPS with remaining maturities of more than 10 years and
#' is intended as a proxy for long-term real rates.
#'
#' @inherit tr_yield_curve
#' @family interest rate
#' @export
#' @examples
#' \dontrun{
#' # get data for a single month
#' tr_real_long_term("202201")
#' # or for the entire year
#' tr_real_long_term(2022)
#' }
tr_real_long_term = function(date = NULL) {
  treasury("daily_treasury_real_long_term", date, parse_real_long_term)
}

parse_real_long_term = function(x) {
  rate = x |>
    xml2::xml_find_all(".//d:RATE") |>
    xml2::xml_double()
  data.table(date = xml_date(x, ".//d:QUOTE_DATE"), rate = rate)
}

clean_maturity = function(dt, prefix) {
  dt[, maturity := gsub(prefix, "", tolower(maturity), fixed = TRUE)]
  dt[, maturity := gsub("(\\d)_(\\d)", "\\1.\\2", maturity)]
  dt[, maturity := gsub("(\\d+)(\\w+)", "\\1 \\2", maturity)][]
}
