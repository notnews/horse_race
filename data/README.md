# Data

The 12 files under `raw/` are the data deposited with the [replication package](https://github.com/notnews/horse_race/tree/5eb1bed49c229cab6776c3fd862044b301cf1722). They enter the analysis at different stages. The release contains the scraped observations with aggregate ratings and the prepared story and story-day files. It begins downstream of the original collection and individual coder assignments.

| File under `raw/` | 2012 rows | 2016 rows | Unit and use |
|---|---:|---:|---|
| `YEAR/agg_YEAR_slant.dta` | 3,753 | 4,172 | Scraped appearance. A story can occur on several pages, lists, or days. Figures 1, A1, A2. |
| `YEAR/regs_YEAR.dta` | 499 | 790 | Prepared story. Tables 1, 2, 4, A3. |
| `YEAR/daysYEAR.dta` | 671 | 1,281 | Prepared appearances used to construct outlet-day counts. Table 3 and the November 7 examples in A2. |
| `YEAR/polls.dta` | 309 | 106 | Dated national polling margins and lagged changes. One record per month and day within year. |
| `trends/googletrends.dta` | 103 observed | 105 observed | One row per relative day, with four outlet-year search series. The first two 2012 dates are missing. |

The three `survey/survey{1,2,3}results.dta` files hold 250, 236, and 250 responses. Respondents selected an article and then answered a question about it. The analysis uses the supplied worker identifier in memory to assess repeated participation. Survey outputs contain aggregate results.

## Relationship to the Extreme Recall surveys

The original *Extreme Recall* study recruited Mechanical Turk workers in 2013 to name politicians who came to mind. The 2023 project reuses that wave and adds a Lucid survey fielded in January 2024. The two recall repositories contain byte-identical copies of the original survey archive, the recoded responses, and the cleaned Stata file used in the 2023 project's first-wave analysis. [Original recall survey](https://github.com/notnews/extreme_recall/tree/52573ddeeb2cd97ff4f2fb26b822a7061f5e2184/data/turk) · [First-wave analysis](https://github.com/notnews/extreme_recall_2023/blob/bea6f89d0b2e6fcff0a79e9897926e94bdf56092/scripts/01_results_w1.R) · [Lucid survey preparation](https://github.com/notnews/extreme_recall_2023/blob/bea6f89d0b2e6fcff0a79e9897926e94bdf56092/scripts/00_survey_df_clean.R)

The 2016 debate surveys also recruited on Mechanical Turk. Their deposited analysis starts with three prepared files containing article choices and answers to a reading check. The recall studies start from different responses and score different tasks. The horse-race deposit contains no fielding script or original survey export that would establish whether the researchers reused collection software. [Original debate survey files and analysis](https://github.com/notnews/horse_race/tree/5eb1bed49c229cab6776c3fd862044b301cf1722/Survey)

The three party shares mislabeled in horse-race Table A5 can be checked directly against the party indicators used in Table A4. All 101 Democratic leaners enter the Democratic group, all 79 Republican leaners enter the Republican group, and all 115 nonleaning independents enter neither group. The original A5 script shortened the Republican-leaner label before tabulating categories. Alphabetizing those labels puts the three shares in the order printed in A5, while the manuscript lists the categories in a different order. [Printed and recounted shares](../docs/audit.md#who-chose-a-debate-story)

The recall data show a different issue for comparisons across waves. In the original recall survey, all 359 eligible respondents’ three-way party codes agree with their stated party and, where applicable, the party they felt closer to. In the later recall paper, Figure 3 uses only people who directly identified as Democrats or Republicans in the first wave. Figure 6 includes leaners with their preferred party in the Lucid wave. The two figures therefore use different definitions of a partisan. [Figure 3 code](https://github.com/notnews/extreme_recall_2023/blob/bea6f89d0b2e6fcff0a79e9897926e94bdf56092/scripts/01_results_w1.R#L515-L521) · [Lucid party coding](https://github.com/notnews/extreme_recall_2023/blob/bea6f89d0b2e6fcff0a79e9897926e94bdf56092/scripts/00_survey_df_clean.R#L92-L106) · [Figure 6 code](https://github.com/notnews/extreme_recall_2023/blob/bea6f89d0b2e6fcff0a79e9897926e94bdf56092/scripts/02_results_w2.R#L283)

## Reading the scores

Higher values favor Republican chances. Slant 1 includes headlines where at most one coder selected ambiguous or irrelevant. Slant 2 requires all coders to regard the headline as relevant. Slant 3 requires all coders to regard it as both relevant and unambiguous. Slant 1 and Slant 2 can each admit stories the other excludes. A missing score removes the observation only for that score.

The story files call these variables `Slant1`, `Slant2`, and `Slant3`. The appearance files call the corresponding fields `davgslant2`, `davgslant1b`, and `davgslant3`, respectively. A coder's score records favorability to a candidate's chances. Whether the headline is accurate is a separate question.

## Dates, lists, and coverage

`mindate` is the story's first date in Stata days since January 1, 1960. The `onDay*` columns indicate every relative day on which the story appeared. `date` records an observation date and can differ from the first date. `onYEARtop10` indicates whether the story made a most-viewed list. `numHR` is the deposited control for competition from other horse race headlines. Its construction code is absent. The regressions use the supplied value.

Both years include Fox, WSJ, Yahoo, and NYT. The paper includes USA Today and HuffPost in 2012, and Google and the Washington Post in 2016. The 2016 appearance and daily files also contain USA Today and HuffPost. The headline regressions contain only the named six outlets each year. [Outlet coverage and its effect](../docs/audit.md)
