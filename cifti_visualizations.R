#===============================================================
#  Load Required Packages and Set Paths
#===============================================================

# ---- Load ciftiTools for handling CIFTI files (dtseries, dlabel) ----
library(ciftiTools)
ciftiTools.setOption('wb_path', "/Applications/workbench")  # Path to Workbench installation

# ---- 3D Visualization Tools ----
library(rgl)                  # For 3D rendering
open3d()                      # Open a new interactive 3D window

library(manipulateWidget)     # Interactive widgets for plots

# ---- Plotting Libraries ----
library(ggplot2)              # Grammar of graphics plotting
library(ggpubr)               # Publication-ready ggplot2 extensions

# ---- Optional: Manually specify full path to wb_command (if needed) ----
wb_path <- "/Applications/workbench/macosxub_apps/wb_command.app/Contents/MacOS/wb_command"

# ---- GIFTI Surface File Support ----
library(gifti)                # For reading/writing GIFTI surface files


#===============================================================
#                   fMRI DATA ANALYSIS - Visual Cortex
#===============================================================
# SECTION 1. This script loads CIFTI BOLD data, identifies visual cortex vertices,
# extracts time series, computes block averages, and plots the response.
#===============================================================

#---------------------------------------------------------------
# 1. Setup and Load CIFTI BOLD Time Series Data
#---------------------------------------------------------------
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard")
list.files()

# Load BOLD dtseries
dtseries_data <- ciftiTools::read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")
str(dtseries_data)  # inspect structure
class(dtseries_data)

surfL <- read_gifti("7DCC3558TASK.L.midthickness.32k_fs_LR.surf.gii")
coords_L <- surfL$data$pointset


# Add cortical surface geometry (for visualization or indexing)
dtseries_data <- add_surf(dtseries_data,
                          surfL = ciftiTools.files()$surf["left"],
                          surfR = ciftiTools.files()$surf["right"])

#---------------------------------------------------------------
# 2. Define Timing Parameters for Checkerboard Stimulus
#---------------------------------------------------------------
TR <- dtseries_data$meta$cifti$time_step      # e.g., 0.8 sec
n_timepoints <- ncol(dtseries_data)           # e.g., 450
total_duration_sec <- n_timepoints * TR       # e.g., 360 sec

# Define ON period and cycle duration
checker_start_sec <- 20
checker_dur_sec <- 10
cycle_sec <- 30

# Compute stimulus onset frames
start_secs <- seq(checker_start_sec, total_duration_sec - checker_dur_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
block_length_frames <- floor(checker_dur_sec / TR)

# Save block timing to file
blocks_df <- data.frame(start_frames, block_length_frames)
write.table(blocks_df, "blocks.txt", sep = " ", row.names = FALSE, col.names = FALSE, quote = FALSE)


#---------------------------------------------------------------
# 3. Load Network Labels and Identify Visual Cortex Vertices
#---------------------------------------------------------------
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")

# Load label key (mapping parcels to networks)
label_key <- read.table("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt",sep = "\t", header = TRUE, stringsAsFactors = FALSE)

# Identify Visual1 and Visual2 networks
visual_keys <- label_key$KEYVALUE[label_key$NETWORK %in% c("Visual1", "Visual2")]

# Load parcellation file (dlabel) and revert to dtseries working dir
dlabel <- ciftiTools::read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")
labels_L <- dlabel$data$cortex_left   # parcel IDs for left hemisphere vertices
labels_R <- dlabel$data$cortex_right  # parcel IDs for right hemisphere vertices
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")
dt <- dtseries_data

#---------------------------------------------------------------
# 4. Extract Visual Cortex Time Series
#---------------------------------------------------------------
# Get vertex indices corresponding to Visual1/2
vis_left_idx <- which(dlabel$data$cortex_left %in% visual_keys)
vis_right_idx <- which(dlabel$data$cortex_right %in% visual_keys)

# Extract time series and combine hemispheres
ts_left <- dt$data$cortex_left[vis_left_idx, , drop = FALSE]
ts_right <- dt$data$cortex_right[vis_right_idx, , drop = FALSE]
vis_ts <- rbind(ts_left, ts_right)

#---------------------------------------------------------------
# 5. Compute % Signal Change for Each 30s Block
#---------------------------------------------------------------
# Re-define design parameters (redundant but safe)
TR <- dt$meta$cifti$time_step
n_timepoints <- ncol(vis_ts)
total_duration <- n_timepoints * TR

block_len <- floor(cycle_sec / TR)
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# Initialize matrix: rows = blocks, columns = timepoints
block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)

# Extract and normalize block time courses
for (i in seq_along(valid_starts)) {
  block_range <- valid_starts[i] + 0:(block_len - 1)
  block_data <- vis_ts[, block_range, drop = FALSE]  # matrix: vertices × timepoints
  
  block_ts <- colMeans(block_data, na.rm = TRUE)     # average across vertices
  baseline <- mean(block_ts[1:(5 / TR)])              # first 5s baseline
  block_mat[i, ] <- 100 * (block_ts - baseline) / baseline  # % signal change
}

# Compute block-average and standard error
block_avg <- colMeans(block_mat, na.rm = TRUE)
block_se <- apply(block_mat, 2, function(x) sd(x, na.rm = TRUE) / sqrt(sum(!is.na(x))))

#---------------------------------------------------------------
# 6. Plot Mean Visual Cortex Response ± SE
#---------------------------------------------------------------
time_axis <- seq(0, by = TR, length.out = block_len)

# Plot mean ± SE
plot(time_axis, block_avg, type = "n", ylim = range(block_mat, na.rm = TRUE),
     xlab = "Time within Block (s)", ylab = "% Signal Change",
     main = "Visual Cortex Response: 30s Cycle\n(mean ± SE)")

# Light gray: individual blocks
for (i in 1:nrow(block_mat)) {
  lines(time_axis, block_mat[i, ], col = "lightgray")
}

# Shaded SE region
polygon(c(time_axis, rev(time_axis)),
        c(block_avg + block_se, rev(block_avg - block_se)),
        col = adjustcolor("blue", alpha.f = 0.2), border = NA)

# Mean trace
lines(time_axis, block_avg, col = "blue", lwd = 2)

# Vertical lines to mark stimulus ON (0–10s)
abline(v = 0, lty = 2, col = "gray30")
abline(v = checker_dur_sec, lty = 2, col = "gray30")

legend("topright", legend = c("Mean ± SE", "Individual Blocks"),
       col = c("blue", "lightgray"), lty = 1, lwd = c(2, 1), bg = "white")

#---------------------------------------------------------------
# End of Script
#---------------------------------------------------------------


#===============================================================
# SECTION 2. Plot Block-Averaged Responses by Visual Cortex Parcel
#===============================================================

#---------------------------------------------------------------
# 1. Load Libraries
#---------------------------------------------------------------
library(RColorBrewer)   # for color palettes

