################################################################################
### FILE START: controls.R
################################################################################

# --- File: R/controls.R ---
# This file contains all user-facing helper functions for parameter configuration.

#' @title Control Global Layout and Chromosome Ring
#' @description A helper function to manage the global layout, spacing, and the base chromosome ring.
#' @param inter_chr_gap Gap between chromosomes in base pairs.
#' @param chr_compression Compression factor for chromosome length display (0-1).
#' @param chr_track_radius A numeric vector `c(inner, outer)` for the chromosome label track's relative radius.
#' @param layer_priorities A named numeric vector for layer drawing priority (larger number = drawn first/bottom).
#' @export
manbar_control_layout <- function(
  inter_chr_gap = 3e7,
  chr_compression = 0.6,
  chr_track_radius = c(0.93, 1.0),
  layer_priorities = c(grid = 100, thresholds = 60, points = 10, yaxis = 1)
) {
  list(
    inter_chr_gap = inter_chr_gap,
    chr_compression = chr_compression,
    chr_track_radius = chr_track_radius,
    layer_priorities = layer_priorities
  )
}

#' @title Control Data Track Definition and Positioning
#' @description A helper function to define core properties and positioning of all data tracks.
#' @param ids A character vector of unique track identifiers. The order determines plotting from outermost to innermost.
#' @param names A character vector of display names for each track, used as Y-axis titles. Must be the same length as `ids`.
#' @param significance_thresholds A numeric vector of p-value significance thresholds for each track. Must be the same length as `ids`.
#' @param data_track_radius A numeric vector `c(inner, outer)` defining the total area for data tracks, used for automatic radius calculation.
#' @param track_radii Optional list of numeric vectors `c(inner, outer)` to manually specify individual track radii. Overrides automatic calculation.
#' @export
manbar_control_tracks <- function(
    ids = NULL,
    names = NULL,
    significance_thresholds = NULL,
    data_track_radius = c(0.2, 0.92),
    track_radii = NULL
) {
  list(
    ids = ids,
    names = names,
    significance_thresholds = significance_thresholds,
    data_track_radius = data_track_radius,
    track_radii = track_radii
  )
}

#' @title Control Y-Axis and Grid Lines
#' @description A helper function to manage all parameters for Y-axes, grid lines, and threshold lines.
#' @param axis_positions Vector of positions (in radians) for the Y-axes.
#' @param y_grows_outward Logical. If `TRUE`, Y-axis values increase towards the outer edge.
#' @param y_ticks List or vector for custom Y-axis ticks, e.g., `list(track1=c(0,5,10))`. `NULL` for automatic.
#' @param tick_orientation Orientation of Y-axis ticks. One of "tangential_left", "tangential_right", "radial_out", "radial_in".
#' @param tick_lengths Vector of lengths for Y-axis tick marks.
#' @param tick_lwds Vector of line widths for Y-axis ticks.
#' @param label_cexs Vector of text sizes for Y-axis labels.
#' @param label_offsets Vector of offset distances for Y-axis labels.
#' @param axis_colors Vector of colors for the Y-axis lines.
#' @param axis_lwds Vector of line widths for the Y-axes.
#' @param grid_colors Vector of colors for the grid lines.
#' @param grid_lwds Vector of line widths for the grid lines.
#' @param threshold_colors Vector of colors for the significance threshold lines.
#' @param threshold_ltys Vector of line types for the threshold lines.
#' @param threshold_lwds Vector of line widths for the threshold lines.
#' @export
manbar_control_axis_grid <- function(
    axis_positions = pi/2,
    y_grows_outward = TRUE,
    y_ticks = NULL,
    tick_orientation = "tangential_left",
    tick_lengths = 0.015,
    tick_lwds = 1.2,
    label_cexs = 0.40,
    label_offsets = 0.015,
    axis_colors = "black",
    axis_lwds = 1.0,
    grid_colors = "#F0F0F0",
    grid_lwds = 1.0,
    threshold_colors = "red",
    threshold_ltys = 2,
    threshold_lwds = 1.0
) {
    list(
        axis_positions = axis_positions,
        y_grows_outward = y_grows_outward,
        y_ticks = y_ticks,
        tick_orientation = tick_orientation,
        tick_lengths = tick_lengths,
        tick_lwds = tick_lwds,
        label_cexs = label_cexs,
        label_offsets = label_offsets,
        axis_colors = axis_colors,
        axis_lwds = axis_lwds,
        grid_colors = grid_colors,
        grid_lwds = grid_lwds,
        threshold_colors = threshold_colors,
        threshold_ltys = threshold_ltys,
        threshold_lwds = threshold_lwds
    )
}

#' @title Control Data Point Parameters
#' @description A helper function to manage all parameters related to the appearance of data points.
#' @param pch Global plotting character for points. Can be a list for track-specific values.
#' @param size_mode Point sizing mode: "fixed", "by_value", or "by_significance".
#' @param cex Point size for "fixed" mode.
#' @param size_range A numeric vector `c(min, max)` for point size in other modes.
#' @param alpha_mode Point alpha mode: "fixed", "by_value", or "by_significance".
#' @param alpha Point alpha value for "fixed" mode.
#' @param alpha_range A numeric vector `c(min, max)` for point alpha range in other modes.
#' @export
manbar_control_points <- function(
    pch = 19,
    size_mode = "fixed",
    cex = 0.4,
    size_range = c(0.3, 0.8),
    alpha_mode = "fixed",
    alpha = 1.0,
    alpha_range = c(0.4, 1.0)
) {
  list(
    pch = pch,
    size_mode = size_mode,
    cex = cex,
    size_range = size_range,
    alpha_mode = alpha_mode,
    alpha = alpha,
    alpha_range = alpha_range
  )
}

#' @title Control Output Parameters
#' @description A helper function to manage file output settings.
#' @param file Output file name without extension.
#' @param format Output format, e.g., "png", "jpg", "pdf", "tiff".
#' @param width Plot width in inches.
#' @param height Plot height in inches.
#' @param dpi Plot resolution in dots per inch (not for PDF).
#' @export
manbar_control_output <- function(
    file = "Universal_Circular_Manhattan_Plot",
    format = "jpg",
    width = 8,
    height = 8,
    dpi = 300
) {
    list(
        file = file,
        format = format,
        width = width,
        height = height,
        dpi = dpi
    )
}

################################################################################
### FILE END: controls.R
################################################################################
