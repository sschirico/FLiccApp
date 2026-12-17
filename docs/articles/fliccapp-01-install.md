# Install and start the app

## Install

Install from the R-universe, which has ready-made binaries for Windows,
macOS and Linux (no Rtools, Xcode or compiler needed). All three
repositories are needed: FLiccApp and FLicc come from the first, the FLR
packages (FLCore, ggplotFL) from the second, everything else (shiny,
shinydashboard, TMB, …) from CRAN.

``` r

repos <- c(hw   = "https://henning-winker.r-universe.dev",
           flr  = "https://flr.r-universe.dev",
           CRAN = "https://cloud.r-project.org")
install.packages("FLiccApp", repos = repos)
```

To avoid typing the repositories every time, put the
`options(repos = ...)` line in your `.Rprofile`
([`usethis::edit_r_profile()`](https://usethis.r-lib.org/reference/edit.html)):

``` r

options(repos = c(hw   = "https://henning-winker.r-universe.dev",
                  flr  = "https://flr.r-universe.dev",
                  CRAN = "https://cloud.r-project.org"))
```

### Development version

The newest code from GitHub is installed from source:

``` r

install.packages(c("FLCore", "ggplotFL"), repos = "https://flr.r-universe.dev")
remotes::install_github("sschirico/FLiccApp")   # also installs FLicc
```

FLicc fits its models with TMB, which compiles C++ code when FLicc is
installed from source. On Windows this needs Rtools (the version that
matches your R, <https://cran.r-project.org/bin/windows/Rtools/>); on
macOS the Xcode command-line tools (`xcode-select --install`).
`pkgbuild::has_build_tools(debug = TRUE)` checks the toolchain.

## Start

``` r

library(FLiccApp)
run_app()
```

The app opens on **Start here**: what FLicc does, links to the user
guides, and the FLicc workflow.
[`run_app()`](https://sschirico.github.io/FLiccApp/reference/run_app.md)
passes its arguments to
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html), for
example `run_app(launch.browser = TRUE)` to open the app in the web
browser instead of the RStudio viewer.

## Templates

The app reads one csv file of length frequencies (one row per length
bin, year and gear: `len`, `year`, `gear`, `count`).
[`fliccapp_templates()`](https://sschirico.github.io/FLiccApp/reference/fliccapp_templates.md)
copies a blank template and the alfonsino example to a folder; both can
also be downloaded in the app’s Setup step.

``` r

fliccapp_templates("my_assessment")
```

The app’s reader,
[`FLicc::lfd_flicc()`](https://rdrr.io/pkg/FLicc/man/lfd_flicc.html),
also takes FLOSS exports, wide tables and `.rds` files holding
`FLQuants`, and says what it converted.

## Update

When a new version of FLicc or of the app is released, update and
restart R:

``` r

update.packages(ask = FALSE, repos = repos)
```

## Troubleshooting

| Message | Cause and fix |
|----|----|
| `could not find function "app_body"` | the app’s files were run line by line, so the files in `inst/app/R` were not loaded. Start the app with [`run_app()`](https://sschirico.github.io/FLiccApp/reference/run_app.md). |
| `there is no package called 'FLCore'` or `package 'FLiccApp' is not available` | include all three repositories in `repos` (see Install). |
| `This needs a newer FLicc package ...` | update the packages (see Update). |
| Installation asks to compile from source | answer **No** to install the ready-made binary. |
| Plots do not appear (Linux) | `ragg` or the cairo libraries do not load; [`run_app()`](https://sschirico.github.io/FLiccApp/reference/run_app.md) falls back to the base png device and says how to repair it. |
