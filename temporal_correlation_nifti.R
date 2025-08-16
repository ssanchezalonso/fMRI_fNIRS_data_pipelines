library(oro.nifti)
library(ggplot2)

# Path to your NIfTI file
setwd("/Users/ssanchezalonso/Desktop")
nifti_file <- "5.nii.gz"

# Load the NIfTI file
data <- readNIfTI(nifti_file)
dim(data)

# Test accessing a small portion of the data (e.g., first 5 time points)
# test_data <- nifti_data[,, ,1:5]  # Subsetting first 5 time points
# print(dim(test_data))  # Should return something like: c(X, Y, Z, 5)
# 


# Get TR from header
tr <- 0.8

# Total number of TRs
total_trs <- 450

# Remove the first 25 TRs and last 13 TRs
remaining_trs <- total_trs - 25 - 13  # 412 TRs remain

# Block length (in TRs)
block_length <- 38  # Adjusted to 38 TRs per block for 30 seconds

# Number of full blocks
n_blocks <- floor(remaining_trs / block_length)

# Initialize a vector for block averages
block_averages <- numeric(n_blocks)

# Loop through blocks and compute the average
for (i in 1:n_blocks) {
  start_tr <- (i - 1) * block_length + 26  # Start after removing first 25 TRs
  end_tr <- i * block_length + 25         # End at 38 TRs after starting
  
  # Extract block data (across all voxels)
  block_data <- data[, , , start_tr:end_tr]
  
  # Calculate the average response for this block (mean across all voxels and time points)
  block_averages[i] <- mean(block_data)
}

# Plot the block averages
plot_data <- data.frame(Block = 1:n_blocks, BlockAverage = block_averages)

# Plot using ggplot2
ggplot(plot_data, aes(x = Block, y = BlockAverage)) +
  geom_bar(stat = "identity") +
  labs(title = "Block Average Response", x = "Block", y = "Average Intensity") +
  theme_minimal()





# Find the voxel with the highest intensity at any time point
max_intensity_voxel <- which.max(data)

# Get the coordinates of the voxel with the highest intensity
max_intensity_coords <- arrayInd(max_intensity_voxel, dim(data))

# Print the coordinates of the voxel
print(max_intensity_coords)  # Should give you the X, Y, Z coordinates


# Get the coordinates for the highest intensity voxel
x <- max_intensity_coords[1]
y <- max_intensity_coords[2]
z <- max_intensity_coords[3]

# Extract the intensity values for this voxel across all time points
voxel_data <- data[x, y, z, ]  # 1D vector for this voxel across time points

# Check the length of the voxel data (it should be the number of TRs)
print(length(voxel_data))  # Should be 450 (or the number of TRs)

# Set the number of TRs to skip (first 25 and last 13)
start_tr <- 26
end_tr <- 425  # After removing 25 + 13 TRs (450 - 25 - 13 = 412)

# Slice the data to get the remaining TRs
voxel_data_block <- voxel_data[start_tr:end_tr]

# Define block length (in TRs)
block_length <- 38  # 38 TRs per block for 30 seconds

# Calculate the number of blocks
n_blocks <- floor(length(voxel_data_block) / block_length)

# Initialize a vector to store the block averages
block_averages <- numeric(n_blocks)

# Loop through the blocks and compute the average for each block
for (i in 1:n_blocks) {
  start_idx <- (i - 1) * block_length + 1
  end_idx <- i * block_length
  block_averages[i] <- mean(voxel_data_block[start_idx:end_idx])
}

# Print block averages to verify
print(block_averages)

# Create a data frame for plotting
plot_data <- data.frame(Block = 1:n_blocks, BlockAverage = block_averages)

# Plot the block averages using ggplot2
library(ggplot2)
ggplot(plot_data, aes(x = Block, y = BlockAverage)) +
  geom_bar(stat = "identity") +
  labs(title = "Average Intensity for Voxel with Highest Intensity Across Blocks",
       x = "Block", y = "Average Intensity") +
  theme_minimal()






# Load necessary libraries
library(oro.nifti)
library(ggplot2)

setwd("/Users/ssanchezalonso/Desktop")
nifti_file <- "5.nii.gz"

# Load the NIfTI file
data <- readNIfTI(nifti_file)
dim(data)

