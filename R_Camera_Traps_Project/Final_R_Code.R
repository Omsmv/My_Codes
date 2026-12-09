
rm(list=ls()) # Cleared any previous memory in the work environment


# STEP 1: INSTALLING USEFUL LIBRARIES

# install.packages(c("tidyverse", "pwr", "lubridate", "moments", "ggplot2", "corrplot", "dplyr", "mgcv", "grid", "gridextra"))
library(tidyverse)                              # library for easy syntax of functions
library(pwr)                                    # library for using power analysis functions
library(lubridate)                              # library for date and time formatting
library(moments)                                # library for advanced descriptive statistics
library(ggplot2)                                # library for data visualization
library(corrplot)                               # library for making correlation plots
library(dplyr)                                  # library for dataframe manipulation
library(mgcv)                                   # library for running GAMs
library(grid)                                   # library for plotting tables
library(gridExtra)                              # additional library for plotting tables


# STEP 2: LOADING THE DATASETS

setwd("C:/SUFONAMA/Bangor/Data_Analysis_and_Management/Camera_trap_dataset") 
                                                # set the working directory to the folder where the data is stored
getwd()                                         # checked if the working directory is properly set
list.files()                                    # listed all the files in the working directory
images_raw <- read_csv("images.csv")            # read the images.csv file
deployments_raw <- read_csv("deployments.csv")  # read the deployments.csv file


# STEP 3: GLIMPSING, LOCATING AND CORRECTING THE ERRORS IN THE DATA

str(images_raw)                                 # checked the structure/datatypes of the dataset
str(deployments_raw)                            # checked the structure/datatypes of the dataset

colSums(is.na(images_raw))                      # Looked for missing values in images_raw
colSums(is.na(deployments_raw))                 # Looked for missing values in deployments_raw
images_raw %>% filter(!is.na(species), fuzzed %in% c("TRUE", "FALSE")) -> images_edited      
# filtered out the rows with NAs from the required columns in images_raw while preserving the TRUE and FALSE groups in the fuzzed column and then saved it as images_edited

images_edited %>% mutate(date = as_date(timestamp))-> images_edited 
# Extracted the date from a mixture of date and time in the timestamp column
images_edited$date <- as.Date(images_edited$date, format = "%Y/%m/%d")
# Identified the day, month and year from the date
images_edited$month <- format(images_edited$date, "%m")   # Extracted the months
images_edited$year <- format(images_edited$date, "%Y")    # Extracted the years

images_edited$month <- as.double(images_edited$month)     # Changing datatype of the month column to a double
images_edited$year <- as.double(images_edited$year)       # Changing datatype of the year column to a double

# Repeated the same for start and end date columns in the deployments_raw dataset:
deployments_edited <- deployments_raw
deployments_edited$start_date <- as.Date(deployments_raw$start_date, format = "%Y/%m/%d")
deployments_edited$end_date <- as.Date(deployments_raw$end_date, format = "%Y/%m/%d")
deployments_edited$start_year <- format(deployments_edited$start_date, "%Y")
deployments_edited$end_year <- format(deployments_edited$end_date, "%Y")


# STEP 4: FILTERING OUT THE REQUIRED COLUMNS OF DATA

images_edited <- images_edited[, c("deployment_id", "month", "year", "number_of_objects", "fuzzed") ]
# selected the required columns by name from images_edited
deployments_edited <- deployments_edited[, c("deployment_id", "start_date", "end_date", "camera_id")]
# selected the required columns by name from deployments_edited

camera_days <- deployments_edited %>% rowwise() %>% mutate(active_days = list(seq(start_date, end_date, by = "day"))) %>% unnest(active_days) %>% mutate(month = month(active_days),year = year(active_days))
# Separated each time-range (start date to end date) when the camera(s) were active into daily row entries of active days for every month and year, and saved it as camera_days data


# STEP 5: GROUPING AND SUMMARIZING THE DATA

monthly_camera_days <- camera_days %>% group_by(year, month) %>% summarise(monthly_active_days = n_distinct(active_days), .groups = "drop")
# Grouped the number of distinct active days per month (irrespective of the number of cameras deployed)
yearly_camera_days <- camera_days %>% group_by(year) %>% summarise(yearly_active_days = n_distinct(active_days), .groups = "drop")
# Grouped the number of distinct active days per year (irrespective of the number of cameras deployed)

cameras_per_month <- camera_days %>% group_by(year, month) %>% summarise(cameras_active_per_month = n_distinct(camera_id), .groups = "drop")
# Grouped the number of distinct camera IDs (or # of distinct cameras) used per month
cameras_per_year <- camera_days %>% group_by(year) %>% summarise(cameras_active_per_year = n_distinct(camera_id), .groups = "drop")
# Grouped the number of distinct camera IDs (or # of distinct cameras) used per year

