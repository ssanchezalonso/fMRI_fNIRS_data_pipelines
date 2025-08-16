# This script takes average and timeseries fNIRS data, identifies the voxel with the highest signal and plot them.

#---------------------------------------------------------------
#------------------------ Load Packages ------------------------
#---------------------------------------------------------------
library(R.matlab)
library(ggplot2)
library(reshape2)


#---------------------------------------------------------------
#------------------- HBO DATA ----------------------------------
#---------------------------------------------------------------
setwd("/Users/ssanchezalonso/NIRScout_data/adults/checkerboard/data/montage1/7DCC3558TASK")
list.files()

# Load HBO data
badata_HbOvol <- readMat('badata_HbOvol.mat') # subject‑specific DOT space (not MNI).
names(badata_HbOvol)
attach(badata_HbOvol)
badata <- badata.HbOvol
dim(badata)

# Load HBR data
badata_HbRvol <- readMat('badata_HbRvol.mat')
names(badata_HbRvol)
attach(badata_HbRvol)
hbr <- badata.HbRvol
dim(hbr)

# Load HBT data
badata_HbTvol <- readMat('badata_HbTvol.mat')
names(badata_HbTvol)
attach(badata_HbTvol)
hbt <- badata.HbTvol
dim(hbt)

# - Code using Cortex_HbO

library(R.matlab)
# x, y, z: voxel positions in the 176×208×176 MNI grid.
# 
# affine %*% [x y z 1]: converts to real-world MNI coordinates in mm, which are needed for reporting, ROI matching, and multimodal comparisons.

# Load data
hbo_atlas <- h5read("HbO_atlas.mat", "HbO_atlas") # $HbO_atlas  # 4D: X × Y × Z × Time
affine <- readMat("atlas_affine.mat")$affine

dims <- dim(hbo_atlas)  # 176 208 176  30 -- 1mm MNI152 nonlinear, MNI152 (FSL/“Colin27”)

x <- 57; y <- 22; z <- 91  # pick a voxel in MNI atlas space

# Time series
voxel_ts <- hbo_atlas[x, y, z, ]
plot(voxel_ts, type = "l", xlab = "Time", ylab = "HbO (ΔμM)",
     main = sprintf("Voxel (%d,%d,%d)", x, y, z))


affine_mni152 <- matrix(c(
  -1, 0, 0,  89,
  0, 1, 0, -127+42,  # or -85 for cropped FSL space
  0, 0, 1,  -71,
  0, 0, 0,   1
), nrow = 4, byrow = TRUE)

voxel_to_mni <- function(x, y, z, affine) {
  idx0 <- c(x-1, y-1, z-1, 1)  # convert to 0-based
  coords <- affine %*% idx0
  coords[1:3]
}

voxel_to_mni(57,22,91,affine_mni152)

# X (Left‑Right): 176 voxels → 176 mm field of view
# 
# Y (Posterior‑Anterior): 208 voxels → 208 mm
# 
# Z (Inferior‑Superior): 176 voxels → 176 mm
# 
# Centered at the MNI origin (AC).


library(R.matlab)

# Pick a voxel
x <- 90; y <- 120; z <- 80
ts <- hbo_atlas[x, y, z, ]  # voxel time series

# Plot time series
plot(ts, type = "l", xlab = "Time (samples)", ylab = "HbO (ΔμM)",
     main = sprintf("Voxel (%d, %d, %d)", x, y, z))

# Convert to MNI mm
mni <- (affine %*% c(x, y, z, 1))[1:3]
print(mni)



get_voxel_timeseries_mni <- function(x, y, z, hbo_atlas, affine) {
  ts <- hbo_atlas[x, y, z, ]
  mni <- (affine %*% c(x, y, z, 1))[1:3]
  list(timeseries = ts, mni = mni)
}

# Example usage:
res <- get_voxel_timeseries_mni(88, 102, 87, hbo_atlas, affine)
plot(res$timeseries, type = "l")
print(res$mni)


badata <- hbo_atlas
# Step 1: Initialize variables to store the maximum signal and voxel coordinates
max_signal <- -Inf  # Set to negative infinity initially to find the max signal
max_voxel <- c(NA, NA, NA)  # To store the coordinates of the voxel with the highest signal

# Step 2: Loop through all voxels to find the one with the highest signal over time
for (x in 1:dim(badata)[1]) {
  for (y in 1:dim(badata)[2]) {
    for (z in 1:dim(badata)[3]) {
      
      # Extract the time series for the current voxel (x, y, z)
      time_series <- badata[x, y, z, ]  # Assuming badata is your 4D matrix
      
      # Find the maximum signal value for this voxel over time
      voxel_max_signal <- max(time_series)
      
      # Update if this is the highest signal seen so far
      if (voxel_max_signal > max_signal) {
        max_signal <- voxel_max_signal
        max_voxel <- c(x, y, z)  # Store the coordinates of the voxel with the max signal
      }
    }
  }
}

# --- PLOT 1: Basic print out the voxel with the highest signal
cat("Voxel with highest signal is at (X, Y, Z):", max_voxel, "\n")
# Voxel with highest signal is at (X, Y, Z): 30 9 45 

cat("Maximum signal value: ", max_signal, "\n")


# -- Code to identify the 10 voxels with the maximum intensity signal

library(ggplot2)


# Assume badata is a 4D array: X × Y × Z × Time
dims <- dim(badata)  # e.g.,  88 102  87  30
spatial_dims <- dims[1:3]
n_voxels <- prod(spatial_dims)

# Reshape the 4D array into 2D: [n_voxels, time]
flat_data <- array(badata, dim = c(n_voxels, dims[4]))

# Compute max signal over time for each voxel
max_signals <- apply(flat_data, 1, max, na.rm = TRUE)

# Get the top 10 voxel indices
top_indices <- order(-max_signals)[1:10]
#top_indices <- order(-max_signals)


# Convert 1D indices back to (x, y, z) coordinates
coords <- arrayInd(top_indices, .dim = spatial_dims)
coords_38 <- coords[coords[, 1] == 38, , drop = FALSE]
coords_38_df <- as.data.frame(coords_38)
names(coords_38_df) <- c("X", "Y", "Z")