#---------------------------------------------------------------
# 2. Load Label Key, Parcellation, and Time Series Data
#---------------------------------------------------------------
# Set working directories
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard")

library(ciftiTools)
ciftiTools.setOption('wb_path', "/Applications/workbench") 
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii", drop_data = FALSE)

setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")
# Load parcellation file (dlabel) and revert to dtseries working dir
dlabel <- ciftiTools::read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")
labels_L <- dlabel$data$cortex_left   # parcel IDs for left hemisphere vertices
labels_R <- dlabel$data$cortex_right  # parcel IDs for right hemisphere vertices
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")
dt <- dtseries_data


#---------------------------------------------------------------
# 3. Define Timing Parameters
#---------------------------------------------------------------
TR <- dt$meta$cifti$time_step      # e.g., 0.8 sec
n_timepoints <- ncol(dt)           # e.g., 450
total_duration_sec <- n_timepoints * TR       # e.g., 360 sec


# Block design
checker_start_sec <- 20
checker_dur_sec <- 10
cycle_sec <- 30

block_len <- floor(cycle_sec / TR)         # Samples per 30s block
rest_baseline_len <- floor(10 / TR)        # Baseline from last 10s of each block

# Valid stimulus start times (ensure full 30s blocks fit)
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]


#---------------------------------------------------------------
# 4. Plot Combined Hemispheres (All Visual Parcels)
#---------------------------------------------------------------
# Select visual parcels
visual_parcels <- label_key[label_key$NETWORK %in% c("Visual1", "Visual2"), ]
# dlabel$data is one long vector for all brainordinates

# Set colors
colors <- brewer.pal(min(nrow(visual_parcels), 8), "Set1")

# Initialize empty plot
plot(NULL, xlim = c(0, cycle_sec), ylim = c(-2, 5),
     xlab = "Time within Block (s)", ylab = "% Signal Change",
     main = "Visual Cortex Parcels: Block-Averaged Responses")

# Loop through each parcel
for (i in seq_len(nrow(visual_parcels))) {
  parcel_id <- visual_parcels$KEYVALUE[i]
  parcel_name <- visual_parcels$GLASSERLABELNAME[i]
  hemi <- visual_parcels$HEMISPHERE[i]
  
  # Extract vertex indices and time series
  ts <- if (hemi == "L") {
    idx <- which(dlabel$data$cortex_left == parcel_id)
    dt$data$cortex_left[idx, , drop = FALSE]
  } else {
    idx <- which(dlabel$data$cortex_right == parcel_id)
    dt$data$cortex_right[idx, , drop = FALSE]
  }
  
  # Skip if no data
  if (length(idx) == 0 || nrow(ts) == 0) next
  
  # Compute block responses (baseline-corrected)
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
    baseline <- mean(tail(block_ts, rest_baseline_len))
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  # Average across blocks
  trace <- colMeans(block_mat, na.rm = TRUE)
  
  # Plot line
  lines(seq(0, by = TR, length.out = block_len), trace,
        col = colors[(i - 1) %% length(colors) + 1], lwd = 2)
}

# Mark stimulus ON window (0–10s)
abline(v = 0, lty = 2, col = "gray40")
abline(v = checker_dur_sec, lty = 2, col = "gray40")

# Add legend
legend("topright", legend = visual_parcels$GLASSERLABELNAME,
       col = colors, lwd = 2, cex = 0.7, bg = "white", title = "Visual Parcels")



#===============================================================
# Optional: Plot Hemispheres Separately
#===============================================================

# Setup side-by-side panel
par(mfrow = c(1, 2))
hemispheres <- c("L", "R")
colors <- brewer.pal(8, "Set1")

for (h in seq_along(hemispheres)) {
  hemi <- hemispheres[h]
  parcels <- label_key[label_key$NETWORK %in% c("Visual1", "Visual2") &
                         label_key$HEMISPHERE == hemi, ]
  
  plot(NULL, xlim = c(0, cycle_sec), ylim = c(-2, 5),
       xlab = "Time within Block (s)", ylab = "% Signal Change",
       main = paste(ifelse(hemi == "L", "Left", "Right"), "Hemisphere"))
  
  for (i in seq_len(nrow(parcels))) {
    parcel_id <- parcels$KEYVALUE[i]
    parcel_name <- parcels$GLASSERLABELNAME[i]
    
    ts <- if (hemi == "L") {
      idx <- which(dlabel$data$cortex_left == parcel_id)
      dt$data$cortex_left[idx, , drop = FALSE]
    } else {
      idx <- which(dlabel$data$cortex_right == parcel_id)
      dt$data$cortex_right[idx, , drop = FALSE]
    }
    
    if (length(idx) == 0 || nrow(ts) == 0) next
    
    block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
    for (b in seq_along(valid_starts)) {
      range <- valid_starts[b] + 0:(block_len - 1)
      block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
      baseline <- mean(tail(block_ts, rest_baseline_len))
      block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
    }
    
    trace <- colMeans(block_mat, na.rm = TRUE)
    
    lines(seq(0, by = TR, length.out = block_len), trace,
          col = colors[(i - 1) %% length(colors) + 1], lwd = 2)
  }
  
  abline(v = 0, lty = 2, col = "gray40")
  abline(v = checker_dur_sec, lty = 2, col = "gray40")
  
  legend("topright", legend = parcels$GLASSERLABELNAME, col = colors,
         lwd = 2, cex = 0.7, bg = "white", title = paste(hemi, "Parcels"))
}

# Reset layout
par(mfrow = c(1, 1))



# Set layout with extra bottom margin
par(mfrow = c(1, 2), mar = c(6, 4, 4, 2))  # more bottom margin
hemispheres <- c("L", "R")
colors <- brewer.pal(8, "Set1")

for (h in seq_along(hemispheres)) {
  hemi <- hemispheres[h]
  parcels <- label_key[label_key$NETWORK %in% c("Visual1", "Visual2") &
                         label_key$HEMISPHERE == hemi, ]
  
  plot(NULL, xlim = c(0, cycle_sec), ylim = c(-2, 5),
       xlab = "Time within Block (s)", ylab = "% Signal Change",
       main = paste(ifelse(hemi == "L", "Left", "Right"), "Hemisphere"))
  
  for (i in seq_len(nrow(parcels))) {
    parcel_id <- parcels$KEYVALUE[i]
    ts <- if (hemi == "L") {
      idx <- which(dlabel$data$cortex_left == parcel_id)
      dt$data$cortex_left[idx, , drop = FALSE]
    } else {
      idx <- which(dlabel$data$cortex_right == parcel_id)
      dt$data$cortex_right[idx, , drop = FALSE]
    }
    
    if (length(idx) == 0 || nrow(ts) == 0) next
    
    block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
    for (b in seq_along(valid_starts)) {
      range <- valid_starts[b] + 0:(block_len - 1)
      block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
      baseline <- mean(tail(block_ts, rest_baseline_len))
      block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
    }
    
    trace <- colMeans(block_mat, na.rm = TRUE)
    
    lines(seq(0, by = TR, length.out = block_len), trace,
          col = colors[(i - 1) %% length(colors) + 1], lwd = 2)
  }
  
  abline(v = 0, lty = 2, col = "gray40")
  abline(v = checker_dur_sec, lty = 2, col = "gray40")
  

}


