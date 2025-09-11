################################################################################
### FILE START: coordinates.R
################################################################################

# --- File: R/coordinates.R ---
# Contains all functions for coordinate calculation and transformation.
#' @title Linearize Genome
#' @description Converts the chromosome layout into a one-dimensional linear coordinate system.
#' @keywords internal
linearize_genome <- function(chromosome_df, layout_cfg, y_axis_angle) {
  chr_ordered <- chromosome_df %>%
    dplyr::arrange(display_order) %>%
    dplyr::mutate(
      compressed_len = chr_length * layout_cfg$chr_compression,
      chr_len_gap    = compressed_len + layout_cfg$inter_chr_gap,
      cumulative_pos = cumsum(as.numeric(chr_len_gap)),
      start_pos      = dplyr::lag(cumulative_pos, default = 0),
      end_pos        = start_pos + compressed_len,
      mid_pos        = start_pos + compressed_len / 2
    )

  total_len <- max(chr_ordered$cumulative_pos)
  data_angle_range <- 2 * pi
  last_gap_center  <- chr_ordered$end_pos[nrow(chr_ordered)] + layout_cfg$inter_chr_gap / 2
  start_angle <- y_axis_angle - (last_gap_center / total_len) * data_angle_range

  list(
    chr_info = chr_ordered,
    total_len = total_len,
    data_angle_range = data_angle_range,
    calculated_start_angle = start_angle
  )
}

#' @title Process Data Point Coordinates
#' @description Calculates the final plotting position and transformed p-value for each data point.
#' @keywords internal
process_data_points <- function(data_df, linear_result) {
  data_df %>%
    dplyr::left_join(
      dplyr::select(linear_result$chr_info, chr_id, start_pos, chr_length, compressed_len),
      by = "chr_id"
    ) %>%
    dplyr::mutate(
      p_value_transformed = log10_trans(p_value),
      compressed_pos = pmin(pmax(position / chr_length, 0), 1) * compressed_len,
      plot_position  = start_pos + compressed_pos
    ) %>%
    dplyr::filter(!is.na(plot_position), is.finite(p_value_transformed)) %>%
    dplyr::select(-start_pos, -chr_length, -compressed_len, -compressed_pos)
}

#' @title Map a Value to a Radius
#' @description Linearly maps a data value to a position between an inner and outer radius,
#' based on the Y-axis limits.
#' @keywords internal
map_value_to_radius <- function(value, y_lim, r_inner, r_outer, y_grows_outward) {
  y0 <- y_lim[1]
  y1 <- y_lim[2]
  if (!is.finite(y0) || !is.finite(y1) || y1 <= y0) return(rep(NA_real_, length(value)))

  t_val <- pmin(pmax((value - y0) / (y1 - y0), 0), 1)

  if (y_grows_outward) {
    r_inner + t_val * (r_outer - r_inner)
  } else {
    r_outer - t_val * (r_outer - r_inner)
  }
}

################################################################################
### FILE END: coordinates.R
################################################################################