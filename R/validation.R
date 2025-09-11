# --- File: R/validation.R ---
# Contains functions for input data validation and track configuration setup.

#' @title Smartly Calculate Y-Axis Range and Ticks
#' @keywords internal
setup_smart_yaxis <- function(values, n_ticks = 5) {
  v <- values[is.finite(values)]
  if (length(v) == 0) return(list(lim = c(0, 10), ticks = seq(0, 10, 2)))

  data_max <- max(v, na.rm = TRUE)
  y_max <- if (data_max > 10) ceiling(data_max / 5) * 5 else ceiling(data_max)
  if (y_max < data_max) y_max <- ceiling(data_max)

  ticks <- pretty(c(0, y_max), n = n_ticks)
  list(lim = c(0, max(ticks)), ticks = ticks)
}

#' @title Build Y-Axis for a Track
#' @keywords internal
build_yaxis_for_track <- function(values, track_id, y_ticks_config) {
  ticks_override <- resolve_param_per_track(y_ticks_config, track_id, NULL)

  if (is.null(ticks_override)) {
    return(setup_smart_yaxis(values))
  } else {
    v_finite <- values[is.finite(values)]
    vmin <- min(c(0, v_finite, ticks_override), na.rm = TRUE)
    vmax <- max(c(v_finite, ticks_override), na.rm = TRUE)
    if (!is.finite(vmax) || vmax <= vmin) vmax <- vmin + 1
    return(list(lim = c(vmin, vmax), ticks = sort(unique(ticks_override))))
  }
}

#' @title Set Up Configurations for Each Track
#' @description Loops through all tracks and generates a configuration list for each,
#' containing all necessary information for plotting.
#' @keywords internal
setup_track_configurations <- function(track_ordered, processed_data, y_ticks_config, tick_length_config, label_offset_config) {
  track_configs <- list()

  for (i in seq_len(nrow(track_ordered))) {
    tid <- track_ordered$track_id[i]
    tdat <- processed_data %>% dplyr::filter(track_id == !!tid)

    if (nrow(tdat) > 0) {
      yinfo <- build_yaxis_for_track(tdat$p_value_transformed, tid, y_ticks_config)

      track_base_config <- as.list(track_ordered[i, ])

      track_configs[[i]] <- c(
        track_base_config,
        list(
          yaxis = yinfo,
          tick_length_final = resolve_param_per_track(tick_length_config, tid, track_ordered$tick_length[i]),
          label_offset_final = resolve_param_per_track(label_offset_config, tid, track_ordered$label_offset[i]),
          data = tdat
        )
      )
    } else {
      track_configs[[i]] <- NULL
    }
  }

  track_configs <- track_configs[!sapply(track_configs, is.null)]
  return(track_configs)
}

#' @title Validate Input Data
#' @description Checks the structure and content of all input data frames for validity.
#' @keywords internal
validate_inputs <- function(chromosome_df, track_df, data_df, layer_priority) {
  # Validate chromosome_df
  req_chr <- c("chr_id", "chr_name", "chr_length", "display_order", "chr_color")
  if (!all(req_chr %in% names(chromosome_df))) {
    stop("'chromosome_df' is missing required columns: ", paste(setdiff(req_chr, names(chromosome_df)), collapse=", "))
  }
  if (!is.numeric(chromosome_df$chr_length)) stop("'chromosome_df$chr_length' must be a numeric vector.")
  if (any(is.na(chromosome_df$chr_length) | !is.finite(chromosome_df$chr_length) | chromosome_df$chr_length <= 0)) {
    stop("'chromosome_df$chr_length' contains invalid values (NA, Inf, or <= 0).")
  }

  # Validate track_df
  req_track <- c("track_id", "track_name", "track_order", "radius_inner", "radius_outer", "significance_threshold")
  if (!all(req_track %in% names(track_df))) {
    stop("'track_df' is missing required columns: ", paste(setdiff(req_track, names(track_df)), collapse=", "))
  }
  if (any(track_df$radius_inner >= track_df$radius_outer)) stop("'track_df' contains rows where radius_inner >= radius_outer.")

  # Add default style columns to track_df if they are missing
  defaults <- list(
    threshold_color = "red", threshold_lty = 2, threshold_lwd = 1.0,
    axis_color = "black", axis_lwd = 1.0, axis_position = pi/2,
    tick_length = 0.015, tick_lwd = 1.2,
    label_cex = 0.40, label_offset = 0.015,
    grid_color = "#F0F0F0", grid_lwd = 1.0
  )
  for (nm in names(defaults)) {
    if (!nm %in% names(track_df)) track_df[[nm]] <- defaults[[nm]]
  }

  # Validate data_df
  req_data <- c("point_id", "track_id", "chr_id", "position", "p_value", "point_color")
  if (!all(req_data %in% names(data_df))) {
    stop("'data_df' is missing required columns: ", paste(setdiff(req_data, names(data_df)), collapse=", "))
  }

  if (!"draw_priority" %in% names(data_df)) data_df$draw_priority <- Inf
  data_df$draw_priority[is.na(data_df$draw_priority)] <- Inf

  n_before <- nrow(data_df)
  data_df <- data_df[is.finite(data_df$position) & data_df$position > 0, ]
  data_df <- data_df[is.finite(data_df$p_value) & data_df$p_value > 0 & data_df$p_value <= 1, ]
  data_df <- data_df[data_df$chr_id %in% chromosome_df$chr_id, ]
  data_df <- data_df[data_df$track_id %in% track_df$track_id, ]
  n_after <- nrow(data_df)
  if (n_after < n_before) {
    message(n_before - n_after, " points were removed due to invalid values (position, p_value, chr_id, or track_id).")
  }

  req_layers <- c("grid", "thresholds", "points", "yaxis")
  if (!all(req_layers %in% names(layer_priority))) {
    stop("'config$layer_priority' must include: ", paste(req_layers, collapse=", "))
  }

  return(list(chromosome_df = chromosome_df, track_df = track_df, data_df = data_df))
}