coords_38_5 <- coords[coords[, 1] == 38 & coords[, 2] == 5, , drop = FALSE]
coords_38_5_df <- as.data.frame(coords_38_5)
colnames(coords_38_5_df) <- c("X", "Y", "Z")

coords_38_5_5 <- coords[coords[, 1] == 38 & coords[, 2] == 5 & coords[, 3] == 5, , drop = FALSE]



# Create the output data frame
top_voxels <- data.frame(
  X = coords[, 1],
  Y = coords[, 2],
  Z = coords[, 3],
  MaxSignal = max_signals[top_indices]
)

print(top_voxels)
# X Y  Z    MaxSignal
# 1  30 9 45 0.0004153171
# 2  30 9 44 0.0004108802
# 3  30 9 46 0.0004106981
# 4  30 8 45 0.0004096701
# 5  30 8 44 0.0004078402
# 6  29 9 45 0.0004063957
# 7  31 9 45 0.0004059200
# 8  29 9 46 0.0004042180
# 9  31 9 44 0.0004034088
# 10 30 8 46 0.0004026892


# --- restrict voxel search to specific brain areas (coordinates)
# Assume badata is a 4D array: X × Y × Z × Time
dims <- dim(badata)  # e.g., 88 102 87 30
spatial_dims <- dims[1:3]
n_voxels <- prod(spatial_dims)
str(badata)

# Reshape the 4D array into 2D: [n_voxels, time]
flat_data <- array(badata, dim = c(n_voxels, dims[4]))

# Get voxel coordinates for all flattened indices
all_coords <- arrayInd(1:n_voxels, .dim = spatial_dims)

# --- FILTER: Only voxels where x == 11 ---
x_mask <- all_coords[, 1] == 11
flat_data_x11 <- flat_data[x_mask, , drop = FALSE]
coords_x11 <- all_coords[x_mask, , drop = FALSE]

# Compute max signal over time for each voxel in this subset
max_signals_x11 <- apply(flat_data_x11, 1, max, na.rm = TRUE)

# Get the top 10 voxel indices within x = 11
top_indices_x11 <- order(-max_signals_x11)[1:10]

# Extract coordinates for those top voxels
top_coords_x11 <- coords_x11[top_indices_x11, , drop = FALSE]

# Create the output data frame
top_voxels_x11 <- data.frame(
  X = top_coords_x11[, 1],
  Y = top_coords_x11[, 2],
  Z = top_coords_x11[, 3],
  MaxSignal = max_signals_x11[top_indices_x11]
)

print(top_voxels_x11)

# --- Print the top 10 voxels
cat("Top 10 voxels with the highest maximum signals:\n")
print(top_voxels)

# --- PLOT: Plot the time series for the top 10 voxels
summary(time_series)
plot(time_series, type = "l")  # quick base R check


library(ggplot2)
library(patchwork)

plot_list <- list()
for (i in 1:nrow(top_voxels)) {
  x <- top_voxels$X[i]
  y <- top_voxels$Y[i]
  z <- top_voxels$Z[i]
  
  ts <- badata[x, y, z, ]
  if (all(is.na(ts)) || sd(ts, na.rm = TRUE) == 0) next  # skip invalid or flat series
  
  df <- data.frame(TR = seq_along(ts), Signal = ts,
                   Voxel = paste0("(", x, ",", y, ",", z, ")"))
  
  plot_list[[length(plot_list) + 1]] <- ggplot(df, aes(x = TR, y = Signal)) +
    geom_line(color = "steelblue", size = 0.8) +
    ggtitle(paste("Voxel", x, y, z)) +
    xlab("Time (TR)") + ylab("Signal") +
    theme_minimal()
}

# Plot if there are any
if (length(plot_list) > 0) {
  print(wrap_plots(plot_list, ncol = 2))
} else {
  warning("No valid voxel time series to plot.")
}


print(wrap_plots(plot_list, ncol = 2))
length(plot_list)  # should be 10


#  Check which voxels actually contain valid signal in fNIRS
library(dplyr)

