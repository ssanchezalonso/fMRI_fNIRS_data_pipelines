


# -- Visualization of the mean of right and left cortices (i.e., no subcortical structures)
library(ciftiTools)

# Load the dtseries file
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii", brainstructures = c("left", "right"))

# Check time dimension (should be something like: n_vertices x n_timepoints)
dim(dt$data$cortex_left)  # e.g., 29696 x 450 (vertices x timepoints)


# Compute mean over time for left and right hemispheres
mean_left <- rowMeans(dt$data$cortex_left)
mean_right <- rowMeans(dt$data$cortex_right)

# Create a new xifti object with one timepoint
dt_mean <- dt  # copy original object
dt_mean$data$cortex_left <- matrix(mean_left, ncol = 1)
dt_mean$data$cortex_right <- matrix(mean_right, ncol = 1)
dt_mean$meta$time <- NULL  # remove time metadata to treat it as a scalar

# Plot the mean activity across time for each brain structure
# Plot the scalar map
plot(dt_mean)
write_cifti(dt_mean, "mean_activation.dscalar.nii")

# Remove the first 10 sec in dtseries
TR <- 0.8  # seconds per volume
remove_seconds <- 10
remove_n <- ceiling(remove_seconds / TR)  # round up to full frames


# Remove first N timepoints from cortex data
dtseries_data$data$cortex_left <- dtseries_data$data$cortex_left[, -(1:remove_n), drop = FALSE]
dtseries_data$data$cortex_right <- dtseries_data$data$cortex_right[, -(1:remove_n), drop = FALSE]

# If subcortical data is present
if (!is.null(dtseries_data$data$subcort)) {
  dtseries_data$data$subcort <- dtseries_data$data$subcort[, -(1:remove_n), drop = FALSE]
}

str(dtseries_data)
# Remove time metadata
if (!is.null(dt$meta$time)) {
  dtseries_data$meta$cifti$time_step <- dtseries_data$meta$cifti$time_step # keep original TR
  dtseries_data$meta$cifti$time_start  <- dtseries_data$meta$cifti$time_start + remove_n * TR  # update start
}

ncol(dtseries_data$data$cortex_left)  # should be original minus 13








# Get left and right cortex indices for Visual1 & Visual2
vis_left_idx <- which(dlabel$data$cortex_left %in% visual_keys)
vis_right_idx <- which(dlabel$data$cortex_right %in% visual_keys)


# Extract time series
ts_left <- dtseries_data$data$cortex_left[vis_left_idx, , drop = FALSE]
ts_right <- dtseries_data$data$cortex_right[vis_right_idx, , drop = FALSE]

# Combine and compute mean signal across vertices
mean_vis_ts <- colMeans(rbind(ts_left, ts_right), na.rm = TRUE)


plot(mean_vis_ts, type = "l", lwd = 2, col = "blue",
     xlab = "Time (frames)", ylab = "Mean Signal",
     main = "Visual Cortex (Visual1 + Visual2) Time Series")



#_____________________________________________________
# ----------------------------
# 1. Setup
# ----------------------------
library(ciftiTools)

# Set path to Connectome Workbench
ciftiTools.setOption('wb_path', "/Applications/workbench")







#---------------------------------------------------------------
#------------------- HBO DATA ----------------------------------
#---------------------------------------------------------------
# Read and visualize a CIFTI file 
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard")
list.files()

dtseries_data <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")
dtseries_data
str(dtseries_data)

# Add GIFTI surface geometries
cifti_fname <- ciftiTools::ciftiTools.files()$cifti["dtseries"]
surfL_fname <- ciftiTools.files()$surf["left"]
surfR_fname <- ciftiTools.files()$surf["right"]
dtseries_data <- add_surf(dtseries_data, surfL=surfL_fname, surfR=surfR_fname)
dtseries_data

# Get the number of timepoints and TR
n_timepoints <- ncol(dtseries_data)           # number of timepoints: 450 (360/0.8)
TR <- dtseries_data$meta$cifti$time_step      # TR in seconds: 0.8
total_duration_sec <- n_timepoints * TR       # Total duration: 360 sec

# Create timing file
# For example: checkerboard starts at 20s, lasts 10s, alternates with 20s rest
checker_start_sec <- 20
checker_dur_sec <- 10
cycle_sec <- 30

# Compute start frames
start_secs <- seq(checker_start_sec, total_duration_sec - checker_dur_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
block_length_frames <- floor(checker_dur_sec / TR)

# Build and write blocks.txt (timig files)
blocks_df <- data.frame(start_frames, block_length_frames)
write.table(blocks_df, "blocks.txt", sep = " ", row.names = FALSE, col.names = FALSE, quote = FALSE)


# -- Visualization of mean signal in V1
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")

# ----------------------------
# 2. Load label key
# ----------------------------
label_key <- read.table("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt",sep = "\t", header = TRUE, stringsAsFactors = FALSE)
head(label_key)
str(label_key)

# Get KEYVALUEs for Visual1 and Visual2 networks
visual_keys <- label_key$KEYVALUE[label_key$NETWORK %in% c("Visual1", "Visual2")]

# ----------------------------
# 3. Load parcellation and functional data
# ----------------------------
dlabel <- read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard")
dt <- dtseries_data


# ----------------------------
# 4. Get vertex indices for visual cortex
# ----------------------------
vis_left_idx <- which(dlabel$data$cortex_left %in% visual_keys)
vis_right_idx <- which(dlabel$data$cortex_right %in% visual_keys)


# ----------------------------
# 5. Extract visual cortex time series
# ----------------------------
ts_left <- dt$data$cortex_left[vis_left_idx, , drop = FALSE]
ts_right <- dt$data$cortex_right[vis_right_idx, , drop = FALSE]
vis_ts <- rbind(ts_left, ts_right)

# ----------------------------
# 6. Define block design parameters
# ----------------------------
TR <- dt$meta$cifti$time_step    # Repetition time
n_timepoints <- ncol(vis_ts)
total_duration <- n_timepoints * TR

checker_start_sec <- 20     # first checkerboard stimulus onset
checker_dur_sec <- 10       # duration of stimulus ON period
cycle_sec <- 30             # stimulus cycle (stim + baseline)
block_len <- floor(cycle_sec / TR)  # now 30s per block

# Get start times for each cycle
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)