# standalone legend for left hemisphere
legend_labels <- label_key$GLASSERLABELNAME[
  label_key$NETWORK %in% c("Visual1", "Visual2") & 
    label_key$HEMISPHERE == "L"
]
legend_labels <- legend_labels[!is.na(legend_labels)]
print(legend_labels)

str(label_key)
table(label_key$NETWORK)
table(label_key$HEMISPHERE)

colors <- brewer.pal(length(legend_labels), "Set1")

# Plot standalone legend
par(mar = c(0, 0, 0, 0))
plot.new()
plot.window(xlim = c(0, 1), ylim = c(0, 1))

legend("center",
       legend = legend_labels,
       col = colors,
       lwd = 2,
       cex = 0.8,
       title = "Left Hemisphere Visual Parcels",
       bg = "white")



# standalone legend for left hemisphere
legend_labels <- label_key$GLASSERLABELNAME[
  label_key$NETWORK %in% c("Visual1", "Visual2") & 
    label_key$HEMISPHERE == "R"
]
legend_labels <- legend_labels[!is.na(legend_labels)]
print(legend_labels)

str(label_key)
table(label_key$NETWORK)
table(label_key$HEMISPHERE)

colors <- brewer.pal(length(legend_labels), "Set1")

# Plot standalone legend
par(mar = c(0, 0, 0, 0))
plot.new()
plot.window(xlim = c(0, 1), ylim = c(0, 1))

legend("center",
       legend = legend_labels,
       col = colors,
       lwd = 2,
       cex = 0.8,
       title = "Right Hemisphere Visual Parcels",
       bg = "white")



#===============================================================
# Identify Parcel with Highest % Signal Change
#===============================================================

#-------------------------------
# 1. Define Parameters
#-------------------------------
TR <- 0.8                          # Repetition time in seconds
cycle_sec <- 30                   # Block cycle duration (stim + rest)
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor(10 / TR)

n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

checker_start_sec <- 20
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

#-------------------------------
# 2. Filter Visual Cortex Parcels
#-------------------------------
visual_parcels <- label_key[label_key$NETWORK %in% c("Visual1", "Visual2"), ]

#-------------------------------
# 3. Find Parcel with Highest Peak
#-------------------------------
max_signal <- -Inf
best_parcel <- NULL
best_trace <- NULL

for (i in seq_len(nrow(visual_parcels))) {
  parcel_id <- visual_parcels$KEYVALUE[i]
  hemi <- visual_parcels$HEMISPHERE[i]
  parcel_name <- visual_parcels$GLASSERLABELNAME[i]
  
  # Extract time series for the parcel
  ts <- if (hemi == "L") {
    idx <- which(dlabel$data$cortex_left == parcel_id)
    dt$data$cortex_left[idx, , drop = FALSE]
  } else {
    idx <- which(dlabel$data$cortex_right == parcel_id)
    dt$data$cortex_right[idx, , drop = FALSE]
  }
  
  # Skip empty parcels
  if (length(idx) == 0 || nrow(ts) == 0) next
  
  # Block-wise normalization (% signal change)
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
    baseline <- mean(tail(block_ts, rest_baseline_len))
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  # Compute mean trace and peak
  trace <- colMeans(block_mat, na.rm = TRUE)
  max_response <- max(trace, na.rm = TRUE)
  
  # Check if this parcel has the highest peak so far
  if (max_response > max_signal) {
    max_signal <- max_response
    best_parcel <- parcel_name
    best_trace <- trace
  }
}

# Output top parcel
cat("Parcel with highest peak signal change:", best_parcel, "\n")
cat("Maximum signal change (%):", round(max_signal, 2), "\n")

# Parcel with highest peak signal change: L_PIT_ROI 
# Maximum signal change (%): 2.34 

#===============================================================
# SECTION 3. Identify and Plot Top 10 Visual Parcels by Peak Response
#===============================================================
TR <- 0.8
cycle_sec <- 30
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor(10 / TR)

n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

checker_start_sec <- 20
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# Visual cortex parcels only
visual_parcels <- label_key[label_key$NETWORK %in% c("Visual1", "Visual2"), ]

# Track max signal change
max_signal <- -Inf
best_parcel <- NULL
best_trace <- NULL

for (i in seq_len(nrow(visual_parcels))) {
  parcel_id <- visual_parcels$KEYVALUE[i]
  hemi <- visual_parcels$HEMISPHERE[i]
  parcel_name <- visual_parcels$GLASSERLABELNAME[i]
  
  # Get time series
  if (hemi == "L") {
    idx <- which(dlabel$data$cortex_left == parcel_id)
    ts <- dt$data$cortex_left[idx, , drop = FALSE]
  } else {
    idx <- which(dlabel$data$cortex_right == parcel_id)
    ts <- dt$data$cortex_right[idx, , drop = FALSE]
  }
  
  if (length(idx) == 0 || nrow(ts) == 0) next
  
  # Compute block-averaged, percent-signal-change trace
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
    baseline <- mean(tail(block_ts, rest_baseline_len))
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  trace <- colMeans(block_mat, na.rm = TRUE)
  max_response <- max(trace, na.rm = TRUE)
  
  if (max_response > max_signal) {
    max_signal <- max_response
    best_parcel <- parcel_name
    best_trace <- trace
  }
}

cat("Parcel with highest peak signal change:", best_parcel, "\n")
cat("Maximum signal change (%):", round(max_signal, 2), "\n")


#_____________________________________________________
# Top 10 peak parcels

# Setup
TR <- 0.8
cycle_sec <- 30
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor(10 / TR)

n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

checker_start_sec <- 20
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# Visual cortex parcels only
visual_parcels <- label_key[label_key$NETWORK %in% c("Visual1", "Visual2"), ]

# Initialize result list
results <- list()

