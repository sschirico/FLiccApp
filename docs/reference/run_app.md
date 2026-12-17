# Start the FLicc app

Opens the FLicc Shiny app. It starts on **Start here**, which describes
FLicc, links to the user guides and shows the FLicc workflow. The steps
in the left panel then take you from loading length compositions and
life history, through running and checking the model, to stock status
and length-based indicators. The app calls the FLicc functions, so
everything done in the app can be repeated in a script (see
[`vignette("fliccapp-02-user-guide")`](https://sschirico.github.io/FLiccApp/articles/fliccapp-02-user-guide.md)).

## Usage

``` r
run_app(...)
```

## Arguments

- ...:

  passed to
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html), e.g.
  `launch.browser = TRUE` or `port = 3838`.

## Value

called for its side effect (runs the app).

## Examples

``` r
if (interactive()) run_app()
```