# Group by voxel and check if the signal is non-NA and non-flat
valid_voxels <- badata %>%
  group_by(X, Y, Z) %>%
  summarize(
    n_non_na = sum(!is.na(Signal)),
    sd_signal = sd(Signal, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  filter(n_non_na > 0 & sd_signal > 0)


max_voxel <- c(38,9,47)  # To store the coordinates of the voxel with the highest signal

# Step 4: Extract and plot the time series of the voxel with the highest signal
time_series_max <- badata[max_voxel[1], max_voxel[2], max_voxel[3], ]
time_series_hbr <- hbr[max_voxel[1], max_voxel[2], max_voxel[3], ]
time_series_hbt <- hbt[max_voxel[1], max_voxel[2], max_voxel[3], ]


# Create a dataframe for ggplot
time_df_max <- data.frame(Time = 1:length(time_series_max), HbO = time_series_max, HbR = time_series_hbr, HbT = time_series_hbt)


# Option 1: Only HBO, Plot using ggplot
library(ggplot2)
ggplot(time_df_max, aes(x = Time, y = HbO)) +
  geom_line(color = "#1f78b4", size = 1.5)+
  labs(title = paste("HbO Signal Over Time at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
       x = "Time (seconds)", y = "HbO Signal") +  # More informative axis labels
  theme_minimal(base_size = 15) +  # Minimal theme with larger base font size
  theme(axis.text.x = element_text(angle = 45, hjust = 1),  # Rotate X axis labels for readability
        plot.title = element_text(size = 18, face = "bold", hjust = 0.5),  # Bold and centered title
        plot.subtitle = element_text(size = 14, face = "italic", hjust = 0.5),  # Subtitle in italic
        axis.title = element_text(size = 14, face = "bold"),  # Bold axis titles
        axis.text = element_text(size = 12))  + # Larger axis tick labels
  scale_y_continuous(labels = scales::number_format(scale = 1))  # Adjust Y-axis number format
  

# -- Option 2: Plot showing HBO, HbR and HbT
library(tidyr)
library(ggplot2)

# Your original time series
time_df_max <- data.frame(
  Time = 1:length(time_series_max),
  HbO = time_series_max,
  HbR = time_series_hbr,
  HbT = time_series_hbt
)

# Convert to long format
time_df_long <- pivot_longer(time_df_max, cols = c(HbO, HbR, HbT), names_to = "Signal", values_to = "Value")

# Plot
ggplot(time_df_long, aes(x = Time, y = Value, color = Signal)) +
  geom_line(size = 1.5) +
  scale_color_manual(values = c(HbO = "#1f78b4", HbR = "#e31a1c", HbT = "#33a02c")) +  # Blue, Red, Green
  labs(
    title = paste("HbO, HbR, and HbT Signals Over Time at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
    x = "Time (seconds)",
    y = "Signal Amplitude",
    color = "Signal Type"
  ) +
  theme_minimal(base_size = 15) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title = element_text(size = 18, face = "bold", hjust = 0.5),
    axis.title = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 12)
  )



#---  PLOT 2: Refined Plot for HbO Signal Time Series
library(ggplot2)

# Plot using ggplot with enhancements
ggplot(time_df_max, aes(x = Time, y = HbO)) +
  geom_line(color = "#1f78b4", size = 1.2) +  # Use a solid blue line with a slightly thicker width
  geom_point(color = "#e31a1c", size = 2) +   # Add red points on the line for emphasis
  labs(title = paste("HbO Signal Over Time at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
       x = "Time (seconds)", y = "HbO Signal") +  # More informative axis labels
  theme_minimal(base_size = 15) +  # Minimal theme with larger base font size
  theme(axis.text.x = element_text(angle = 45, hjust = 1),  # Rotate X axis labels for readability
        plot.title = element_text(size = 18, face = "bold", hjust = 0.5),  # Bold and centered title
        plot.subtitle = element_text(size = 14, face = "italic", hjust = 0.5),  # Subtitle in italic
        axis.title = element_text(size = 14, face = "bold"),  # Bold axis titles
        axis.text = element_text(size = 12)) +  # Larger axis tick labels
  scale_x_continuous(breaks = seq(1, length(time_series_max), by = 10)) +  # Adjust X-axis ticks
  scale_y_continuous(labels = scales::number_format(scale = 1)) +  # Adjust Y-axis number format
  geom_smooth(method = "loess", se = FALSE, color = "green", size = 1)  # Add smooth line for better trends



# -- Plot showing HbO, HbR and HbT
library(ggplot2)
library(tidyr)

# Compute HbT
time_series_hbt <- time_series_max + time_series_hbr

# Create a data frame in long format
time_df_max <- data.frame(
  Time = 1:length(time_series_max),
  HbO = time_series_max,
  HbR = time_series_hbr,
  HbT = time_series_hbt
)

# Reshape to long format
time_df_long <- pivot_longer(time_df_max, cols = c(HbO, HbR, HbT), names_to = "Signal", values_to = "Value")

# Plot
ggplot(time_df_long, aes(x = Time, y = Value, color = Signal)) +
  geom_line(size = 1.2) +  # Line plot
  geom_point(size = 2, alpha = 0.7) +  # Points for each time point
  #geom_smooth(method = "loess", se = FALSE, size = 1, linetype = "dashed") +  # Smoothed trend lines
  scale_color_manual(values = c(HbO = "#1f78b4", HbR = "#e31a1c", HbT = "#33a02c")) +  # Blue, red, green
  labs(
    title = paste("HbO, HbR, and HbT Signals Over Time at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
    x = "Time (seconds)",
    y = "Signal Amplitude",
    color = "Signal Type"
  ) +
  theme_minimal(base_size = 15) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title = element_text(size = 18, face = "bold", hjust = 0.5),
    axis.title = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 12)
  ) +
  scale_x_continuous(breaks = seq(1, length(time_series_max), by = 10)) +
  scale_y_continuous(labels = scales::number_format(scale = 1))




# -- PLOT 3 showing percent signal change over time
# Assume time_series_max is the signal at each time point (your 4D matrix converted to time series)

# Step 1: Get the baseline value at time point 1 (stimulus onset)
baseline_signal <- time_series_max[1]  # Signal value at the first time point (stimulus onset)

# Step 2: Calculate the percent signal change relative to the baseline at time point 1
test <- (time_series_max - baseline_signal/ baseline_signal) 
psc <- (time_series_max - baseline_signal) / abs(baseline_signal) * 100

# Create a dataframe for plotting
time_df_psc <- data.frame(Time = 1:length(psc), Percent_Signal_Change = psc)

# Step 3: Plot the percent signal change using ggplot
ggplot(time_df_psc, aes(x = Time, y = Percent_Signal_Change)) +
  geom_line(color = "#1f78b4", size = 1.2) +  # Line for the signal change
  geom_point(color = "#e31a1c", size = 2) +   # Red points on the line
  labs(title = "Percent Signal Change Over Time (Aligned to Stimulus Onset)",
       x = "Time (seconds)", y = "Percent Signal Change (%)") +
  theme_minimal(base_size = 15) +  # Clean theme with readable font size
  theme(axis.text.x = element_text(angle = 45, hjust = 1),  # Rotate X axis labels
        plot.title = element_text(size = 18, face = "bold", hjust = 0.5),  # Bold and centered title
        axis.title = element_text(size = 14, face = "bold"),  # Bold axis titles
        axis.text = element_text(size = 12)) +  # Larger axis tick labels
  scale_x_continuous(breaks = seq(1, length(psc), by = 10)) +  # Adjust X axis ticks
  scale_y_continuous(labels = scales::number_format(scale = 1))  # Format Y axis labels




# -- Plot showing HbO, HbR and HbT
# Calculate baseline values for each signal (at time point 1, stimulus onset)
baseline_hbo <- time_series_max[1]
baseline_hbr <- time_series_hbr[1]
baseline_hbt <- time_series_hbt[1]

# Calculate percent signal change (PSC) relative to the baseline for each signal
psc_hbo <- (time_series_max - baseline_hbo) / abs(baseline_hbo) * 100
psc_hbr <- (time_series_hbr - baseline_hbr) / abs(baseline_hbr) * 100
psc_hbt <- (time_series_hbt - baseline_hbt) / abs(baseline_hbt) * 100

# Create a dataframe for plotting
time_df_psc <- data.frame(
  Time = 1:length(psc_hbo),
  HbO = psc_hbo,
  HbR = psc_hbr,
  HbT = psc_hbt
)

# Reshape to long format for ggplot
library(tidyr)
time_df_long <- pivot_longer(time_df_psc, cols = c(HbO, HbR, HbT), names_to = "Signal", values_to = "Percent_Signal_Change")

# Plot
ggplot(time_df_long, aes(x = Time, y = Percent_Signal_Change, color = Signal)) +
  geom_line(size = 1.2) +  # Line for the signal change
  geom_point(size = 2, alpha = 0.7) +  # Points for each time point
  geom_smooth(method = "loess", se = FALSE, size = 1, linetype = "dashed") +  # Smoothed trend lines
  scale_color_manual(values = c(HbO = "#1f78b4", HbR = "#e31a1c", HbT = "#33a02c")) +  # Blue, red, green
  labs(
    title = paste("Percent Signal Change Over Time at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
    x = "Time (seconds)",
    y = "Percent Signal Change (%)",
    color = "Signal Type"
  ) +
  theme_minimal(base_size = 15) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title = element_text(size = 18, face = "bold", hjust = 0.5),
    axis.title = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 12)
  ) +
  scale_x_continuous(breaks = seq(1, length(psc_hbo), by = 10)) +
  scale_y_continuous(labels = scales::number_format(scale = 1))





# -- PLOT 4 showing percent signal change over time with different aesthetics
psc_df <- data.frame(
  Time = 1:length(psc),  # Assuming each point is one time unit
  PSC = psc
)

# Plot
ggplot(psc_df, aes(x = Time, y = PSC)) +
  geom_line(color = "blue", size = 1.5) +
  geom_point(color = "darkblue", size = 2) +
  theme_minimal(base_size = 16) +
  labs(
    title = "Percent Signal Change Over Time",
    x = "Time Points",
    y = "Percent Signal Change (%)"
  ) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold"),
    axis.title = element_text(face = "bold"),
    axis.text = element_text(color = "black"),
    panel.grid.major = element_line(color = "grey80"),
    panel.grid.minor = element_blank()
  )


