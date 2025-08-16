# =============================================================================
# Visual Cortex fMRI Analysis Using CIFTI and GIFTI Data in R
# =============================================================================
# Author: Sara Sanchez-Alonso
# Description: This script performs block-averaged percent signal change (PSC)
# analysis of BOLD data in the visual cortex using dtseries.nii, dlabel.nii,
# and surface GIFTI files. It also identifies top vertices/parcels based on
# response characteristics such as peak PSC, latency, and AUC.
# =============================================================================

# -----------------------------------------------------------------------------
# 1. Load Required Libraries
# -----------------------------------------------------------------------------
library(ciftiTools)     # For reading CIFTI files
library(gifti)          # For surface geometry
library(rgl)            # For 3D visualization
library(ggplot2)        # For plotting
library(ggpubr)         # For enhanced ggplot features
library(RColorBrewer)   # For color palettes

# -----------------------------------------------------------------------------
# 2. Set Paths and Load Data
# -----------------------------------------------------------------------------
ciftiTools.setOption('wb_path', "/Applications/workbench")
setwd("...")  # Update with your working directory

# Load BOLD dtseries data
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")
dt <- add_surf(dt,
               surfL = ciftiTools.files()$surf["left"],
               surfR = ciftiTools.files()$surf["right"])

# Load label key and parcellation (dlabel) files
label_key <- read.table("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt",
                        sep = "\t", header = TRUE, stringsAsFactors = FALSE)
dlabel <- read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")

# -----------------------------------------------------------------------------
# 3. Define Experimental Timing Parameters
# -----------------------------------------------------------------------------
TR <- 0.8                # Repetition time (in seconds)
cycle_sec <- 30         # Duration of each block (stim + rest)
stim_dur_sec <- 10      # Stimulus duration
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor((cycle_sec - stim_dur_sec) / TR)

n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR
checker_start_sec <- 20
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# -----------------------------------------------------------------------------
# 4. Analysis Functions (e.g., Nearest Vertex)
# -----------------------------------------------------------------------------
find_nearest_vertex <- function(optode_xyz, mni_coords) {
  dists <- apply(mni_coords, 1, function(row) sum((row - optode_xyz)^2))
  which.min(dists)
}

# -----------------------------------------------------------------------------
# 5. Example: Extract and Visualize Vertex Data
# -----------------------------------------------------------------------------
vertex_id <- 10699
ts <- dt$data$cortex_left[vertex_id, ]
time <- seq(0, by = TR, length.out = length(ts))
plot(time, ts, type = "l", main = paste("Signal at Vertex", vertex_id),
     xlab = "Time (s)", ylab = "BOLD signal")

# -----------------------------------------------------------------------------
# 6. Compute Block-Averaged PSC and AUC/Latency
# -----------------------------------------------------------------------------
# Split time series into blocks and compute PSC
block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
for (i in seq_along(valid_starts)) {
  range <- valid_starts[i] + 0:(block_len - 1)
  block_mat[i, ] <- ts[range]
}
baseline_range <- (floor(20 / TR) + 1):block_len
psc_mat <- sweep(block_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "-")
psc_mat <- 100 * sweep(psc_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "/")

# Average trace and standard error
mean_trace <- colMeans(psc_mat, na.rm = TRUE)
se_trace <- apply(psc_mat, 2, function(x) sd(x, na.rm = TRUE) / sqrt(sum(!is.na(x))))

# Latency and AUC
peak_index <- which.max(mean_trace)
latency_to_peak <- time[peak_index]
auc <- sum(diff(time) * (head(mean_trace, -1) + tail(mean_trace, -1)) / 2)

cat("Vertex:", vertex_id, "\n")
cat("Latency to peak:", round(latency_to_peak, 2), "s\n")
cat("AUC:", round(auc, 2), "%·s\n")

# Plot PSC with shaded SE
plot(time, mean_trace, type = "l", col = "blue", lwd = 2,
     ylim = range(c(mean_trace + se_trace, mean_trace - se_trace), na.rm = TRUE),
     xlab = "Time (s)", ylab = "% Signal Change",
     main = "Block-Averaged PSC")
polygon(c(time, rev(time)),
        c(mean_trace + se_trace, rev(mean_trace - se_trace)),
        col = rgb(0, 0, 1, 0.2), border = NA)
matlines(time, t(psc_mat), col = rgb(0.7, 0.7, 0.7, 0.5), lty = 1)

# -----------------------------------------------------------------------------
# 7. Summary (extend for full analysis across parcels or vertices)
# -----------------------------------------------------------------------------
# This template can be extended to loop through parcels or vertices to compute
# latency, AUC, and top responders across the visual cortex.