for (i in seq_len(nrow(visual_parcels))) {
  parcel_id <- visual_parcels$KEYVALUE[i]
  hemi <- visual_parcels$HEMISPHERE[i]
  parcel_name <- visual_parcels$GLASSERLABELNAME[i]
  
  # Get time series
  if (hemi == "L") {
    idx <- which(dlabel$data$cortex_left == parcel_id)
    ts <- dt$data$cortex_left[idx, , drop = FALSE]
  } else {
    idx <- which(dlabel$data$cortex_right == parcel_id)
    ts <- dt$data$cortex_right[idx, , drop = FALSE]
  }
  
  if (length(idx) == 0 || nrow(ts) == 0) next
  
  # Compute block-averaged, percent-signal-change trace
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
    baseline <- mean(tail(block_ts, rest_baseline_len))
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  trace <- colMeans(block_mat, na.rm = TRUE)
  max_response <- max(trace, na.rm = TRUE)
  
  # Store results
  results[[length(results) + 1]] <- list(
    name = parcel_name,
    hemi = hemi,
    max_response = max_response,
    trace = trace
  )
}

results_df <- do.call(rbind, lapply(results, function(r) {
  data.frame(name = r$name,
             hemi = r$hemi,
             max_response = r$max_response,
             stringsAsFactors = FALSE)
}))

# Keep traces in a separate list
traces <- lapply(results, function(r) r$trace)

par(mfrow = c(2, 5))  # 2 rows, 5 columns

for (i in 1:10) {
  trace <- traces[[i]]
  time_axis <- seq(0, by = TR, length.out = length(trace))  # safer than using block_len
  
  plot(time_axis, trace, type = "l", col = "blue", lwd = 2,
       xlab = "Time (s)", ylab = "% Signal Change",
       main = paste(results_df$name[i], "\n(", results_df$hemi[i], ")"))
  abline(v = 0, lty = 2, col = "gray")
  abline(v = 10, lty = 2, col = "gray")
}

par(mfrow = c(1, 1))  # reset layout

# Full cean code extracting the top 10 parcels with highest signal change in visual cortex areas
# Each of the top 10 parcels (from Visual1/2) is plotted in a grid
# Signal is normalized to % signal change using the rest period (last 10s of 30s block) as baseline
# Vertical lines mark the stimulus ON period (0–10s)


# ---------- Same plot as above using different colors---------- 

# --- Parameters ---
TR <- 0.8  # or dt$meta$time$step
cycle_sec <- 30
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor(10 / TR)

n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

checker_start_sec <- 20
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# --- Filter visual cortex parcels ---
visual_parcels <- label_key[label_key$NETWORK %in% c("Visual1", "Visual2"), ]

# --- Extract and analyze each parcel ---
results <- list()

for (i in seq_len(nrow(visual_parcels))) {
  parcel_id <- visual_parcels$KEYVALUE[i]
  hemi <- visual_parcels$HEMISPHERE[i]
  parcel_name <- visual_parcels$GLASSERLABELNAME[i]
  
  # Get parcel time series
  if (hemi == "L") {
    idx <- which(dlabel$data$cortex_left == parcel_id)
    ts <- dt$data$cortex_left[idx, , drop = FALSE]
  } else {
    idx <- which(dlabel$data$cortex_right == parcel_id)
    ts <- dt$data$cortex_right[idx, , drop = FALSE]
  }
  
  if (length(idx) == 0 || nrow(ts) == 0) next
  
  # Block-average and percent signal change
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
    baseline <- mean(tail(block_ts, rest_baseline_len))
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  trace <- colMeans(block_mat, na.rm = TRUE)
  max_response <- max(trace, na.rm = TRUE)
  
  results[[length(results) + 1]] <- list(
    name = parcel_name,
    hemi = hemi,
    max_response = max_response,
    trace = trace
  )
}

# --- Convert to data frame and get top 10 parcels ---
# Filter out NULL or incomplete entries
results_clean <- Filter(function(r) {
  !is.null(r$name) &&
    !is.null(r$hemi) &&
    !is.null(r$max_response) &&
    !is.null(r$latency) &&
    !is.null(r$auc) &&
    !anyNA(c(r$name, r$hemi, r$max_response, r$latency, r$auc))
}, results)


results_df <- do.call(rbind, lapply(results, function(r) {
  data.frame(name = r$name,
             hemi = r$hemi,
             max_response = r$max_response,
             stringsAsFactors = FALSE)
}))
traces <- lapply(results, function(r) r$trace)

# Sort and get top 10
top_idx <- order(-results_df$max_response)[1:10]
top10_df <- results_df[top_idx, ]
top10_traces <- traces[top_idx]

# --- Plot top 10 parcels ---
colors <- brewer.pal(10, "Set3")
par(mfrow = c(2, 5), mar = c(4, 4, 3, 1))

for (i in 1:10) {
  trace <- top10_traces[[i]]
  time_axis <- seq(0, by = TR, length.out = length(trace))
  
  plot(time_axis, trace, type = "l", col = colors[i], lwd = 2,
       xlab = "Time (s)", ylab = "% Signal Change",
       main = paste0(top10_df$name[i], "\n(", top10_df$hemi[i], ")"))
  
  abline(v = 0, lty = 2, col = "gray")
  abline(v = 10, lty = 2, col = "gray")
}

par(mfrow = c(1, 1))  # Reset layout

# Latency to peak: time from block start to peak (in seconds)
peak_index <- which.max(trace)
latency_sec <- (peak_index - 1) * TR

# Area under the curve: sum of signal across time (could also integrate more precisely)
auc <- sum(trace, na.rm = TRUE)

results[[length(results) + 1]] <- list(
  name = parcel_name,
  hemi = hemi,
  max_response = max_response,
  latency = latency_sec,
  auc = auc,
  trace = trace
)


results_df <- do.call(rbind, lapply(results_clean, function(r) {
  data.frame(
    name = r$name,
    hemi = r$hemi,
    max_response = r$max_response,
    latency = r$latency,
    auc = r$auc,
    stringsAsFactors = FALSE
  )
}))

traces <- lapply(results_clean, function(r) r$trace)
cat("Number of valid parcels:", length(results_clean), "\n")


#===============================================================
# Load CIFTI, Surface, and Parcellation Data + Plot V1 Vertices
#===============================================================

#---------------------------------------------------------------
# 1. Load Required Libraries
#---------------------------------------------------------------
library(ciftiTools)
library(gifti)
library(rgl)

#---------------------------------------------------------------
# 2. Set Working Directory and Load Data
#---------------------------------------------------------------

# Set working directory for parcellation files
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")

# Load parcel label key
label_key <- read.table("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt",
                        sep = "\t", header = TRUE, stringsAsFactors = FALSE)

# Load parcellation dlabel file
dlabel <- read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")

# Set working directory for functional data and surfaces
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard")

# Load dtseries data
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")

# Load surface file for left hemisphere (used for MNI coordinates)
surfL <- readgii("7DCC3558TASK.L.midthickness.32k_fs_LR.surf.gii")
str(surfL)
surfR <- readgii("7DCC3558TASK.R.midthickness.32k_fs_LR.surf.gii")
str(surfR)

# Inspect first few MNI coordinates
head(surfL$data$pointset)