images_edited %>% group_by(year, month, fuzzed) %>% summarise(monthly_detections = sum(number_of_objects), .groups = "drop") -> monthly_detections 
# Grouped the animal detections on a monthly basis and according to the protection statuses
images_edited %>% group_by(year, fuzzed)%>%summarise(yearly_detections = sum(number_of_objects), .groups = "drop") -> yearly_detections 
# Grouped the animal detections on a yearly basis and according to the protection statuses


# STEP 6: JOINING DATASETS AND CALCULATING TDRC

monthly_tdrc <- monthly_detections %>% left_join(monthly_camera_days, by = c("year", "month")) %>%
  left_join(cameras_per_month, by = c("year", "month")) %>% mutate(TDRC = round((monthly_detections / (monthly_active_days*cameras_active_per_month)),3)) %>% mutate(thirty_day_TDRC = round(TDRC*30,3))
# Matching and joining the columns from monthly_camera_days and cameras_per_month datasets to the monthly detections dataset, using the year and month columns as the common conjoiners...then the monthly TDRCs are calculated and added as a column to the new dataset
monthly_tdrc <- monthly_tdrc[-c(22), ]
yearly_tdrc <- yearly_detections %>% left_join(yearly_camera_days, by = "year") %>%
  left_join(cameras_per_year, by = "year") %>% mutate(TDRC = round((yearly_detections / (yearly_active_days*cameras_active_per_year)),3)) %>% mutate(thirty_day_TDRC = round(TDRC*30,3)) %>% mutate(annual_day_TDRC = TDRC*365)
# Matching and joining the columns from yearly_camera_days and cameras_per_year datasets to the yearly detections dataset, using the year column as the common conjoiner...then the annual TDRCs are calculated and added as a column to the new dataset


# STEP 7: EXPORTING THE DATA

write_csv(monthly_tdrc, "monthly_TDRC.csv")    # Exporting the dataset in a .csv format
write_csv(yearly_tdrc, "annual_TDRC.csv")      # Exporting the dataset in a .csv format


# STEP 8: CONDUCTING A POWER ANALYSIS

skewness(monthly_tdrc$thirty_day_TDRC)
skewness(yearly_tdrc$annual_day_TDRC)
# Found out the normality of the data: The data are non-normal

group_m1 <- monthly_tdrc %>% filter(fuzzed == "TRUE") %>% pull(thirty_day_TDRC)
group_y1 <- yearly_tdrc %>% filter(fuzzed == "TRUE") %>% pull(annual_day_TDRC)
# Defined group 1s by filtering for protected species and its corresponding monthly/annual day TDRCs
group_m2 <- monthly_tdrc %>% filter(fuzzed == "FALSE") %>% pull(thirty_day_TDRC)
group_y2 <- yearly_tdrc %>% filter(fuzzed == "FALSE") %>% pull(annual_day_TDRC)
# Defined group 2s by filtering for unprotected species and its corresponding monthly/annual day TDRCs

d_m <- (mean(group_m1) - mean(group_m2)) / sd(c(group_m1, group_m2))
d_y <- (mean(group_y1) - mean(group_y2)) / sd(c(group_y1, group_y2))
d_m
d_y
# Calculated the monthly and yearly effect sizes

pwr.t.test(d = d_m, power = 0.8, sig.level = 0.05, type = "two.sample")
pwr.t.test(d = d_y, power = 0.8, sig.level = 0.05, type = "two.sample")
# The power is approximated for the non-normal data under the assumption that the conditions for the t-test fit it

pwr.r.test(r = 0.3, sig.level = 0.05, power = 0.8)
# A more robust power analysis is conducted using the conditions for the Spearman correlation ranked test

# Result: Both monthly/yearly aggregated data are not statistically robust, but the sample size of the monthly aggregated data is only slightly lower than the ideal sample size.  Hence, we will not proceed with anymore analysis for the yearly data.


# STEP 9: CALCULATING THE DESCRIPTIVE STATISTICS

