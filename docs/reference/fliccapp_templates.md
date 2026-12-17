# Copy the length-frequency template and example file

Writes the csv files that the app reads to a folder. The same files can
be downloaded in the app's Setup step.

## Usage

``` r
fliccapp_templates(dir = ".", overwrite = FALSE)
```

## Arguments

- dir:

  Folder to write to (created).

- overwrite:

  Replace existing files.

## Value

The paths of the files written, invisibly.

## Details

- `FLicc_lfd_template.csv`: blank template, one row per length bin, year
  and gear, with the columns `len` (lower edge of the length bin, cm),
  `year`, `gear` and `count` (number of fish measured).

- `FLicc_lfd_example_alfonsino.csv`: splendid alfonsino, from the
  `alfonsino` dataset in FLicc (the app's example data).

The app's reader,
[`FLicc::lfd_flicc()`](https://rdrr.io/pkg/FLicc/man/lfd_flicc.html),
also accepts other layouts (for example, FLOSS exports, wide tables and
`.rds` files holding `FLQuants`).

## Examples

``` r
fliccapp_templates(tempdir())
```