# -- Plot showing HbO, HbR and HbT

# Create a dataframe for plotting
psc_df <- data.frame(
  Time = 1:length(psc_hbo),
  HbO = psc_hbo,
  HbR = psc_hbr,
  HbT = psc_hbt
)

# Reshape the dataframe into long format for ggplot
library(tidyr)
psc_df_long <- pivot_longer(psc_df, cols = c(HbO, HbR, HbT), names_to = "Signal", values_to = "Percent_Signal_Change")

# Plot
ggplot(psc_df_long, aes(x = Time, y = Percent_Signal_Change, color = Signal)) +
  geom_line(size = 1.5) +  # Line for the percent signal change
  geom_point(size = 2) +   # Points for each time point
  scale_color_manual(values = c(HbO = "blue", HbR = "red", HbT = "green")) +  # Colors for different signals
  theme_minimal(base_size = 16) +  # Clean and readable theme
  labs(
    title = "Percent Signal Change Over Time",
    x = "Time Points",
    y = "Percent Signal Change (%)"
  ) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold"),
    axis.title = element_text(face = "bold"),
    axis.text = element_text(color = "black"),
    panel.grid.major = element_line(color = "grey80"),
    panel.grid.minor = element_blank()
  )


# -- PLOT 5: showing percent signal change over time 
# Assume your data is stored in time_series_max
z_scored_signal <- scale(time_series_max)

# z_scored_signal is now a matrix; make it a vector
z_scored_signal <- as.vector(z_scored_signal)

# Baseline-correct: shift signal so it starts at 0
z_scored_signal <- z_scored_signal - z_scored_signal[1]


library(ggplot2)

# Create a data frame
z_df <- data.frame(
  Time = 1:length(z_scored_signal),
  Z = z_scored_signal
)

# Plot
ggplot(z_df, aes(x = Time, y = Z)) +
  geom_line(color = "purple", size = 1.5) +
  geom_point(color = "darkmagenta", size = 2) +
  theme_minimal(base_size = 16) +
  labs(
    title = "Z-scored Signal Over Time",
    x = "Time Points",
    y = "Z-Score"
  ) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold"),
    axis.title = element_text(face = "bold"),
    axis.text = element_text(color = "black"),
    panel.grid.major = element_line(color = "grey80"),
    panel.grid.minor = element_blank()
  )


# - Plot showing HbO, HbT and HbR
# Assuming your signals are already extracted:
# time_series_max for HbO, time_series_hbr for HbR, and time_series_hbt for HbT

time_series_hbt <- time_series_max + time_series_hbr
print(time_series_hbt)



# Z-score normalization for all signals (if needed)
z_scored_HbO <- scale(time_series_max) - scale(time_series_max)[1]
z_scored_HbR <- scale(time_series_hbr) - scale(time_series_hbr)[1]
z_scored_HbT <- scale(time_series_hbt) - scale(time_series_hbt)[1]

# Create a dataframe for all three signals
time_df <- data.frame(
  Time = 1:length(z_scored_HbO),
  HbO = z_scored_HbO,
  HbR = z_scored_HbR,
  HbT = z_scored_HbT
)

# Plot the three signals using ggplot
library(ggplot2)
ggplot(time_df, aes(x = Time)) +
  geom_line(aes(y = HbO, color = "HbO"), size = 1.5) +  # HbO signal
  geom_point(aes(y = HbO, color = "HbO"), size = 2) +
  geom_line(aes(y = HbR, color = "HbR"), size = 1.5) +  # HbR signal
  geom_point(aes(y = HbR, color = "HbR"), size = 2) +
  geom_line(aes(y = HbT, color = "HbT"), size = 1.5) +  # HbT signal
  geom_point(aes(y = HbT, color = "HbT"), size = 2) +
  labs(
    title = "Z-scored HbO, HbR, and HbT Signals Over Time",
    x = "Time Points",
    y = "Z-Score"
  ) +
  scale_color_manual(values = c("HbO" = "red", "HbR" = "blue", "HbT" = "green")) +  # Custom colors
  theme_minimal(base_size = 16) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold"),
    axis.title = element_text(face = "bold"),
    axis.text = element_text(color = "black"),
    panel.grid.major = element_line(color = "grey80"),
    panel.grid.minor = element_blank()
  )


#-- Plot difference between HbO and HbT
# Calculate the difference between HbO and HbR
HbO_HbR_diff <- time_series_max - time_series_hbr

