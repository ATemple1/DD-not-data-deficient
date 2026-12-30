## ============================================================================
## 01_dd_species_comparison.R
##
## Asks whether species listed as Data Deficient (DD) are in fact poorly
## studied. Places each DD species' publication count within the distribution
## of counts for data-sufficient species (LC to EX), and identifies the DD
## species above the 75th, 95th and 99th percentiles of that distribution.
##
## Produces: Figure — DD_Paper_Distribution.png
##           Percentiles are printed to the console.
##
## Input data (in data/):
##   species_papers_final.csv — publications per species and IUCN Red List
##                              category, all species
##   scopus_results_final.csv — publications per DD species, from searches on
##                              the accepted name only (no synonyms)
##
## Requires internet access: silhouettes are downloaded from PhyloPic.
##
## Run from the repository root (the DD-not-data-deficient folder). In RStudio,
## set it with Session > Set Working Directory > Choose Directory.
## ============================================================================

library(tidyverse)
library(ggrepel)
library(rphylopic)
library(grid)
library(cowplot)

seed <- 2009    # project-wide seed; identical in every script
set.seed(seed)
options(scipen = 999)
dir.create("output", showWarnings = FALSE)


# --- Load data ----------------------------------------------------------------

d1 <- read.csv("data/species_papers_final.csv")
d2 <- read.csv("data/scopus_results_final.csv")


# --- Percentiles --------------------------------------------------------------

## Percentiles for all species and for DD species only (the latter from searches
## that exclude synonyms). DD species at or above the 99th (d3), 95th (d4) and
## 75th (d5) percentiles of LC-EX species are kept, with each species' percentile
## within the LC-EX distribution added as a column.

## LC-EX papers
lcex_q <- quantile((d1 %>% filter(status != "DD"))$papers, probs = c(.50, .75, .95, .99, .999), na.rm = TRUE)
lcex_q
## 50% = 2, 75% = 6, 95% = 81, 99% = 490, 99.9% = 3919

## DD papers with synonyms
quantile((d1 %>% filter(status == "DD"))$papers, probs = c(.50, .75, .95, .99, .999), na.rm = TRUE)
## 50% = 0, 75% = 1, 95% = 7, 99% = 48, 99.9% = 728

## DD papers without synonyms
quantile(d2$papers, probs = c(.50, .75, .95, .99, .999), na.rm = TRUE)
## 50% = 0, 75% = 1, 95% = 5, 99% = 27, 99.9% = 411

## percentile of each species within the LC-EX distribution
ecdf_lcex <- ecdf((d1 %>% filter(status != "DD"))$papers)

d3 <- d2 %>%
  filter(papers >= lcex_q["99%"]) %>%
  mutate(pct_LCEX = 100 * ecdf_lcex(papers))
d4 <- d2 %>%
  filter(papers >= lcex_q["95%"]) %>%
  mutate(pct_LCEX = 100 * ecdf_lcex(papers))
d5 <- d2 %>%
  filter(papers >= lcex_q["75%"]) %>%
  mutate(pct_LCEX = 100 * ecdf_lcex(papers))


# --- Distribution of papers ---------------------------------------------------

## LC-EX and DD species, with dashed vlines at the 75th, 95th and 99th
## percentiles of LC-EX species.

unique(d1$status)

x_seq <- seq(0, max(log1p(d1$papers)), length.out = 1000)

surv_main <- data.frame(
  x = x_seq,
  y = 1 - ecdf(log1p(d1$papers[d1$status != "DD"]))(x_seq),
  group = "Non-DD"
)

surv_dd <- data.frame(
  x = x_seq,
  y = 1 - ecdf(log1p(d1$papers[d1$status == "DD"]))(x_seq),
  group = "DD"
)