get_mode <- function(x) {
  ux <- na.omit(unique(round(x,2))) 
ux[which.max(tabulate(match(round(x,2), ux)))]
}
# Defined a function to calculate the mode by finding the unique values in the response variable while omitting the NAs, then locating the value which has the highest frequency.  
monthly_stats <- monthly_tdrc %>% group_by(fuzzed) %>% summarise(mean_TDRC = mean(TDRC, na.rm = TRUE), median_TDRC = median(TDRC, na.rm = TRUE), mode_TDRC = get_mode(TDRC), var_TDRC = var(TDRC, na.rm = TRUE), sd_TDRC = sd(TDRC, na.rm = TRUE), sterr_TDRC = sd(TDRC, na.rm = TRUE)/sqrt(sum(!is.na(TDRC))), IQR_TDRC = IQR(TDRC, na.rm = TRUE), skew_TDRC = skewness(TDRC, na.rm = TRUE), kurt_TDRC = kurtosis(TDRC, na.rm = TRUE))
yearly_stats <- yearly_tdrc %>% group_by(fuzzed) %>% summarise(mean_TDRC = mean(TDRC, na.rm = TRUE), median_TDRC = median(TDRC, na.rm = TRUE), mode_TDRC = get_mode(TDRC), var_TDRC = var(TDRC, na.rm = TRUE), sd_TDRC = sd(TDRC, na.rm = TRUE), sterr_TDRC = sd(TDRC, na.rm = TRUE)/sqrt(sum(!is.na(TDRC))), IQR_TDRC = IQR(TDRC, na.rm = TRUE), skew_TDRC = skewness(TDRC, na.rm = TRUE), kurt_TDRC = kurtosis(TDRC, na.rm = TRUE))
# Calculated the mean, median, mode, variance, standard deviation, interquartile range, skewness, kurtosis, and standard error for the monthly and yearly TDRC values separately for protected (fuzzed = true) and unprotected (fuzzed = false) species
monthly_table <- monthly_stats %>% mutate(across(where(is.numeric), ~ round(.x, 4)))
yearly_table <- yearly_stats %>% mutate(across(where(is.numeric), ~ round(.x, 4)))
# Round stats to 4 decimal places
monthly_table <- monthly_table %>% tidyr::pivot_longer(-fuzzed, names_to = "Statistic", values_to = "Value") %>% tidyr::pivot_wider(names_from = fuzzed, values_from = Value)
yearly_table <- yearly_table %>% tidyr::pivot_longer(-fuzzed, names_to = "Statistic", values_to = "Value") %>% tidyr::pivot_wider(names_from = fuzzed, values_from = Value)
# Reshape into wide format: statistics as rows, groups as columns
colnames(monthly_table) <- c("30-day Statistic", "Unprotected", "Protected")
colnames(yearly_table) <- c("365-day Statistic", "Unprotected", "Protected")
# Renaming table columns
table_1 <- tableGrob(monthly_table, rows = NULL, theme = ttheme_default(core = list(fg_params = list(cex = 1.4)), colhead = list(fg_params = list(cex = 1.4, fontface = "bold"))))
grid.newpage()
grid.draw(table_1)
png("30-day_TDRC_summary_table.png", width = 2000, height = 1200, res = 300)
grid.draw(table_1)
dev.off()
dev.off()
table_2 <- tableGrob(yearly_table, rows = NULL, theme = ttheme_default(core = list(fg_params = list(cex = 1.4)), colhead = list(fg_params = list(cex = 1.4, fontface = "bold"))))
grid.newpage()
grid.draw(table_2)
png("365-day_TDRC_summary_table.png", width = 2000, height = 1200, res = 300)
grid.draw(table_2)
dev.off()
dev.off()
# Plotting and saving the table

# Results:-

    # General trends: 
        # I.   Value of variance is smaller than the means, indicates clustering of the data around the means
        # II.  Positive skews, pointing towards non-normality
        # III. Leptokurtic datasets: Long tails and outliers

    # Protected (fuzzed = TRUE) vs Unprotected (fuzzed = FALSE) species comparison:
        # I.   Means and medians of the protected were greater, suggesting higher detection rates
        # II.  Variance, SDs, and IQRs of protected species were higher, pointing to greater relative dispersion from the means
        # III. Standard errors are higher for protected species, implying protected samples might not be representative of the population

    # Monthly vs Yearly comparison:
        # I.   Monthly means and medians were higher, so yearly aggregation might be diluting detection signals
        # II.  Yearly variances, SDs and standard errors were higher, indicating monthly trends are less uncertain and fluctuating 
        # III. Yearly skewness and kurtosis were higher (especially for protected detection rates)


# STEP 10: PLOTTING THE STATISTICS AND DATA

ggplot(monthly_tdrc, aes(x = thirty_day_TDRC, fill = fuzzed)) + geom_histogram(binwidth = 1, position = "identity", alpha = 0.5, colour = "grey30") + scale_fill_manual(values = c("TRUE" = "#3b6ba5", "FALSE" = "#e07b39"), labels = c("Unprotected", "Protected")) + labs(title = "Histogram of 30-day TDRC", x = "Thirty-Day TDRC (detections per camera per 30 days)", y = "Count", fill = "Species Status") + theme_light(base_size = 13) + theme(plot.title = element_text(size = 16, face = "bold", hjust = 0.5), axis.title.x = element_text(margin = margin(t = 10)), axis.title.y = element_text(margin = margin(r = 10)), legend.position = "top", legend.title = element_text(face = "bold"), panel.grid.major = element_blank(), panel.grid.minor = element_blank()
  )
ggsave("Monthly_TDRC_Histogram.png", width = 10, height = 6, dpi = 300)
# Plotted and saved the histogram for 30-day monthly TDRC values for protected and unprotected species