# Create a dataframe with the difference
diff_df <- data.frame(
  Time = 1:length(HbO_HbR_diff),
  HbO_HbR_Diff = HbO_HbR_diff
)

# Plot the difference using ggplot
library(ggplot2)
ggplot(diff_df, aes(x = Time, y = HbO_HbR_Diff)) +
  geom_line(color = "purple", size = 1.5) +
  geom_point(color = "darkmagenta", size = 2) +
  labs(
    title = "Difference Between HbO and HbR Over Time",
    x = "Time Points",
    y = "HbO - HbR Difference"
  ) +
  theme_minimal(base_size = 16) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold"),
    axis.title = element_text(face = "bold"),
    axis.text = element_text(color = "black"),
    panel.grid.major = element_line(color = "grey80"),
    panel.grid.minor = element_blank()
  )


# Summary statistics for HbO, HbR, and HbT
summary(time_series_max)
summary(time_series_hbr)
summary(time_series_hbt)

# Plot the three signals: HbO, HbR, and HbT, along with their differences
library(ggplot2)

# Create a dataframe with all signals and differences
time_df_diff <- data.frame(
  Time = 1:length(time_series_max),
  HbO = time_series_max,
  HbR = time_series_hbr,
  HbT = time_series_hbt,
  HbO_HbR_Diff = time_series_max - time_series_hbr,
  HbT_HbO_Diff = time_series_hbt - time_series_max
)

# Plot
ggplot(time_df_diff, aes(x = Time)) +
  geom_line(aes(y = HbO, color = "HbO"), size = 1.5) +
  geom_point(aes(y = HbO, color = "HbO"), size = 2) +
  geom_line(aes(y = HbR, color = "HbR"), size = 1.5) +
  geom_point(aes(y = HbR, color = "HbR"), size = 2) +
  geom_line(aes(y = HbT, color = "HbT"), size = 1.5) +
  geom_point(aes(y = HbT, color = "HbT"), size = 2) +
  geom_line(aes(y = HbO_HbR_Diff, color = "HbO - HbR Diff"), size = 1.2, linetype = "dashed") +
  geom_line(aes(y = HbT_HbO_Diff, color = "HbT - HbO Diff"), size = 1.2, linetype = "dotted") +
  labs(
    title = "HbO, HbR, HbT Signals and Their Differences",
    x = "Time Points",
    y = "Signal Value"
  ) +
  scale_color_manual(values = c(
    "HbO" = "red", "HbR" = "blue", "HbT" = "green", 
    "HbO - HbR Diff" = "purple", "HbT - HbO Diff" = "orange"
  )) +
  theme_minimal(base_size = 16) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold"),
    axis.title = element_text(face = "bold"),
    axis.text = element_text(color = "black"),
    panel.grid.major = element_line(color = "grey80"),
    panel.grid.minor = element_blank()
  )




# -- Checking hbT

head(time_series_hbt)
head(time_series_max)
range(time_series_max)  # HbO range
range(time_series_hbt)  # HbT range


# Create a dataframe for raw signals before scaling
time_df_raw <- data.frame(
  Time = 1:length(time_series_max),
  HbO = time_series_max,
  HbR = time_series_hbr,
  HbT = time_series_hbt
)

# Plot raw signals without scaling
ggplot(time_df_raw, aes(x = Time)) +
  geom_line(aes(y = HbO, color = "HbO"), size = 1.5) +
  geom_point(aes(y = HbO, color = "HbO"), size = 2) +
  geom_line(aes(y = HbR, color = "HbR"), size = 1.5) +
  geom_point(aes(y = HbR, color = "HbR"), size = 2) +
  geom_line(aes(y = HbT, color = "HbT"), size = 1.5) +
  geom_point(aes(y = HbT, color = "HbT"), size = 2) +
  labs(
    title = "HbO, HbR, and HbT Signals Over Time",
    x = "Time Points",
    y = "Signal Value"
  ) +
  scale_color_manual(values = c("HbO" = "purple", "HbR" = "darkred", "HbT" = "green")) +
  theme_minimal(base_size = 16)





#---------------------------------------------------------------
#------------------- HBO DATA: Full timeseries ----------------------------------
#---------------------------------------------------------------
setwd("/Users/ssanchezalonso/NIRScout_data/adults/checkerboard/data/montage1/7DCC3558TASK")
library(rhdf5)
# Read the datasets
full_HbOVol <- h5read("full_HbOvol.mat", "full_HbOVol")
dim(full_HbOVol)

full_HbRVol <- h5read("full_HbRvol.mat", "full_HbRVol")
dim(full_HbRVol)

full_HbTVol <- h5read("full_HbTvol.mat", "full_HbTVol")
dim(full_HbTVol)

# 88: x-dimension (e.g., the width of the brain volume)
# 102: y-dimension (e.g., the height of the brain volume)
# 87: z-dimension (e.g., the depth of the brain volume)
# 401: time points or samples (likely representing different time slices)
# 



# -- PLOT 1: Time course of a single voxel with samples (TR) on x axis
# -- Note: Voxel was selected by exploring NeuroDOT visualization
#voxel_signal <- full_HbOVol[58, 7, 40, ]  # extract time series
voxel_signal <- full_HbOVol[38, 9, 47, ]  # extract time series

plot(voxel_signal, type = "l", col = "blue", lwd = 2,
     xlab = "Time (samples)", ylab = "HbO Signal Change",
     main = "Signal Over Time at Voxel (38, 9, 47)")

# Updated plot with z-score data
z_voxel_signal <- scale(voxel_signal)  # subtract mean and divide by SD
z_voxel_signal <- as.numeric(z_voxel_signal)  # convert from matrix to vector

minmax_voxel_signal <- (voxel_signal - min(voxel_signal, na.rm = TRUE)) /
  (max(voxel_signal, na.rm = TRUE) - min(voxel_signal, na.rm = TRUE))

z_voxel_signal <- scale(voxel_signal)
z_voxel_signal <- as.numeric(z_voxel_signal)

plot(z_voxel_signal, type = "l", col = "red", lwd = 2,
     xlab = "Time (samples)", ylab = "Z-scored HbO Signal",
     main = "Z-Scored Signal at Voxel (38, 9, 47)")
abline(h = 0, col = "gray", lty = 2)