# Manually specify the voxel with the highest intensity (adjust based on your data)
max_voxel <- c(30, 95, 40)  # Example voxel coordinates with the highest signal


# Extract the time series for the specified voxel across all time points
time_series_max <- data[max_voxel[1], max_voxel[2], max_voxel[3], ]

# Create a dataframe for ggplot to store the time series data
time_df_max <- data.frame(
  Time = 1:length(time_series_max),  # Time in TRs (each TR corresponds to 0.8 seconds)
  BOLD = time_series_max
)

# Plot the BOLD signal over time at the voxel with the highest signal
ggplot(time_df_max, aes(x = Time, y = BOLD)) +
  geom_line(color = "#1f78b4", size = 1.5) +  # Customize line color and thickness
  labs(
    title = paste("BOLD Signal Over Time at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
    x = "Time (TRs)", 
    y = "BOLD Signal"
  ) +  # More informative axis labels
  theme_minimal(base_size = 15) +  # Minimal theme with larger base font size
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),  # Rotate X axis labels for readability
    plot.title = element_text(size = 18, face = "bold", hjust = 0.5),  # Bold and centered title
    plot.subtitle = element_text(size = 14, face = "italic", hjust = 0.5),  # Subtitle in italic
    axis.title = element_text(size = 14, face = "bold"),  # Bold axis titles
    axis.text = element_text(size = 12)  # Larger axis tick labels
  ) +
  scale_y_continuous(labels = scales::number_format(scale = 1))  # Adjust Y-axis number format

    


# Convert Time to seconds (TR = 0.8 seconds)
time_df_max$Time_seconds <- time_df_max$Time * 0.8

# Plot the BOLD signal with Time in seconds
ggplot(time_df_max, aes(x = Time_seconds, y = BOLD)) +
  geom_line(color = "#1f78b4", size = 1.5) +
  labs(
    title = paste("BOLD Signal Over Time at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
    x = "Time (seconds)", 
    y = "BOLD Signal"
  ) +
  theme_minimal(base_size = 15) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title = element_text(size = 18, face = "bold", hjust = 0.5),
    plot.subtitle = element_text(size = 14, face = "italic", hjust = 0.5),
    axis.title = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 12)
  ) +
  scale_y_continuous(labels = scales::number_format(scale = 1))




# Convert TRs to seconds (TR = 0.8 seconds)
TR_duration <- 0.8
remove_first_TRs <- 20 / TR_duration  # First 20 seconds (in TRs)
remove_last_TRs <- 10 / TR_duration  # Last 10 seconds (in TRs)

# Remove the first 20 seconds and last 10 seconds of the time series
trimmed_time_series <- time_series_max[(remove_first_TRs + 1):(length(time_series_max) - remove_last_TRs)]

# Create a new dataframe with the trimmed time series
time_df_trimmed <- data.frame(
  Time = (remove_first_TRs + 1):(length(time_series_max) - remove_last_TRs),  # Adjusted time indices
  BOLD = trimmed_time_series
)

# Convert the time axis to seconds (TR = 0.8 seconds)
time_df_trimmed$Time_seconds <- time_df_trimmed$Time * TR_duration

# Plot the BOLD signal after removing the first 20 seconds and last 10 seconds
ggplot(time_df_trimmed, aes(x = Time_seconds, y = BOLD)) +
  geom_line(color = "#1f78b4", size = 1.5) +
  labs(
    title = paste("BOLD Signal Over Time at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
    x = "Time (seconds)", 
    y = "BOLD Signal"
  ) +
  theme_minimal(base_size = 15) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    plot.title = element_text(size = 18, face = "bold", hjust = 0.5),
    plot.subtitle = element_text(size = 14, face = "italic", hjust = 0.5),
    axis.title = element_text(size = 14, face = "bold"),
    axis.text = element_text(size = 12)
  ) +
  scale_y_continuous(labels = scales::number_format(scale = 1))

    


# Duration of each block in seconds and corresponding TRs
block_duration_seconds <- 30  # 30 seconds per block
block_duration_TRs <- block_duration_seconds / TR_duration  # Convert to TRs (since TR = 0.8 seconds)

# Number of blocks
num_blocks <- floor(length(trimmed_time_series) / block_duration_TRs)