# Only keep blocks that fully fit within the time series
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# ----------------------------
# 7. Compute 30s block average
# ----------------------------
block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)

for (i in seq_along(valid_starts)) {
  block_range <- valid_starts[i] + 0:(block_len - 1)
  block_data <- vis_ts[, block_range, drop = FALSE]
  block_mat[i, ] <- colMeans(block_data, na.rm = TRUE)
}

block_avg <- colMeans(block_mat, na.rm = TRUE)

# ----------------------------
# 7. Compute normalized % signal change per 30s block
# ----------------------------

# Define block length (30s = stim + rest)
block_len <- floor(cycle_sec / TR)

# Find all valid block starts
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# Initialize matrix: rows = blocks, columns = timepoints
block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)

for (i in seq_along(valid_starts)) {
  block_range <- valid_starts[i] + 0:(block_len - 1)
  block_data <- vis_ts[, block_range, drop = FALSE]  # shape: vertices × block_len
  
  # Average across vertices
  block_ts <- colMeans(block_data, na.rm = TRUE)
  
  # Normalize to percent signal change for this block
  baseline <- mean(block_ts[1:(5/TR)])  # first 5s as baseline
  block_mat[i, ] <- 100 * (block_ts - baseline) / baseline
}

# Compute average and standard error
block_avg <- colMeans(block_mat, na.rm = TRUE)
block_se <- apply(block_mat, 2, function(x) sd(x, na.rm = TRUE) / sqrt(sum(!is.na(x))))

# Time axis
time_axis <- seq(0, by = TR, length.out = block_len)



# ----------------------------
# 8. Plot
# ----------------------------
time_axis <- seq(0, by = TR, length.out = block_len)

plot(time_axis, block_avg, type = "l", lwd = 2, col = "blue",
     xlab = "Time within Block (s)", ylab = "Mean Signal",
     main = "Block-Averaged Visual Cortex Response (30s cycle)")

# Mark stimulus ON period: 0–10s
abline(v = 0, lty = 2, col = "gray")
abline(v = checker_dur_sec, lty = 2, col = "gray")


# ----------------------------
# 8. Plot results
# ----------------------------
plot(time_axis, block_avg, type = "n", ylim = range(block_mat, na.rm = TRUE),
     xlab = "Time within Block (s)", ylab = "% Signal Change",
     main = "Visual Cortex Response: 30s Cycle\n(mean ± SE)")

# Optional: gray lines for each block
for (i in 1:nrow(block_mat)) {
  lines(time_axis, block_mat[i, ], col = "lightgray")
}

# Add confidence interval (shaded)
polygon(c(time_axis, rev(time_axis)),
        c(block_avg + block_se, rev(block_avg - block_se)),
        col = adjustcolor("blue", alpha.f = 0.2), border = NA)

# Plot mean trace
lines(time_axis, block_avg, col = "blue", lwd = 2)

# Mark stimulus ON period: 0–10s
abline(v = 0, lty = 2, col = "gray30")
abline(v = checker_dur_sec, lty = 2, col = "gray30")

legend("topright", legend = c("Mean ± SE", "Individual Blocks"),
       col = c("blue", "lightgray"), lty = 1, lwd = c(2, 1), bg = "white")


# What this plot shows:
# Blue line: mean % signal change across blocks
# Shaded band: ±1 standard error
# Gray lines: individual block responses (noisy but informative)
# Vertical lines at 0s and 10s show stimulus ON window












#_____________________________________________________
# Per parcel plot
library(ciftiTools)
library(RColorBrewer)


# Load files
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")
label_key <- read.table("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt",
                        sep = "\t", header = TRUE, stringsAsFactors = FALSE)
dlabel <- read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard")
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")

# Define TR and time info
TR <- 0.8
n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

# Block parameters
checker_start_sec <- 20
checker_dur_sec <- 10
cycle_sec <- 30
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor(10 / TR)

# Compute valid block starts
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# Get all visual parcels (Visual1 and Visual2 only)
visual_parcels <- label_key[label_key$NETWORK %in% c("Visual1", "Visual2"), ]

# Set up plot
colors <- brewer.pal(min(nrow(visual_parcels), 8), "Set1")
plot(NULL, xlim = c(0, cycle_sec), ylim = c(-2, 5),
     xlab = "Time within Block (s)", ylab = "% Signal Change",
     main = "Visual Cortex Parcels: Block-Averaged Responses")

