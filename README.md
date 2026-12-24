# SkyVote Survey Results

Results of the SkyVote feature survey for [The Night Ahead](https://github.com/Jacobrl/TheNightAhead), analysed in R Markdown.

## The survey

Built in Qualtrics and shared on LinkedIn, Instagram and Discord between 23 November and 2 December 2026. 28 people completed it. It asked respondents to rank five possible features, and split the wording of one feature ("AI sky guide" or plain "sky guide") to test whether the AI label changed answers. The full write-up is in `output/report.html`.

## Layout

- `data/raw/`: the Qualtrics export. Not committed, because answers may identify people.
- `data/clean/`: the cleaned, anonymised data used by the report.
- `R/`: scripts that turn the raw export into clean data.
- `output/`: the knitted report.

## How to run

1. Install the packages, in R:

   ```r
   install.packages(c("rmarkdown", "qualtRics", "janitor", "here", "tidyverse",
                      "scales", "knitr", "kableExtra"))
   ```

2. Optional, and only if you have the raw export: put it in `data/raw/` as `skyvote_december_feature_2026-12-24.csv`, then rebuild the clean data from the project root:

   ```sh
   Rscript R/clean_survey.R
   ```

   The clean data is already committed, so you can skip this step.

3. Knit the report. Open `report.Rmd` in RStudio and click **Knit**, or run:

   ```sh
   Rscript -e 'rmarkdown::render("report.Rmd", output_dir = "output")'
   ```

   The report is written to `output/report.html`.

## How AI was used

Jacob designed and ran the survey and made the product decisions. Claude Code (Anthropic's Claude Opus 5.5) was used as a coding and writing assistant: it wrote the cleaning script and the analysis code, recommended the statistical tests, grouped the free-text answers into themes and drafted parts of the report. Jacob directed the analysis, then reviewed and edited the code and text.
