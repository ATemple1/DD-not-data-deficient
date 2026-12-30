# When Data Deficient Does Not Mean Data Deficient

**Andrew J. Temple**

Code and data for Temple (2027) When Data Deficient Does Not Mean Data Deficient. *Conservation Letters*. https://doi.org/10.1111/con4.70113

## Overview

This repository compares the number of peer-reviewed publications on each DD species with the distribution of publications across data-sufficient species (Least Concern to Extinct), and identifies the DD species that have been studied more than most data-sufficient species. The comparison is descriptive: each DD species is placed at its percentile in the data-sufficient distribution.

The analysis:

1. **Comparison of DD and data-sufficient species:** percentiles of publications per species, and the DD species above the 75th, 95th and 99th percentiles for data-sufficient species (`01_dd_species_comparison.R`)

## Repository structure

```
DD-not-data-deficient/
├── README.md
├── LICENSE
├── .gitignore
├── session_info.txt                  # Computing environment (from 99_session_info.R)
├── data/                             # Processed, analysis-ready data
│   ├── species_papers_final.csv      # Publications and Red List category, all species
│   ├── scopus_results_final.csv      # Publications per DD species, accepted names only
│   └── DD_species.csv                # DD species list (input to the Scopus search)
├── analysis/                         # Run in numbered order from the repository root
│   ├── 00_scopus_extraction.R        # Optional: Scopus publication counts for DD species
│   ├── 01_dd_species_comparison.R
│   └── 99_session_info.R
└── output/                           # Generated figures and tables (not tracked)
    └── .gitkeep
```

## 1. System requirements

### Software

- R (≥ 4.3.0); RStudio optional
- R packages (versions used to produce the reported results): `cowplot` (1.1.3), `ggrepel` (0.9.6), `grid` (4.3.0), `rphylopic` (1.5.0), `rscopus` (0.9.0), `tidyverse` (2.0.0)
- Full environment: [`session_info.txt`](session_info.txt)
- Internet access when running `01_dd_species_comparison.R`, which downloads PhyloPic silhouettes with `rphylopic`

### Tested on

- macOS 15.8.3 (x86_64), R 4.3.0

### Hardware

No non-standard hardware is required.

## 2. Installation guide