ggplot(monthly_tdrc, aes(x = thirty_day_TDRC, fill = fuzzed)) + geom_density(alpha = 0.5) + scale_fill_manual(values = c("TRUE" = "#3b6ba5", "FALSE" = "#e07b39"), labels = c("Unprotected", "Protected")) + labs(title = "Density Plot for 30-day TDRC", x = "30-Day TDRC (detections per camera per 30 days)", y = "Density", fill = "Species Status") + theme_light(base_size = 13) + theme(plot.title = element_text(size = 16, face = "bold", hjust = 0.5), axis.title.x = element_text(margin = margin(t = 10)), axis.title.y = element_text(margin = margin(r = 10)), legend.position = "top", legend.title = element_text(face = "bold"), panel.grid.major = element_blank(), panel.grid.minor = element_blank()
  )
ggsave("Monthly_TDRC_Density.png", plot = last_plot(), width = 10, height = 6, dpi = 300)
# Plotted and saved the density plot for 30-day monthly TDRC values for protected and unprotected species

# Result: 1-6 detections per camera per 30 days are most frequently seen for unprotected species as compared to a much larger spread seen for the protected species

library(mgcv)

monthly_tdrc <- monthly_tdrc %>% mutate(month_year = as.Date(paste(year, month, "01", sep = "-"))) # Prepare month-year column
gam_models <- monthly_tdrc %>% group_by(fuzzed) %>% do(model = gam(thirty_day_TDRC ~ s(as.numeric(month_year)), data = ., family = gaussian())) # Fit GAM models per group
rsq_values <- gam_models %>% mutate(rsq = summary(model)$r.sq) # Extract R-squared values
ggplot(monthly_tdrc, aes(x = month_year, y = thirty_day_TDRC, group = fuzzed, color = fuzzed)) + geom_point(size = 3, alpha = 0.6) + geom_smooth(method = "gam", formula = y ~ s(x), se = FALSE, size = 2) + scale_color_manual(values = c("TRUE" = "#2a9d8f", "FALSE" = "#e76f51"), labels = c("Unprotected", "Protected")) + labs(title = "Monthly Variation in 30-Day TDRC", x = "Time", y = "30-Day TDRC (detections per camera per 30 days)", color = "Species Status") + theme_minimal(base_size = 16) + theme(plot.title = element_text(size = 22, face = "bold", hjust = 0.5), plot.subtitle = element_text(size = 16, hjust = 0.5, color = "grey40"), axis.text.x = element_text(angle = 45, hjust = 1, size = 13), axis.text.y = element_text(size = 13), axis.title.x = element_text(margin = margin(t = 12), face = "bold", size = 15), axis.title.y = element_text(margin = margin(r = 12), face = "bold", size = 15), legend.position = "top", legend.title = element_text(face = "bold", size = 14), legend.text = element_text(size = 13), panel.grid.major = element_line(color = "grey85", size = 0.3), panel.grid.minor = element_blank()) + annotate("text", x = min(monthly_tdrc$month_year), y = max(monthly_tdrc$thirty_day_TDRC), label = paste0("R² (Unprotected) = ", round(rsq_values$rsq[rsq_values$fuzzed == FALSE], 2)), color = "#e76f51", hjust = 0, size = 5, fontface = "bold") + annotate("text", x = min(monthly_tdrc$month_year), y = max(monthly_tdrc$thirty_day_TDRC) * 0.9, label = paste0("R² (Protected) = ", round(rsq_values$rsq[rsq_values$fuzzed == TRUE], 2)), color = "#2a9d8f", hjust = 0, size = 5, fontface = "bold")
# Plotted monthly variations in the 30-day TDRC values on a line plot
ggsave("Monthly_TDRC_Lineplot.png", plot = last_plot(), width = 10, height = 6, dpi = 300) # Saved the plot

# Result: There seems to be a dip in the protected species population while a peak in the unprotected species populations in 2007. This could be part of the cyclical nature of the species interaction and/or due to the intensified illegal wildlife trade of protected species in Tanzania during the mid-2000s.

ggplot(monthly_tdrc, aes(x = fuzzed, y = thirty_day_TDRC, fill = fuzzed)) + geom_boxplot(alpha = 0.6, outlier.shape = 16, outlier.size = 2) + scale_fill_manual(values = c("TRUE" = "#3b6ba5", "FALSE" = "#e07b39"), labels = c("Unprotected", "Protected")) + labs(title = "Boxplots of 30-Day TDRC", x = "Species Status", y = "30-Day TDRC (detections per camera per 30 days)", fill = "Protection Status") + theme_light(base_size = 13) +
  theme(plot.title = element_text(face = "bold", size = 16, hjust = 0.5), legend.position = "top", panel.grid.major = element_blank(), panel.grid.minor = element_blank()
  )
ggsave("Monthly_TDRC_boxplot.png", height = 8, width = 5, dpi = 300)
# Plotted box plots for 30-day monthly TDRC values separately for protected and unprotected species

# The results for the descriptive statistics can be visualised here