# Loop through parcels
for (i in seq_len(nrow(visual_parcels))) {
  parcel_id <- visual_parcels$KEYVALUE[i]
  parcel_name <- visual_parcels$GLASSERLABELNAME[i]
  
  # Get vertex indices
  hemi <- visual_parcels$HEMISPHERE[i]
  if (hemi == "L") {
    idx <- which(dlabel$data$cortex_left == parcel_id)
    ts <- dt$data$cortex_left[idx, , drop = FALSE]
  } else {
    idx <- which(dlabel$data$cortex_right == parcel_id)
    ts <- dt$data$cortex_right[idx, , drop = FALSE]
  }
  
  # Skip if no data
  if (length(idx) == 0 || nrow(ts) == 0) next
  
  # Extract and normalize blocks
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
    
    # Baseline from last 10s of block (rest period)
    baseline <- mean(tail(block_ts, rest_baseline_len))
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  # Mean trace across blocks
  trace <- colMeans(block_mat, na.rm = TRUE)
  
  # Plot
  lines(seq(0, by = TR, length.out = block_len), trace,
        col = colors[(i - 1) %% length(colors) + 1], lwd = 2)
}

# Add vertical lines for stimulus window
abline(v = 0, lty = 2, col = "gray40")
abline(v = checker_dur_sec, lty = 2, col = "gray40")

legend("topright", legend = visual_parcels$GLASSERLABELNAME, col = colors,
       lwd = 2, cex = 0.7, bg = "white", title = "Visual Parcels")


#_____________________________________________________
# Another option separating left and right hemisphere
# Load everything as before (label_key, dlabel, dt, etc.)

# Setup two-panel plot
par(mfrow = c(1, 2))  # 1 row, 2 columns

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
    
    if (hemi == "L") {
      idx <- which(dlabel$data$cortex_left == parcel_id)
      ts <- dt$data$cortex_left[idx, , drop = FALSE]
    } else {
      idx <- which(dlabel$data$cortex_right == parcel_id)
      ts <- dt$data$cortex_right[idx, , drop = FALSE]
    }
    
    if (length(idx) == 0 || nrow(ts) == 0) next
    
    # Extract and normalize blocks
    block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
    for (b in seq_along(valid_starts)) {
      range <- valid_starts[b] + 0:(block_len - 1)
      block_ts <- colMeans(ts[, range, drop = FALSE], na.rm = TRUE)
      baseline <- mean(tail(block_ts, rest_baseline_len))
      block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
    }
    
    trace <- colMeans(block_mat, na.rm = TRUE)
    
    # Plot trace
    lines(seq(0, by = TR, length.out = block_len), trace,
          col = colors[(i - 1) %% length(colors) + 1], lwd = 2)
  }
  
  # Add stimulus window markers
  abline(v = 0, lty = 2, col = "gray40")
  abline(v = checker_dur_sec, lty = 2, col = "gray40")
  
  legend("topright", legend = parcels$GLASSERLABELNAME, col = colors,
         lwd = 2, cex = 0.7, bg = "white", title = paste(hemi, "Parcels"))
}

# Reset panel layout
par(mfrow = c(1, 1))











#_____________________________________________________

# identify parcel with the highest signal change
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

#_______________________________________

#_____________________________________________________
# Mapping individual voxels/vertices

# Example: Get time series from vertex index 12345 in the left cortex
vertex_index <- 12345  # must be ≤ 29696 for left hemisphere (32k mesh)
v_ts <- dt$data$cortex_left[vertex_index, ]  # dimensions: 1 x time

library(gifti)

# Load the surface with MNI coordinates
surf <- readgii("fs_LR.32k.L.midthickness_MNI.surf.gii")

# Get 3D MNI coordinate of the vertex
v_mni <- surf$data$pointset[vertex_index, ]  # [x, y, z]


TR <- 0.8  # in seconds
time_axis <- seq(0, by = TR, length.out = length(v_ts))

plot(time_axis, v_ts, type = "l", col = "darkblue", lwd = 2,
     xlab = "Time (s)", ylab = "Signal", main = paste("Vertex", vertex_index))


v1_vertices <- c(12345, 12456, 13000)  # example
v1_ts <- dt$data$cortex_left[v1_vertices, ]
mean_v1_ts <- colMeans(v1_ts, na.rm = TRUE)

plot(time_axis, mean_v1_ts, type = "l", col = "red", lwd = 2,
     main = "Mean V1 Vertex Signal")


#_____________________________________________________


# -- Calculating the block average
# library(ciftiTools)
# dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")
# str(dt$data)

TR <- dtseries_data$meta$cifti$time_step 
checker_start_sec <- 20
checker_dur_sec <- 10
cycle_sec <- 30
n_timepoints <-  ncol(dtseries_data)  
n_timepoints <- ncol(dt$data$cortex_left)

# Get total scan duration
total_duration <- n_timepoints * TR

