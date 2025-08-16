


library(reshape2)
library(ggplot2)

# Convert to long format
setwd("/Users/ssanchezalonso/NIRScout_data/adults/checkerboard/data/montage1/7DCC3558TASK")
DOT_Par_tt <- readMat('DOT_Par_tt.mat')
class(DOT_Par_tt)
length(DOT_Par_tt)
str(DOT_Par_tt)


df <- melt(DOT_Par_tt)
str(df)
colnames(df) <- c("parcel", "time", "value")

# Heatmap of the full matrix
ggplot(df, aes(x = time, y = parcel, fill = value)) +
  geom_tile() +
  scale_fill_viridis_c(option = "plasma") +
  labs(title = "DOT Signal (Parcels x Time)", x = "Time", y = "Parcel", fill = "Signal") +
  theme_minimal()




# Remove parcels with zero signal
# Convert list of vectors to matrix (360 x 20)
DOT_matrix <- do.call(rbind, DOT_Par_tt)

# Remove parcels with no signal
active_rows <- rowSums(DOT_matrix != 0) > 0

# Average across active parcels
avg_trace <- colMeans(DOT_matrix[active_rows, ])
length(avg_trace)


# Plot
plot(avg_trace, type = "l", lwd = 2, col = "blue",
     main = "Average Time Trace Across Active Parcels",
     xlab = "Time", ylab = "Signal")


setwd("/Users/ssanchezalonso/Desktop/")
glasser_labels <- read.csv("HCP-MMP1_UniqueRegionList.csv")
class(glasser_labels)
glasser_labels_region <- glasser_labels$region

# Select a subset of parcels to label (e.g., the first 20)
parcels_to_label <- 1:20

# Plot the average time trace
plot(avg_trace, type = "l", lwd = 2, col = "blue",
     main = "Average Time Trace Across Active Parcels",
     xlab = "Time", ylab = "Signal")

# Overlay parcel labels
for (parcel in parcels_to_label) {
  text(x = 1, y = avg_trace[parcel], labels = glasser_labels_region[parcel],
       col = "red", pos = 4, cex = 0.7)  # Adjust 'x', 'y', and 'pos' as needed
}


# Calculate the mean signal for each parcel (row)
mean_signal_per_parcel <- rowMeans(DOT_matrix)

# Identify top 10 parcels with the highest mean signal
top_parcels <- order(mean_signal_per_parcel, decreasing = TRUE)[1:10]

# Plot the average time trace
plot(avg_trace, type = "l", lwd = 2, col = "blue",
     main = "Average Time Trace Across Active Parcels",
     xlab = "Time", ylab = "Signal")

# Highlight the selected top parcels
points(top_parcels, avg_trace[top_parcels], col = "red", pch = 19)

# Optionally, add labels to these parcels
for (parcel in top_parcels) {
  text(x = 1, y = avg_trace[parcel], labels = glasser_labels_region[parcel],
       col = "red", pos = 4, cex = 0.7)
}


# ----

# Calculate the mean signal across time for each parcel (row)
mean_signal_per_parcel <- rowMeans(DOT_matrix)

# Identify the top 3 parcels with the highest mean signal
top_3_parcels <- order(mean_signal_per_parcel, decreasing = TRUE)[1:3]
top_3_parcels

# Assume 'glasser_labels' contains the labels for the 360 parcels
glasser_labels_region <- 1:360  # Example, replace with actual labels

# Calculate the average time trace across active parcels
avg_trace <- colMeans(DOT_matrix)

# Plot the average time trace across all active parcels
plot(avg_trace, type = "l", lwd = 2, col = "blue",
     main = "Average Time Trace Across Active Parcels",
     xlab = "Time", ylab = "Signal")

# Highlight the top 3 parcels by plotting their individual time traces
for (parcel in top_3_parcels) {
  lines(DOT_matrix[parcel, ], col = "red", lwd = 2)  # Plot the time trace in red
}

# Add labels with parcel names (Glasser labels) for the top 3 parcels
for (parcel in top_3_parcels) {
  # Adding the parcel label
  text(x = 1, y = avg_trace[parcel], labels = paste("Parcel", glasser_labels_region[parcel]),
       col = "red", pos = 4, cex = 0.7)  # Adjust position (x, y) and 'pos' as needed
}



top_3_parcels