ggplot(monthly_tdrc, aes(x = factor(month), y = thirty_day_TDRC, fill = fuzzed)) + geom_boxplot(alpha = 0.6) + scale_fill_manual(values = c("TRUE" = "#3b6ba5", "FALSE" = "#e07b39"), labels = c("Unprotected", "Protected")) + labs(title = "Monthly Variation in 30-day TDRC", x = "Month", y = "30-day TDRC (detections per camera per 30 days)", fill = "Species Status") + theme_light(base_size = 13) + theme(plot.title = element_text(face = "bold", size = 16, hjust = 0.5), legend.position = "top", panel.grid.major = element_blank(), panel.grid.minor = element_blank()
  )
ggsave("Seasonality_Monthly_TDRC_Boxplots.png", plot = last_plot(), width = 10, height = 6, dpi = 300)
# Plotted for visualising the seasonality confounder

# Results: No trends were observed for the unprotected species, however lower detection rates were noted for protected species during the peak winter months (December, January, and February). Significant detections were also observed during March and November. These trends might be correlated to hibernation-related behaviours. The missing monthly observations for April and May make it difficult to confidently infer one way or the other.

ggplot(cameras_per_month, aes(x = factor(month), y = cameras_active_per_month)) + geom_bar(stat = "identity", fill = "#6a51a3") + labs(title = "Number of Active Cameras per Month", x = "Month", y = "Camera Count") + theme_light(base_size = 13) + theme(plot.title = element_text(face = "bold", size = 16, hjust = 0.5), panel.grid.major = element_blank(), panel.grid.minor = element_blank()
  )
ggsave("Cameras_Per_Month_Barplot.png", plot = last_plot(), width = 8, height = 5, dpi = 300)
# Plotted for visualising the number of active cameras

# Result: The highest number of cameras were active in July, while virtually no cameras were active between April-May.

monthly_avg <- monthly_camera_days %>% group_by(month) %>% summarise(avg_active_days = mean(monthly_active_days, na.rm = TRUE))
monthly_avg$month <- factor(monthly_avg$month, levels = 1:12, labels = c("Jan","Feb","Mar","Apr","May","Jun","Jul","Aug","Sep","Oct","Nov","Dec"))
ggplot(monthly_avg, aes(x = month, y = avg_active_days)) + geom_col(fill = "#2c7fb8", width = 0.7) + labs(title = "Monthly Average Camera-Active Days across Years", x = "Month per year", y = "Average Active Days") + theme_minimal(base_size = 14) + theme(plot.title = element_text(face = "bold", size = 18, hjust = 0.5, color = "#2c3e50"), axis.title.x = element_text(margin = margin(t = 10), face = "bold"), axis.title.y = element_text(margin = margin(r = 10), face = "bold"), axis.text.x = element_text(size = 12, face = "bold", color = "#2c3e50"), axis.text.y = element_text(size = 12, color = "#2c3e50"), panel.grid.major = element_blank(), panel.grid.minor = element_blank()
  )
ggsave("Active_Days_Per_Month_Per_Year_Barplot.png", plot = last_plot(), width = 8, height = 5, dpi = 300)
# Plotted and saved the plot for visualising the average number of camera active days per month across years

# Result: The average number of days when the cameras were active vary significantly across the months

cor_data <- monthly_tdrc[, c("monthly_detections", "thirty_day_TDRC", "month", "monthly_active_days", "cameras_active_per_month")]
# Selected relevant continuous variables
cor_matrix <- cor(cor_data, use = "complete.obs")   # Generated the correlation matrix
corrplot(cor_matrix, method = "color", type = "upper", addCoef.col = "black", tl.col = "black", tl.cex = 0.9, col = colorRampPalette(c("#d73027", "#ffffbf", "#1a9850"))(200), title = "Correlation Matrix of TDRC and Quantifiable Confounders", mar = c(0,0,2,0)) 
# Plotted the correlation plot using the matrix data
png("Correlation_Heatmap_TDRC.png", width = 1000, height = 800, res = 150)
heatmap_plot <- corrplot(cor_matrix, method = "color", type = "upper", addCoef.col = "black", tl.col = "black", tl.cex = 0.9, col = colorRampPalette(c("#d73027", "#ffffbf", "#1a9850"))(200), title = "Correlation Matrix of TDRC and Quantifiable Confounders", mar = c(0,0,2,0))
# Saved the correlation plot
dev.off()
dev.off()

# Results: The camera effort variables (monthly active days and cameras active per month) are weakly but inversely correlated to the thirty-day TDRC as expected from the definition, whereas the monthly detections are strongly correlated to the thirty-day TDRC in a positive manner. The camera efforts are also positively correlated to the monthly detections since more camera effort results in higher detections.   


# STEP 11: HYPOTHESIS TESTING

shapiro.test(monthly_tdrc$thirty_day_TDRC[monthly_tdrc$fuzzed == TRUE])
shapiro.test(monthly_tdrc$thirty_day_TDRC[monthly_tdrc$fuzzed == FALSE])
# Tested for the normality of the protected and unprotected data for the monthly datasets