# Block timing
checker_start_sec <- 20
checker_dur_sec <- 10
cycle_sec <- 30
block_len <- floor(checker_dur_sec / TR)
start_secs <- seq(checker_start_sec, total_duration - checker_dur_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# Helper: extract timepoints from each region for a single block
extract_block <- function(data_list, frames) {
  lapply(data_list, function(region_data) {
    region_data[, frames, drop = FALSE]
  })
}

# Extract all blocks
blocks_data <- lapply(valid_starts, function(start) {
  frames <- start + seq_len(block_len) - 1
  extract_block(dt$data, frames)
})

# Average across blocks
# For each region: reduce across blocks, then rowMean
avg_data <- lapply(names(dt$data), function(region) {
  region_blocks <- lapply(blocks_data, function(block) block[[region]])
  mean_matrix <- Reduce("+", region_blocks) / length(region_blocks)
  matrix(rowMeans(mean_matrix), ncol = 1)
})
names(avg_data) <- names(dt$data)


# Create new xifti object with averaged timepoint
dt_avg <- dt
dt_avg$data <- avg_data

# Save the result
write_cifti(dt_avg, "checker_avg.dtseries.nii")

# Find all start times (in seconds) of checkerboard blocks
start_secs <- seq(checker_start_sec, total_duration_sec - checker_dur_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
block_length_frames <- floor(checker_dur_sec / TR)

start_frames <- c(25, 62, 100, 137, 175, 212, 250, 287, 325, 362, 400)
block_length_frames <- 11

# Now safely extract and average the blocks
blocks_data <- lapply(start_frames, function(start) {
  idx <- start + seq_len(block_length_frames) - 1
  dt$data[, idx, drop = FALSE]
})

# Average across blocks
block_avg_matrix <- Reduce("+", blocks_data) / length(blocks_data)

# Replace data with the averaged block (as 1 timepoint)
dt_avg <- dt
dt_avg$data <- matrix(rowMeans(block_avg_matrix), ncol = 1)

# Save the result
write_cifti(dt_avg, "checker_avg.dtseries.nii")

# visualize result
library(ciftiTools)

avg_dt <- read_cifti("checker_avg.dtseries.nii")

# Plot the single averaged timepoint (only one column)
plot(avg_dt)
plot(avg_dt, idx = 1, colors = "blue-red", zlim = c(-2, 2))


# -- Visualize point from visual cortex
vertex_idx <- 5000  # change to your desired vertex
# Checkerboard blocks
checker_start_sec <- 20
plot_window_sec <- 30
cycle_sec <- 30  # 10s checker, 20s rest

# Timepoints per 30s window
window_len <- floor(plot_window_sec / TR)

# Start frames of each checkerboard block
start_secs <- seq(checker_start_sec, total_duration - plot_window_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + window_len <= n_timepoints]

# Extract 30s of data from each checkerboard onset
ts_blocks <- lapply(valid_starts, function(start) {
  idx <- start + seq_len(window_len) - 1
  dt$data$cortex_left[vertex_idx, idx]
})

# Convert to matrix: rows = blocks, cols = timepoints
ts_matrix <- do.call(rbind, ts_blocks)

# Average across blocks
block_avg_ts <- colMeans(ts_matrix)
time_within_block <- seq(0, by = TR, length.out = length(block_avg_ts))

# Plot
plot(time_within_block, block_avg_ts, type = "l", lwd = 2,
     xlab = "Time since checkerboard onset (s)", ylab = "Signal",
     main = paste("30-sec Time Course after Checkerboard Onset\nVertex", vertex_idx, "- Left Cortex"))


# Plot all block trials as background
matplot(time_within_block, t(ts_matrix), type = "l", col = "grey", lty = 1,
        xlab = "Time (s)", ylab = "Signal",
        main = "Individual Trials + Block Average")
lines(time_within_block, block_avg_ts, col = "red", lwd = 2)



# Visualize MNI coordinate

mni_coord <- c(-30, -85, 10)  # Replace with your target coordinate
# Get subcortical transform matrix
trans_mat <- dt$meta$subcort$trans_mat  # 4x4 matrix from MNI to voxel space

# Convert MNI → voxel indices
voxel_coord <- round(solve(trans_mat) %*% c(mni_coord, 1))[1:3]

mask <- dt$meta$subcort$mask  # logical array [91 x 109 x 91]
dims <- dim(mask)

# Safety check: are we within volume bounds?
if (any(voxel_coord < 1) || any(voxel_coord > dims)) {
  stop("Voxel coordinate is outside the brain volume.")
}

# Check mask at voxel
is_masked <- mask[voxel_coord[1], voxel_coord[2], voxel_coord[3]]


# Read the gifti surface file
surf <- readgii("fs_LR.32k.R.midthickness.surf.gii")
coords <- surf$data$pointset  # 32k x 3 matrix of MNI coordinates

# find the vertex neaerest to your mni coordinate
mni_coord <- c(30, 9, 45)  # your visual cortex coordinate

# Compute distances from each vertex
distances <- apply(coords, 1, function(v) sqrt(sum((v - mni_coord)^2)))
vertex_index <- which.min(distances)

cat("Closest vertex index:", vertex_index, "\n")
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")
ts_full <- dt$data$cortex_left[vertex_index, ]
str(dt)



# Get medial wall mask for right cortex
mask <- dt$meta$cortex$medial_wall_mask$right  # logical vector, length 32,492

# Map from surface space (fs_LR 32k) to data index
# This gives you all included vertices
included_vertices <- which(!mask)

# Now check:
length(included_vertices) == nrow(dt$data$cortex_right)  # Should be TRUE

# Your surface vertex index (from fs_LR 32k)
surface_vertex_index <- vertex_index  # from earlier code

# Check if this vertex is included
if (!mask[surface_vertex_index]) {
  # Find the corresponding row in the data matrix
  data_index <- which(included_vertices == surface_vertex_index)
  
  # Now extract the time series
  ts_full <- dt$data$cortex_right[data_index, ]
} else {
  stop("Your selected MNI coordinate maps to a vertex inside the medial wall (excluded in the CIFTI file).")
}



#  Find the nearest unmasked vertex to your MNI coordinate
library(ciftiTools)
library(gifti)

# 1. Load your CIFTI file
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")

# 2. Load the right hemisphere surface
surf <- readgii("fs_LR.32k.R.midthickness.surf.gii")  # adjust path if needed
coords <- surf$data$pointset                         # vertex MNI coordinates (32492 x 3)

# 3. Get medial wall mask for right cortex
mask <- dt$meta$cortex$medial_wall_mask$right        # logical vector of length 32492
included_vertices <- which(!mask)                    # indices of unmasked vertices
included_coords <- coords[included_vertices, ]       # MNI coords of valid vertices

# 4. Your original MNI coordinate (in medial wall)
mni_coord <- c(30, 9, 45)

# 5. Find closest unmasked vertex
distances <- apply(included_coords, 1, function(v) sqrt(sum((v - mni_coord)^2)))
min_idx <- which.min(distances)

# 6. Map back to surface + data indices
surface_vertex_index <- included_vertices[min_idx]  # in fs_LR space
data_index <- min_idx                               # row in dt$data$cortex_right

# 7. Extract time series
ts_full <- dt$data$cortex_right[data_index, ]

# Check which vertex you are using: 
cat("Using surface vertex", surface_vertex_index,
    "with MNI coordinates:", paste(round(coords[surface_vertex_index, ], 1), collapse = ", "), "\n")
# Using surface vertex 2827 with MNI coordinates: 6.2, 6.6, 28.4 

# extract 30 blocks and plot the average
# Define timing
TR <- dt$meta$cifti$time_step
plot_window_sec <- 30
window_len <- floor(plot_window_sec / TR)

checker_start_sec <- 20
cycle_sec <- 30
n_timepoints <- length(ts_full)
total_duration <- n_timepoints * TR

start_secs <- seq(checker_start_sec, total_duration - plot_window_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + window_len <= n_timepoints]

# Extract windows
ts_matrix <- sapply(valid_starts, function(start) {
  idx <- start + seq_len(window_len) - 1
  ts_full[idx]
})

# Average and plot
block_avg_ts <- rowMeans(ts_matrix)
time_within_block <- seq(0, by = TR, length.out = window_len)

plot(time_within_block, block_avg_ts, type = "l", lwd = 2,
     xlab = "Time since checkerboard onset (s)", ylab = "Signal",
     main = paste("Block-Averaged Response Near MNI (30, 9, 45)"))


# Code using Left V1
library(ciftiTools)
library(gifti)

# --- Load CIFTI data ---
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")

# --- Load left hemisphere midthickness surface ---
surf <- readgii("fs_LR.32k.L.midthickness.surf.gii")
coords <- surf$data$pointset  # 32492 x 3 matrix

# --- Medial wall mask ---
mask <- dt$meta$cortex$medial_wall_mask$left
included_vertices <- which(!mask)
included_coords <- coords[included_vertices, ]

# --- MNI coordinate in Left V1 ---
mni_coord <- c(-30, -85, 10)

# --- Find closest unmasked vertex ---
distances <- apply(included_coords, 1, function(v) sqrt(sum((v - mni_coord)^2)))
min_idx <- which.min(distances)
surface_vertex_index <- included_vertices[min_idx]  # fsLR vertex
data_index <- min_idx  # index in dt$data$cortex_left

# --- Extract full time series from that vertex ---
ts_full <- dt$data$cortex_left[data_index, ]

# --- Block timing ---
TR <- dt$meta$cifti$time_step         # e.g., 0.8s
plot_window_sec <- 30
window_len <- floor(plot_window_sec / TR)

checker_start_sec <- 20              # first checker block
cycle_sec <- 30                      # 10s checker + 20s rest
n_timepoints <- length(ts_full)
total_duration <- n_timepoints * TR

start_secs <- seq(checker_start_sec, total_duration - plot_window_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + window_len <= n_timepoints]

# --- Extract time windows for each block ---
ts_matrix <- sapply(valid_starts, function(start) {
  idx <- start + seq_len(window_len) - 1
  ts_full[idx]
})

# --- Compute block-average and time axis ---
block_avg_ts <- rowMeans(ts_matrix)
time_within_block <- seq(0, by = TR, length.out = window_len)

# --- Plot ---
plot(time_within_block, block_avg_ts, type = "l", lwd = 2,
     xlab = "Time since checkerboard onset (s)", ylab = "Signal",
     main = paste("Block-Averaged Response\nNearest Vertex to MNI (-30, -85, 10) — Left V1"))






# -- Find the vertex with the highest signal
TR <- dt$meta$cifti$time_step
n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

checker_start_sec <- 20
block_duration <- 10
cycle_duration <- 30

block_len <- floor(block_duration / TR)
start_secs <- seq(checker_start_sec, total_duration - block_duration, by = cycle_duration)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]


# Helper: extract all checker timepoints as a flat vector of indices
checker_indices <- unlist(lapply(valid_starts, function(start) start + seq_len(block_len) - 1))

# Function to get max across time for each vertex
get_peak <- function(region_data) {
  apply(region_data[, checker_indices, drop = FALSE], 1, max)
}

# Peak per vertex for left and right cortices
left_peaks <- get_peak(dt$data$cortex_left)
right_peaks <- get_peak(dt$data$cortex_right)

# Get global max
max_left <- max(left_peaks)
max_right <- max(right_peaks)

if (max_left >= max_right) {
  side <- "left"
  vertex_index <- which.max(left_peaks)
  ts_full <- dt$data$cortex_left[vertex_index, ]
} else {
  side <- "right"
  vertex_index <- which.max(right_peaks)
  ts_full <- dt$data$cortex_right[vertex_index, ]
}

cat("Max peak found in", side, "hemisphere, vertex index", vertex_index, "\n")

plot_window_sec <- 30
window_len <- floor(plot_window_sec / TR)

ts_matrix <- sapply(valid_starts, function(start) {
  idx <- start + seq_len(window_len) - 1
  ts_full[idx]
})

block_avg_ts <- rowMeans(ts_matrix)
time_within_block <- seq(0, by = TR, length.out = window_len)

# Plot average
plot(time_within_block, block_avg_ts, type = "l", lwd = 2,
     xlab = "Time since checker onset (s)", ylab = "Signal",
     main = paste("Block-Averaged Signal\nPeak Vertex in", side, "hemisphere (#", vertex_index, ")"))



# Create scalar data with 0s and a 1 at the peak vertex
scalar_data <- list(
  cortex_left = if (side == "left") {
    x <- rep(0, nrow(dt$data$cortex_left))
    x[vertex_index] <- 1
    matrix(x, ncol = 1)
  } else NULL,
  
  cortex_right = if (side == "right") {
    x <- rep(0, nrow(dt$data$cortex_right))
    x[vertex_index] <- 1
    matrix(x, ncol = 1)
  } else NULL,
  
  subcort = NULL
)

dt_scalar <- dt
dt_scalar$data <- scalar_data

# Save to dscalar
write_cifti(dt_scalar, "peak_vertex.dscalar.nii")





xii <- read_cifti(
  cifti_fname, 
  surfL_fname=surfL_fname, surfR_fname=surfR_fname,
  resamp_res=4000
)
view_xifti_surface(xii) # or plot(xii)
# view_xifti_volume(xii) if subcortex is present


# Access CIFTI data ---------------------------------------------
cortexL <- xii$data$cortex_left
cortexL_mwall <- xii$meta$medial_wall_mask$left
cortexR <- xii$data$cortex_right
cortexR_mwall <- xii$meta$medial_wall_mask$right
# subcortVol <- xii$data$subcort
# subcortLabs <- xii$meta$subcort$labels
# subcortMask <- xii$meta$subcort$mask
surfL <- xii$surf$cortex_left
surfR <- xii$surf$cortex_right



# Create a `"xifti"` from data ----------------------------------
xii2 <- as.xifti(
  cortexL=cortexL, cortexL_mwall=cortexL_mwall,
  cortexR=cortexR, cortexR_mwall=cortexR_mwall,
  #subcortVol=subcortVol, subcortLabs=subcortLabs,
  #subcortMask=subcortMask,
  surfL=surfL, surfR=surfR
)


# Write a CIFTI file --------------------------------------------
#write_cifti(xii2, "my_cifti.dtseries.nii")


# Surface visualization
# Normally `cex.title` doesn't need to be set, as it defaults to a good choice.
#   But when knitting static images this way, the default becomes a bit too big
#   based on how knitting works.
view_xifti_surface(dtseries_data, idx=1, zlim=c(1,2), title='color_mode = "sequential"', cex.title=1.3)





#_____________________________________________________
# Load files
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard/ColeAnticevicNetPartition-master")
label_key <- read.table("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt",
                        sep = "\t", header = TRUE, stringsAsFactors = FALSE)
dlabel <- read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")
setwd("/Users/ssanchezalonso/Desktop/main_folder/Yale_CSC/Research/ResearchProjects/fMRI.fNIRS/Simult-fMRI-fNIRS/5.Data_Analysis/2.fMRI_data_analysis/checkerboard_wb/bold5_checkerboard")
dt <- read_cifti("7DCC3558TASK_bold5_Atlas.dtseries.nii")

library(gifti)
surfL <- readgii("7DCC3558TASK.L.midthickness.32k_fs_LR.surf.gii")
str(surfL)
head(surfL$data$pointset)  # MNI coordinates of first few vertices


# Example: map vertex 1234 → MNI coordinates
vertex <- 1234
mni_xyz <- surfL$data$pointset[vertex, ]
print(mni_xyz)  # x, y, z in MNI space

# Get signal at this vertex
signal <- dt$data$cortex_left[vertex, ]
plot(signal, type = "l", main = paste("Signal at vertex", vertex))

find_nearest_vertex <- function(optode_xyz, mni_coords) {
  dists <- apply(mni_coords, 1, function(row) sum((row - optode_xyz)^2))
  which.min(dists)
}



#_____________________________________________________
# - identfiy vertices associated with a given parcel
dlabel <- read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")
label_key <- read.csv("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt", sep = "\t")
label_id <- label_key$KEYVALUE[which(label_key$GLASSERLABELNAME == "L_V1_ROI")]
print(label_id)
v1_vertices <- which(dlabel$data$cortex_left == label_id)

# plot where these vertices are on the brain
library(cifti)
library(gifti)
library(rgl)  # For 3D visualization

# # dlabel parcellation
# dlabel <- read_cifti("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR.dlabel.nii")
# 
# # MNI surface mesh (Left hemisphere)
# surfL <- gifti::readgii("fs_LR.32k.L.midthickness_MNI.surf.gii")
# 
# # Parcellation label key
# label_key <- read.csv("CortexSubcortex_ColeAnticevic_NetPartition_wSubcorGSR_parcels_LR_LabelKey.txt", sep = "\t")

# Get label index
label_id <- label_key$KEYVALUE[which(label_key$GLASSERLABELNAME == "L_V1_ROI")]

# Get the vertex indices in cortex_left
v1_vertices <- which(dlabel$data$cortex_left == label_id)

# Plot on brain surface
coords <- surfL$data$pointset  # MNI coordinates of all left hemisphere vertices

# Color: highlight V1 in red, rest in gray
colors <- rep("gray", nrow(coords))
colors[v1_vertices] <- "red"

open3d()
plot3d(coords, col = colors, size = 2, type = "s", xlab = "X", ylab = "Y", zlab = "Z", aspect = FALSE)
title3d("L_V1_ROI on MNI Surface")

# Map verticex to MNI coord
v1_mni_coords <- coords[v1_vertices, ]
head(v1_mni_coords)












#_____________________________________________________
# Identfiy the vertex wtih the highest signal change
# === Parameters ===
TR <- 0.8
cycle_sec <- 30
stim_dur_sec <- 10
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor((cycle_sec - stim_dur_sec) / TR)

n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

checker_start_sec <- 20
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# === Initialize tracker ===
max_signal <- -Inf
best_vertex <- NA
best_trace <- NULL

# === Loop over vertices ===
for (v in 1:nrow(dt$data$cortex_left)) {
  ts <- dt$data$cortex_left[v, ]
  if (all(is.na(ts))) next
  
  # Build block matrix
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (b in seq_along(valid_starts)) {
    range <- valid_starts[b] + 0:(block_len - 1)
    block_ts <- ts[range]
    baseline <- mean(block_ts[(stim_dur_sec / TR + 1):block_len], na.rm = TRUE)  # Use rest period
    block_mat[b, ] <- 100 * (block_ts - baseline) / baseline
  }
  
  trace <- colMeans(block_mat, na.rm = TRUE)
  max_response <- max(trace, na.rm = TRUE)
  
  if (!is.na(max_response) && max_response > max_signal) {
    max_signal <- max_response
    best_vertex <- v
    best_trace <- trace
  }
}

# === Output ===
cat("Vertex with highest peak % signal change:", best_vertex, "\n")
cat("Peak signal change (%):", round(max_signal, 2), "\n")

# === Plot time course ===
time_vec <- seq(0, by = TR, length.out = length(best_trace))
plot(time_vec, best_trace, type = "l", col = "blue", lwd = 2,
     main = paste("Best Vertex:", best_vertex),
     xlab = "Time (s)", ylab = "% Signal Change")
abline(v = stim_dur_sec, col = "red", lty = 2)  # End of stimulus


#_____________________________________________________
# --- Identify the top 10 vertices with highest signal change
# === Setup ===
TR <- 0.8
cycle_sec <- 30
stim_dur_sec <- 10
block_len <- floor(cycle_sec / TR)
rest_baseline_len <- floor((cycle_sec - stim_dur_sec) / TR)

n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR

checker_start_sec <- 20
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# === Store signal change per vertex ===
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

# === Create a data frame of results ===
summary_df <- do.call(rbind, lapply(vertex_info, function(x) {
  data.frame(vertex = x$vertex, max_response = x$max_response)
}))

# === Top 10 vertices ===
top10 <- summary_df[order(-summary_df$max_response), ][1:10, ]

# === Plot their time courses ===
plot(NULL, xlim = c(0, block_len * TR), ylim = range(sapply(vertex_info, `[[`, "trace"), na.rm = TRUE),
     xlab = "Time (s)", ylab = "% Signal Change", main = "Top 10 Vertex Traces")

cols <- rainbow(10)
for (i in 1:10) {
  v_id <- top10$vertex[i]
  trace <- vertex_info[[which(sapply(vertex_info, `[[`, "vertex") == v_id)]]$trace
  lines(seq(0, by = TR, length.out = length(trace)), trace, col = cols[i], lwd = 2)
}
legend("topright", legend = paste("Vertex", top10$vertex), col = cols, lwd = 2)










# -- Plot a single vertex for further exploration
# Set TR (repetition time)
TR <- 0.8  # in seconds

# Vertex index of interest
vertex_id <- 10699

# Extract the signal time course for that vertex
signal <- dt$data$cortex_left[vertex_id, ]

# Time axis
time <- seq(0, by = TR, length.out = length(signal))

# Plot
plot(time, signal, type = "l", col = "blue", lwd = 2,
     xlab = "Time (s)", ylab = "Signal", main = paste("Time Course - Vertex", vertex_id))


# Smooth the time course
lines(time, stats::filter(signal, rep(1/5, 5), sides = 2), col = "red", lwd = 2)
legend("topright", legend = c("Raw", "Smoothed"), col = c("blue", "red"), lwd = 2)

# percent signal change
baseline <- mean(signal[1:(10 / TR)])  # e.g., first 10s as baseline
psc <- 100 * (signal - baseline) / baseline
plot(time, psc, type = "l", col = "darkgreen", lwd = 2,
     xlab = "Time (s)", ylab = "% Signal Change", main = paste("PSC - Vertex", vertex_id))



#_____________________________________________________
# Compute block average for a single vertex
# --- Parameters ---
TR <- 0.8
cycle_sec <- 30
block_len <- floor(cycle_sec / TR)  # full cycle: stim + rest = 30s
checker_start_sec <- 20
n_timepoints <- ncol(dt$data$cortex_left)
total_duration <- n_timepoints * TR
start_secs <- seq(checker_start_sec, total_duration - cycle_sec, by = cycle_sec)
start_frames <- floor(start_secs / TR)
valid_starts <- start_frames[start_frames + block_len <= n_timepoints]

# --- Extract vertex time course ---
vertex_id <- 10699
ts <- dt$data$cortex_left[vertex_id, ]
mni_coords <- surfL$data$pointset[vertex_id, ]
print(mni_coords)


# --- Slice into blocks ---
block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)