# Extract the vertex coordinates (first data array)
coords <- surfL$data$pointset  # A matrix: rows = vertices, columns = x,y,z
vertex_index <- 24817  # Vertex of interest
vertex_coords <- coords[vertex_index + 1, ]  
# +1 because R is 1-indexed but GIFTI data is 0-indexed

print(vertex_coords)

library(gifti)
library(rgl)  # for 3D visualization

# Load the GIFTI surface
surf <- read_gifti("7DCC3558TASK.L.midthickness.32k_fs_LR.surf.gii")
coords <- surf$data$pointset  # matrix: vertices × (x,y,z)
faces <- surf$data$triangle   # connectivity

# Function to get coordinates for a list of vertices
get_vertex_coords <- function(vertex_indices, coords_matrix) {
  # Add +1 to convert from 0-based (Workbench) to 1-based (R)
  coords_matrix[vertex_indices + 1, , drop = FALSE]
}

# Example: extract coordinates for vertex 24817
vertex_indices <- c(24817)  
vertex_coords <- get_vertex_coords(vertex_indices, coords)
print(vertex_coords)


# Open a 3D window
open3d()
shade3d(
  tmesh3d(
    vertices = t(coords),
    indices = t(faces + 1),  # R is 1-based
    homogeneous = FALSE
  ),
  color = "lightgray", alpha = 0.7
)

# Add a red sphere for the vertex
points3d(vertex_coords, color = "red", size = 10)
par(mfrow = c(1, 1))  # reset layout


#===============================================================
# 3. Map a Vertex to MNI Coordinates and Plot Signal
#===============================================================
# Set working directories
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard")
dt <- ciftiTools::read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")
str(dt)

setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")
# Load parcellation file (dlabel) and revert to dtseries working dir
dlabel <- ciftiTools::read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")
labels_L <- dlabel$data$cortex_left   # parcel IDs for left hemisphere vertices
labels_R <- dlabel$data$cortex_right  # parcel IDs for right hemisphere vertices
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")
#dt <- dtseries_data

# Example: map vertex index 1234 to MNI space
vertex <- 10699 # 1234, 10699, 24820
mni_xyz <- surfL$data$pointset[vertex, ]
print(mni_xyz)

# Plot BOLD time course at this vertex
signal <- dt$data$cortex_left[vertex, ]
plot(signal, type = "l", main = paste("Signal at Vertex", vertex),
     xlab = "Time (TRs)", ylab = "Signal Intensity")


# Load the label key (if not already loaded)
label_key <- read.table("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt",
                        sep = "\t", header = TRUE, stringsAsFactors = FALSE)



get_parcel_for_vertex <- function(vertex, labels_L, labels_R, label_key) {
  if (vertex <= length(labels_L)) {
    parcel_id <- labels_L[vertex]
    hemi <- "L"
  } else {
    v_idx <- vertex - length(labels_L)
    parcel_id <- labels_R[v_idx]
    hemi <- "R"
  }
  parcel_name <- label_key$GLASSERLABELNAME[label_key$KEYVALUE == parcel_id]
  list(vertex = vertex, hemisphere = hemi, parcel_id = parcel_id, parcel_name = parcel_name)
}

# Example:
get_parcel_for_vertex(63372, labels_L, labels_R, label_key)




get_parcel_for_mni_coord <- function(mni_coord, vertices_L, vertices_R, labels_L, labels_R, label_key) {
  # Validate and coerce the MNI coordinate
  mni_coord <- as.numeric(mni_coord)
  if (length(mni_coord) != 3 || any(is.na(mni_coord))) {
    stop("mni_coord must be a numeric vector of length 3 (x, y, z)")
  }
  
  # Ensure vertices are matrices
  vertices_L <- as.matrix(vertices_L)
  vertices_R <- as.matrix(vertices_R)
  
  if (ncol(vertices_L) != 3 || ncol(vertices_R) != 3) {
    stop("Vertex matrices must have 3 columns (x, y, z)")
  }
  
  # Combine both hemispheres' vertices
  all_vertices <- rbind(vertices_L, vertices_R)
  
  # Expand mni_coord to match number of rows for subtraction
  mni_matrix <- matrix(mni_coord, nrow = nrow(all_vertices), ncol = 3, byrow = TRUE)
  
  # Compute Euclidean distance from each vertex to mni_coord
  dists <- rowSums((all_vertices - mni_matrix)^2)
  
  # Find closest vertex
  closest_vertex <- which.min(dists)
  
  # Determine hemisphere and label
  if (closest_vertex <= nrow(vertices_L)) {
    parcel_id <- labels_L[closest_vertex]
    hemi <- "L"
    vertex_index <- closest_vertex
  } else {
    vertex_index <- closest_vertex
    parcel_id <- labels_R[closest_vertex - nrow(vertices_L)]
    hemi <- "R"
  }
  
  parcel_name <- label_key$GLASSERLABELNAME[label_key$KEYVALUE == parcel_id]
  
  list(
    mni_coord = mni_coord,
    vertex = vertex_index,
    hemisphere = hemi,
    parcel_id = parcel_id,
    parcel_name = ifelse(length(parcel_name) > 0, parcel_name, NA)
  )
}


get_parcel_for_mni_coord(
  mni_coord = c(58, 7, 40),
  vertices_L = surfL$data$pointset,
  vertices_R = surfR$data$pointset,
  labels_L = dlabel$data$cortex_left,
  labels_R = dlabel$data$cortex_right,
  label_key = label_key
)



# Function that also returns mni coordinates
get_parcel_and_mni_from_0based_vertex <- function(vertex_0, labels_L, labels_R, label_key, surfL, surfR) {
  # Convert to 1-based
  vertex_1 <- vertex_0 + 1
  
  if (vertex_1 <= length(labels_L)) {
    parcel_id <- labels_L[vertex_1]
    hemi <- "L"
    mni_coord <- surfL$data$pointset[vertex_1, ]
  } else {
    v_idx <- vertex_1 - length(labels_L)
    parcel_id <- labels_R[v_idx]
    hemi <- "R"
    mni_coord <- surfR$data$pointset[v_idx, ]
  }
  
  parcel_name <- label_key$GLASSERLABELNAME[label_key$KEYVALUE == parcel_id]
  
  data.frame(
    vertex = vertex_0,
    hemisphere = hemi,
    parcel_id = parcel_id,
    parcel_name = ifelse(length(parcel_name) > 0, parcel_name, NA),
    x = mni_coord[1],
    y = mni_coord[2],
    z = mni_coord[3],
    stringsAsFactors = FALSE
  )
}

vertices <- parcel_vertices
results <- do.call(rbind, lapply(parcel_vertices, function(vtx) {
  get_parcel_and_mni_from_0based_vertex(vtx, labels_L, labels_R, label_key, surfL, surfR)
}))
print(results)


#===============================================================
# 4. Define Utility Function: Find Nearest Vertex
#===============================================================

