################################################################################
### FILE START: utils.R
################################################################################

# --- File: R/utils.R ---
# Contains general-purpose helper functions.
#' @title Resolve Parameter Value for a Specific Track
#' @keywords internal
resolve_param_per_track <- function(param, track_id, fallback) {
  if (is.null(param)) return(fallback)
  if ((is.numeric(param) || is.character(param)) && length(param) == 1 && is.null(names(param))) return(param)
  if (is.list(param)) {
    if (!is.null(param[[track_id]])) return(param[[track_id]])
    if (!is.null(param[["default"]])) return(param[["default"]])
  }
  if ((is.numeric(param) || is.character(param)) && !is.null(names(param))) {
      if(track_id %in% names(param)) return(param[[track_id]])
  }
  fallback
}


#' @title Resolve DPI for a Specific Output Format
#' @keywords internal
resolve_dpi <- function(dpi_param, fmt, fallback = 300) {
  if (is.null(dpi_param)) return(fallback)
  if (is.numeric(dpi_param) && length(dpi_param) == 1) return(as.numeric(dpi_param))
  if (is.list(dpi_param)) {
    names(dpi_param) <- tolower(names(dpi_param))
    if (!is.null(dpi_param[[fmt]])) return(as.numeric(dpi_param[[fmt]]))
  }
  fallback
}

#' @title Validate Color Strings (Corrected Version)
#' @description Robustly checks if color strings are valid, returning a default color if not.
#' @keywords internal
validate_color <- function(colors, default = "black") {
  sapply(colors, function(color) {
    if (is.na(color) || is.null(color) || !nzchar(color)) {
      return(default)
    }
    tryCatch({
      rgb_vals <- grDevices::col2rgb(color)
      if (any(is.na(rgb_vals))) {
        warning("Invalid color '", color, "', replaced with '", default, "'.", call. = FALSE)
        return(default)
      }
      return(color)
    }, error = function(e) {
      warning("Invalid color '", color, "', replaced with '", default, "'.", call. = FALSE)
      return(default)
    })
  }, USE.NAMES = FALSE)
}


#' @title Open Graphics Device
#' @keywords internal
open_graphics_device <- function(output_cfg) {
  fn <- paste0(output_cfg$file, ".", tolower(output_cfg$format))
  the_dpi <- resolve_dpi(output_cfg$dpi, output_cfg$format)

  switch(tolower(output_cfg$format),
         "jpg"  = grDevices::jpeg(filename = fn, width = output_cfg$width, height = output_cfg$height, units = "in", res = the_dpi),
         "jpeg" = grDevices::jpeg(filename = fn, width = output_cfg$width, height = output_cfg$height, units = "in", res = the_dpi),
         "png"  = grDevices::png(filename = fn, width = output_cfg$width, height = output_cfg$height, units = "in", res = the_dpi),
         "tiff" = grDevices::tiff(filename = fn, width = output_cfg$width, height = output_cfg$height, units = "in", res = the_dpi, compression = "lzw"),
         "tif"  = grDevices::tiff(filename = fn, width = output_cfg$width, height = output_cfg$height, units = "in", res = the_dpi, compression = "lzw"),
         "pdf"  = grDevices::pdf(file = fn, width = output_cfg$width, height = output_cfg$height, onefile = FALSE),
         stop("Unsupported output_format: ", output_cfg$format)
  )

  list(filename = fn, dpi = the_dpi)
}


#' @title -log10 Transformation
#' @description Safely transforms p-values to the -log10 scale, handling zeros and invalid values.
#' @keywords internal
log10_trans <- function(p) {
  p_clean <- p
  is_valid <- is.finite(p) & p > 0 & p <= 1
  if (!any(is_valid)) return(rep(NA_real_, length(p)))

  min_p <- min(p[is_valid], na.rm = TRUE)
  p_clean[p == 0 & is.finite(p)] <- min_p * 0.1

  vals <- -log10(p_clean)
  vals[!is_valid] <- NA
  vals
}

#' @title Calculate Data Point Sizes
#' @keywords internal
calculate_point_sizes <- function(data, track_cfg, point_cfg) {
  n <- nrow(data)
  if (point_cfg$size_mode == "by_value") {
    y_lim <- track_cfg$yaxis$lim
    t_val <- pmin(pmax((data$p_value_transformed - y_lim[1]) / (y_lim[2] - y_lim[1]), 0), 1)
    return(point_cfg$size_range[1] + t_val * (point_cfg$size_range[2] - point_cfg$size_range[1]))
  } else if (point_cfg$size_mode == "by_significance") {
    is_sig <- data$p_value <= track_cfg$significance_threshold
    return(ifelse(is_sig, point_cfg$size_range[2], point_cfg$size_range[1]))
  } else { # "fixed"
    return(rep(point_cfg$cex, n))
  }
}

#' @title Calculate Data Point Alphas
#' @keywords internal
calculate_point_alphas <- function(data, track_cfg, point_cfg) {
  n <- nrow(data)
  if (point_cfg$alpha_mode == "by_value") {
    y_lim <- track_cfg$yaxis$lim
    t_val <- pmin(pmax((data$p_value_transformed - y_lim[1]) / (y_lim[2] - y_lim[1]), 0), 1)
    return(point_cfg$alpha_range[1] + t_val * (point_cfg$alpha_range[2] - point_cfg$alpha_range[1]))
  } else if (point_cfg$alpha_mode == "by_significance") {
    is_sig <- data$p_value <= track_cfg$significance_threshold
    return(ifelse(is_sig, point_cfg$alpha_range[2], point_cfg$alpha_range[1]))
  } else { # "fixed"
    return(rep(point_cfg$alpha, n))
  }
}

#' @title Resolve Data Point Shape (pch)
#' @keywords internal
resolve_point_pch <- function(track_id, point_cfg) {
  resolve_param_per_track(point_cfg$pch, track_id, fallback = 19)
}


# 解决R CMD check中的"no visible binding"警告
utils::globalVariables(c(
  "track_order", "display_order", "chr_length", "compressed_len",
  "chr_len_gap", "cumulative_pos", "start_pos", "chr_id",
  "p_value", "position", "compressed_pos", "plot_position",
  "p_value_transformed", "track_id", "max_p"
))


################################################################################
### FILE END: utils.R
################################################################################