# Results: None of the sub-datasets have a normal distribution due to all the W-statistic values being < 0.95 and significant p-values rejecting the hypotheses of normality.

monthly_tdrc%>%group_by(fuzzed)%>%summarise(Mean = mean(thirty_day_TDRC, na.rm = TRUE), SD = sd(thirty_day_TDRC, na.rm = TRUE))->summarised_monthly_data 
summarised_monthly_data
# Summarized the mean and standard deviation of the 30-day TDRC into a new dataframe

monthly_h0_mean <- summarised_monthly_data%>%filter(fuzzed == "FALSE")%>%pull(Mean) 
# Extracted the monthly null hypothesis mean for the simulation 
monthly_h0_sd <- summarised_monthly_data%>%filter(fuzzed == "FALSE")%>%pull(SD) 
# Extracted the monthly standard deviation for the simulation

monthly_sample_size <- 72  # Set the size of the monthly population to simulate

monthly_h1_mean<-summarised_monthly_data%>%filter(fuzzed == "TRUE")%>%pull(Mean)
# Extracted the monthly unknown population mean for the simulation

monthly_sim_data <- data.frame(value = rnorm(monthly_sample_size, mean = monthly_h0_mean, sd = monthly_h0_sd))
# Simulated the monthly data to fit a normal distribution

sim_mon_plot <- ggplot(monthly_sim_data, aes(x = value)) + geom_histogram(aes(y = after_stat(density)), bins = 30, fill = "#6baed6", color = "white", alpha = 0.8) + geom_density(color = "#08519c", linewidth = 1.2) + geom_vline(aes(xintercept = monthly_h1_mean, color = "Protected (H1) Mean", linetype = "Protected (H1) Mean"), linewidth = 1) + geom_vline(aes(xintercept = monthly_h0_mean, color = "Unprotected (H0) Mean", linetype = "Unprotected (H0) Mean"), linewidth = 1) + labs(title = "Simulated Distribution of 30-Day TDRC", x = "Simulated 30-day TDRC Values (detections per camera per 30 days)", y = "Density", color = "Lines", linetype = "Lines") + scale_color_manual(values = c("Protected (H1) Mean" = "#d73027", "Unprotected (H0) Mean" = "#08519c")) + scale_linetype_manual(values = c("Protected (H1) Mean" = "dashed", "Unprotected (H0) Mean" = "dotted")) + theme_classic(base_size = 14) + theme(plot.title = element_text(face = "bold", size = 18, hjust = 0.5), axis.title.x = element_text(margin = margin(t = 10), face = "bold"), axis.title.y = element_text(margin = margin(r = 10), face = "bold"), axis.text = element_text(color = "black"), panel.grid = element_blank(), legend.position = "top", legend.title = element_text(face = "bold")
)
sim_mon_plot
ggsave("Simulated_monthly_distribution.png", sim_mon_plot, width = 8, height = 6, dpi = 300)
# Created and saved the density plot of the monthly simulated data

# The Mann Whitney U test / Wilcoxon Rank-Sum test was selected for the monthly data because we were testing one logical (protection status) and one quantitative (TDRC) variable where we were comparing two groups of the explanatory variable (unprotected vs protected) containing independant samples coming from non-normal data. 

test_result <- wilcox.test(thirty_day_TDRC ~ fuzzed, data = monthly_tdrc)
# Ran the wilcoxon rank-sum test
N <- nrow(monthly_tdrc)
z_value <- qnorm(test_result$p.value/2, lower.tail = FALSE) * sign(test_result$statistic - (N/2))
r_effect <- paste0(round(z_value / sqrt(N), 4), " (Moderate)")
# Found the effect-size
wilcox_table <- data.frame("Test" = c("W-Statistic", "p-value", "Verdict", "Alternative Hypothesis", "Standardized Effect Size (r)", "Effect Direction"), "Wilcoxon Rank-Sum Test" = c(round(test_result$statistic, 4), signif(test_result$p.value, 3), "Null Hypothesis is Rejected (p<0.05)", "30-day TDRC: Protected > Unprotected", r_effect, "Protection Status → 30-day TDRC"))
table <- tableGrob(wilcox_table, rows = NULL, theme = ttheme_default(core = list(fg_params = list(cex = 1.4)), colhead = list(fg_params = list(cex = 1.4, fontface = "bold"))))
grid.newpage()
grid.draw(table)
png("wilcoxon_test_results_with_effect_sizes.png", width = 2500, height = 1000, res = 300)
grid.draw(table)
dev.off()
dev.off()
# Built, plotted and saved the results table

# Result: The null hypothesis can be rejected for the 30-day TDRC dataset. Also, as the unknown population mean is greater than the null hypothesis mean, hence the Alternative Hypothesis 2: "Protected species have higher monthly detection rates as compared to unprotected species" is proved true for the monthly TDRC dataset. 


