
<!-- README.md is generated from README.Rmd. Please edit that file -->

# Manbarout

[![R](https://img.shields.io/badge/R-%E2%89%A54.0-blue.svg)](https://www.r-project.org/)
[![License:
MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub
issues](https://img.shields.io/github/issues/hzauhuangxianzhe/Manbarout)](https://github.com/hzauhuangxianzhe/Manbarout/issues)
[![GitHub
stars](https://img.shields.io/github/stars/hzauhuangxianzhe/Manbarout)](https://github.com/hzauhuangxianzhe/Manbarout/stargazers)

**通用圆形曼哈顿图R包 - 基因组数据可视化的专业工具**

Manbarout是一个专为基因组数据可视化设计的R包，能够生成高质量的多轨道圆形曼哈顿图。该包采用模块化的控制函数架构，提供直观且功能强大的API接口，支持高度自定义的绘图参数配置。

## 核心特性

- **模块化架构**: 通过控制函数分组管理参数，逻辑清晰
- **高度可定制**: 支持轨道布局、颜色样式、坐标轴等全面配置  
- **多轨道支持**: 可同时展示多种类型的基因组关联数据
- **专业输出**: 支持多种高质量图像格式，适合科研出版
- **性能优化**: 针对大规模基因组数据进行了优化处理

## 安装

``` r
# 从GitHub安装
devtools::install_github("hzauhuangxianzhe/Manbarout")

# 加载包
library(Manbarout)
```

## 快速开始

``` r
library(Manbarout)

# 加载示例数据
data(chromosome_df_cotton)
data(data_df_cotton)

# 基础绘图
result <- Manbarout(
  chromosome_df = chromosome_df_cotton,
  data_df = data_df_cotton,
  tracks = manbar_control_tracks(
    ids = c("gene", "tad", "loop"),
    names = c("基因QTL", "域QTL", "环QTL"),
    significance_thresholds = c(0.05, 0.01, 0.001)
  )
)
```

## 数据要求

### chromosome_df (必需)

包含染色体信息的数据框，需要以下列： - `chr_id` - 染色体唯一标识符 -
`chr_name` - 染色体显示名称  
- `display_order` - 排列顺序 - `chr_color` - 显示颜色 - `chr_length` -
染色体长度(bp)，可选，如未提供将自动计算

### data_df (必需)

包含数据点信息的数据框，需要以下列： - `point_id` - 数据点唯一标识符 -
`track_id` - 轨道标识符 - `chr_id` - 染色体标识符  
- `position` - 染色体位置(bp) - `p_value` - P值 (0,1\] - `point_color` -
点颜色 - `draw_priority` - 绘制优先级(可选)

## 参数配置

Manbarout使用模块化的控制函数来管理参数：

### 布局控制: `manbar_control_layout()`

- `inter_chr_gap` - 染色体间间隙大小
- `chr_compression` - 染色体长度压缩比例(0-1)
- `chr_track_radius` - 染色体标签环半径范围
- `layer_priorities` - 图层绘制优先级

### 轨道控制: `manbar_control_tracks()`

- `ids` (必需) - 轨道标识符向量
- `names` (必需) - 轨道显示名称
- `significance_thresholds` (必需) - 各轨道显著性阈值
- `data_track_radius` - 数据轨道总区域
- `track_radii` - 手动指定各轨道半径

### 轴线网格控制: `manbar_control_axis_grid()`

- `axis_positions` - Y轴位置(弧度)
- `y_grows_outward` - Y值增长方向
- `y_ticks` - 自定义Y轴刻度
- `tick_orientation` - 刻度方向
- 各种样式参数(颜色、宽度、大小等)

### 数据点控制: `manbar_control_points()`

- `pch` - 点形状
- `size_mode` - 大小模式(“fixed”, “by_value”, “by_significance”)
- `alpha_mode` - 透明度模式
- 相关的大小和透明度范围参数

### 输出控制: `manbar_control_output()`

- `file` - 输出文件名
- `format` - 输出格式(png, jpg, pdf, tiff)
- `width/height` - 图像尺寸
- `dpi` - 分辨率

## 高级用法示例

``` r
# 自定义配置示例
result <- Manbarout(
  chromosome_df = chromosome_df_cotton,
  data_df = data_df_cotton,
  
  # 轨道配置
  tracks = manbar_control_tracks(
    ids = c("gene", "tad"),
    names = c("基因QTL", "域QTL"),
    significance_thresholds = c(0.05, 0.01),
    track_radii = list(c(0.7, 0.9), c(0.4, 0.6))
  ),
  
  # 布局配置
  layout = manbar_control_layout(
    inter_chr_gap = 2e7,
    chr_compression = 0.8
  ),
  
  # 数据点配置
  points = manbar_control_points(
    size_mode = "by_significance",
    alpha_mode = "by_value"
  ),
  
  # 输出配置
  output = manbar_control_output(
    file = "my_plot",
    format = "pdf",
    width = 10,
    height = 10
  )
)
```

## 示例数据

包内置了来自*Gossypium
hirsutum*(棉花)的QTL研究示例数据，包含三个轨道的基因组关联数据。

## 系统要求

- R版本 ≥ 4.0.0
- 必需包：dplyr, grDevices, graphics

## 引用

    Xianzhe Huang (2025). Manbarout: Universal Circular Manhattan Plots for Genomic Data 
    Visualization. R package version 1.1.0. 
    https://github.com/hzauhuangxianzhe/Manbarout

## 许可证

MIT License

## 获取帮助

- [GitHub
  Issues](https://github.com/hzauhuangxianzhe/Manbarout/issues) -
  问题报告和功能请求
- 文档: `?Manbarout` - 查看详细帮助
- 示例: `vignette("getting-started", package = "Manbarout")` -
  查看入门指南