# -- basline corrected plot
TR <- 0.8  # seconds per sample
baseline_duration <- 10  # seconds
baseline_points <- baseline_duration / TR  # e.g., 10s / 0.8s = 12.5 → 12

# Compute mean of the first N time points
baseline_mean <- mean(voxel_signal[1:floor(baseline_points)], na.rm = TRUE)

# Subtract the baseline from the entire signal
baseline_corrected_signal <- voxel_signal - baseline_mean
z_corrected_signal <- scale(baseline_corrected_signal)
z_corrected_signal <- as.numeric(z_corrected_signal)
# Simple baseline correction: subtract the first value
signal_start_zero <- voxel_signal - voxel_signal[1]


plot(signal_start_zero, type = "l", col = "blue", lwd = 2,
     xlab = "Time (samples)", ylab = "Baseline-Corrected HbO Signal",
     main = "Signal with 10s Baseline Removed")
abline(h = 0, col = "gray", lty = 2)


# PLOT 2: Same as plot 1 but with gray lines for stimulus
# Extract the time series for a specific voxel (30, 9, 45)
voxel_signal <- full_HbOVol[38, 9, 47,  ]  # extract time series

# Create the plot of the signal over time
plot(voxel_signal, type = "l", col = "blue", lwd = 2,
     xlab = "Time (samples)", ylab = "HbO Signal Change",
     main = "Signal Over Time at Voxel (30, 9, 45)")

# Define the time windows to highlight (e.g., 20-30, 50-60, etc.)
time_windows <- seq(25, 342, by = 37.5)  # Start at 20, 50, 80, etc.

# Loop through the time windows and add rectangles (highlighting regions)
for (start_time in time_windows) {
  rect(xleft = start_time, ybottom = min(voxel_signal), 
       xright = start_time + 10, ytop = max(voxel_signal), 
       col = rgb(0.5, 0.5, 0.5, alpha = 0.5), border = NA)
}

# -- Plot with three concentration species
# Extract time series from the same voxel
voxel_HbO <- full_HbOVol[38, 9, 47,  ]
voxel_HbR <- full_HbRVol[38, 9, 47,  ]
voxel_HbT <- full_HbTVol[38, 9, 47,  ]

# Baseline correct (subtract mean of first 10 seconds = 12.5 TRs ≈ 13 TRs)
baseline_idx <- 1:13
HbO_corrected <- voxel_HbO - mean(voxel_HbO[baseline_idx])
HbR_corrected <- voxel_HbR - mean(voxel_HbR[baseline_idx])
HbT_corrected <- voxel_HbT - mean(voxel_HbT[baseline_idx])

# Z-score
HbO_z <- scale(HbO_corrected)
HbR_z <- scale(HbR_corrected)
HbT_z <- scale(HbT_corrected)

# Create time vector (in seconds, assuming TR = 0.8s)
time_sec <- seq(0, by = 0.8, length.out = length(voxel_HbO))

# Plot HbO
plot(time_sec, HbO_z, type = "l", col = "blue", lwd = 2,
     xlab = "Time (seconds)", ylab = "Z-scored Signal (Baseline-Corrected)",
     main = "HbO, HbR, and HbT at Voxel (58, 7, 40)",
     ylim = range(c(HbO_z, HbR_z, HbT_z)))


# Add HbR and HbT
lines(time_sec, HbR_z, col = "red", lwd = 2)
lines(time_sec, HbT_z, col = "black", lwd = 2, lty = 2)  # Dashed line for HbT


# Add highlight rectangles
time_windows <- seq(20, 320, by = 30)  # Starting at 20s, every 30s
for (start_time in time_windows) {
  rect(xleft = start_time, ybottom = par("usr")[3], 
       xright = start_time + 10, ytop = par("usr")[4], 
       col = rgb(0.5, 0.5, 0.5, 0.4), border = NA)
}

# Add a legend
legend("topright", legend = c("HbO", "HbR", "HbT"),
       col = c("blue", "red", "green"), lwd = 2)




#-- only HBO and HbR
# Assume you've already extracted and z-scored the signals:
voxel_HbO <- full_HbOVol[58, 7, 40, ] # 38, 9, 47,
voxel_HbR <- full_HbRVol[58, 7, 40,]

# Z-score each
HbO_z <- as.vector(scale(voxel_HbO))
HbR_z <- as.vector(scale(voxel_HbR))

# Time axis (in seconds)
time_sec <- seq(0, by = 0.8, length.out = length(HbO_z))

# Plot HbO
plot(time_sec, HbO_z, type = "l", col = "blue", lwd = 2,
     xlab = "Time (seconds)", ylab = "Z-scored Signal",
     main = "HbO and HbR Signal at Voxel (58, 7, 40)")

# Add HbR with dashed line
lines(time_sec, HbR_z, col = "red", lwd = 2)  # lty = 2 makes it dashed

# Optional: Add a legend
legend("topright", legend = c("HbO", "HbR"), 
       col = c("blue", "red"), lty = c(1, 1), lwd = 2)




# PLOT 3: Same as prior plots but with time in seconds
voxel_signal <- full_HbOVol[38, 9, 47, ]
time_in_seconds <- seq(0, by = 0.8, length.out = length(voxel_signal))

plot(time_in_seconds, voxel_signal, type = "l", col = "blue", lwd = 2,
     xlab = "Time (seconds)", ylab = "HbO Signal Change",
     main = "Signal Over Time at Voxel (38, 9, 47)")


# Define the time windows to highlight (e.g., 20-30, 50-60, etc.)
time_windows <- seq(20, 360, by = 30)  # Start at 20, 50, 80, etc.

# Loop through the time windows and add rectangles (highlighting regions)
for (start_time in time_windows) {
  rect(xleft = start_time, ybottom = min(voxel_signal), 
       xright = start_time + 10, ytop = max(voxel_signal), 
       col = rgb(0.5, 0.5, 0.5, alpha = 0.5), border = NA)
}





# -- PLOT 4: z-scored signal
# Extract signal
voxel_signal <- full_HbOVol[38, 9, 47,]

# Z-score the signal
z_voxel_signal <- as.vector(scale(voxel_signal))

# Create time vector in seconds
time_in_seconds <- seq(0, by = 0.8, length.out = length(z_voxel_signal))