p01 <- ggplot() +
  geom_area(data = surv_main, aes(x, y), fill = "#F9E814", colour = "black") +
  geom_area(data = surv_dd,   aes(x, y), fill = "#D1D1C6", colour = "black") +
  geom_vline(xintercept = log1p(c(lcex_q["75%"], lcex_q["95%"], lcex_q["99%"])),
             linetype = "dashed", colour = "grey40", linewidth = 0.3) +
  geom_text_repel(data = d4,
                  aes(x = log1p(papers), y = 0, label = sci_name),
                  angle = 90, size = 6/.pt, fontface = "italic",
                  nudge_y = 0.2, hjust = 0,
                  force_pull = 0.01,
                  box.padding = 0.04,
                  direction = "x",
                  min.segment.length = 0,
                  segment.size = 0.3,
                  segment.color = "grey50",
                  inherit.aes = FALSE) +
  annotate("text", x = .5, y = 0.1, label = "DD", size = 6/.pt, hjust = .5, vjust = .5, fontface = "bold") +
  annotate("text", x = 1.2, y = 0.25, label = "LC to EX", size = 6/.pt, hjust = .5, vjust = .5, fontface = "bold") +
  annotate("text", x = 2, y = 0.75, label = "75th percentile for\ndata-sufficient species\n(6 publications)", size = 6/.pt, hjust = 0, vjust = 1, fontface = "bold") +
  annotate("text", x = 4.45, y = 0.75, label = "95th percentile for\ndata-sufficient species\n(81 publications)", size = 6/.pt, hjust = 0, vjust = 1, fontface = "bold") +
  annotate("text", x = 6.25, y = 0.75, label = "99th percentile for\ndata-sufficient species\n(490 publications)", size = 6/.pt, hjust = 0, vjust = 1, fontface = "bold") +
  scale_x_continuous(name = "Peer-reviewed publications per species",
                     breaks = log1p(c(0, 1, 3, 10, 30, 100, 300, 1000, 3000, 10000)),
                     labels = c(0, 1, 3, 10, 30, 100, 300, 1000, 3000, 10000),
                     limits = c(0, log1p(3300))) +
  scale_y_continuous(limits = c(0, .75), breaks = c (0, .1, .2, .3, .4, .5, .6, .7)) +
  labs(y = "Proportion of species with ≥ x publications") +
  coord_cartesian(expand = FALSE) +
  theme_classic() +
  theme(text = element_text(size = 6))
p01


# --- Taxonomic silhouettes ----------------------------------------------------

p02 <- rasterGrob(get_phylopic(uuid = get_uuid(name = "Orcinus orca", n = 2)[2], format = "raster"))
p03 <- rasterGrob(get_phylopic(uuid = get_uuid(name = "Arapaima gigas"), format = "raster"))

p04 <- get_phylopic(uuid = get_uuid(name = "Eptatretus stoutii"), format = "raster") ## mammal needs to be flipped
# Rotate 90° clockwise
p04 <- aperm(p04, c(2, 1, 3))
p04 <- p04[nrow(p04):1, , ]
p04 <- rasterGrob(p04)

p05 <- rasterGrob(get_phylopic(uuid = get_uuid(name = "Natator depressus", n = 3)[3], format = "raster"))
p06 <- rasterGrob(get_phylopic(uuid = get_uuid(name = "Lophius", n = 2)[2], format = "raster"))


# --- Final figure -------------------------------------------------------------

pX <- ggdraw() +
  draw_plot(p01,
            x = 0, y = 0, width = 1, height = 1) +
  draw_grob(p02, x = 0.9, y = 0.68, width = 0.1, height = 0.1) +
  draw_grob(p03, x = 0.79, y = 0.66, width = 0.1, height = 0.1) +
  draw_grob(p04, x = 0.68, y = 0.66, width = 0.1, height = 0.1) +
  draw_grob(p05, x = 0.57, y = 0.65, width = 0.1, height = 0.1) +
  draw_grob(p06, x = 0.46, y = 0.67, width = 0.1, height = 0.1) +
  draw_label(label = "killer whale", size = 5, x = .95, y = .8, hjust = .5) +
  draw_label(label = "arapaima", size = 5, x = .84, y = .8, hjust = .5) + ## can swicth to .78 to have the labels align more closely with non-kw silhouettes
  draw_label(label = "Pacific hagfish", size = 5, x = .73, y = .8, hjust = .5) +
  draw_label(label = "flatback turtle", size = 5, x = .62, y = .8, hjust = .5) +
  draw_label(label = "yellow goosefish", size = 5, x = .51, y = .8, hjust = .5) 
  
pX
ggsave("output/DD_Paper_Distribution.png", pX, width = 15, height = 8, units = "cm", dpi = 1200, bg = "white")