find_nearest_vertex <- function(optode_xyz, mni_coords) {
  dists <- apply(mni_coords, 1, function(row) sum((row - optode_xyz)^2))
  which.min(dists)
}

#===============================================================
# 5. Identify and Visualize Vertices in a Parcel (L_V3A_ROI)
#===============================================================

# Get label ID for parcel "L_V3A_ROI"
label_id <- label_key$KEYVALUE[which(label_key$GLASSERLABELNAME == "L_V3A_ROI")]
print(paste("Label ID for L_V3A_ROI:", label_id))

# Get vertex indices for L_V3A_ROI in left hemisphere
parcel_vertices <- which(dlabel$data$cortex_left == label_id)
head(dlabel$data$cortex_left )
# Get MNI coordinates for all left-hemisphere vertices
coords <- surfL$data$pointset
str(surfL)

# Create color vector: red for V1, gray for others
colors <- rep("gray", nrow(coords))
colors[parcel_vertices] <- "red"

# Plot vertices in 3D using rgl
open3d()
plot3d(coords, col = colors, size = 2, type = "s",
       xlab = "X", ylab = "Y", zlab = "Z", aspect = FALSE)
title3d("L_V1_ROI on MNI Surface")

# Get MNI coordinates of the vertices
mni_coords <- coords[parcel_vertices, ]
head(mni_coords)

# [,1]       [,2]      [,3]
# [1,] -16.76973 -90.636597  19.39767
# [2,] -44.23001   5.902598 -19.75509
# [3,] -43.49092   6.507219 -19.66204
# [4,] -42.41022   7.128384 -19.58713
# [5,] -41.24656   7.752517 -19.92585
# [6,] -40.17052   8.354599 -20.87756

# --- Extract time series for parcel "L_V3A_ROI" ---

label_id <- label_key$KEYVALUE[which(label_key$GLASSERLABELNAME == "L_V3A_ROI")]
parcel_vertices <- which(dlabel$data$cortex_left == label_id)
print(dlabel$data$cortex_left)

# Get time series for all vertices in the left hemisphere
full_ts <- dt$data$cortex_left  # matrix: [# vertices x time]
dim(full_ts)

# Subset only the parcel's vertices
parcel_ts <- full_ts[parcel_vertices, , drop = FALSE]  # matrix: [# parcel vertices x time]

dim(parcel_ts)      # should match: [length(parcel_vertices), number of timepoints]
length(parcel_vertices) == nrow(parcel_ts)  # should be TRUE


# Plot mean signal for the entire parcel: Block averaged responses per parcel
block_mat <- array(NA, dim = c(length(valid_starts), block_len, length(parcel_vertices)))


for (v in seq_along(parcel_vertices)) {
  ts <- parcel_ts[v, ]
  if (all(is.na(ts))) next
  
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- ts[range]
    baseline <- mean(block_ts[(stim_dur_sec / TR + 1):block_len], na.rm = TRUE)
    block_mat[b, , v] <- 100 * (block_ts - baseline) / baseline
  }
}

# Average across blocks & vertices
parcel_trace <- apply(block_mat, 2, mean, na.rm = TRUE)  # mean trace
parcel_se <- apply(block_mat, 2, function(x) sd(x, na.rm = TRUE) / sqrt(sum(!is.na(x))))  # SE


# Plot time course (mean ± SE)
time_vec <- seq(0, by = TR, length.out = block_len)
parcel_name = "L_V3A_ROI"

plot(time_vec, parcel_trace, type = "l", col = "blue", lwd = 2,
     ylim = range(parcel_trace - parcel_se, parcel_trace + parcel_se, na.rm = TRUE),
     main = paste("Parcel:", parcel_name),
     xlab = "Time (s)", ylab = "% Signal Change")
polygon(c(time_vec, rev(time_vec)),
        c(parcel_trace + parcel_se, rev(parcel_trace - parcel_se)),
        col = adjustcolor("blue", alpha.f = 0.2), border = NA)
abline(v = stim_dur_sec, col = "red", lty = 2)  # Mark end of stimulus window


#===============================================================
# Plot all vertices within a parcel
#===============================================================

# Compute block-averaged traces for each vertex
vertex_traces <- list()

for (v_idx in seq_along(parcel_vertices)) {
  ts <- parcel_ts[v_idx, ]
  if (all(is.na(ts))) next
  
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- ts[range]
    baseline <- mean(block_ts[(stim_dur_sec / TR + 1):block_len], na.rm = TRUE)
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  trace <- colMeans(block_mat, na.rm = TRUE)
  vertex_traces[[as.character(parcel_vertices[v_idx])]] <- trace
}


# Plot all vertex traces with legend
time_vec <- seq(0, by = TR, length.out = block_len)
colors <- rainbow(length(vertex_traces))

plot(NULL, xlim = c(0, cycle_sec),
     ylim = range(unlist(vertex_traces), na.rm = TRUE),
     xlab = "Time (s)", ylab = "% Signal Change",
     main = paste("All Vertices in", parcel_name))

i <- 1
for (vertex_name in names(vertex_traces)) {
  lines(time_vec, vertex_traces[[vertex_name]], col = colors[i], lwd = 2)
  i <- i + 1
}

# Mark stimulus window
abline(v = stim_dur_sec, col = "red", lty = 2)
ncols <- ceiling(length(vertex_traces) / 6)  # e.g., 10 items per column
legend("bottomright",
       legend = paste("Vertex", names(vertex_traces)),
       col = colors, lwd = 2, cex = 0.7, bg = "white",
       ncol = ncols)




# --- Identify vertices in a single parcel with the highest signal change and plot them 

vertex_info <- data.frame(vertex = parcel_vertices, peak_response = NA)

for (i in seq_along(parcel_vertices)) {
  ts <- parcel_ts[i, ]
  if (all(is.na(ts))) next
  
  # Block-average for this vertex
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- ts[range]
    baseline <- mean(block_ts[(stim_dur_sec / TR + 1):block_len], na.rm = TRUE)
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  trace <- colMeans(block_mat, na.rm = TRUE)
  vertex_info$peak_response[i] <- max(trace, na.rm = TRUE)
}

vertex_info <- vertex_info[order(-vertex_info$peak_response), ]
head(vertex_info, 10)  # Top 10 vertices
top10_vertices <- head(vertex_info, 10)

# vertex peak_response
# 96   10699     10.073789
# 91   10654     10.041912
# 75   10515      9.070714
# 81   10563      9.054370
# 86   10609      8.370921
# 80   10562      7.171044
# 92   10655      6.609861
# 104  10785      6.393612
# 100  10742      5.594140
# 101  10743      4.944110
# > 

# Get top 10 vertex IDs (already sorted in top10_vertices)
top10_ids <- as.character(top10_vertices$vertex)

# Subset the traces for just these vertices
top10_traces <- vertex_traces[top10_ids]

