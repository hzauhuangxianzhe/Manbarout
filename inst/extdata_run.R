# This script reads raw data files and creates the final R data objects
# (.rda) for the package. It should be run once to generate the data
# in the `data/` directory.

# Step 1: Load necessary libraries
# install.packages(c("usethis", "dplyr", "stringr")) # Run this if you don't have them
library(dplyr)
library(stringr)
library(usethis)


# Step 2: Read raw data from local files
# (Replace with the actual path to your raw data files)
message("Reading raw data files...")
genome_info <- read.table("./inst/extdata/l128.genome.lst", header = FALSE, sep = "\t", stringsAsFactors = FALSE)
colnames(genome_info) <- c("chr_id","chr_length")

gene_raw <- read.table("./inst/extdata/extracted_eQTL_data.tsv", header = TRUE, sep = "\t", stringsAsFactors = FALSE)
tad_raw  <- read.table("./inst/extdata/extracted_TAD_QTL_data.tsv", header = TRUE, sep = "\t", stringsAsFactors = FALSE)
loop_raw <- read.table("./inst/extdata/extracted_loop_QTL_data.tsv", header = TRUE, sep = "\t", stringsAsFactors = FALSE)


# Step 3: Process Chromosome Data
message("Processing chromosome data...")
chr_order_map <- data.frame(
  chr_id = c(paste0("HC04_D", sprintf("%02d", 13:1)),
             paste0("HC04_A", sprintf("%02d", 13:1))),
  display_order = 1:26, stringsAsFactors = FALSE
)

chromosome_df_cotton <- genome_info %>%
  left_join(chr_order_map, by = "chr_id") %>%
  filter(!is.na(display_order)) %>%
  mutate(chr_name = gsub("HC04_", "", chr_id),
         chr_color = ifelse(grepl("_A", chr_id), "#3A6B8A", "#65A4CF")) %>%
  select(chr_id, chr_name, chr_length, display_order, chr_color) %>%
  arrange(display_order)

# Step 4: Process Track and Point Data
message("Processing track and point data...")

# Track Definition
track_df_cotton <- data.frame(
  track_id               = c("gene",  "tad",     "loop"),
  track_name             = c("eQTL",  "TAD-QTL", "Loop-QTL"),
  track_order            = c(1,       2,         3),
  radius_inner           = c(0.20,    0.45,      0.70),
  radius_outer           = c(0.40,    0.65,      0.90),
  significance_threshold = c(0.05,    0.01,      0.01),
  threshold_color        = "#D43F3A",
  threshold_lty          = 2,
  threshold_lwd          = 1,
  axis_color             = "black",
  axis_lwd               = 1,
  axis_position          = pi/2,
  tick_length            = 0.015,
  tick_lwd               = 1.2,
  label_cex              = 0.40,
  label_offset           = 0.015,
  grid_color             = "#F0F0F0",
  grid_lwd               = 1,
  stringsAsFactors       = FALSE
)

# Helper function to parse variant IDs
parse_data <- function(df) {
  df %>%
    mutate(
      chr_part = sapply(strsplit(var_id, "_"), function(x) {
        hc <- x[grepl("HC04", x)]
        if (length(hc)) hc[1] else x[1]
      }),
      Position = as.numeric(sapply(strsplit(var_id, "_"), function(x) {
        n <- x[grepl("^[0-9]+$", x)]
        if (length(n)) n[length(n)] else NA
      })),
      chr_num = dplyr::case_when(
        grepl("HC04_A", chr_part) ~ as.numeric(gsub("HC04_A", "", chr_part)),
        grepl("HC04_D", chr_part) ~ as.numeric(gsub("HC04_D", "", chr_part)) + 13,
        grepl("^[0-9]+$", chr_part) ~ as.numeric(chr_part),
        TRUE ~ NA_real_
      ),
      HC04_format = dplyr::case_when(
        chr_num >= 1  & chr_num <= 13 ~ paste0("HC04_A", sprintf("%02d", chr_num)),
        chr_num >= 14 & chr_num <= 26 ~ paste0("HC04_D", sprintf("%02d", chr_num - 13)),
        TRUE ~ NA_character_
      )
    ) %>%
    filter(!is.na(HC04_format), !is.na(Position))
}

gene <- parse_data(gene_raw)
tad  <- parse_data(tad_raw)
loop <- parse_data(loop_raw)

sig_gene <- gene %>% filter(qval < 0.05) %>% pull(var_id) %>% unique()
sig_tad  <- tad  %>% filter(FDR_pval < 0.01 & r_squared > 0.05) %>% pull(var_id) %>% unique()
sig_loop <- loop %>% filter(FDR_pval < 0.01 & r_squared > 0.05) %>% pull(var_id) %>% unique()

cols <- c(Red="#D43F3A", Green="#4CAE4C", Blue="#357EBD", Pink="#FF69B4", Yellow="#FFD700", Grey="#CCCCCC")

gene_df <- gene %>%
  mutate(is_sig = qval < 0.05,
         color_name = dplyr::case_when(
           !is_sig ~ "Grey",
           var_id %in% sig_tad  & var_id %in% sig_loop ~ "Red",
           var_id %in% sig_tad  ~ "Blue",
           var_id %in% sig_loop ~ "Green",
           TRUE ~ "Yellow"
         ),
         point_color = cols[color_name],
         draw_priority = 2) %>%
  transmute(point_id = var_id, track_id = "gene", chr_id = HC04_format,
            position = Position, p_value = qval, point_color, draw_priority)

tad_df <- tad %>%
  mutate(is_sig = FDR_pval < 0.01 & r_squared > 0.05,
         color_name = dplyr::case_when(
           !is_sig ~ "Grey",
           var_id %in% sig_gene & var_id %in% sig_loop ~ "Red",
           var_id %in% sig_gene ~ "Blue",
           var_id %in% sig_loop ~ "Pink",
           TRUE ~ "Yellow"
         ),
         point_color = cols[color_name],
         draw_priority = 3) %>%
  transmute(point_id = var_id, track_id = "tad", chr_id = HC04_format,
            position = Position, p_value = FDR_pval, point_color, draw_priority)

loop_df <- loop %>%
  mutate(is_sig = FDR_pval < 0.01 & r_squared > 0.05,
         color_name = dplyr::case_when(
           !is_sig ~ "Grey",
           var_id %in% sig_gene & var_id %in% sig_tad ~ "Red",
           var_id %in% sig_gene ~ "Green",
           var_id %in% sig_tad  ~ "Pink",
           TRUE ~ "Yellow"
         ),
         point_color = cols[color_name],
         draw_priority = 1) %>%
  transmute(point_id = var_id, track_id = "loop", chr_id = HC04_format,
            position = Position, p_value = FDR_pval, point_color, draw_priority)

data_df_cotton <- bind_rows(gene_df, tad_df, loop_df)

# Step 5: Save the processed data frames to the `data/` directory
# This command must be run from within your RStudio Project.
# It will create a file named `data/cotton_data.rda`.
message("Saving processed data to data/cotton_data.rda...")
usethis::use_data(chromosome_df_cotton, track_df_cotton, data_df_cotton, overwrite = TRUE)

message("Data processing and saving complete.")