for (i in seq_along(valid_starts)) {
  range <- valid_starts[i] + 0:(block_len - 1)
  block_mat[i, ] <- ts[range]
}

# --- Percent signal change per block (baseline = last 10s of block) ---
baseline_range <- (floor(20 / TR) + 1):block_len  # last 10s = rest period
psc_mat <- sweep(block_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "-")
psc_mat <- 100 * sweep(psc_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "/")

# --- Compute block-averaged trace + CI ---
mean_trace <- colMeans(psc_mat, na.rm = TRUE)
se_trace <- apply(psc_mat, 2, function(x) sd(x, na.rm = TRUE) / sqrt(sum(!is.na(x))))
time <- seq(0, by = TR, length.out = block_len)

# --- Latency to Peak ---
peak_index <- which.max(mean_trace)
latency_to_peak <- time[peak_index]
peak_value <- mean_trace[peak_index]

cat("Latency to peak for vertex", vertex_id, "is", round(latency_to_peak, 2), "seconds\n")
cat("Peak % signal change:", round(peak_value, 2), "%\n")

# --- AUC: Area Under the Curve ---
# We'll use the trapezoidal rule: AUC = ∑ (y_i + y_{i+1}) / 2 * Δt

auc <- sum(diff(time) * (head(mean_trace, -1) + tail(mean_trace, -1)) / 2)
cat("AUC for vertex", vertex_id, "is", round(auc, 2), "%*s\n")
# You can interpret the AUC as the total % signal accumulated over the 30s block


