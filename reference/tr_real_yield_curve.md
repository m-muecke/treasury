# Daily treasury par real yield curve rates

The par real curve, which relates the par real yield on a Treasury
Inflation Protected Security (TIPS) to its time to maturity, is based on
the closing market bid prices on the most recently auctioned TIPS in the
over-the-counter market. The par real yields are derived from input
market prices, which are indicative quotations obtained by the Federal
Reserve Bank of New York at approximately 3:30 PM each business day.
Treasury began publishing this series on January 2, 2004. At that time
Treasury released 1 year of historical data.

## Usage

``` r
tr_real_yield_curve(date = NULL)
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

## See also

Other interest rate:
[`tr_bill_rate()`](https://m-muecke.github.io/treasury/reference/tr_bill_rate.md),
[`tr_long_term_rate()`](https://m-muecke.github.io/treasury/reference/tr_long_term_rate.md),
[`tr_real_long_term()`](https://m-muecke.github.io/treasury/reference/tr_real_long_term.md),
[`tr_yield_curve()`](https://m-muecke.github.io/treasury/reference/tr_yield_curve.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# get data for a single month
tr_real_yield_curve("202201")
# or for the entire year
tr_real_yield_curve(2022)
} # }
```