# Colors for the 10 traces
colors <- rainbow(length(top10_traces))
time_vec <- seq(0, by = TR, length.out = block_len)

# Plot
plot(NULL, xlim = c(0, cycle_sec),
     ylim = range(unlist(top10_traces), na.rm = TRUE),
     xlab = "Time (s)", ylab = "% Signal Change",
     main = paste("Top 10 Vertices in", parcel_name))

i <- 1
for (vertex_id in names(top10_traces)) {
  lines(time_vec, top10_traces[[vertex_id]], col = colors[i], lwd = 2)
  i <- i + 1
}

# Add legend with vertex IDs
legend("topright", legend = paste("Vertex", names(top10_traces)),
       col = colors, lwd = 2, cex = 0.8, ncol = 2)


# Get MNI coordinates of the vertices
top10_ids <- as.integer(top10_ids)
mni_coords_top10 <- coords[top10_ids, ]
head(mni_coords_top10)

#===============================================================
# Identify Vertex with the Highest Signal Change
#===============================================================

# === Parameters ===
TR <- 0.8                        # Repetition time in seconds
cycle_sec <- 30                 # Full block duration (stimulus + rest)
stim_dur_sec <- 10             # Stimulus duration within each block
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor((cycle_sec - stim_dur_sec) / TR)

n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

# Compute valid start times for blocks
checker_start_sec <- 20
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# === Initialize tracking variables ===
max_signal <- -Inf
best_vertex <- NA
best_trace <- NULL

# === Loop through all vertices ===
for (v in 1:nrow(dt$data$cortex_left)) {
  ts <- dt$data$cortex_left[v, ]
  if (all(is.na(ts))) next  # Skip empty/invalid vertices
  
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  
  # Extract blocks for this vertex
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- ts[range]
    
    # Baseline from rest period (after stimulus ends)
    baseline <- mean(block_ts[(stim_dur_sec / TR + 1):block_len], na.rm = TRUE)
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  trace <- colMeans(block_mat, na.rm = TRUE)
  max_response <- max(trace, na.rm = TRUE)
  
  # Update if this vertex has highest response so far
  if (!is.na(max_response) && max_response > max_signal) {
    max_signal <- max_response
    best_vertex <- v
    best_trace <- trace
  }
}

# === Output result ===
cat("Vertex with highest peak % signal change:", best_vertex, "\n")
cat("Peak signal change (%):", round(max_signal, 2), "\n")
# Vertex with highest peak % signal change: 20214 
# Peak signal change (%): 12.17 


# === Plot the time course ===
time_vec <- seq(0, by = TR, length.out = length(best_trace))
plot(time_vec, best_trace, type = "l", col = "blue", lwd = 2,
     main = paste("Best Vertex:", best_vertex),
     xlab = "Time (s)", ylab = "% Signal Change")
abline(v = stim_dur_sec, col = "red", lty = 2)  # Mark end of stimulus window


#===============================================================
# Identify and Plot Top 10 Vertices by Signal Change
#===============================================================

# === Reuse setup variables from above ===

# === Initialize list to store each vertex's signal data ===
vertex_info <- list()

for (v in 1:nrow(dt$data$cortex_left)) {
  ts <- dt$data$cortex_left[v, ]
  if (all(is.na(ts))) next
  
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- ts[range]
    
    baseline <- mean(block_ts[(stim_dur_sec / TR + 1):block_len], na.rm = TRUE)
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  trace <- colMeans(block_mat, na.rm = TRUE)
  max_response <- max(trace, na.rm = TRUE)
  
  if (!is.na(max_response)) {
    vertex_info[[length(vertex_info) + 1]] <- list(
      vertex = v,
      max_response = max_response,
      trace = trace
    )
  }
}

# === Create data frame with summary info ===
summary_df <- do.call(rbind, lapply(vertex_info, function(x) {
  data.frame(vertex = x$vertex, max_response = x$max_response)
}))

# === Get top 10 vertices by max response ===
# Sort by response and take top 10
top10 <- summary_df[order(-summary_df$max_response), ][1:10, ]
top10_vertices <- top10$vertex  # these are 0-based indices

# Extract coordinates (convert to 1-based for R)
mni_coords <- surfL$data$pointset[top10_vertices + 1, ]


# Combine vertex ID and coordinates
top10_mni <- data.frame(
  vertex = top10_vertices,
  x = mni_coords[, 1],
  y = mni_coords[, 2],
  z = mni_coords[, 3]
)

# View the table
# print(top10_mni)
# vertex         x         y          z
# 1   20214 -35.48941 55.450405 -12.535115
# 2   19192 -58.44126  6.371411   4.085865
# 3   20261 -36.46417 58.739372  -7.949350
# 4   10699 -38.43958  5.532088  -5.486307
# 5   10654 -38.64346  4.268604  -8.149359
# 6   19168 -47.05446  8.183032  22.687588
# 7   19220 -57.96342 -4.981246   8.832284
# 8   20354 -33.26233 57.696018  -3.668058
# 9   19356 -48.45975  3.596965  18.475950
# 10  10515 -37.63367  2.750472 -14.612625

# === Plot the top 10 traces ===
plot(NULL,
     xlim = c(0, block_len * TR),
     ylim = range(sapply(vertex_info, `[[`, "trace"), na.rm = TRUE),
     xlab = "Time (s)", ylab = "% Signal Change",
     main = "Top 10 Vertex Traces")

# Assign distinct colors
cols <- rainbow(10)

# Plot each trace
for (i in 1:10) {
  v_id <- top10$vertex[i]
  trace <- vertex_info[[which(sapply(vertex_info, `[[`, "vertex") == v_id)]]$trace
  time_axis <- seq(0, by = TR, length.out = length(trace))
  lines(time_axis, trace, col = cols[i], lwd = 2)
}

# Add legend
legend("topright",
       legend = paste("Vertex", top10$vertex),
       col = cols, lwd = 2)




#===============================================================
# Explore the Time Course of a Single Vertex
#===============================================================


# --- Parameters ---
TR <- 0.8
vertex_id <- 10699
cutoff_sec <- 20
cutoff_idx <- floor(cutoff_sec / TR) + 1

# --- Extract and trim signal ---
raw_signal <- dt$data$cortex_left[vertex_id, ]
signal <- raw_signal[cutoff_idx:length(raw_signal)]
time <- seq(0, by = TR, length.out = length(signal))

# --- Z-score and shift to start at zero ---
z_signal <- scale(signal)
z_signal <- as.numeric(z_signal)
z_signal <- z_signal - z_signal[1]

# --- Apply simple moving average smoothing (window size = 5) ---
smooth_z <- stats::filter(z_signal, rep(1/5, 5), sides = 2)

