# The supply of media slant across outlets and demand for slant within outlets

Marcel Garz, Gaurav Sood, Daniel F. Stone, and Justin Wallace. *European Journal of Political Economy* 63 (2020), 101877.

[Article](https://doi.org/10.1016/j.ejpoleco.2020.101877) · [Author manuscript and appendix](ms/horse_race.pdf) · [Replication audit](docs/audit.md) · [Data guide](data/README.md)

## Research question

When outlets describe the same presidential campaign, whose chances do their headlines favor? Within each outlet, are stories favorable to its typical readers more likely to make its most-viewed list?

The study follows six outlets per election from late July through Election Day in 2012 and 2016. Coders rated headlines on a scale from −1 (better news for the Democrat) to +1 (better news for the Republican). Three definitions of slant handle coder disagreement over relevance and ambiguity differently. A separate study asked online survey participants to choose an article after each of three debates in 2016.

## Findings

Fox headlines scored 0.340 points above Yahoo in 2012 and 0.238 above Google in 2016 after accounting for the day each story first appeared. The New York Times scored 0.312 and 0.363 points below the corresponding reference outlets. The Wall Street Journal also scored below Google in 2016, despite its right-leaning readership.

![Same-day outlet differences in headline favorability, 2012 and 2016](figs/headline_slant.png)

Dots show differences on the first slant measure. The bars are 95% confidence intervals that allow stories first appearing on the same date to have correlated errors. Positive differences indicate more Republican-favorable headlines.

Within Fox, a one-point increase in Republican favorability was associated with a **17.0 percentage point increase** in the probability of making the most-viewed list in 2012 and a **13.1 point decrease** in 2016. The 2012 estimate falls to 2.9 points when a smooth time trend replaces the indicators for every day a story was available. The lists record relative popularity. The reader's identity and the number of clicks are unknown. [Table 4](tabs/table_4.csv) · [Table A3](tabs/table_a3.csv)

The audit also found that two extra outlets enter the 2016 daily comparisons, that the Table 3 note places a time adjustment in the wrong models, and that three party shares have the wrong labels in Table A5. The audit gives the printed and reconstructed values, including the results under the six-outlet definition. [Audit](docs/audit.md)

## Reproduce

From the repository root with R 4.6.0 and GNU Make, run

```sh
make restore check
```

For a clean Linux run, use `make ci-docker`. The container restores the locked R packages, rebuilds the exhibits in a temporary directory, and runs the same numerical checks. The local run writes to `tabs/` and `figs/`. The packaged manuscript is the March 18, 2020 author PDF used for numerical comparison.

| Path | Contents |
|---|---|
| [data/raw](data/raw) | Twelve deposited Stata files, organized by election, survey, and Google Trends |
| [R](R) | Functions for preparing data, estimating models, and drawing figures |
| [scripts](scripts) | Numbered stages for estimation and figures |
| [tabs](tabs) | Rebuilt estimates, denominators, uncertainty, example headlines, and sensitivity checks |
| [figs](figs) | Reconstructed figures and the headline comparison above |
| [tests](tests) | Numerical checks against independently transcribed manuscript cells |

The original Stata code is available in [the Git history](https://github.com/notnews/horse_race/tree/5eb1bed49c229cab6776c3fd862044b301cf1722).
