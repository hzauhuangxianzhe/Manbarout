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

# Step 4: Process Point Data
message("Processing point data...")

# Helper function to parse variant IDs (no changes needed here)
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
message("Saving processed data to data/ directory...")
usethis::use_data(chromosome_df_cotton, data_df_cotton, overwrite = TRUE)

message("Data processing and saving complete.")


# Step 6: Example of how to call the new Manbarout function
# This part is for demonstration and shows how to use the final, most logical API.

if (TRUE) {

  # Call the refactored Manbarout function using the final control function structure
  Manbarout(
    chromosome_df = chromosome_df_cotton,
    data_df = data_df_cotton,

    # 1. Global Layout & Chromosome Ring (using defaults)
    layout = manbar_control_layout(),

    # 2. Data Track Definition & Positioning
    tracks = manbar_control_tracks(
      ids = c("gene", "tad", "loop"),
      names =  c("eQTL", "TAD-QTL", "Loop-QTL"),
      significance_thresholds = c(0.05, 0.05, 0.05),
      # Radii are now logically grouped with the tracks they define
      track_radii = list(
        c(0.70, 0.90),  # for "gene" track (outermost)
        c(0.45, 0.65),  # for "tad" track (middle)
        c(0.20, 0.40)   # for "loop" track (innermost)
      )
    ),

    # 3. Y-Axis and Grid Lines
    axis_grid = manbar_control_axis_grid(
      y_grows_outward = FALSE,
      threshold_colors = "#D43F3A",
      axis_positions = pi / 2
    ),

    # 4. Data Point Style
    points = manbar_control_points(
      size_mode = "by_significance",
      size_range = c(0.2, 0.6),
      alpha_mode = "by_significance",
      alpha_range = c(0.5, 1.0)
    ),

    # 5. Output Settings
    output = manbar_control_output(
      file = "Final_Manbarout_Plot_Example",
      format = "png",
      dpi = 300
    )
  )
}
