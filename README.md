Manbarout
================

<!-- README.md is generated from README.Rmd. Please edit that file -->

# Manbarout

[![R](https://img.shields.io/badge/R-%E2%89%A53.5-blue.svg)](https://www.r-project.org/)
[![License:
MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub
issues](https://img.shields.io/github/issues/hzauhuangxianzhe/Manbarout)](https://github.com/hzauhuangxianzhe/Manbarout/issues)

**Universal Circular Manhattan Plots for Genomic Data Visualization**

Manbarout creates highly customizable, multi-track circular Manhattan
plots for genomic association studies including GWAS, QTL mapping, and
other genomic analyses.

## Features

- Multi-track visualization in concentric circular tracks
- Fine-grained control over colors, point sizes, and transparency
- Publication-ready outputs (JPG, PNG, PDF, TIFF)
- Smart Y-axis scaling with automatic tick placement
- Point priority system for overlapping data
- Adjustable chromosome compression

## Installation

``` r
# Install from GitHub
devtools::install_github("hzauhuangxianzhe/Manbarout")
```

## Quick Start

``` r
library(Manbarout)

# Load example data
data(chromosome_df_cotton)
data(track_df_cotton)
data(data_df_cotton)

# Create basic plot
result <- Manbarout(
    chromosome_df = chromosome_df_cotton,
    track_df = track_df_cotton,
    data_df = data_df_cotton
)
```

## Example Output

The package includes example data from a *Gossypium hirsutum* (cotton)
QTL study with three tracks:

``` r
# Load package and data
library(Manbarout)
data(chromosome_df_cotton)
data(track_df_cotton)
data(data_df_cotton)

# Chromosome information
head(chromosome_df_cotton, 3)
#>     chr_id chr_name chr_length display_order chr_color
#> 1 HC04_D13      D13   65092848             1   #65A4CF
#> 2 HC04_D12      D12   64840153             2   #65A4CF
#> 3 HC04_D11      D11   73407149             3   #65A4CF

# Track configuration  
track_df_cotton
#>   track_id track_name track_order radius_inner radius_outer
#> 1     gene       eQTL           1         0.20         0.40
#> 2      tad    TAD-QTL           2         0.45         0.65
#> 3     loop   Loop-QTL           3         0.70         0.90
#>   significance_threshold threshold_color threshold_lty threshold_lwd axis_color
#> 1                   0.05         #D43F3A             2             1      black
#> 2                   0.01         #D43F3A             2             1      black
#> 3                   0.01         #D43F3A             2             1      black
#>   axis_lwd axis_position tick_length tick_lwd label_cex label_offset grid_color
#> 1        1      1.570796       0.015      1.2       0.4        0.015    #F0F0F0
#> 2        1      1.570796       0.015      1.2       0.4        0.015    #F0F0F0
#> 3        1      1.570796       0.015      1.2       0.4        0.015    #F0F0F0
#>   grid_lwd
#> 1        1
#> 2        1
#> 3        1

# Sample data points
head(data_df_cotton, 3)
#>    point_id track_id   chr_id position     p_value point_color draw_priority
#> 1  1_890131     gene HC04_A01   890131 0.141079000     #CCCCCC             2
#> 2  1_433803     gene HC04_A01   433803 0.000705982     #FFD700             2
#> 3 1_1192478     gene HC04_A01  1192478 0.376262000     #CCCCCC             2
```

### Generated Plot

When you run the example code above, it generates a circular Manhattan
plot showing: - **eQTL track** (outer): Expression QTLs in red/gray -
**TAD-QTL track** (middle): Topologically Associated Domain QTLs in
green/gray  
- **Loop-QTL track** (inner): Chromatin Loop QTLs in blue/gray

The plot displays 26 cotton chromosomes (D13-D01, A13-A01) with
significance thresholds and grid lines for each track.

<figure>
<img src="man/figures/cotton_example_plot.png" alt="Example Plot" />
<figcaption aria-hidden="true">Example Plot</figcaption>
</figure>

*Figure: Multi-track circular Manhattan plot showing eQTL, TAD-QTL, and
Loop-QTL results across the cotton genome*

## Advanced Usage

``` r
# Custom configuration
config <- list(
    geometry = list(
        y_grows_outward = FALSE,
        chr_compression = 0.6
    ),
    output = list(
        output_format = "png",
        plot_width = 10,
        plot_height = 10,
        dpi = 300
    ),
    points = list(
        size_mode = "by_significance",
        alpha_mode = "by_value"
    )
)

# Generate plot with custom settings
result <- Manbarout(
    chromosome_df = chromosome_df_cotton,
    track_df = track_df_cotton,
    data_df = data_df_cotton,
    config = config
)
```

## Data Requirements

**Chromosome DataFrame:** - `chr_id`: Chromosome identifier -
`chr_name`: Display name  
- `chr_length`: Length in base pairs - `display_order`: Plotting order -
`chr_color`: Color code

**Track DataFrame:** - `track_id`: Track identifier - `track_name`:
Display name - `track_order`: Track order (innermost to outermost) -
`radius_inner`, `radius_outer`: Track boundaries (0-1) -
`significance_threshold`: P-value threshold

**Data DataFrame:** - `point_id`: Point identifier - `track_id`: Track
assignment - `chr_id`: Chromosome location - `position`: Genomic
position - `p_value`: Association p-value - `point_color`: Point color -
`draw_priority`: Drawing order (optional)

## Citation

    Huang Xianzhe (2024). Manbarout: Universal Circular Manhattan Plots for Genomic Data 
    Visualization. R package version 1.0.0. 
    https://github.com/hzauhuangxianzhe/Manbarout

## License

MIT License. See [LICENSE](LICENSE) file for details.

## Issues and Support

- [GitHub Issues](https://github.com/hzauhuangxianzhe/Manbarout/issues)
- Documentation: `?Manbarout`
