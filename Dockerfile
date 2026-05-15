# ecoty-core — 方案 A：scRNA Discovery + Bulk Recovery（两条 qmd）共用 EcoTyper R 栈
# 基底：scrna-base；安装 R包汇总.md 中与 Discovery / Bulk 并集相关的 CRAN/Bioc 包。
# HiClimR 依赖 NetCDF（ncdf4）；Bulk CustomDiscovery 需 unzip。
# 运行时仍须挂载或 COPY EcoTyper 源码树至 ECOTYPER_ECOTYPER_DIR（含 pipeline、Carcinoma/Lymphoma 等）。
#
# 构建示例：
#   docker build -t quay.io/1733295510/ecoty-core:V1.0.0 .

FROM quay.io/1733295510/scrna-base:V1.0.1

LABEL maintainer="1733295510 <1733295510@qq.com>"
LABEL org.opencontainers.image.title="ecoty-core"
LABEL org.opencontainers.image.description="EcoTyper: Discovery + Bulk Recovery qmd layer (NMF, ComplexHeatmap, HiClimR, etc.)."

ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8
ENV ECOTYPER_ECOTYPER_DIR=/opt/ecotyper

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      libnetcdf-dev \
      unzip \
 && rm -rf /var/lib/apt/lists/*

# circlize / NMF 版本与组织内 scRNA-communication 等镜像对齐思路一致；其余走 CRAN 当前兼容版本。
# matrixTests：EcoTyper scRNA pipeline（state_discovery_scRNA_filter_genes / doDE）依赖，缺则 Step 1 失败、无法生成 Ecotypes。
RUN R -e "install.packages(c( \
      'config', 'argparse', 'HiClimR', 'doParallel', \
      'plyr', 'colorspace', 'cowplot', 'cluster', 'yaml', \
      'matrixTests' \
    ), repos = 'https://cloud.r-project.org')"

RUN R -e "remotes::install_version('circlize', '0.4.17', repos = 'https://cloud.r-project.org', upgrade = 'never')"

RUN R -e "remotes::install_version('NMF', '0.28', repos = 'https://cloud.r-project.org', upgrade = 'never')"

RUN R -e "BiocManager::install(c('ComplexHeatmap', 'Biobase'), ask = FALSE, update = FALSE)"

RUN R -e " \
  suppressPackageStartupMessages({ \
    library(config); library(argparse); library(HiClimR); library(doParallel); \
    library(NMF); library(plyr); library(reshape2); library(cowplot); \
    library(colorspace); library(cluster); library(viridis); \
    library(ComplexHeatmap); library(Biobase); library(circlize); library(yaml); \
    library(matrixTests); \
    library(RColorBrewer); library(ggplot2); library(parallel); \
  }); \
  cat('ecoty-core OK\n') \
"

WORKDIR /work
