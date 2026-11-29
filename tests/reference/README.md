# Numerical benchmarks

The reference edition is the [March 18, 2020 author manuscript](../../ms/horse_race.pdf). These fixtures were transcribed from its printed tables separately from the analysis of the Stata files. The rebuild never reads the benchmark cells to estimate a coefficient or construct an outcome.

| Fixture | Printed quantities |
|---|---|
| `headlines.csv` | Table 1 means and counts, Tables 2, 4 and A3 coefficients, standard errors, significance stars, adjusted R-squared, and model sample sizes. Each repeated fit statistic is recorded once per model. |
| `daily.csv` | Table 3 by year, outlet, slant measure, and predictor. The comparison checks coefficients and sample sizes. Bootstrap standard errors and stars are retained as printed references. |
| `published_a2.csv` | The 18 printed headlines, source outlets, available scores, and most-viewed indicators. |
| `published_a4.csv` | The survey interactions, standard errors, stars, adjusted R-squared, and sample sizes. |
| `published_a5.csv` | The printed category shares and denominators, including the three discrepancies described in the audit. |
| `inputs.csv` | Content digests of the twelve Stata files in Git commit `5eb1bed`. |

Floating-point comparisons allow half a unit in the last printed decimal. The count checks require the printed integer.
