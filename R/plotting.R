################################################################################
### FILE START: plotting.R
################################################################################

# --- File: R/plotting.R ---
# Contains all low-level drawing functions that interact with the graphics device.

# Define constants to avoid "magic numbers"
CIRCLE_RESOLUTION <- 360
DEFAULT_LABEL_CEX <- 0.6

#' @title Draw a Sector
#' @keywords internal
draw_sector <- function(start_angle, end_angle, r_inner, r_outer, col, border = NA) {
  theta <- seq(start_angle, end_angle, length.out = 100)
  graphics::polygon(
    c(r_outer * cos(theta), rev(r_inner * cos(theta))),
    c(r_outer * sin(theta), rev(r_inner * sin(theta))),
    col = col, border = border
  )
}

#' @title Draw the Chromosome Track
#' @keywords internal
draw_chromosome_track <- function(linear_result, chr_track_radius) {
  chr_info <- linear_result$chr_info
  total_len <- linear_result$total_len
  start_angle <- linear_result$calculated_start_angle
  angle_range <- linear_result$data_angle_range

  for (i in seq_len(nrow(chr_info))) {
    a0 <- start_angle + (chr_info$start_pos[i] / total_len) * angle_range
    a1 <- start_angle + (chr_info$end_pos[i]   / total_len) * angle_range
    am <- start_angle + (chr_info$mid_pos[i]  / total_len) * angle_range
    col <- validate_color(chr_info$chr_color[i], default = "#4297D8")

    draw_sector(a0, a1, chr_track_radius[1], chr_track_radius[2], col, border = "black")

    tr <- mean(chr_track_radius)
    graphics::text(
      tr * cos(am), tr * sin(am), labels = chr_info$chr_name[i],
      srt = (am * 180 / pi) - 90, adj = c(0.5, 0.5),
      cex = DEFAULT_LABEL_CEX, col = "white", font = 2
    )
  }

  theta <- seq(0, 2*pi, length.out = CIRCLE_RESOLUTION)
  graphics::lines(chr_track_radius[2] * cos(theta), chr_track_radius[2] * sin(theta), col = "black", lwd = 2)
  graphics::lines(chr_track_radius[1] * cos(theta), chr_track_radius[1] * sin(theta), col = "black", lwd = 2)
}

#' @title Draw Grid Lines
#' @keywords internal
draw_grids <- function(track_configs, y_grows_outward) {
  theta <- seq(0, 2 * pi, length.out = CIRCLE_RESOLUTION)
  for (cfg in track_configs) {
    if (is.null(cfg)) next
    for (tick in cfg$yaxis$ticks) {
      r <- map_value_to_radius(tick, cfg$yaxis$lim, cfg$radius_inner, cfg$radius_outer, y_grows_outward)
      if (is.finite(r)) {
        graphics::lines(r * cos(theta), r * sin(theta), col = cfg$grid_color, lwd = cfg$grid_lwd)
      }
    }
  }
}

#' @title Draw Threshold Lines
#' @keywords internal
draw_thresholds <- function(track_configs, y_grows_outward) {
  theta <- seq(0, 2 * pi, length.out = CIRCLE_RESOLUTION)
  for (cfg in track_configs) {
    if (is.null(cfg)) next
    thr <- -log10(cfg$significance_threshold)
    r <- map_value_to_radius(thr, cfg$yaxis$lim, cfg$radius_inner, cfg$radius_outer, y_grows_outward)
    if (is.finite(r)) {
      graphics::lines(r * cos(theta), r * sin(theta), col = cfg$threshold_color, lty = cfg$threshold_lty, lwd = cfg$threshold_lwd)
    }
  }
}

#' @title Draw Y-Axes
#' @keywords internal
draw_yaxis <- function(track_configs, tick_orientation, y_grows_outward) {
  for (cfg in track_configs) {
    if (is.null(cfg)) next
    a <- cfg$axis_position
    graphics::lines(c(cfg$radius_inner * cos(a), cfg$radius_outer * cos(a)),
                    c(cfg$radius_inner * sin(a), cfg$radius_outer * sin(a)),
                    col = cfg$axis_color, lwd = cfg$axis_lwd)

    for (tick in cfg$yaxis$ticks) {
      r <- map_value_to_radius(tick, cfg$yaxis$lim, cfg$radius_inner, cfg$radius_outer, y_grows_outward)
      if (!is.finite(r)) next

      sx <- r * cos(a); sy <- r * sin(a)
      ta <- switch(tick_orientation,
                   "tangential_right" = a + pi / 2,
                   "radial_out"       = a,
                   "radial_in"        = a + pi,
                   "tangential_left"  = a - pi / 2,
                   a - pi / 2 )

      ex <- sx + cfg$tick_length_final * cos(ta)
      ey <- sy + cfg$tick_length_final * sin(ta)
      graphics::lines(c(sx, ex), c(sy, ey), col = cfg$axis_color, lwd = cfg$tick_lwd)

      lx <- ex + cfg$label_offset_final * cos(ta)
      ly <- ey + cfg$label_offset_final * sin(ta)
      graphics::text(lx, ly, labels = tick, adj = c(0, 0.5), cex = cfg$label_cex, col = cfg$axis_color)
    }
  }
}

