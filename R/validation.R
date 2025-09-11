################################################################################
### FILE START: validation.R
################################################################################

# --- File: R/validation.R ---
# Contains functions for input data validation and track configuration setup.
#' @title Calculate Automatic Radii for Tracks
#' @description Divides a given radius range into N equal-width tracks.
#' @keywords internal
calculate_auto_radii <- function(n_tracks, radius_range = c(0.2, 0.92)) {
  if (n_tracks <= 0) return(data.frame(radius_inner = numeric(), radius_outer = numeric()))

  total_width <- radius_range[2] - radius_range[1]
  track_width <- total_width / n_tracks

  # Order from outermost to innermost
  outers <- seq(from = radius_range[2], by = -track_width, length.out = n_tracks)
  inners <- outers - track_width

  data.frame(radius_inner = inners, radius_outer = outers)
}

#' @title Build Track Data Frame from Parameters
#' @description Creates a track configuration data frame from vectors of parameters.
#' @keywords internal
build_track_df_from_params <- function(tracks_cfg, axis_grid_cfg) {
  n_tracks <- length(tracks_cfg$ids)

  if (length(tracks_cfg$names) != n_tracks || length(tracks_cfg$significance_thresholds) != n_tracks) {
    stop("Lengths of 'ids', 'names', and 'significance_thresholds' in manbar_control_tracks() must match.")
  }

  if (is.null(tracks_cfg$track_radii)) {
    radii <- calculate_auto_radii(n_tracks, tracks_cfg$data_track_radius)
  } else {
    track_radii <- tracks_cfg$track_radii
    if (!is.list(track_radii)) stop("'track_radii' must be a list.")
    if (length(track_radii) != n_tracks) {
      stop("Length of 'track_radii' (", length(track_radii), ") must match length of 'ids' (", n_tracks, ").")
    }
    all_valid <- sapply(track_radii, function(r) {
        is.numeric(r) && length(r) == 2 && !any(is.na(r)) && r[1] < r[2] && r[1] >= 0 && r[2] <= 1
    })
    if (!all(all_valid)) {
        stop("Each element of 'track_radii' must be a numeric vector of length 2 in the form c(inner, outer), where 0 <= inner < outer <= 1.")
    }
    radii_matrix <- do.call(rbind, track_radii)
    radii <- as.data.frame(radii_matrix)
    colnames(radii) <- c("radius_inner", "radius_outer")
  }

  track_df <- data.frame(
    track_id = tracks_cfg$ids,
    track_name = tracks_cfg$names,
    significance_threshold = tracks_cfg$significance_thresholds,
    track_order = seq_len(n_tracks),
    stringsAsFactors = FALSE
  )
  track_df <- cbind(track_df, radii)

  # Process optional style parameters from the axis_grid_cfg list
  param_to_col_map <- list(
    threshold_colors = "threshold_color", threshold_ltys = "threshold_lty", threshold_lwds = "threshold_lwd",
    axis_colors = "axis_color", axis_lwds = "axis_lwd", axis_positions = "axis_position",
    tick_lengths = "tick_length", tick_lwds = "tick_lwd",
    label_cexs = "label_cex", label_offsets = "label_offset",
    grid_colors = "grid_color", grid_lwds = "grid_lwd"
  )

  for (param_name in names(param_to_col_map)) {
    col_name <- param_to_col_map[[param_name]]
    values <- axis_grid_cfg[[param_name]] # Get values from the config list
    track_df[[col_name]] <- rep_len(values, n_tracks)
  }

  return(track_df)
}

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
#' @description Loops through all tracks and generates a configuration list for each.
#' @keywords internal
setup_track_configurations <- function(track_ordered, processed_data, y_ticks_config) {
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
          tick_length_final = track_ordered$tick_length[i],
          label_offset_final = track_ordered$label_offset[i],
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
validate_inputs <- function(chromosome_df, data_df) {
  req_chr <- c("chr_id", "chr_name", "display_order", "chr_color")
  if (!all(req_chr %in% names(chromosome_df))) {
    stop("'chromosome_df' is missing required columns: ", paste(setdiff(req_chr, names(chromosome_df)), collapse=", "))
  }

  if (!"chr_length" %in% names(chromosome_df)) {
      message("`chr_length` column not found in `chromosome_df`. Calculating from data points...")
      chromosome_df$chr_length <- NA_real_
  }

  chrs_to_calc <- unique(chromosome_df$chr_id[is.na(chromosome_df$chr_length)])
  if (length(chrs_to_calc) > 0) {
      message("Calculating lengths for chromosomes: ", paste(chrs_to_calc, collapse=", "))
      max_pos <- data_df %>%
          dplyr::filter(chr_id %in% chrs_to_calc) %>%
          dplyr::group_by(chr_id) %>%
          dplyr::summarise(max_p = max(position, na.rm = TRUE))

      chromosome_df <- chromosome_df %>%
          dplyr::left_join(max_pos, by = "chr_id") %>%
          dplyr::mutate(chr_length = ifelse(is.na(chr_length), max_p, chr_length)) %>%
          dplyr::select(-max_p)
  }

  if (any(is.na(chromosome_df$chr_length) | !is.finite(chromosome_df$chr_length) | chromosome_df$chr_length <= 0)) {
    stop("'chromosome_df$chr_length' contains invalid values (NA, Inf, or <= 0) after calculation.")
  }

  req_data <- c("point_id", "track_id", "chr_id", "position", "p_value", "point_color")
  if (!all(req_data %in% names(data_df))) {
    stop("'data_df' is missing required columns: ", paste(setdiff(req_data, names(data_df)), collapse=", "))
  }

  if (!"draw_priority" %in% names(data_df)) data_df$draw_priority <- Inf
  data_df$draw_priority[is.na(data_df$draw_priority)] <- Inf

  n_before <- nrow(data_df)
  valid_chrs <- chromosome_df$chr_id
  data_df <- data_df[is.finite(data_df$position) & data_df$position > 0, ]
  data_df <- data_df[is.finite(data_df$p_value) & data_df$p_value > 0 & data_df$p_value <= 1, ]
  data_df <- data_df[data_df$chr_id %in% valid_chrs, ]
  n_after <- nrow(data_df)
  if (n_after < n_before) {
    message(n_before - n_after, " points were removed due to invalid values (position, p_value, or chr_id).")
  }

  return(list(chromosome_df = chromosome_df, data_df = data_df))
}

################################################################################
### FILE END: validation.R
################################################################################