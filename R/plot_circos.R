# FILE: R/plot_circos.R

#-------------------------------------------------------------------------------
# 1. Internal Helper Functions (not exported to the user)
#-------------------------------------------------------------------------------

#' Calculate Smart Y-axis Ticks
#' @noRd
setup_smart_yaxis <- function(df, n_ticks = 5) {
  values <- df$value[is.finite(df$value)]
  if(length(values) == 0) return(list(lim = c(0, 10), ticks = seq(0, 10, 2)))
  data_max <- max(values, na.rm = TRUE)
  y_max <- ceiling(data_max / 5) * 5
  if(y_max < data_max) y_max <- ceiling(data_max / 2) * 2
  ticks <- pretty(c(0, y_max), n = n_ticks)
  list(lim = c(0, max(ticks)), ticks = ticks)
}

#' Draw a Sector of an Annulus
#' @noRd
draw_sector <- function(start_angle, end_angle, r_inner, r_outer, col, border = NA) {
  theta <- seq(start_angle, end_angle, length.out = 100)
  graphics::polygon(c(r_outer * cos(theta), rev(r_inner * cos(theta))),
                    c(r_outer * sin(theta), rev(r_inner * sin(theta))),
                    col = col, border = border)
}


#-------------------------------------------------------------------------------
# 2. Core Plotting Function (exported to the user)
#-------------------------------------------------------------------------------