1. Install [R](https://cran.r-project.org/) and, optionally, [RStudio](https://posit.co/download/rstudio-desktop/).
2. Install the required packages:

```r
install.packages(c("tidyverse", "ggrepel", "rphylopic", "cowplot", "rscopus"))
```

Typical install time: a few minutes.

## 3. Demo and reproduction

The analysis runs on the data provided in `data/`; no separate demo dataset is needed.

From the repository root, run the scripts in order, each in a fresh R session:

`00_scopus_extraction.R` is optional: it needs a Scopus API key, and its published output is already in `data/` (see Instructions for use).

Alternatively, open the scripts in RStudio with the working directory set to the repository root (Session > Set Working Directory > Choose Directory) and source them in order. No paths or keys need to be edited in these scripts.

### Expected output

| Script | Output (in `output/`) | Manuscript item | Description |
|---|---|---|---|
| `00_scopus_extraction.R` (optional) | `scopus_results_final.csv`, `DD_search_strings.csv`, `scopus_results_checkpoint.csv` | — | New Scopus counts per DD species, search strings and saved progress |
| `01_dd_species_comparison.R` | `DD_Paper_Distribution.png` | Fig. 1 | Proportion of DD and data-sufficient species with at least x publications, with the DD species above the 95th percentile labelled |
| `01_dd_species_comparison.R` | — (console output) | Main text | Percentiles of publications per species |
| `99_session_info.R` | `session_info.txt` (repository root) | — | Computing environment |

Under `Rscript`, plots drawn to screen are written to `Rplots.pdf`.

The analysis takes under a few minutes. Label positions in the figure are set by a repulsion algorithm and may differ slightly from the published version. Silhouettes are looked up live on [PhyloPic](https://www.phylopic.org/) by taxon name and position in the search results, so the images can change if PhyloPic is updated.

## 4. Instructions for use

To apply the analysis to other species, replace `data/species_papers_final.csv` and `data/scopus_results_final.csv` with files that have the same columns (see Data dictionary). In `01_dd_species_comparison.R`, the percentile labels, axis limits, silhouettes and common names are written for these data and must be changed by hand.

To repeat the Scopus search, open `analysis/00_scopus_extraction.R`, replace the placeholder below, and run it from the repository root.

| Placeholder | Replace with |
|---|---|
| `YOUR_SCOPUS_API_KEY` | Your own key from the [Elsevier Developer Portal](https://dev.elsevier.com/). Do not commit it. |

The script saves its progress and resumes where it stopped. New counts are written to `output/scopus_results_final.csv`; copy that file into `data/` to use them in the analysis. Scopus is updated continuously, so new counts will differ from the published ones.

Scopus has a limit on the number of api calls that can be made at any one time. 

## Data dictionary

All files are comma-separated, UTF-8, with a single header row.

### `data/species_papers_final.csv`

Read by `01_dd_species_comparison.R`.

| Variable | Description | Type / unit |
|---|---|---|
| `sci_name` | Accepted scientific name (IUCN) | Categorical (64,707 unique) |
| `status` | IUCN Red List category: `LC`, `NT`, `VU`, `EN`, `CR`, `EW`, `EX` or `DD`. `DD` is Data Deficient; all others are treated as data-sufficient | Categorical (8 levels) |
| `papers` | Scopus-indexed publications referring to the species, by accepted name or synonyms | Numeric, count (0–59,019) |

**Missing data:** none.

### `data/scopus_results_final.csv`

Read by `01_dd_species_comparison.R`, which uses `sci_name` and `papers`.

| Variable | Description | Type / unit |
|---|---|---|
| `sci_name` | Accepted scientific name (IUCN) | Categorical (8,658 unique) |
| `search_string` | Scopus query used for the species | Text |
| `papers` | Scopus-indexed publications matching the query (accepted name only, no synonyms) | Numeric, count (0–1,544) |
| `pub` | Year the Red List assessment was published | Numeric, year (1996–2026) |
| `assessed` | Year the Red List assessment took place | Numeric, year (1996–2026) |

**Missing data:** none.

### `data/DD_species.csv`

Read by `00_scopus_extraction.R`, which uses `sci_name` only.

| Variable | Description | Type / unit |
|---|---|---|
| `sci_name` | Accepted scientific name (IUCN) | Categorical (8,658 unique) |
| `redlistCategory` | IUCN Red List category | Categorical (1 level: Data Deficient) |
| `yearPublished` | Year the Red List assessment was published | Numeric, year (1996–2026) |
| `scope` | Geographic scope(s) of the assessment; all include Global | Categorical (15 levels) |
| `in_date` | Age of the assessment by year published: `Current` (2016–2026), `Outdated` (2006–2015) or `Severely Outdated` (2004 or earlier) | Categorical (3 levels) |

**Missing data:** none.

## Data sources and provenance

| Source | Used for | Version / access date | Link |
|---|---|---|---|
| Scopus | `papers` in `scopus_results_final.csv` | Extracted 10 August 2026 | https://www.scopus.com |
| Scopus | `papers` in `species_papers_final.csv` | <access date> | https://www.scopus.com |
| IUCN Red List of Threatened Species | Species and `status` in `species_papers_final.csv` | Version 2025-2; accessed <date> | https://www.iucnredlist.org |
| IUCN Red List of Threatened Species | DD species list and assessment years in `DD_species.csv` and `scopus_results_final.csv` | <version>; accessed <date> | https://www.iucnredlist.org |

**scopus_results_final.csv:** one Scopus search per DD species, for the accepted scientific name in the title, abstract or keywords, without synonyms. Restricted to articles, reviews, book chapters, letters and notes. The full code is in `analysis/00_scopus_extraction.R`. `pub` and `assessed` were added afterwards from the Red List and are not created by that script.

**species_papers_final.csv:** Scopus publication counts for each species, from searches on the accepted name and synonyms, joined to the Red List category.

**DD_species.csv:** species with a global Red List assessment of Data Deficient, one row per species.

## Citation

Temple, A. J. 2027. When Data Deficient Does Not Mean Data Deficient. *Conservation Letters*. https://doi.org/10.1111/con4.70113

## License

Code in `analysis/` is licensed under the [MIT License](LICENSE). Data in `data/` are licensed under [CC-BY-4.0](https://creativecommons.org/licenses/by/4.0/), except where third-party terms apply (see Data sources and provenance). See [LICENSE](LICENSE).