# Create a vector to store the block averages
block_averages <- numeric(num_blocks)

# Loop through each block and calculate the average signal for each block
for (i in 1:num_blocks) {
  start_index <- (i - 1) * block_duration_TRs + 1
  end_index <- min(i * block_duration_TRs, length(trimmed_time_series))
  block_averages[i] <- mean(trimmed_time_series[start_index:end_index])
}

# Create a dataframe for ggplot with block averages
time_df_block_averages <- data.frame(
  Block = 1:num_blocks,
  Block_Average_BOLD = block_averages
)

# Convert block index to time in seconds (Block 1 corresponds to the time after the 20 seconds removed)
time_df_block_averages$Time_seconds <- time_df_block_averages$Block * block_duration_seconds

# Plot the block-averaged BOLD signal
ggplot(time_df_block_averages, aes(x = Time_seconds, y = Block_Average_BOLD)) +
  geom_line(color = "#1f78b4", size = 1.5) +  # Customize line color and thickness
  labs(
    title = paste("Block-Averaged BOLD Signal at Voxel (", paste(max_voxel, collapse = ", "), ")", sep = ""),
    x = "Time (seconds)", 
    y = "Block-Averaged BOLD Signal"
  ) +  # More informative axis labels
  theme_minimal(base_size = 15) +  # Minimal theme with larger base font size
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),  # Rotate X axis labels for readability
    plot.title = element_text(size = 18, face = "bold", hjust = 0.5),  # Bold and centered title
    plot.subtitle = element_text(size = 14, face = "italic", hjust = 0.5),  # Subtitle in italic
    axis.title = element_text(size = 14, face = "bold"),  # Bold axis titles
    axis.text = element_text(size = 12)  # Larger axis tick labels
  )



# Duration of each block in seconds and corresponding TRs
block_duration_seconds <- 30  # 30 seconds per block
block_duration_TRs <- block_duration_seconds / TR_duration  # Convert to TRs (since TR = 0.8 seconds)

# Number of blocks
num_blocks <- floor(length(trimmed_time_series) / block_duration_TRs)

# Create a vector to store the block averages
block_averages <- numeric(num_blocks)

# Loop through each block and calculate the average signal for each block
for (i in 1:num_blocks) {
  start_index <- (i - 1) * block_duration_TRs + 1
  end_index <- min(i * block_duration_TRs, length(trimmed_time_series))
  block_averages[i] <- mean(trimmed_time_series[start_index:end_index])
}

# Create a dataframe for ggplot with block averages
time_df_block_averages <- data.frame(
  Block = 1:num_blocks,
  Block_Average_BOLD = block_averages
)

# Convert block index to time in seconds (Block 1 corresponds to the time after the 20 seconds removed)
time_df_block_averages$Time_seconds <- time_df_block_averages$Block * block_duration_seconds

# Plot the block-averaged BOLD signal with x-axis in 30-second blocks
ggplot(time_df_block_averages, aes(x = Time_seconds, y = Block_Average_BOLD)) +
  geom_line(color = "#1f78b4", size = 1.5) +  # Customize line color and thickness
  labs(
    title = "Block-Averaged BOLD Signal Over Time",
    x = "Time (seconds)", 
    y = "Block-Averaged BOLD Signal"
  ) +  # More informative axis labels
  theme_minimal(base_size = 15) +  # Minimal theme with larger base font size
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),  # Rotate X axis labels for readability
    plot.title = element_text(size = 18, face = "bold", hjust = 0.5),  # Bold and centered title
    axis.title = element_text(size = 14, face = "bold"),  # Bold axis titles
    axis.text = element_text(size = 12)  # Larger axis tick labels
  ) +
  scale_x_continuous(breaks = seq(0, max(time_df_block_averages$Time_seconds), by = 30))  # Ensure x-axis ticks are in 30-second intervals



    
    
    
# Specify the voxel coordinates (x, y, z)
voxel_coords <- c(22, -98, 9)


# Extract the time series for the selected voxel
time_series <- nifti_data[voxel_coords[1], voxel_coords[2], voxel_coords[3], ]

# Create a data frame for plotting
time_series_df <- data.frame(
  Time = 1:length(time_series),
  Signal = time_series
)

