# -- Code to generate figures for fMRI-fNIRS manuscript

#---------------------------------------------------------------
#------------------------ Load Packages ------------------------
#---------------------------------------------------------------
library(data.table)
library(tidyr)
library(dplyr)
library(ggplot2)


#---------------------------------------------------------------
#------ Figure 1. Timecourse of activations in a single voxel---
#---------------------------------------------------------------
setwd("/Users/ssanchezalonso/NIRS_Data_checkerboard_NeuroDOT/fMRI-fNIRS-paper/7DCC3558TASK")

# -- Visualization of HbO
cortex_HbO <- read.csv("cortex_HbO.csv", header=FALSE)
structure(cortex_HbO)
nrow(cortex_HbO) # 295571
ncol(cortex_HbO) # 401
head(cortex_HbO)
colnames(cortex_HbO) <- c(1:401)

t_cortex_HbO <- transpose(cortex_HbO)
colnames(t_cortex_HbO) <- rownames(cortex_HbO)
rownames(t_cortex_HbO) <- colnames(cortex_HbO)
# structure(t_cortex_HbO)
voxel_HbO = t_cortex_HbO[,1]
time = c(1:401)
t_cortex_HbO2 <- cbind(t_cortex_HbO, time)
t_cortex_HbO2$time
t_cortex_HbO2_df <- data.frame(time, voxel_HbO)
write.csv(t_cortex_HbO2_df, "./t_cortex_HbO2_df.csv", row.names=FALSE)

#write.csv(t_cortex_HbO2, "./t_cortex_HbO2.csv", row.names=FALSE)


ggplot(data = t_cortex_HbO2, aes(x = time, y = voxel_HbO))+
  geom_line(color = "#00AFBB", size = 2)


# -- Visualization of HbR
cortex_HbR <- read.csv("cortex_HbR.csv", header=FALSE)
structure(cortex_HbR)
nrow(cortex_HbR) # 295571
ncol(cortex_HbR) # 401
head(cortex_HbR)
colnames(cortex_HbR) <- c(1:401)

t_cortex_HbR <- transpose(cortex_HbR)
colnames(t_cortex_HbR) <- rownames(cortex_HbR)
rownames(t_cortex_HbR) <- colnames(cortex_HbR)
# structure(t_cortex_HbO)
voxel_HbR = t_cortex_HbR[,1]
time1 = c(1:401)
time2 = c(1:401)
t_cortex_HbR2 <- cbind(t_cortex_HbR, time)
t_cortex_HbR2$time
t_cortex_HbR2_df <- data.frame(time, voxel_HbR)
write.csv(t_cortex_HbR2_df, "./t_cortex_HbR2_df.csv", row.names=FALSE)


ggplot(data = t_cortex_HbR2, aes(x = time, y = voxel_HbR))+
  geom_line(color = "#E7B800", size = 2)

#write.csv(t_cortex_HbR2, "t_cortex_HbR2.csv", row.names=FALSE)

# Multiple line plot
df <- data.frame(time, voxel_HbO, voxel_HbR)
head(df)
tail(df)

time_bind = rbind(time1, time2)
Hb_bind= rbind(voxel_HbO, voxel_HbR)
df_new = data.frame(time_bind, Hb_bind)
head(df_new)
tail(df_new)


df2 <- df %>% pivot_longer(cols=c('voxel_HbO', 'voxel_HbR'),
                    names_to='HbX',
                    names_prefix="voxel_Hb",
                    values_to='value')


head(df2)
tail(df2)

ggplot(df2, aes(x = time, y = value)) + 
  geom_line(aes(color = HbX), size = 1) +
  scale_color_manual(values = c("#00AFBB", "#E7B800")) +
  theme_minimal()


test <- read.csv("test_hbX.csv", header=TRUE)
head(test)
tail(test)
ggplot(test, aes(x = time, y = value)) + 
  geom_line(aes(color = HbX), size = 1) +
  scale_color_manual(values = c("#00AFBB", "#E7B800")) +
  theme_minimal()

# -- Visualization of HbT
cortex_HbT <- read.csv("cortex_HbT.csv", header=FALSE)
structure(cortex_HbT)
nrow(cortex_HbT) # 295571
ncol(cortex_HbT) # 401
head(cortex_HbT)
colnames(cortex_HbT) <- c(1:401)

t_cortex_HbT <- transpose(cortex_HbT)
colnames(t_cortex_HbT) <- rownames(cortex_HbT)
rownames(t_cortex_HbT) <- colnames(cortex_HbT)
# structure(t_cortex_HbO)
voxel = t_cortex_HbT[,1]
time = c(1:401)
t_cortex_HbT2 <- cbind(t_cortex_HbT, time)
t_cortex_HbT2$time

ggplot(data = t_cortex_HbT2, aes(x = time, y = voxel))+
  geom_line(color = "navyblue", size = 2)

# Multiple line plot