# STEP 12: FINDING A SUITABLE STATISTICAL MODEL

mod_lm <- lm(thirty_day_TDRC ~ fuzzed, data = monthly_tdrc)
summary(mod_lm)
AIC(mod_lm)
# Ran a linear model to set a baseline despite the non-normal nature of the data
png("lm_resid_vs_fitted.png", width = 800, height = 600, res = 120)
plot(mod_lm, which = 1)
dev.off()
png("lm_qqplot.png", width = 800, height = 600, res = 120)
plot(mod_lm, which = 2)
dev.off()
png("lm_scale_location.png", width = 800, height = 600, res = 120)
plot(mod_lm, which = 3)
dev.off()
png("lm_resid_vs_leverage.png", width = 800, height = 600, res = 120)
plot(mod_lm, which = 5)
dev.off()
png("lm_histogram.png", width = 800, height = 600, res = 120)
hist(resid(mod_lm), main = "Histogram of LM Residuals", xlab = "LM Residuals", col = "skyblue", border = "white")
dev.off()
# Plotted and saved the residuals in individual png files

# Result: Even though the model reconfirmed the results of our hypothesis testing, it was not a good fit as the residual plots were not centered at zero. This could also be seen by the low R-squared value. 

mod_loglm <- lm(log(thirty_day_TDRC) ~ fuzzed, data = monthly_tdrc)
summary(mod_loglm)
exp(coef(mod_loglm))
AIC(mod_loglm)
# Ran a log-transformed linear model as it is suitable for right-skewed data. The model uses a log-link.
png("loglm_resid_vs_fitted.png", width = 800, height = 600, res = 120)
plot(mod_loglm, which = 1)
dev.off()
png("loglm_qqplot.png", width = 800, height = 600, res = 120)
plot(mod_loglm, which = 2)
dev.off()
png("loglm_scale_location.png", width = 800, height = 600, res = 120)
plot(mod_loglm, which = 3)
dev.off()
png("loglm_resid_vs_leverage.png", width = 800, height = 600, res = 120)
plot(mod_loglm, which = 5)
dev.off()
png("loglm_histogram.png", width = 800, height = 600, res = 120)
hist(resid(mod_loglm), main = "Histogram of Log-transformed LM Residuals", xlab = "Log-transformed LM Residuals", col = "skyblue", border = "white")
dev.off()
# Plotted and saved the residuals in individual png files

# Result: Even though the log scale provided a better fitting, the model still lacked robustness due to assumptions of normality and homoscedascity. The residuals and R-squared performed similar to the LM.

mod_gamma <- glm(thirty_day_TDRC ~ fuzzed, family = Gamma(link = "log"), data = monthly_tdrc)
summary(mod_gamma)
exp(coef(mod_gamma))
# Ran a generalised linear model with a gamma distribution as it is suitable for data that has variance smaller than the value of the mean. The model uses a log-link.
png("gamma_resid_vs_fitted.png", width = 800, height = 600, res = 120)
plot(mod_gamma, which = 1)
dev.off()
png("gamma_qqplot.png", width = 800, height = 600, res = 120)
plot(mod_gamma, which = 2)
dev.off()
png("gamma_scale_location.png", width = 800, height = 600, res = 120)
plot(mod_gamma, which = 3)
dev.off()
png("gamma_resid_vs_leverage.png", width = 800, height = 600, res = 120)
plot(mod_gamma, which = 5)
dev.off()
png("gamma_histogram.png", width = 800, height = 600, res = 120)
hist(resid(mod_gamma), main = "Histogram of Log-transformed Gamma Residuals", xlab = "Log-transformed Gamma Residuals", col = "skyblue", border = "white")
dev.off()
# Plotted and saved the residuals in individual png files

# Result: The gamma-distributed generalised linear model confirmed the outcome of the hypothesis testing, and also showed dispersion < 1, i.e. the data was reconfirmed to be under-dispersed.  The model seemed to be a reasonable fit for the assumptions applied on the data. The deviance values suggested that the model managed to explain some variance through the attributes of the protection status, but a large amount of variance still remained unexplained. Hence, multiple predictor models would be useful to explain this, and the generated AIC would be a good metric to compare these models. The residual plots looked quite balanced and did not hint at any disconformities.

AIC(mod_lm, mod_loglm, mod_gamma)
# Compared the AICs of the above models

# STEP 13: MODELLING THE CONFOUNDERS

