# --- File: R/data.R ---
# This file contains documentation for the package's example datasets.

#' Example Chromosome Data for Gossypium hirsutum
#'
#' A dataset containing the chromosome layout for the cotton genome example.
#' The display order is set to arrange chromosomes D13->D01 followed by A13->A01.
#'
#' @format A data frame with 26 rows and 5 variables:
#' \describe{
#'   \item{chr_id}{Unique identifier for the chromosome (e.g., 'HC04_D13').}
#'   \item{chr_name}{Short name for display on the plot (e.g., 'D13').}
#'   \item{chr_length}{The total length of the chromosome in base pairs.}
#'   \item{display_order}{The integer order for plotting the chromosomes.}
#'   \item{chr_color}{The color assigned to the chromosome.}
#' }
#' @source Processed from the `l128.genome.lst` example file.
"chromosome_df_cotton"

#' Example Track Configuration Data for Cotton QTLs
#'
#' A dataset defining the three concentric tracks for the cotton QTL example:
#' eQTL, TAD-QTL, and Loop-QTL.
#'
#' @format A data frame with 3 rows and 17 variables:
#' \describe{
#'   \item{track_id}{Unique identifier for the track ('gene', 'tad', 'loop').}
#'   \item{track_name}{Display name for the track ('eQTL', 'TAD-QTL', 'Loop-QTL').}
#'   \item{track_order}{The integer order for plotting the tracks (1, 2, 3).}
#'   \item{radius_inner}{The inner radius for the track (0.0 to 1.0).}
#'   \item{radius_outer}{The outer radius for the track (0.0 to 1.0).}
#'   \item{significance_threshold}{The p-value threshold for the track.}
#'   \item{axis_color}{Color for the axis lines.}
#'   \item{axis_lwd}{Line width for the axis.}
#'   \item{axis_position}{Position of the axis in radians.}
#'   \item{grid_color}{Color for grid lines.}
#'   \item{grid_lwd}{Line width for grid lines.}
#'   \item{label_cex}{Text size for labels.}
#'   \item{label_offset}{Offset distance for labels.}
#'   \item{threshold_color}{Color for significance threshold line.}
#'   \item{threshold_lty}{Line type for threshold.}
#'   \item{threshold_lwd}{Line width for threshold.}
#'   \item{tick_length}{Length of tick marks.}
#'   \item{tick_lwd}{Line width for ticks.}
#' }
#' @source Created for the package example.
"track_df_cotton"

#' Example QTL Data for Gossypium hirsutum
#'
#' A combined dataset containing p-values and positions for three types of QTLs
#' (eQTL, TAD-QTL, Loop-QTL) mapped across the cotton genome.
#'
#' @format A data frame with 1,189,451 rows and 7 variables:
#' \describe{
#'   \item{point_id}{Unique identifier for the data point (variant ID).}
#'   \item{track_id}{The track to which the point belongs ('gene', 'tad', 'loop').}
#'   \item{chr_id}{The chromosome identifier where the point is located.}
#'   \item{position}{The position of the point on the chromosome in base pairs.}
#'   \item{p_value}{The significance value for the association.}
#'   \item{point_color}{The color assigned to the point based on significance and overlap.}
#'   \item{draw_priority}{The priority for drawing, where smaller numbers are drawn on top.}
#' }
#' @source Processed from the `extracted_*_data.tsv` example files.
"data_df_cotton"