# Plot the z-scored signal
plot(time_in_seconds, z_voxel_signal, type = "l", col = "blue", lwd = 2,
     xlab = "Time (seconds)", ylab = "Z-scored HbO Signal Change",
     main = "Z-scored Signal at Voxel (38, 9, 47)")

# Define the time windows to highlight (e.g., 20–30s, 50–60s, etc.)
time_windows <- seq(20, 360, by = 30)

# Highlight time windows (each 10 sec wide)
for (start_time in time_windows) {
  rect(xleft = start_time, ybottom = min(z_voxel_signal), 
       xright = start_time + 10, ytop = max(z_voxel_signal), 
       col = rgb(0.5, 0.5, 0.5, alpha = 0.5), border = NA)
}


#-- Plot with HbO and HbR
# -- PLOT 4: z-scored signal

# Extract signals
# From BOLD data: vertex 10699, MNI -38.081261   5.449152  -4.550397
voxel_HbO <- full_HbOVol[38, 9, 47,]
voxel_HbR <- full_HbRVol[38, 9, 47,] # 38, 9, 47,

-16.769730  -90.6365967  19.39767456

# Z-score each signal
z_HbO <- as.vector(scale(voxel_HbO))
z_HbR <- as.vector(scale(voxel_HbR))

# Create time vector in seconds
time_in_seconds <- seq(0, by = 0.8, length.out = length(z_HbO))

# Plot HbO (solid blue)
plot(time_in_seconds, z_HbO, type = "l", col = "blue", lwd = 2,
     xlab = "Time (seconds)", ylab = "Z-scored Signal",
     main = "Z-scored HbO and HbR at Voxel (58, 7, 40)")

# Add HbR (dashed red)
lines(time_in_seconds, z_HbR, col = "red", lwd = 2)

# Highlight time windows (each 10 sec wide)
time_windows <- seq(20, 360, by = 30)
for (start_time in time_windows) {
  rect(xleft = start_time, ybottom = min(c(z_HbO, z_HbR)), 
       xright = start_time + 10, ytop = max(c(z_HbO, z_HbR)), 
       col = rgb(0.5, 0.5, 0.5, alpha = 0.5), border = NA)
}

# Add legend
legend("topright", legend = c("HbO", "HbR"),
       col = c("blue", "red"), lty = c(1, ), lwd = 2)





# -- PLOT 5: Signal averaged across selected ROI

# Extract and average ROI signal
roi <- full_HbOVol[35:45, 1:10, 1:10, ]
avg_roi_signal <- apply(roi, 4, mean, na.rm = TRUE)

# Time vector in seconds
time_in_seconds <- seq(0, by = 0.8, length.out = length(avg_roi_signal))

# Plot with x-axis in seconds
plot(time_in_seconds, avg_roi_signal, type = "l", col = "purple", lwd = 2,
     xlab = "Time (seconds)", ylab = "HbO Signal",
     main = "Average Signal in 3×3×3 ROI around (30:32, 9:11, 45:47)")

# Define time windows in seconds (e.g., 20–30s, 50–60s, etc.)
highlight_windows_sec <-seq(20, 360, by = 30)  # Start at 20, 50, 80, etc.

# Highlight the regions
for (start_sec in highlight_windows_sec) {
  rect(xleft = start_sec, ybottom = min(avg_roi_signal), 
       xright = start_sec + 8, ytop = max(avg_roi_signal), 
       col = rgb(0.5, 0.5, 0.5, alpha = 0.4), border = NA)
}



# -- PLOT 6: Signal for a given voxel with time in seconds, z-scored and baseline corrected
# Extract signal
voxel_signal <- full_HbOVol[38, 9, 47, ]

# Define the baseline period (e.g., first 20 seconds -> 25 TRs)
baseline_period <- 1:25  # 25 TRs, assuming 0.8s per TR

# Compute the baseline mean
baseline_mean <- mean(voxel_signal[baseline_period])

# Baseline-correct the signal
baseline_corrected_signal <- voxel_signal - baseline_mean

# Z-score the baseline-corrected signal
z_baseline_corrected_signal <- as.vector(scale(baseline_corrected_signal))

# Create time vector in seconds
time_in_seconds <- seq(0, by = 0.8, length.out = length(z_baseline_corrected_signal))

# Plot the baseline-corrected and z-scored signal
plot(time_in_seconds, z_baseline_corrected_signal, type = "l", col = "blue", lwd = 2,
     xlab = "Time (seconds)", ylab = "HbO Signal Change",
     main = "Z-scored and Baseline-corrected Signal at Voxel (58, 7, 40)")

# Define the time windows to highlight (e.g., 20–30s, 50–60s, etc.)
time_windows <- seq(20, 360, by = 30)

# Highlight time windows (each 10 sec wide)
for (start_time in time_windows) {
  rect(xleft = start_time, ybottom = min(z_baseline_corrected_signal), 
       xright = start_time + 10, ytop = max(z_baseline_corrected_signal), 
       col = rgb(0.5, 0.5, 0.5, alpha = 0.5), border = NA)
}


# -- Plot showing hbo and hbr
# -- PLOT 6: HbO and HbR, z-scored and baseline-corrected

# Extract signals
voxel_HbO <- full_HbOVol[38, 9, 47, ]
voxel_HbR <- full_HbRVol[38, 9, 47, ]

# Define the baseline period (e.g., first 20 seconds -> 25 TRs)
baseline_period <- 1:25  # assuming 0.8s per TR

# Baseline-correct both signals
HbO_baseline <- mean(voxel_HbO[baseline_period])
HbR_baseline <- mean(voxel_HbR[baseline_period])
HbO_corrected <- voxel_HbO - HbO_baseline
HbR_corrected <- voxel_HbR - HbR_baseline

# Z-score the baseline-corrected signals
z_HbO <- as.vector(scale(HbO_corrected))
z_HbR <- as.vector(scale(HbR_corrected))

# Create time vector in seconds
time_in_seconds <- seq(0, by = 0.8, length.out = length(z_HbO))

# Plot HbO
plot(time_in_seconds, z_HbO, type = "l", col = "blue", lwd = 2,
     xlab = "Time (seconds)", ylab = "Z-scored Signal",
     main = "Z-scored & Baseline-corrected HbO and HbR at Voxel (58, 7, 40)")