#' @title Draw All Data Points
#' @keywords internal
draw_all_points <- function(track_configs, linear_result, point_cfg, y_grows_outward) {
  pool <- list()

  for (cfg in track_configs) {
    if (is.null(cfg) || nrow(cfg$data) == 0) next

    td <- cfg$data
    ang <- linear_result$calculated_start_angle +
      (td$plot_position / linear_result$total_len) * linear_result$data_angle_range
    rad <- map_value_to_radius(td$p_value_transformed, cfg$yaxis$lim,
                               cfg$radius_inner, cfg$radius_outer, y_grows_outward)

    is_valid <- is.finite(ang) & is.finite(rad)
    if (!any(is_valid)) next

    td <- td[is_valid, , drop = FALSE]; ang <- ang[is_valid]; rad <- rad[is_valid]

    cex_vals <- calculate_point_sizes(td, cfg, point_cfg)
    alpha_vals <- calculate_point_alphas(td, cfg, point_cfg)

    safe_colors_rgb <- sapply(td$point_color, function(col) {
      valid_col <- validate_color(col, default = "black")
      return(as.vector(grDevices::col2rgb(valid_col, alpha = TRUE)))
    })

    if (nrow(safe_colors_rgb) != 4) {
      stop("Color processing failed: expected 4 rows (RGBA) but got ", nrow(safe_colors_rgb))
    }
    rgb_matrix <- safe_colors_rgb

    final_alpha <- pmin(pmax(alpha_vals * (rgb_matrix[4, ] / 255), 0), 1)
    final_colors <- grDevices::rgb(rgb_matrix[1, ], rgb_matrix[2, ], rgb_matrix[3, ],
                                   alpha = final_alpha * 255, maxColorValue = 255)

    pool[[length(pool) + 1]] <- data.frame(
      x = rad * cos(ang),
      y = rad * sin(ang),
      col = final_colors,
      cex = cex_vals,
      pch = resolve_point_pch(cfg$track_id, point_cfg),
      priority = td$draw_priority,
      stringsAsFactors = FALSE
    )
  }

  if (length(pool) > 0) {
    tryCatch({
      pts <- dplyr::bind_rows(pool)
      pts <- pts[order(pts$priority, decreasing = FALSE), , drop = FALSE]

      valid_idx <- is.finite(pts$x) & is.finite(pts$y) & !is.na(pts$col)
      if (any(valid_idx)) {
        safe_pch <- suppressWarnings(as.numeric(pts$pch[valid_idx]))
        safe_pch[is.na(safe_pch)] <- 19

        graphics::points(pts$x[valid_idx], pts$y[valid_idx],
                         col = pts$col[valid_idx],
                         pch = safe_pch,
                         cex = pts$cex[valid_idx])
      }
    }, error = function(e) {
      warning("An error occurred while drawing data points: ", e$message)
    })
  }
}

#' @title Render the Entire Plot
#' @description Calls all drawing functions in the correct, prioritized order.
#' @keywords internal
render_plot <- function(linear_result, track_configs, layout_cfg, axis_grid_cfg, point_cfg) {

  graphics::par(mar = c(0.2, 0.2, 0.2, 0.2), xpd = TRUE)
  graphics::plot(NULL, xlim = c(-1.2, 1.2), ylim = c(-1.2, 1.2), type = "n", axes = FALSE, xlab = "", ylab = "", asp = 1)

  draw_chromosome_track(linear_result, layout_cfg$chr_track_radius)

  layers <- data.frame(
    layer = names(layout_cfg$layer_priorities),
    prio  = layout_cfg$layer_priorities,
    tie   = rank(-layout_cfg$layer_priorities, ties.method = "first"),
    stringsAsFactors = FALSE
  )
  layers <- layers[order(layers$prio, layers$tie, decreasing = TRUE), ]

  for (layer_name in layers$layer) {
    if (layer_name == "grid") {
      draw_grids(track_configs, axis_grid_cfg$y_grows_outward)
    } else if (layer_name == "thresholds") {
      draw_thresholds(track_configs, axis_grid_cfg$y_grows_outward)
    } else if (layer_name == "points") {
      draw_all_points(track_configs, linear_result, point_cfg, axis_grid_cfg$y_grows_outward)
    } else if (layer_name == "yaxis") {
      draw_yaxis(track_configs, axis_grid_cfg$tick_orientation, axis_grid_cfg$y_grows_outward)
    }
  }
}

################################################################################
### FILE END: plotting.R
################################################################################