mod_g1 <- glm(thirty_day_TDRC ~ fuzzed, family = Gamma(link = "log"), data = monthly_tdrc)
mod_g2 <- glm(thirty_day_TDRC ~ fuzzed + monthly_active_days, family = Gamma(link = "log"), data = monthly_tdrc)
mod_g3 <- glm(thirty_day_TDRC ~ fuzzed + cameras_active_per_month, family = Gamma(link = "log"), data = monthly_tdrc)
mod_g4 <- glm(thirty_day_TDRC ~ fuzzed + month, family = Gamma(link = "log"), data = monthly_tdrc)
mod_g5 <- glm(thirty_day_TDRC ~ fuzzed + monthly_active_days + cameras_active_per_month, family = Gamma(link = "log"), data = monthly_tdrc)
mod_g6 <- glm(thirty_day_TDRC ~ fuzzed + cameras_active_per_month + month, family = Gamma(link = "log"), data = monthly_tdrc)
mod_g7 <- glm(thirty_day_TDRC ~ fuzzed + monthly_active_days + month, family = Gamma(link = "log"), data = monthly_tdrc)
mod_g8 <- glm(thirty_day_TDRC ~ fuzzed + monthly_active_days + cameras_active_per_month + month, family = Gamma(link = "log"), data = monthly_tdrc)
# Ran several gamma distributed, multiple predictor, generalised linear models below using different combinations of the quantified confounding variables

summary(mod_g1)
summary(mod_g2)
summary(mod_g3)
summary(mod_g4)
summary(mod_g5)
summary(mod_g6)
summary(mod_g7)
summary(mod_g8)
# Computed and compared the summaries of the models.

# Result: Subjectively looking for the optimal solution of the minimum values of the residual deviances and AICs while maximizing the degrees of freedom retained, the G4 model maintains 69 degrees of freedom while providing a reasonably low residual deviance. Hence, the monthly variation explains optimal variation as compared to any combination using the active_days_per_month or the cameras_active_per_month confounders.

# STEP 14: MODEL PREDICTION AND REPORTING

new_gmcat <- data.frame(fuzzed = unique(monthly_tdrc$fuzzed), month = get_mode(monthly_tdrc$month))
# Created a new data-frame which contains the protection status and the month with the most observations
pred_gmcat <- predict(mod_g4, new_gmcat, type = "link", se.fit = T)
# Created another data-frame with the predicted values using the G4 model on the previously created dataset

new_gmcat$fit <- exp(pred_gmcat$fit) 
# Back-transformed the predicted values from the gamma model
new_gmcat$lwr <- exp(pred_gmcat$fit - 1.96*pred_gmcat$se.fit) 
# Found the lower bound of a 95% confidence interval for the predicted values 
new_gmcat$upr <- exp(pred_gmcat$fit + 1.96*pred_gmcat$se.fit) 
# Found the upper bound of a 95% confidence interval for the predicted values 

pred_plot <- ggplot() + geom_jitter(data = monthly_tdrc, aes(x = fuzzed, y = thirty_day_TDRC), width = 0.2, alpha = 0.4, color = "grey50", size = 2) + geom_point(data = new_gmcat, aes(x = fuzzed, y = fit), color = "#d73027", size = 5) + geom_errorbar(data = new_gmcat, aes(x = fuzzed, ymin = lwr, ymax = upr), width = 0.15, color = "#d73027", size = 1.2) + labs(title = "Predicted Effect of Protection Status on 30-day TDRC using Gamma-distributed GLM", x = "Protection Status", y = "Predicted Thirty-day TDRC") + scale_x_discrete(labels = c("FALSE" = "UNPROTECTED", "TRUE" = "PROTECTED")) + theme_minimal(base_size = 18) + theme(plot.title = element_text(face = "bold", size = 20, hjust = 0.5), axis.title = element_text(face = "bold"), axis.text = element_text(color = "black", size = 16), panel.grid.major = element_blank(), panel.grid.minor = element_blank()
)
ggsave("Gamma_Categorical_Prediction.png", pred_plot, width = 14, height = 6, dpi = 300)
pred_plot
# Plotted and saved the predicted values against the thirty-day TDRC values along with the 95% confidence interval 

summary(mod_g4)

# Reporting from a Gamma categorical model:-

# We fitted a Gamma GLM with a log link to test how the thirty-day TDRC values varied with the protection status of the animals and their detection months.
# The protected status showed a significant positive association with the thirty-day TDRC values (β = 0.605 ± 0.195 SE, t = 3.106, p = 0.00275), indicating that protected species were detected more frequently than unprotected species. Hence, protection measures may enhance detectability (implying higher activity levels) among protected populations.
# Detection months were also associated with differences in protection status. Compared to the unprotected status of species, the detection months had a higher but non-significant association with thirty-day TDRC (β = 0.0421, exp(β) = 1.043, p = 0.130), suggesting that seasonal variation may play a limited role in influencing detection rates for the current sample sizes.
# The model showed moderate evidence of under-dispersion (dispersion = 0.679), suggesting that the observed variability in thirty-day TDRC was slightly lower than expected under the Gamma distribution.
# These results indicate that protection status shapes species detectability. For example, protected species generally have slightly higher predicted detection rates than unprotected species. These results could be biased due to the locations of the camera placements i.e. if the cameras were placed in protected reserves, that could lead to higher detections of protected species due to the somewhat enclosed nature of their populations, thereby causing a bias in the observations.

