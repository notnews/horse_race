# Replication audit

The same-day comparisons of headline favorability reproduce in both elections. For the 2016 daily story counts in Table 3, the main analysis retains the paper’s code specification. In the Washington Post model, it compares the Post with all seven other outlets in the daily file. A robustness check uses only the five other outlets named in the study description. The Post contributes the same 188 scored story appearances over 105 days in both runs. Recalculating the other outlets’ story counts and average slant changes the estimate from **0.224 to 0.074** on the first slant measure. These estimates are changes in log expected daily story counts per one-point increase in the average Republican favorability of other outlets' headlines. The corresponding changes in expected counts are about 25% and 8%. The new bootstrap standard errors are 0.274 and 0.239 on the log scale, so both estimates are imprecise.

The comparison edition is the authors' March 18, 2020 manuscript. The statistical inputs are the twelve files deposited in commit `5eb1bed`. The tests compare R output to the printed tables, independently of the Stata scripts. [Manuscript and appendix](../ms/horse_race.pdf) · [Journal article](https://doi.org/10.1016/j.ejpoleco.2020.101877) · [Benchmarks](../tests/reference/README.md)

## What each comparison measures

| Exhibit | Observation and comparison | Evidence and interpretation |
|---|---|---|
| Tables 1 and 2 | A scored story. Compare outlets after adjusting for the first date on which a story appeared. | The Slant 1 models use 425 stories in 2012 and 696 in 2016. The other scores use 382 and 277 in 2012, and 501 and 381 in 2016. The coefficients describe the favorability of headlines the outlets carried. |
| Table 3 | An outlet on a calendar day. Compare its number of scored stories across days with different polling margins or different average slant at other outlets. | All 48 coefficients reproduce to three decimals. Membership of the comparison group, the treatment of neighboring dates, and the specification of time matter for interpretation. |
| Tables 4 and A3 | A story within an outlet. Compare its chance of appearing on a most-viewed list across different headline scores. | For Fox in 2016, a one-point increase in Slant 1 predicts a 13.1 percentage point decrease in list appearance. Readers, exposures, and total clicks are unobserved. |
| Figure 1 and Figures A1–A3 | Scraped appearances over time, national daily polling margins, and daily search indices. | Frequent appearances give a date more weight in the archived Figure 1. Google Trends measures search interest. Total readership cannot be recovered from it. |
| Figure A4 and Tables A4–A5 | A participant's article choice after one of three 2016 debates. Compare changes across debates and political groups. | All 24 interaction estimates and their robust standard errors reproduce. Changes in the headlines, events, and survey samples limit interpretation as a causal effect of congeniality. |

### When outlets publish

Table 3 always adjusts for the number of scored stories at other outlets, allowing that relationship to curve. The **peer-slant models** also adjust for a fourth-degree time trend. The printed table note assigns that trend to the **poll models**. The body text and the archived code agree. Applying the note literally changes the 2012 Fox polling coefficient under Slant 3 from **+0.186 to −0.192**. For 2012, the models use 103 dates for peer slant and 101 for polls. All 2016 models use 105 dates. The panel fills missing outlet-days with zero scored stories. This assumes that a missing record represents no qualifying story that day. Without collection logs, an undetected gap in scraping would look the same. A day with no scored headlines at other outlets receives the paper's stipulated peer-slant value of zero. [Coefficients under both specifications](../tabs/table_3.csv)

The 2016 story-day input supplies 179 scored HuffPost appearances and two USA Today appearances during the analysis window for Slant 1. They enter the peer-count and peer-slant controls. In the named six-outlet comparison, Fox's peer-slant coefficient moves from −0.091 to −0.233. All six-outlet estimates use the same calendar and modeling choices. [Six-outlet estimates](../tabs/table_3_six_outlets.csv)

The original scripts request bootstrap standard errors without setting a seed or saving the resamples. The rebuild draws 500 samples of dates with replacement and records the number of usable fits. As a separate check on dependence across nearby dates, we resampled consecutive seven-day blocks. For the 2016 WSJ polling coefficient of −0.335, the 95% percentile interval is [−0.653, −0.037] with single dates and [−0.852, +0.094] with blocks. The 2016 NYT peer-slant coefficient of −0.787 under Slant 2 stays negative under both procedures. Block length is a sensitivity choice. [Intervals and successful draws](../tabs/daily_block_intervals.csv)

### What made the most-viewed list

In 2012, 25 of 63 Fox Slant 1 stories made the list. The average scores were +0.37 for most-viewed stories and +0.27 for the others. In 2016, 47 of 70 made the list, with average scores of 0.00 and +0.35, respectively. These counts put the change in the fitted relationship in context. They describe relative popularity among a site's stories. The data cannot distinguish a typical Fox reader choosing a surprising story from a different reader arriving for that story. [Means and counts](../tabs/table_1.csv)

The WSJ estimate under the strictest score illustrates how little variation can support a large coefficient. In 2016, **14 of 15** WSJ stories scored −1. The remaining headline, “clinton picks up support from women swing voters,” scored −⅓ and made the list. The Table A3 slope is +0.676 (SE 0.187) without competing-headline controls. Removing that one story leaves no within-outlet variation from which to estimate a slope. [Score counts](../tabs/headline_score_counts.csv) · [Date-trend models](../tabs/table_a3.csv)

