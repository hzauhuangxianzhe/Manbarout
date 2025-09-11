# --- File: R/main.R ---
# This file contains the main user-facing function and configuration handlers.

#' @title Create Default Plotting Configuration
#' @description Generates a list containing all configurable parameters and their default values.
#' @return A list containing the default configuration.
#' @keywords internal
create_default_config <- function() {
  list(
    # Geometry and layout configuration
    geometry = list(
      inter_chr_gap    = 3e7,
      chr_compression  = 0.6,
      chr_track_radius = c(0.93, 1.0),
      y_grows_outward  = TRUE
    ),
    # Output configuration
    output = list(
      output_file   = "Universal_Circular_Manhattan_Plot",
      output_format = "jpg",
      plot_width    = 8,
      plot_height   = 8,
      dpi           = 300
    ),
    # Y-axis and tick configuration
    yaxis = list(
      y_ticks          = NULL,
      tick_length      = NULL,
      label_offset     = NULL,
      tick_orientation = "tangential_left"
    ),
    # Data point style configuration
    points = list(
      pch             = 19,
      size_mode       = "fixed",
      cex             = 0.4,
      size_range      = c(0.3, 0.8),
      alpha_mode      = "fixed",
      alpha           = 1.0,
      alpha_range     = c(0.4, 1.0)
    ),
    # Layer drawing priority configuration
    layer_priority = list(
      grid       = 100,
      thresholds = 60,
      points     = 10,
      yaxis      = 1
    )
  )
}

#' @title Merge User and Default Configurations
#' @description Recursively merges a user-provided configuration list into the default configuration.
#' @param default_config The default configuration list.
#' @param user_config The user-provided configuration list.
#' @return The merged configuration list.
#' @keywords internal
merge_configs <- function(default_config, user_config) {
  if (is.null(user_config)) return(default_config)
  for (name in names(user_config)) {
    if (is.list(default_config[[name]]) && is.list(user_config[[name]])) {
      default_config[[name]] <- merge_configs(default_config[[name]], user_config[[name]])
    } else {
      default_config[[name]] <- user_config[[name]]
    }
  }
  default_config
}


#' @title Draw a Universal Circular Manhattan Plot (Final Version)
#' @description A powerful and flexible function to generate multi-track circular Manhattan plots from genomic data.
#'
#' @param chromosome_df A data frame containing chromosome information. Required columns: `chr_id`, `chr_name`, `chr_length`, `display_order`, `chr_color`.
#' @param track_df A data frame containing track configuration. Required columns: `track_id`, `track_name`, `track_order`, `radius_inner`, `radius_outer`, `significance_threshold`.
#' @param data_df A data frame containing the data points. Required columns: `point_id`, `track_id`, `chr_id`, `position`, `p_value`, `point_color`. Optional column: `draw_priority`.
#' @param config An optional list to override the default plotting configurations.
#'
#' @return Invisibly returns a list containing the calculated results and the output file path.
#' @export
#'
#' @importFrom dplyr %>% arrange filter left_join mutate select transmute bind_rows lag case_when
#' @importFrom stringr str_match str_sub
#' @importFrom grDevices col2rgb dev.off jpeg png tiff pdf rgb
#' @importFrom graphics par plot points lines text polygon
Manbarout <- function(chromosome_df, track_df, data_df, config = NULL) {

  # 1. Initial Parameter Validation
  if (!is.data.frame(chromosome_df)) stop("'chromosome_df' must be a data frame.")
  if (!is.data.frame(track_df)) stop("'track_df' must be a data frame.")
  if (!is.data.frame(data_df)) stop("'data_df' must be a data frame.")
  if (!is.null(config) && !is.list(config)) stop("'config' must be a list or NULL.")

  # 2. Configuration Management
  default_config <- create_default_config()
  cfg <- merge_configs(default_config, config)

  # 3. Input Data Validation
  validation_result <- validate_inputs(chromosome_df, track_df, data_df, cfg$layer_priority)
  chromosome_df <- validation_result$chromosome_df
  track_df      <- validation_result$track_df
  data_df       <- validation_result$data_df

  # 4. Coordinate System Calculation
  track_ordered <- track_df %>% dplyr::arrange(track_order)
  y_axis_angle_for_alignment <- track_ordered$axis_position[1]

  linear_result <- linearize_genome(
    chromosome_df   = chromosome_df,
    chr_compression = cfg$geometry$chr_compression,
    inter_chr_gap   = cfg$geometry$inter_chr_gap,
    y_axis_angle    = y_axis_angle_for_alignment
  )

  processed_data <- process_data_points(data_df, linear_result)

  # 5. Build Detailed Configurations for Each Track
  track_configs <- setup_track_configurations(
    track_ordered       = track_ordered,
    processed_data      = processed_data,
    y_ticks_config      = cfg$yaxis$y_ticks,
    tick_length_config  = cfg$yaxis$tick_length,
    label_offset_config = cfg$yaxis$label_offset
  )

  # 6. Open Graphics Device and Render Plot
  dev_info <- open_graphics_device(
    base_name   = cfg$output$output_file,
    fmt         = cfg$output$output_format,
    width       = cfg$output$plot_width,
    height      = cfg$output$plot_height,
    dpi_param   = cfg$output$dpi
  )
  on.exit(grDevices::dev.off(), add = TRUE)

  render_plot(
    linear_result = linear_result,
    track_configs = track_configs,
    cfg           = cfg
  )

  # 7. Return Results
  invisible(list(
    linear_result = linear_result,
    track_configs = track_configs,
    file = dev_info$filename
  ))
}
