Manbarout
================

<!-- README.md is generated from README.Rmd. Please edit that file -->

# Manbarout 🧬

[![R](https://img.shields.io/badge/R-%E2%89%A53.5-blue.svg)](https://www.r-project.org/)
[![License:
MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub
issues](https://img.shields.io/github/issues/hzauhuangxianzhe/Manbarout)](https://github.com/hzauhuangxianzhe/Manbarout/issues)
[![GitHub
stars](https://img.shields.io/github/stars/hzauhuangxianzhe/Manbarout)](https://github.com/hzauhuangxianzhe/Manbarout/stargazers)

**Universal Circular Manhattan Plots for Genomic Data Visualization**

Manbarout is a powerful R package that creates highly customizable,
multi-track circular Manhattan plots for genomic association studies
including GWAS, QTL mapping, and other genomic analyses. The package
provides publication-ready visualizations with fine-grained control over
aesthetics, multiple output formats, and advanced features like point
priority systems for overlapping data.

## ✨ Features

- **Multi-track visualization**: Display multiple datasets (e.g., eQTL,
  TAD-QTL, Loop-QTL) in concentric circular tracks
- **Highly customizable**: Fine-grained control over colors, point
  sizes, transparency, and layout parameters
- **Publication-ready outputs**: Support for JPG, PNG, PDF, and TIFF
  formats with customizable DPI
- **Smart scaling**: Automatic or manual Y-axis configuration with
  intelligent tick placement
- **Point priority system**: Control drawing order for overlapping data
  points
- **Chromosome compression**: Adjustable chromosome length compression
  for optimal visualization
- **Flexible styling**: Per-track configuration of thresholds, grids,
  and aesthetic parameters

## 📦 Installation

Install Manbarout directly from GitHub using `devtools`:

``` r
# Install devtools if you haven't already
if (!requireNamespace("devtools", quietly = TRUE)) {
    install.packages("devtools")
}

# Install Manbarout from GitHub
devtools::install_github("hzauhuangxianzhe/Manbarout")
```

### Dependencies

Manbarout requires the following R packages: - `dplyr` (\>= 1.0.0) -
`stringr` (\>= 1.4.0)

## 🚀 Quick Start

Here’s a simple example using the built-in cotton genome dataset:

``` r
library(Manbarout)

# Load example data
data(chromosome_df_cotton)
data(track_df_cotton)
data(data_df_cotton)

# Create a basic circular Manhattan plot
result <- Manbarout(
    chromosome_df = chromosome_df_cotton,
    track_df = track_df_cotton,
    data_df = data_df_cotton
)
```

## 📊 Example Data Structure

The package includes comprehensive example datasets from a *Gossypium
hirsutum* (cotton) QTL study:

### Chromosome Data (`chromosome_df_cotton`)

``` r
head(chromosome_df_cotton)
#>     chr_id chr_name chr_length display_order chr_color
#> 1 HC04_D13      D13   60341370             1   #FF6B6B
#> 2 HC04_D12      D12   59595494             2   #4ECDC4
#> 3 HC04_D11      D11   65782267             3   #45B7D1
#> 4 HC04_D10      D10   51950379             4   #96CEB4
#> 5 HC04_D09      D09   49917036             5   #FFEAA7
#> 6 HC04_D08      D08   62542751             6   #DDA0DD
```

### Track Configuration (`track_df_cotton`)

``` r
head(track_df_cotton)
#>   track_id track_name track_order radius_inner radius_outer significance_threshold
#> 1     gene       eQTL           1         0.60         0.75              1.00e-05
#> 2      tad    TAD-QTL           2         0.45         0.60              1.00e-04
#> 3     loop   Loop-QTL           3         0.30         0.45              1.00e-03
```

### Data Points (`data_df_cotton`)

``` r
head(data_df_cotton)
#>           point_id track_id    chr_id  position      p_value point_color draw_priority
#> 1 CotAD_01_00001_G     gene HC04_D13   1000000 3.245e-06    #FF4444            10
#> 2 CotAD_01_00002_G     gene HC04_D13   2000000 8.932e-05    #888888            50
#> 3 CotAD_01_00003_T      tad HC04_D13   1500000 2.156e-05    #44FF44            20
#> 4 CotAD_01_00004_L     loop HC04_D13   2500000 5.432e-04    #4444FF            30
```

## 🎨 Advanced Customization

### Custom Configuration Example

``` r
# Define advanced plot configuration
custom_config <- list(
    geometry = list(
        inter_chr_gap = 3e7,           # Gap between chromosomes
        chr_compression = 0.6,          # Chromosome length compression
        y_grows_outward = FALSE         # Y-axis direction
    ),
    output = list(
        output_file = "my_manhattan_plot",
        output_format = "png",
        plot_width = 10,
        plot_height = 10,
        dpi = 300
    ),
    points = list(
        size_mode = "by_significance", # or "fixed", "by_value"
        cex = 0.5,
        size_range = c(0.3, 1.0),
        alpha_mode = "by_value",
        alpha_range = c(0.4, 1.0)
    ),
    yaxis = list(
        y_ticks = list(
            gene = c(0, 2, 4, 6, 8),  # Custom ticks for eQTL track
            default = NULL             # Auto-generate for others
        ),
        tick_orientation = "tangential_left"
    ),
    layer_priority = list(
        grid = 100,
        thresholds = 60,
        points = 10,
        yaxis = 1
    )
)

# Generate the plot with custom configuration
result <- Manbarout(
    chromosome_df = chromosome_df_cotton,
    track_df = track_df_cotton,
    data_df = data_df_cotton,
    config = custom_config
)
```

### Per-Track Styling

``` r
# Example track configuration with custom styling
track_df_styled <- data.frame(
    track_id = c("gwas", "eqtl", "metab"),
    track_name = c("GWAS", "eQTL", "mQTL"),
    track_order = c(1, 2, 3),
    radius_inner = c(0.7, 0.5, 0.3),
    radius_outer = c(0.85, 0.65, 0.45),
    significance_threshold = c(5e-8, 1e-5, 1e-4),
    threshold_color = c("red", "blue", "green"),
    grid_color = c("#F0F0F0", "#E8F4FF", "#F0FFF0"),
    axis_color = c("black", "darkblue", "darkgreen")
)
```

## 📋 Input Data Requirements

### Chromosome DataFrame

- **chr_id**: Unique chromosome identifier
- **chr_name**: Display name for the chromosome
- **chr_length**: Chromosome length in base pairs
- **display_order**: Integer order for chromosome arrangement
- **chr_color**: Color for chromosome track

### Track DataFrame

- **track_id**: Unique track identifier
- **track_name**: Display name for the track
- **track_order**: Integer order for track arrangement (innermost to
  outermost)
- **radius_inner**: Inner radius of the track (0.0 to 1.0)
- **radius_outer**: Outer radius of the track (0.0 to 1.0)
- **significance_threshold**: P-value threshold for significance line

### Data DataFrame

- **point_id**: Unique identifier for each data point
- **track_id**: Track assignment for the data point
- **chr_id**: Chromosome location
- **position**: Genomic position in base pairs
- **p_value**: Association p-value
- **point_color**: Color for the data point
- **draw_priority** (optional): Drawing priority (lower values drawn on
  top)

## 🎯 Use Cases

Manbarout is perfect for:

- **GWAS results**: Visualize genome-wide association studies across
  multiple traits
- **QTL mapping**: Display quantitative trait loci from linkage or
  association mapping
- **Multi-omics integration**: Combine results from genomics,
  transcriptomics, and metabolomics
- **Comparative genomics**: Compare association patterns across species
  or populations
- **Functional genomics**: Visualize eQTL, pQTL, and other molecular
  QTLs

## 📚 Citation

If you use Manbarout in your research, please cite:

    Huang Xianzhe (2024). Manbarout: Universal Circular Manhattan Plots for Genomic Data 
    Visualization. R package version 1.0.0. 
    https://github.com/hzauhuangxianzhe/Manbarout

## 🤝 Contributing

We welcome contributions to Manbarout! Please see our [Contributing
Guidelines](CONTRIBUTING.md) for details on:

- Reporting bugs
- Suggesting enhancements
- Submitting pull requests
- Code style guidelines

### Development Setup

``` r
# Clone the repository
git clone https://github.com/hzauhuangxianzhe/Manbarout.git
cd Manbarout

# Install development dependencies
devtools::install_dev_deps()

# Run tests
devtools::test()

# Check package
devtools::check()
```

## 📄 License

Manbarout is released under the MIT License. See [LICENSE](LICENSE) file
for details.

## 🐛 Bug Reports and Feature Requests

Please use the [GitHub
Issues](https://github.com/hzauhuangxianzhe/Manbarout/issues) page to:

- Report bugs
- Request new features
- Ask questions about usage
- Suggest improvements

When reporting bugs, please include: - Your R version
(`sessionInfo()`) - Manbarout version - Minimal reproducible example -
Error messages (if any)

## 📞 Support

- **Documentation**: See function help pages (`?Manbarout`)
- **Issues**: [GitHub
  Issues](https://github.com/hzauhuangxianzhe/Manbarout/issues)
- **Discussions**: [GitHub
  Discussions](https://github.com/hzauhuangxianzhe/Manbarout/discussions)

## 🔗 Related Packages

- **qqman**: Traditional Manhattan and Q-Q plots

- ## **CMplot**: Circular Manhattan plots with different features

**Made with ❤️ for the genomics community**
