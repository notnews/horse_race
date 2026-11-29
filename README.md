# The supply of media slant across outlets and demand for slant within outlets

Marcel Garz, Gaurav Sood, Daniel F. Stone, and Justin Wallace. *European Journal of Political Economy* 63 (2020), 101877.

[Journal article](https://doi.org/10.1016/j.ejpoleco.2020.101877) · [Manuscript and appendix](ms/horse_race.pdf) · [Data guide](data/README.md) · [Replication audit](docs/audit.md)

In the 2012 and 2016 presidential campaigns, Fox’s headlines about the presidential race were more favorable to the Republican candidate, on average, than those in the New York Times. Within Fox, the relationship between favorability and popularity changed direction. More Republican-favorable headlines were more likely to make its most-viewed list in 2012 and less likely to make it in 2016.

## Headlines and readership

The study followed six news outlets from late July through Election Day in each campaign. Coders read headlines about the candidates’ chances of winning and rated whose chances each headline favored. Scores run from −1 for good news for the Democrat to +1 for good news for the Republican. The paper uses three scoring rules because coders sometimes disagreed about whether a headline was relevant or what it meant.

Among stories first reported on the same day, Fox averaged 0.34 points above Yahoo in 2012, and the New York Times averaged 0.31 points below Yahoo. In 2016 the reference outlet was Google News. Fox averaged 0.24 points above Google and the Times averaged 0.36 points below it. The Wall Street Journal also fell below Google despite its right-leaning readership. [Table 2](tabs/table_2.csv)

![Differences in headline favorability by outlet in the 2012 and 2016 campaigns](figs/headline_slant.png)

Each dot shows an outlet’s average difference from that year’s reference outlet on the first slant measure. Positive values mean more Republican-favorable headlines. Bars show 95% confidence intervals that allow stories first reported on the same day to have correlated scores.

At Fox, a one-point shift in a headline’s score toward the Republican candidate was associated with a 17 percentage point increase in its chance of making the most-viewed list in 2012 and a 13 point decrease in 2016. The 2012 estimate falls to 3 points when a smooth time trend replaces the separate adjustments for each day a story was available. The lists show which stories ranked highly. They do not reveal who clicked or how many clicks a story received. [Table 4](tabs/table_4.csv) · [Table A3](tabs/table_a3.csv)

Three Mechanical Turk surveys measured individual choices after debates in 2016. Participants picked one of four articles to read. After the first debate, when the Fox headline favored Clinton, 40 of 121 Democrats chose it. After the vice-presidential debate, when the Fox headline favored Pence, 5 of 114 did. Independents chose Fox 4 of 44 and 4 of 42 times, respectively. These counts describe respondents who passed the reading check. [Survey counts](tabs/figure_a4.csv) · [Survey models](tabs/table_a4.csv)

## How often outlets covered the race

Table 3 asks whether an outlet ran more horse-race stories on days when other outlets’ headlines favored one candidate. All 48 published coefficients reproduce. For the Washington Post in 2016, the original code compares the Post’s daily story count with headlines at seven other outlets. Five are in the paper’s stated 2016 sample. The other two are HuffPost and USA Today. We retain all seven peers in the main analysis because their headlines measure what other outlets were reporting that day. HuffPost accounts for 179 of the 181 additional scored story appearances.

As a robustness check, we kept the Post’s 188 scored story appearances across the same 105 days and recalculated the number and average score of other outlets’ stories using only the five named peers. On the first slant measure, a one-point shift toward Republicans at the other outlets corresponded to **25% more Post stories with seven peers** and **8% more with five**. Both estimates are imprecise. The audit also documents which Table 3 models adjust for time and corrects three party labels in the survey summary. [Original specification](tabs/table_3.csv) · [Six-outlet check](tabs/table_3_six_outlets.csv) · [Audit](docs/audit.md)

## Reproduce the results

From the repository root, with R 4.6.0 and GNU Make installed, run

```sh
make restore check
```

This restores the locked R packages, rebuilds the tables and figures, and checks the numbers against the March 18, 2020 author manuscript. For a clean Linux run, use `make ci-docker`.

| Directory | Contents |
|---|---|
| [data/raw](data/raw) | Twelve deposited Stata files covering the elections, debate surveys, and Google Trends |
| [R](R) and [scripts](scripts) | Analysis functions and the numbered scripts that run them |
| [tabs](tabs) and [figs](figs) | Rebuilt estimates, sample counts, robustness checks, and figures |
| [tests](tests) | Checks against the printed tables and the original data files |

The original Stata scripts are in the [replication deposit](https://github.com/notnews/horse_race/tree/5eb1bed49c229cab6776c3fd862044b301cf1722).