In the archived 2016 A3 script, restoring the data between the first and final three columns also restores the observation date. That date differs from the first-publication date for 62 of 790 rows. Using the first-publication date consistently reproduces all six printed columns. For all 1,289 stories, the earliest exposure day and the total number of flagged exposure days agree with the supplied first date and duration. The rebuild retains the supplied competition count, `numHR`. A simple recount of scored stories debuting at the same outlet on the same date agrees with it for only 262 of 499 stories in 2012 and 453 of 790 in 2016. The original construction of the broader count is undocumented.

### Which observations enter the figures and examples

The archived Figure 1 gives Slant 1 scores to 2,566 appearances from eight outlets. Restricting to six leaves 2,104 and changes the mean from −0.353 to −0.318. After the archive's poll join, each daily polling margin appears between two and 69 times. The mean across 2,939 appearances is −6.160 percentage points, compared with −6.142 across the 105 equally weighted polling days. The new figures expose these choices. Dots show observed daily means. Lines use a Gaussian kernel with a fixed 14-day bandwidth. The manuscript contains the original Stata local-polynomial plots and their confidence bands. The R figures use a common smoothing rule and omit bands. [Figure 1, archived inputs](../figs/figure_1_archived.pdf) · [Figure 1, six outlets and equal-day polling](../figs/figure_1_six_outlets.pdf) · [Counts and means](../tabs/figure_1_coverage.csv)

The 2012 appendix figure applies the deposited opinion-headline exclusions. Both outlet-panel figures use the six displayed outlets. The 2012 search series have 103 nonmissing dates, compared with 105 in 2016. [2012 headlines](../figs/figure_a1.pdf) · [2016 headlines](../figs/figure_a2.pdf) · [Google Trends](../figs/figure_a3.pdf)

All 18 headlines in Table A2 can be matched by outlet and text to the November 7, 2016 story-day file, including their scores, missing values, and most-viewed status. Four further stories at the six named outlets have a Slant 1 score that day. For example, “most polls show clinton narrowly leading trump on election eve” appears for Yahoo with a score of −1. All four additional stories score −1. The rebuilt extract includes all 22. The archived script named `tableA2.do` instead regressed 2012 polling results on headline slant and pointed to a private Dropbox path. [Complete extract](../tabs/table_a2.csv) · [Printed examples](../tests/reference/published_a2.csv)

### Who chose a debate story

Of 736 survey responses, 654 passed the reading check. Excluding 16 respondents who selected “Other” for party leaves 638, split 226, 216, and 196 across debates. One missing gender response reduces the regressions to 637 observations from 583 distinct workers. The 54 repeat workers each participated twice. Table A4's candidate panel includes a different respondent with a missing candidate preference in the reference group. Excluding that response gives 636 observations and changes the debate 3 Clinton-supporter interaction for choosing NYT from +0.122 to +0.140.

The Table A4 interaction for Democrats choosing Fox after debate 2 is −0.293 (SE 0.079). It measures how much more Democrats' choices changed than independents' choices between debates 1 and 2. The adjusted change **within Democrats** is −0.285. In the underlying data, Democrats chose Fox 40/121 times after debate 1 and 5/114 times after debate 2. Independents chose it 4/44 and 4/42 times. Allowing repeated answers from the same worker to be correlated gives an SE of 0.079 for the interaction. [Model contrasts and worker-clustered errors](../tabs/table_a4.csv) · [Choice counts](../tabs/figure_a4.csv)

The reading check came after the choice. In debate 3, 40 of 101 NYT choosers failed, compared with 5 of 47 Fox choosers and 5 of 102 readers of the other news. Including all reading scores moves the debate 3 Democrat–Fox interaction from −0.221 to −0.256. For NYT it moves from −0.023 to +0.064. Respondents encountered real headlines from different debates. Attribution to a headline's congeniality requires assuming that other changes in the choices or participants would have affected the political groups similarly. [Reading-check counts](../tabs/reading_check.csv) · [Survey choices](../figs/figure_a4.pdf)

Three party labels in the manuscript's Table A5 carry another category's share. The recount uses the recorded party text and the same denominator of 638. All 18 other category shares and all reported denominators reproduce.

| Recorded party | Printed share | Count | Rebuilt share |
|---|---:|---:|---:|
| Lean Democratic | .124 | 101 | .158 |
| Independent, no lean | .158 | 115 | .180 |
| Lean Republican | .180 | 79 | .124 |

[Full sample characteristics](../tabs/table_a5.csv) · [Printed values](../tests/reference/published_a5.csv)

## What the deposit can establish

The 12 data files allow independent re-estimation from the recorded scores and prepared samples. The tests cover counts, score-specific denominators, poll join cardinality, coefficients, standard errors, sample sizes, and the discrepancies documented above. The three scores are treated as observed ratings throughout. The deposit lacks individual coders' responses and the full collection, scoring, and story-linkage programs. Intercoder agreement, the scraper's recall, and uncertainty in the constructed scores therefore cannot be verified from these files.

Table A1 gives coder instructions and Table A6 lists the survey choices. Both are in the manuscript. Several prose-only analyses, including the surprise models, alternative wild-bootstrap inference by outlet, and the hand count of debate links, have no deposited results to compare against. Aggregate list membership and search activity cannot identify an individual reader's motive for choosing an article. The paper's proposed mechanisms remain interpretations of the observed patterns.
