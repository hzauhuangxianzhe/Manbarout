################################################################################
### FILE START: data.R
################################################################################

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
#' Example Track Configuration Data for Gossypium hirsutum
#'
#' A dataset containing track configuration information for the cotton genome example.
#' This data frame provides pre-configured track layout and styling parameters
#' for the three-track visualization (gene, TAD, loop QTLs).
#'
#' @format A data frame with track configuration variables:
#' \describe{
#'   \item{track_id}{Unique identifier for the track ('gene', 'tad', 'loop').}
#'   \item{track_name}{Display name for the track used as Y-axis labels.}
#'   \item{track_order}{Order of tracks from outer to inner (1, 2, 3).}
#'   \item{significance_threshold}{P-value threshold for significance lines.}
#'   \item{radius_inner}{Inner radius boundary of the track.}
#'   \item{radius_outer}{Outer radius boundary of the track.}
#'   \item{axis_position}{Angular position of the Y-axis for this track.}
#'   \item{axis_color}{Color of the axis line.}
#'   \item{axis_lwd}{Line width of the axis.}
#'   \item{grid_color}{Color of the grid lines.}
#'   \item{grid_lwd}{Line width of the grid lines.}
#'   \item{threshold_color}{Color of the significance threshold line.}
#'   \item{threshold_lty}{Line type of the threshold line.}
#'   \item{threshold_lwd}{Line width of the threshold line.}
#'   \item{tick_length}{Length of the axis tick marks.}
#'   \item{tick_lwd}{Line width of the tick marks.}
#'   \item{label_cex}{Text size of the axis labels.}
#'   \item{label_offset}{Offset distance of the labels from tick marks.}
#' }
#' @source Generated from track configuration parameters for cotton genome visualization.
"track_df_cotton"
################################################################################
### FILE END: data.R
################################################################################