# Plot the time series
ggplot(time_series_df, aes(x = Time, y = Signal)) +
  geom_line(color = "royalblue", size = 1) +
  ggtitle(paste("Voxel Time Series at", paste(voxel_coords, collapse = ", "))) +
  xlab("Time (TRs)") +
  ylab("Signal Intensity") +
  theme_minimal()


# Find the maximum intensity voxel
max_value <- max(nifti_data)
max_index <- which(nifti_data == max_value, arr.ind = TRUE)

cat("The voxel with the highest intensity is at:", max_index, "\n")
cat("Maximum intensity value:", max_value, "\n")







# -- Block average signal using seconds instead of TRs
library(oro.nifti)
library(ggplot2)

# Path to your NIfTI file
setwd("/Users/ssanchezalonso/Desktop")
nifti_file <- "5.nii.gz"

# Load the NIfTI file
nifti_data <- readNIfTI(nifti_file)
dim(nifti_data)

# Define TR duration in seconds
TR_duration <- 0.8

# Get the number of timepoints (TRs) in the dataset
num_timepoints <- dim(nifti_data)[4]

# Convert block length to seconds
block_length_seconds <- 30  # Replace with your desired block length in seconds
block_length_TRs <- block_length_seconds / TR_duration

# Define the start and end times in seconds
start_time_seconds <- 0
end_time_seconds <- 360
start_TR <- ceiling(start_time_seconds / TR_duration)
end_TR <- floor(end_time_seconds / TR_duration)

# Trim the NIfTI data to the specified time range
trimmed_nifti_data <- nifti_data[, , , start_TR:end_TR]

# Save the trimmed data as a new NIfTI file (optional)
writeNIfTI(trimmed_nifti_data, "trimmed_bold_seconds.nii.gz")

cat("Trimmed data saved as trimmed_bold_seconds.nii.gz\n")

# Now proceed with the block-averaging as before using trimmed_nifti_data

# Calculate the number of blocks based on the trimmed time range
num_blocks <- floor((end_time_seconds - start_time_seconds) / block_length_seconds)

# Initialize a matrix to store block-averaged time series for all voxels
block_avg_data <- array(NA, dim = c(dim(trimmed_nifti_data)[1], dim(trimmed_nifti_data)[2], dim(trimmed_nifti_data)[3], num_blocks))

# Loop through all voxels and compute the block average for each voxel
for (x in 1:dim(trimmed_nifti_data)[1]) {
  for (y in 1:dim(trimmed_nifti_data)[2]) {
    for (z in 1:dim(trimmed_nifti_data)[3]) {
      # Extract the voxel time series
      voxel_time_series <- trimmed_nifti_data[x, y, z, ]
      
      # Reshape the time series into blocks (block_length_TRs rows, num_blocks columns)
      blocks <- matrix(voxel_time_series, nrow = block_length_TRs, ncol = num_blocks)
      
      # Compute the block average for the voxel
      block_avg <- rowMeans(blocks)
      
      # Assign the block averages to the block_avg_data array
      block_avg_data[x, y, z, ] <- block_avg
    }
  }
}

# Save the block-averaged data as a NIfTI file
block_avg_nifti <- nifti(block_avg_data, header = trimmed_nifti_data@header)
writeNIfTI(block_avg_nifti, "block_avg_bold_seconds.nii.gz")

cat("Block-averaged data saved as block_avg_bold_seconds.nii.gz\n")

# Optionally, you can plot a voxel's time series
# Select a voxel of interest (e.g., voxel at (30, 30, 15))
voxel_coords <- c(30, 30, 15)
voxel_time_series <- block_avg_data[voxel_coords[1], voxel_coords[2], voxel_coords[3], ]

# Create a data frame for plotting
time_series_df <- data.frame(
  Time = seq(start_time_seconds, end_time_seconds, length.out = num_blocks),
  Signal = voxel_time_series
)

# Plot the block-averaged time series for the selected voxel
ggplot(time_series_df, aes(x = Time, y = Signal)) +
  geom_line(color = "royalblue", size = 1) +
  ggtitle(paste("Block-Averaged Time Series for Voxel", paste(voxel_coords, collapse = ", "))) +
  xlab("Time (s)") +
  ylab("Average Signal Intensity") +
  theme_minimal()