# --- Plot ---
plot(time, mean_trace, type = "l", col = "blue", lwd = 2,
     xlab = "Time (s)", ylab = "% Signal Change", main = paste("Block-Averaged PSC - Vertex", vertex_id),
     ylim = range(c(mean_trace + se_trace, mean_trace - se_trace), na.rm = TRUE))

# Shaded confidence interval
polygon(c(time, rev(time)),
        c(mean_trace + se_trace, rev(mean_trace - se_trace)),
        col = rgb(0, 0, 1, 0.2), border = NA)

# Overlay individual blocks (in gray)
matlines(time, t(psc_mat), col = rgb(0.7, 0.7, 0.7, 0.5), lty = 1)

legend("topright", legend = c("Mean Trace", "Individual Blocks", "95% CI"), 
       col = c("blue", "gray", rgb(0, 0, 1, 0.2)), lwd = 2, bty = "n")



#_____________________________________________________
# Compute AUC and latency per vertex
vertex_ids <- c(10699, 8234, 12983, 2374, 9781, 11203, 5839, 14321, 7832, 4592)  # example top 10

results <- data.frame(vertex = integer(), auc = numeric(), latency = numeric())

for (vertex_id in vertex_ids) {
  ts <- dt$data$cortex_left[vertex_id, ]
  
  block_mat <- matrix(NA, nrow = length(valid_starts), ncol = block_len)
  for (i in seq_along(valid_starts)) {
    range <- valid_starts[i] + 0:(block_len - 1)
    block_mat[i, ] <- ts[range]
  }
  
  # % signal change using last 10s as baseline
  baseline_range <- (floor(20 / TR) + 1):block_len
  psc_mat <- sweep(block_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "-")
  psc_mat <- 100 * sweep(psc_mat, 1, rowMeans(block_mat[, baseline_range], na.rm = TRUE), FUN = "/")
  
  mean_trace <- colMeans(psc_mat, na.rm = TRUE)
  time <- seq(0, by = TR, length.out = block_len)
  
  # AUC
  auc <- sum(diff(time) * (head(mean_trace, -1) + tail(mean_trace, -1)) / 2)
  
  # Latency
  peak_index <- which.max(mean_trace)
  latency <- time[peak_index]
  
  results <- rbind(results, data.frame(vertex = vertex_id, auc = auc, latency = latency))
}

plot(results$latency, results$auc,
     xlab = "Latency to Peak (s)", ylab = "AUC (%·s)",
     main = "AUC vs. Latency to Peak (Top Vertices)",
     pch = 19, col = "darkblue")

text(results$latency, results$auc, labels = results$vertex, pos = 3, cex = 0.8)

