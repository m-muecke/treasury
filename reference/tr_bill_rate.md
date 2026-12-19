# Daily treasury bill rates

These rates are the daily secondary market quotations on the most
recently auctioned Treasury Bills for each maturity tranche for which
Treasury currently issues new bills. The tranches offered change over
time, so the maturities returned depend on the requested `date`.

## Usage

``` r
tr_bill_rate(date = NULL)

tr_bill_rates(date = NULL)
```

## Source

<https://home.treasury.gov/treasury-daily-interest-rate-xml-feed>

## Arguments

- date:

  (`character(1)` \| `numeric(1)` \| `NULL`)  
  Date in format yyyy or yyyymm. If `NULL`, all data is returned.
  Default `NULL`.

## Value

A
[`data.table::data.table()`](https://rdrr.io/pkg/data.table/man/data.table.html)
containing the rates. The `updated_at` column gives the feed's last
update time as a `POSIXct` (UTC). If no data has been published for
`date`, Treasury responds with HTTP 404 and an error is raised. `NULL`
is returned when the feed has no entries.

## Details

Market quotations are obtained at approximately 3:30 PM each business
day by the Federal Reserve Bank of New York. The Bank Discount rate is
the rate at which a bill is quoted in the secondary market and is based
on the par value, amount of the discount and a 360-day year. The Coupon
Equivalent, also called the Bond Equivalent, or the Investment Yield, is
the bill's yield based on the purchase price, discount, and a 365- or
366-day year. The Coupon Equivalent can be used to compare the yield on
a discount bill to the yield on a nominal coupon security that pays
semiannual interest with the same maturity date.

The `maturity_date` and `cusip` columns give the maturity date and CUSIP
of the specific bill quoted for each maturity tranche.

## Deprecated functions

`tr_bill_rates()` has been deprecated and will be removed in a future
version. Please use `tr_bill_rate()` instead.

## See also

Other interest rate:
[`tr_long_term_rate()`](https://m-muecke.github.io/treasury/reference/tr_long_term_rate.md),
[`tr_real_long_term()`](https://m-muecke.github.io/treasury/reference/tr_real_long_term.md),
[`tr_real_yield_curve()`](https://m-muecke.github.io/treasury/reference/tr_real_yield_curve.md),
[`tr_yield_curve()`](https://m-muecke.github.io/treasury/reference/tr_yield_curve.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# get data for a single month
tr_bill_rate("202201")
# or for the entire year
tr_bill_rate(2022)
} # }
```