# Add HbR (dashed red)
lines(time_in_seconds, z_HbR, col = "red", lwd = 2, lty = 2)

# Highlight time windows (each 10 sec wide)
time_windows <- seq(20, 360, by = 30)
for (start_time in time_windows) {
  rect(xleft = start_time,
       ybottom = min(c(z_HbO, z_HbR)),
       xright = start_time + 10,
       ytop = max(c(z_HbO, z_HbR)),
       col = rgb(0.5, 0.5, 0.5, alpha = 0.5),
       border = NA)
}

# Add legend
legend("topright", legend = c("HbO", "HbR"),
       col = c("blue", "red"), lty = c(1, 2), lwd = 2)





# -- PLOT 7: Heat map to explore signal at single time point. 
# -- Heatmap of voxel intensity at a single point. You choose a specific time index and slide
library(ggplot2)
library(reshape2)

z_slice <- 40
t_point <- 60

slice_data <- full_HbOVol[, , z_slice, t_point]

# Convert to data frame for ggplot
df <- melt(slice_data)
colnames(df) <- c("x", "y", "HbO")

ggplot(df, aes(x = x, y = y, fill = HbO)) +
  geom_tile() +
  scale_fill_viridis_c() +
  coord_fixed() +
  ggtitle(paste("HbO Activation Map at z =", z_slice, "and time =", t_point))


# -- CHECK RANGE OF YOUR DATASET
# Install necessary packages if not already installed
library(R.matlab)
library(ggplot2)
library(gganimate)
library(reshape2)
library(gifski)
library(av)

# Code to select ROI
# Define the voxel ranges for the visual cortex (assuming an MNI-like space)
x_range <- 30:50  # Example x-coordinate range (can vary)
y_range <- 5:25  # Example y-coordinate range (can vary)
z_range <- 40:60  # Example z-coordinate range for occipital/visual cortex

# Subset the HbO volume to select only the voxels in the visual cortex region
dim(full_HbOVol)


# Get the spatial dimensions (x, y, z) ranges
x_range <- range(1:dim(full_HbOVol)[1])
y_range <- range(1:dim(full_HbOVol)[2])
z_range <- range(1:dim(full_HbOVol)[3])

# Print the ranges for each dimension
print(paste("x range: ", x_range[1], "to", x_range[2]))
print(paste("y range: ", y_range[1], "to", y_range[2]))
print(paste("z range: ", z_range[1], "to", z_range[2]))


# -- PLOT 8: Create animation for a single slide

HbO_visual_cortex <- full_HbOVol[x_range, y_range, z_range, ]

# Select z-slice (middle slice for example)
#z_slice <- round(dim(full_HbOVol)[3] / 2) # middle slice
z_slice <- 45
HbO_slice <- full_HbOVol[, , z_slice, ]
 

# Reshape for ggplot
dims <- dim(HbO_slice)
df_list <- lapply(1:dims[3], function(t) {
  mat <- HbO_slice[, , t]
  df <- melt(mat)
  colnames(df) <- c("x", "y", "value")
  df$time <- t
  return(df)
})
df <- do.call(rbind, df_list)

# Plot animation
p <- ggplot(df, aes(x = x, y = y, fill = value)) +
  geom_tile() +
  scale_fill_viridis_c(option = "plasma") + # other options: viridis, inferno and magma
  # scale_fill_gradient2(low = "blue", mid = "white", high = "red") +
  coord_equal() +
  labs(title = "HbO Concentration Over Time", fill = "HbO", subtitle = "Time: {frame_time}") +
  theme_minimal() +
  transition_time(time) +
  ease_aes('linear')

# Render and save as MP4
animate(p, nframes = dims[3], fps = 10, renderer = av_renderer("HbO_animation_visual.mp4"))



# -- PLOT 8: Create animation for a single slide (thresholding data at 50% maximum signal)

HbO_visual_cortex <- full_HbOVol[x_range, y_range, z_range, ]

# Select z-slice (middle slice for example)
#z_slice <- round(dim(full_HbOVol)[3] / 2) # middle slice
z_slice <- 45
HbO_slice <- full_HbOVol[, , z_slice, ]


# Reshape for ggplot
dims <- dim(HbO_slice)
df_list <- lapply(1:dims[3], function(t) {
  mat <- HbO_slice[, , t]
  df <- melt(mat)
  colnames(df) <- c("x", "y", "value")
  df$time <- t
  return(df)
})
df <- do.call(rbind, df_list)

# Compute 50% of the maximum HbO signal
threshold <- 0.5 * max(df$value, na.rm = TRUE)

# Apply threshold: set values below 50% max to NA (for transparency)
#df$value[df$value < threshold] <- NA
df$value[df$value < threshold] <- 0  # or a small baseline value

# Plot animation
p <- ggplot(df, aes(x = x, y = y, fill = value)) +
  geom_tile() +
  scale_fill_viridis_c(option = "plasma") + # other options: viridis, inferno and magma
  # scale_fill_gradient2(low = "blue", mid = "white", high = "red") +
  coord_equal() +
  labs(title = "HbO Concentration Over Time", fill = "HbO", subtitle = "Time: {frame_time}") +
  theme_minimal() +
  transition_time(time) +
  ease_aes('linear')

p
# Render and save as MP4
animate(p, nframes = dims[3], fps = 10, renderer = av_renderer("HbO_animation_visual_thresholded.mp4"))


# --- PLOT 10
# Compute average across time (3rd dimension in HbO_slice)
HbO_avg <- apply(HbO_slice, c(1, 2), mean, na.rm = TRUE)

# Reshape to dataframe for ggplot
df_avg <- melt(HbO_avg)
colnames(df_avg) <- c("x", "y", "value")

# Optional: apply 50% threshold
threshold <- 0.5 * max(df_avg$value, na.rm = TRUE)
df_avg$value[df_avg$value < threshold] <- NA

# Plot static average image
p_avg <- ggplot(df_avg, aes(x = x, y = y, fill = value)) +
  geom_tile() +
  scale_fill_viridis_c(option = "plasma") +
  coord_equal() +
  labs(title = "Average HbO Concentration (z-slice 45)",
       fill = "HbO") +
  theme_minimal()

p_avg
# Save plot
ggsave("HbO_average_response.png", plot = p_avg, width = 6, height = 5)




