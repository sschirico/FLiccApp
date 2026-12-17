# User guide: the app's alfonsino run in a script

Each step of the app calls an FLicc function. This guide runs the app’s
example (splendid alfonsino, *Use example data* in Setup) with all other
settings at the app’s defaults, and repeats it step by step in a script
with the same calls. The results are those the app shows for Run 1. The
[FLicc user
guide](https://henning-winker.github.io/FLicc/FLicc_user_guide.html)
describes each function and its options in full.

``` r

library(FLCore)
library(FLicc)
library(FLiccApp)
```

## 1. Setup

### Data

The example is the `alfonsino` dataset in FLicc: length compositions of
a trawl and a gillnet fishery, 2013 to 2024. The app reads uploaded
files with
[`lfd_flicc()`](https://rdrr.io/pkg/FLicc/man/lfd_flicc.html); here we
read the example file that
[`fliccapp_templates()`](https://sschirico.github.io/FLiccApp/reference/fliccapp_templates.md)
copies (the same file the app offers in Setup).

``` r

f <- fliccapp_templates(tempdir(), overwrite = TRUE)
head(read.csv(f[grepl("alfonsino", f)]))
#>   len year  gear count
#> 1   5 2013 Trawl     0
#> 2   6 2013 Trawl     0
#> 3   7 2013 Trawl     0
#> 4   8 2013 Trawl     0
#> 5   9 2013 Trawl     0
#> 6  10 2013 Trawl     0
lfd <- lfd_flicc(f[grepl("alfonsino", f)], verbose = FALSE)
names(lfd)
#> [1] "Trawl"   "Gillnet"
```

### Life history

The values the app fills in for the example: L∞, k, M, L50 and the
length–weight parameters a and b (lengths in cm, weight in kg).
[`stocklen()`](https://rdrr.io/pkg/FLicc/man/stocklen.html) builds the
length-structured stock, with constant natural mortality (the app’s
default M model).

``` r

lh <- FLPar(linf = 55.7, k = 0.08, M = 0.162, L50 = 31.1859,
            a = 4.721956e-06, b = 3.146168)
stk <- stocklen(lfd, lh, m_model = "constant")
```

### Fishery and model options

Both gears start with S-shaped (logistic) selectivity. The trawl takes
95% of the catch (by weight) and the gillnet 5%. The model options are
the app’s defaults: growth-type groups, CVL = 0.1, the
Dirichlet-multinomial observation model with saturating weighting, and a
random walk in F with σF = 0.3.

``` r

sel <- c("logistic", "logistic")
shares <- c(0.95, 0.05)
settings <- list(CVL = 0.1, pop_model = "gtg", obs_model = "dm", dm_theta = "saturating",
                 sigmaF = 0.3, catch_units = "weight")
```

## 2. Explore data

``` r

plot_lfd(lfd, type = "relmax")
```

![](fliccapp-02-user-guide_files/figure-html/explore-1.png)

``` r

plot_lfdn(lfd)
```

![](fliccapp-02-user-guide_files/figure-html/explore-2.png)

## Run model

``` r

fit <- fiticc(lfd, stk, sel_fun = sel, catch_by_gear = shares,
              settings = settings, n_restart = 5, verbose = FALSE)
flicc_convergence(fit)
#>                              check              value passed
#> 2           Gradient is acceptable          5.986e-06   TRUE
#> 3     Hessian is positive definite               TRUE   TRUE
#> 4        Standard errors available 30 / 30 parameters   TRUE
#> 5 Hessian eigenvalues are positive              12.09   TRUE
#> 6   Newton decrement is negligible            2.4e-14   TRUE
#> 7                          Overall                 ok   TRUE
#>                                                                                        interpretation
#> 2                                                             The fit is close to a stationary point.
#> 3                                                                The model curvature is well behaved.
#> 4                                                  Uncertainty could be estimated for all parameters.
#> 5                                             No flat or negative curvature directions were detected.
#> 6 Expected further gain in log-likelihood (0.5 g'H^-1 g) is below 0.001; NA without Newton polishing.
#> 7              ok: converged; warning: usable, but check the gradient or decrement; fail: do not use.
```

## 3. Model results

SPR by year with its 95% interval, the 40% target and the 20% and 10%
limits:

``` r

plot_spr(fit, ci = TRUE, reflines = TRUE, ref_levels = c(0.4, 0.2, 0.1))
```

![](fliccapp-02-user-guide_files/figure-html/spr-1.png)

Fits to the length compositions in the last four years, and the fitted
selectivity:

``` r

plot_len(fit, year = 2021:2024, by_gear = TRUE)
```

![](fliccapp-02-user-guide_files/figure-html/fits-1.png)

``` r

plot_sel(fit)
```

![](fliccapp-02-user-guide_files/figure-html/sel-1.png)

One-step-ahead residuals:

``` r

res <- resid_flicc(fit, type = "osa")
plot_resid_bubble(res, fit = fit)
```

![](fliccapp-02-user-guide_files/figure-html/resid-1.png)

## 7. Management

Current F and SPR, and the F that gives SPR = 40% (F\*), with steepness
0.7 (the app’s default; SPR and F/F\* do not depend on steepness).

``` r

fcur <- as.numeric(fcur_flicc(fit))[1]
fstar <- as.numeric(fspr_flicc(fit, spr = 40, input = "F"))[1]
c(Fcur = fcur, SPR = as.numeric(sprcur_flicc(fit))[1], Fstar = fstar, `Fcur/F*` = fcur / fstar)
#>       Fcur        SPR      Fstar    Fcur/F* 
#> 0.19866271 0.15027195 0.08039282 2.47114991
eq <- eqstklen(fit, s = 0.7, spr.tgt = 40)
plot_eqcurves(eq, reflines = c(0.4, 0.2, 0.1), s = 0.7)
```

![](fliccapp-02-user-guide_files/figure-html/management-1.png)

## 8. Indicators

Length-based indicators of the SPR target alongside the model (threshold
0.75, the app’s default):

``` r

plot_LBIspr(fit, spr = 40, thresh = 0.75)
```

![](fliccapp-02-user-guide_files/figure-html/indicators-1.png)