# --- Plot both raw and smoothed z-scored signal ---
plot(time, z_signal, type = "l", col = "blue", lwd = 2,
     xlab = "Time (s)", ylab = "Z-scored Signal",
     main = paste("Z-scored Time Course - Vertex", vertex_id))
lines(time, smooth_z, col = "red", lwd = 2)
abline(h = 0, col = "gray", lty = 2)

legend("topright", legend = c("Z-scored", "Smoothed"),
       col = c("blue", "red"), lwd = 2)



#===============================================================
# Compute Block-Averaged PSC for a Single Vertex
#===============================================================

# --- Timing Parameters ---
cycle_sec <- 30                         # Block duration (stim + rest)
block_len <- floor(cycle_sec / TR)     
checker_start_sec <- 20
n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

# --- Compute block start times ---
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# --- Get time course and MNI coordinates ---
ts <- dt$data$cortex_left[vertex_id, ]
mni_coords <- surfL$data$pointset[vertex_id, ]
print(mni_coords)
#  -38.081261   5.449152  -4.550397

# --- Slice time series into blocks ---
block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
for (i in seq_along(valid_starts)) {
  range <- valid_starts[i] + 0:(block_len - 1)
  block_mat[i, ] <- ts[range]
}

# --- Compute PSC per block using last 10s as baseline ---
baseline_range <- (floor(20 / TR) + 1):block_len  # Last 10s = rest
psc_mat <- sweep(block_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "-")
psc_mat <- 100 * sweep(psc_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "/")

# --- Compute mean and SE trace ---
mean_trace <- colMeans(psc_mat, na.rm = TRUE)
se_trace <- apply(psc_mat, 2, function(x) sd(x, na.rm = TRUE) / sqrt(sum(!is.na(x))))
time <- seq(0, by = TR, length.out = block_len)

# --- Latency to peak and AUC ---
peak_index <- which.max(mean_trace)
latency_to_peak <- time[peak_index]
peak_value <- mean_trace[peak_index]

cat("Latency to peak for vertex", vertex_id, "is", round(latency_to_peak, 2), "seconds\n")
cat("Peak % signal change:", round(peak_value, 2), "%\n")

# AUC (area under the curve) using trapezoidal rule
auc <- sum(diff(time) * (head(mean_trace, -1) + tail(mean_trace, -1)) / 2)
cat("AUC for vertex", vertex_id, "is", round(auc, 2), "%·s\n")


# --- Plot mean trace with SE and all individual blocks ---
plot(time, mean_trace, type = "l", col = "blue", lwd = 2,
     xlab = "Time (s)", ylab = "% Signal Change",
     main = paste("Block-Averaged PSC - Vertex", vertex_id),
     ylim = range(c(mean_trace + se_trace, mean_trace - se_trace), na.rm = TRUE))

# Shaded confidence interval (±1 SE)
polygon(c(time, rev(time)),
        c(mean_trace + se_trace, rev(mean_trace - se_trace)),
        col = rgb(0, 0, 1, 0.2), border = NA)

# Overlay individual blocks
matlines(time, t(psc_mat), col = rgb(0.7, 0.7, 0.7, 0.5), lty = 1)

legend("topright", legend = c("Mean Trace", "Individual Blocks", "±1 SE"),
       col = c("blue", "gray", rgb(0, 0, 1, 0.2)), lwd = 2, bty = "n")


#===============================================================
# Optional: Get MNI coordinates and visualize on brain surface
#===============================================================

# --- Get time course and MNI coordinates ---
ts <- dt$data$cortex_left[vertex_id, ]
mni_coords <- surfL$data$pointset[vertex_id, ]
print(mni_coords)
#  -38.081261   5.449152  -4.550397

library(gifti)
library(rgl)

# Load surface for left hemisphere (or right)
# surfL <- readgii("your_surface_file.L.midthickness.32k_fs_LR.surf.gii")
coords <- surfL$data$pointset  # MNI coordinates of each vertex

open3d()
plot3d(coords, col = "gray", size = 1, type = "s",
       xlab = "X", ylab = "Y", zlab = "Z", aspect = FALSE)

target_coord <- c(-38.08126, 5.449152, -4.550397)

# Add red sphere at the target coordinate
spheres3d(x = target_coord[1], 
          y = target_coord[2], 
          z = target_coord[3], 
          radius = 1.5, 
          color = "red")

text3d(target_coord[1], target_coord[2], target_coord[3] + 2,
       texts = "Target MNI", col = "red")


#===============================================================
# Optional: Get vertex from MNI coordinates
#==============================================================
# Example MNI coordinate
mni_coord <- c(30, 9, 45)

# Load surface point coordinates (already done)
coords <- surfL$data$pointset  # matrix [n_vertices x 3]

# Find the index of the closest vertex
dists <- apply(coords, 1, function(row) sum((row - mni_coord)^2))
vertex_index <- which.min(dists)

# Output
cat("Closest vertex index:", vertex_index, "\n") # 2089


# putting eveything together in a single function
find_nearest_vertex <- function(mni_coord, surf_coords) {
  dists <- apply(surf_coords, 1, function(row) sum((row - mni_coord)^2))
  which.min(dists)
}

# Use it
vertex_index <- find_nearest_vertex(mni_coord, surfL$data$pointset)


#===============================================================
# Compute AUC and Latency to Peak for a Set of Vertices
#===============================================================

vertex_ids <- c(20214, 19192, 20261, 10699, 10654, 19168, 19220, 20354, 19356, 10515)

results <- data.frame(vertex = integer(), auc = numeric(), latency = numeric())

for (vertex_id in vertex_ids) {
  ts <- dt$data$cortex_left[vertex_id, ]
  
  # Slice into blocks
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (i in seq_along(valid_starts)) {
    range <- valid_starts[i] + 0:(block_len - 1)
    block_mat[i, ] <- ts[range]
  }
  
  # Percent signal change using last 10s as baseline
  baseline_range <- (floor(20 / TR) + 1):block_len
  psc_mat <- sweep(block_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "-")
  psc_mat <- 100 * sweep(psc_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "/")
  
  mean_trace <- colMeans(psc_mat, na.rm = TRUE)
  time <- seq(0, by = TR, length.out = block_len)
  
  # AUC and latency to peak
  auc <- sum(diff(time) * (head(mean_trace, -1) + tail(mean_trace, -1)) / 2)
  peak_index <- which.max(mean_trace)
  latency <- time[peak_index]
  
  results <- rbind(results, data.frame(vertex = vertex_id, auc = auc, latency = latency))
}

# --- Plot AUC vs Latency ---
plot(results$latency, results$auc,
     xlab = "Latency to Peak (s)", ylab = "AUC (%·s)",
     main = "AUC vs. Latency to Peak (Top Vertices)",
     pch = 19, col = "darkblue")

# Add vertex labels
text(results$latency, results$auc, labels = results$vertex, pos = 3, cex = 0.8)



