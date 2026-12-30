## ============================================================================
## 00_scopus_extraction.R
##
## Counts the Scopus-indexed publications on each Data Deficient (DD) species,
## with one search per accepted scientific name (no synonyms). Documents how
## data/scopus_results_final.csv was built.
##
## OPTIONAL: not needed to reproduce the analysis. Scopus is updated
## continuously, so re-running this script will not return identical counts
## (published counts were extracted on 10 August 2026).
##
## Produces: Table — DD_search_strings.csv
##           Table — scopus_results_checkpoint.csv (progress; allows resuming)
##           Table — scopus_results_final.csv
##
## Input data (in data/):
##   DD_species.csv — DD species list
##
## Run from the repository root (the DD-not-data-deficient folder). In RStudio,
## set it with Session > Set Working Directory > Choose Directory.
## ============================================================================

library(rscopus)
library(tidyverse)

dir.create("output", showWarnings = FALSE)


# --- Build search strings -----------------------------------------------------

## Load synonyms data
synonyms_df <- read.csv("data/DD_species.csv")

## Build column for search term
search_df <- synonyms_df %>%
  distinct(sci_name) %>%
  mutate(
    search_string = paste0('TITLE-ABS-KEY("', sci_name, '")')
  )

## Add a document type filter to the search string
## doctypes we want are article, review, book chapter, letter, and note.
doctype_filter <- " AND DOCTYPE(ar OR re OR ch OR le OR no)"

search_df <- search_df %>%
  mutate(search_string = paste0(search_string, doctype_filter))

## Save the search document
write.csv(search_df, "output/DD_search_strings.csv", row.names = FALSE)


# --- Query Scopus for paper counts per species --------------------------------

## Set and confirm API key
## REPLACE with your own key: register at https://dev.elsevier.com/
set_api_key("YOUR_SCOPUS_API_KEY")
have_api_key()

## EXTRACTED 10 August 2026

# Scopus query pipeline with checkpointing
# Queries species search strings and saves progress to disk
# Resumes from last completed query on restart

# --- Config ---
checkpoint_path <- "output/scopus_results_checkpoint.csv"
checkpoint_every <- 50  # save to disk every N queries

# --- Query function ---
get_scopus_count <- function(query_string) {
  tryCatch({
    res <- scopus_search(
      query     = query_string,
      count     = 1,
      max_count = 1
    )
    as.numeric(res$total_results)
  }, error = function(e) {
    message("  Error: ", conditionMessage(e))
    NA_real_
  })
}

# --- Load checkpoint or start fresh ---
if (file.exists(checkpoint_path)) {
  
  checkpoint <- read_csv(checkpoint_path, show_col_types = FALSE)
  
  # Identify already-completed species (non-NA papers)
  done <- checkpoint %>% filter(!is.na(papers)) %>% pull(sci_name)
  
  # Merge checkpoint results into search_df
  search_df <- search_df %>%
    left_join(
      checkpoint %>% select(sci_name, papers),
      by = "sci_name"
    )
  
  remaining_idx <- which(is.na(search_df$papers))
  
  message("Checkpoint loaded: ", length(done), " species complete, ",
          length(remaining_idx), " remaining")
  
} else {
  
  search_df$papers <- NA_real_
  remaining_idx <- seq_len(nrow(search_df))
  
  message("Starting fresh: ", length(remaining_idx), " species to query")
}

# --- Query loop with checkpointing ---
n_remaining <- length(remaining_idx)

for (j in seq_along(remaining_idx)) {
  
  i <- remaining_idx[j]
  
  message(sprintf("[%d/%d] %s", j, n_remaining, search_df$sci_name[i]))
  
  search_df$papers[i] <- get_scopus_count(search_df$search_string[i])
  
  Sys.sleep(0.5)
  
  # Checkpoint at regular intervals and on final row
  if (j %% checkpoint_every == 0 || j == n_remaining) {
    write_csv(search_df, checkpoint_path)
    message("  >> Checkpoint saved at ", j, "/", n_remaining)
  }
}

message("Done. All ", nrow(search_df), " species queried.")


# --- Save final output --------------------------------------------------------

## written to output/ so that the published counts in data/ are not overwritten
write_csv(search_df, "output/scopus_results_final.csv")