#' Plot a Customizable Circular Manhattan Plot
#'
#' @description
#' This function generates a circular Manhattan plot with support for multiple data tracks.
#' Users provide processed data frames, and the function handles all coordinate
#' transformations and plotting tasks.
#'
#' @param track_data A named list where each element is a data frame representing a data track.
#'   Each data frame must contain the columns 'chr' (chromosome name), 'pos' (physical position),
#'   'value' (the value to be plotted on the y-axis), and 'color_group' (a character string for color mapping).
#' @param chromosome_info A data frame defining the chromosome information and their order in the plot.
#'   Must contain the columns 'chr_name' and 'chr_length'. The row order determines the plotting order.
#' @param track_radii A named list specifying the inner and outer radius for each data track,
#'   e.g., `list(gene=c(0.2, 0.4), tad=c(0.45, 0.65))`. The names must correspond to the names in `track_data`.
#' @param track_thresholds A named list specifying the value for a threshold line in each track, e.g., `list(gene=1.3, tad=2)`.
#' @param color_mapping A named character vector to map 'color_group' strings to actual color values,
#'   e.g., `c(Red="#D43F3A", Grey="#CCCCCC")`.
#' @param point_order A character vector specifying the plotting order of color groups. Points plotted later will be on top.
#' @param chr_track_radius A numeric vector of length 2 specifying the inner and outer radius for the chromosome track, e.g., `c(0.93, 1.0)`.
#' @param chr_color The fill color for the chromosome track sectors.
#' @param inter_chr_gap A numeric value for the size of the gap between chromosomes, in base pairs.
#' @param output_filename A character string giving the name of the output file. If `NULL`, the plot is drawn to the current graphics device.
#' @param output_device The output format, one of "jpeg", "png", "tiff", or "pdf".
#' @param width Numeric, the width of the graphics device.
#' @param height Numeric, the height of the graphics device.
#' @param res Numeric, the nominal resolution in ppi for non-vector formats.
#'
#' @importFrom dplyr %>% left_join mutate arrange filter select lag rename
#' @importFrom graphics par plot lines points text
#' @importFrom grDevices jpeg png tiff pdf dev.off
#' @importFrom rlang .data
#' @importFrom utils globalVariables
#'
#' @return Invisibly returns `NULL`. The function generates a plot as a side effect.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # 1. Prepare chromosome information (row order determines plot order)
#' chrom_info <- data.frame(
#'   chr_name = paste0("chr", 1:5),
#'   chr_length = c(100, 90, 80, 70, 60)
#' )
#'
#' # 2. Prepare data for two tracks
#' set.seed(123)
#' track1_df <- data.frame(
#'   chr = sample(paste0("chr", 1:5), 100, replace = TRUE),
#'   pos = round(runif(100, 1, 100)),
#'   value = runif(100, 0, 10),
#'   color_group = sample(c("high", "low"), 100, replace = TRUE)
#' )
#' track2_df <- data.frame(
#'   chr = sample(paste0("chr", 1:5), 100, replace = TRUE),
#'   pos = round(runif(100, 1, 100)),
#'   value = runif(100, 0, 15),
#'   color_group = sample(c("high", "low"), 100, replace = TRUE)
#' )
#'
#' # 3. Organize tracks into a named list
#' track_list <- list(genes = track1_df, snps = track2_df)
#'
#' # 4. Set plotting parameters
#' radii <- list(genes = c(0.5, 0.7), snps = c(0.75, 0.95))
#' thresholds <- list(genes = 8, snps = 12)
#' colors <- c(high = "red", low = "grey")
#' p_order <- c("low", "high")
#'
#' # 5. Call the plotting function
#' plot_circos(
#'   track_data = track_list,
#'   chromosome_info = chrom_info,
#'   track_radii = radii,
#'   track_thresholds = thresholds,
#'   color_mapping = colors,
#'   point_order = p_order,
#'   output_filename = "example_plot.png"
#' )
#' }
plot_circos <- function(track_data,
                        chromosome_info,
                        track_radii,
                        track_thresholds,
                        color_mapping,
                        point_order,
                        chr_track_radius = c(0.95, 1.0),
                        chr_color = "#4297D8",
                        inter_chr_gap = 3e6,
                        output_filename = NULL,
                        output_device = "png",
                        width = 6, height = 6, res = 300) {

  # --- 1. Argument Validation ---
  if(!all(c("chr_name", "chr_length") %in% names(chromosome_info))) {
    stop("chromosome_info must contain 'chr_name' and 'chr_length' columns.")
  }
  if(!identical(sort(names(track_data)), sort(names(track_radii)))) {
    stop("The names of 'track_data' and 'track_radii' must match perfectly.")
  }

  # --- 2. Genome Linearization ---
  chr_info <- chromosome_info %>%
    dplyr::rename(chr = "chr_name", original_len = "chr_length") %>%
    dplyr::mutate(
      chr_len_gap = .data$original_len + inter_chr_gap,
      cumulative_pos = cumsum(as.numeric(.data$chr_len_gap)),
      start_pos = dplyr::lag(.data$cumulative_pos, default = 0),
      end_pos = .data$start_pos + .data$original_len,
      mid_pos = .data$start_pos + .data$original_len / 2
    )

  total_len <- max(chr_info$cumulative_pos)
  angle_range <- 2 * pi
  start_angle <- pi/2 # Start from the 12 o'clock position

  processed_track_data <- lapply(track_data, function(df) {
    df %>%
      dplyr::left_join(dplyr::select(chr_info, "chr", "start_pos"), by = "chr") %>%
      dplyr::mutate(abs_pos = .data$start_pos + .data$pos) %>%
      dplyr::select(-.data$start_pos)
  })

  # --- 3. Dynamically build track information ---
  tracks_info_internal <- list()
  for (name in names(processed_track_data)) {
    tracks_info_internal[[name]] <- list(
      name = name,
      df = processed_track_data[[name]],
      yaxis = setup_smart_yaxis(processed_track_data[[name]]),
      radius = track_radii[[name]],
      threshold = if (name %in% names(track_thresholds)) track_thresholds[[name]] else NULL,
      axis_color = "black"
    )
  }

  # --- 4. Initialize Graphics Device ---
  if (!is.null(output_filename)) {
    switch(output_device,
           "jpeg" = grDevices::jpeg(output_filename, width=width, height=height, units="in", res=res),
           "png"  = grDevices::png(output_filename, width=width, height=height, units="in", res=res),
           "tiff" = grDevices::tiff(output_filename, width=width, height=height, units="in", res=res),
           "pdf"  = grDevices::pdf(output_filename, width=width, height=height)
    )
  }
  graphics::par(mar = c(0.2, 0.2, 0.2, 0.2), xpd = TRUE)
  graphics::plot(NULL, xlim=c(-1.1, 1.1), ylim=c(-1.1, 1.1), type="n", axes=FALSE, xlab="", ylab="", asp=1)

  # --- 5. Layered Plotting ---

  # a. Draw chromosomes
  for (i in 1:nrow(chr_info)) {
    s_angle <- start_angle - (chr_info$start_pos[i] / total_len) * angle_range
    e_angle <- start_angle - (chr_info$end_pos[i] / total_len) * angle_range
    m_angle <- start_angle - (chr_info$mid_pos[i] / total_len) * angle_range
    draw_sector(e_angle, s_angle, chr_track_radius[1], chr_track_radius[2], chr_color, border = "black")
    graphics::text((chr_track_radius[1] + chr_track_radius[2]) / 2 * cos(m_angle),
                   (chr_track_radius[1] + chr_track_radius[2]) / 2 * sin(m_angle),
                   labels = chr_info$chr[i], srt = (m_angle * 180 / pi) - 90,
                   adj = c(0.5, 0.5), cex = 0.6, col = "white", font = 2)
  }

  # b. Draw grid lines
  theta <- seq(0, 2 * pi, length.out = 300)
  for (track in tracks_info_internal) {
    for (tick in track$yaxis$ticks) {
      r <- track$radius[1] + (track$radius[2] - track$radius[1]) * (tick - track$yaxis$lim[1]) / (track$yaxis$lim[2] - track$yaxis$lim[1])
      if (r >= track$radius[1] && r <= track$radius[2]) {
        graphics::lines(r * cos(theta), r * sin(theta), col = "#F0F0F0", lwd = 1)
      }
    }
    if (!is.null(track$threshold)) {
      r_thresh <- track$radius[1] + (track$radius[2] - track$radius[1]) * (track$threshold - track$yaxis$lim[1]) / (track$yaxis$lim[2] - track$yaxis$lim[1])
      if (r_thresh >= track$radius[1] && r_thresh <= track$radius[2]) {
        graphics::lines(r_thresh * cos(theta), r_thresh * sin(theta), col = "black", lty = 2, lwd = 1)
      }
    }
  }

  # c. Draw data points
  for (track in tracks_info_internal) {
    df_clean <- track$df %>% dplyr::filter(is.finite(.data$value))
    angles <- start_angle - (df_clean$abs_pos / total_len) * angle_range
    radii  <- track$radius[1] + (track$radius[2] - track$radius[1]) * (df_clean$value - track$yaxis$lim[1]) / (track$yaxis$lim[2] - track$yaxis$lim[1])

    valid_idx <- radii >= track$radius[1] & radii <= track$radius[2]
    x_coords <- (radii * cos(angles))[valid_idx]
    y_coords <- (radii * sin(angles))[valid_idx]
    colors_to_plot <- color_mapping[df_clean$color_group[valid_idx]]

    df_plot <- data.frame(x=x_coords, y=y_coords, color=colors_to_plot, group=df_clean$color_group[valid_idx])

    for (layer in point_order) {
      subset_data <- df_plot[df_plot$group == layer, ]
      if(nrow(subset_data) > 0) {
        graphics::points(subset_data$x, subset_data$y, col = as.character(subset_data$color), pch = 19, cex = 0.4)
      }
    }
  }

  # d. Draw Y-axes
  y_axis_angle <- pi/2
  for (track in tracks_info_internal) {
    graphics::lines(c(track$radius[1] * cos(y_axis_angle), track$radius[2] * cos(y_axis_angle)),
                    c(track$radius[1] * sin(y_axis_angle), track$radius[2] * sin(y_axis_angle)),
                    col = track$axis_color, lwd = 1)
    for (tick in track$yaxis$ticks) {
      if(tick >= track$yaxis$lim[1] && tick <= track$yaxis$lim[2]) {
        r_tick <- track$radius[1] + (track$radius[2] - track$radius[1]) * (tick - track$yaxis$lim[1]) / (track$yaxis$lim[2] - track$yaxis$lim[1])
        graphics::lines(c(r_tick * cos(y_axis_angle), r_tick * cos(y_axis_angle) + 0.01),
                        c(r_tick * sin(y_axis_angle), r_tick * sin(y_axis_angle)),
                        col = track$axis_color, lwd = 1.5)
        graphics::text(r_tick * cos(y_axis_angle) + 0.015, r_tick * sin(y_axis_angle),
                       labels = tick, adj = c(0, 0.5), cex = 0.35, col = track$axis_color)
      }
    }
  }


  # --- 6. Close Graphics Device ---
  if (!is.null(output_filename)) {
    grDevices::dev.off()
  }

  cat("Plotting complete.\n")
  return(invisible(NULL))
}
