library(tidyverse)

canid_SR <- read_csv("canid_SR.csv")

# BUILDING VISUALISATIONS

# data and aes inside ggplot main function
ggplot(canid_SR, aes(x = dist_to_city, y = SH)) + 
  geom_point() +
  ggtitle("plot 1")

# data inside ggplot main function, aes inside geom function
ggplot(canid_SR ) + 
  geom_point(aes(dist_to_city,SH)) +
  ggtitle("plot 2")

# both data and aes inside geom function
ggplot() + 
  geom_point(data = canid_SR,aes(dist_to_city,SH)) +
  ggtitle("plot 3")

# Get exactly the same results for plots 1, 2, and 3

# SAVING FIGURES

# Method 1 
ggplot(canid_SR, aes(x= dist_to_city, y = SH, col = bait_type, size = actual_lat)) +   
  geom_point()
ggsave("MyPlot.png")

#Method 2 
MyPlot <- ggplot(canid_SR, aes(x= dist_to_city, y = SH, col = bait_type, size = actual_lat)) +
  geom_point()  
MyPlot
ggsave("MyPlot_2.png", height = 6, width = 6, dpi = 400)

#Method 3 - PDF 
MyPlot <- ggplot(canid_SR, aes(x= dist_to_city, y = SH, col = bait_type, size = actual_lat)) +
  geom_point()  
MyPlot
ggsave("MyPlot_3.pdf", height = 10, width = 20, units = "cm")

# ADDING ADDITIONAL AESTHETICS

ggplot(canid_SR, aes(x= dist_to_city, y = SH, col = bait_type)) +
  geom_point() #colour by another factor in the dataset, this time bait type

ggplot(canid_SR, aes(x= dist_to_city, y = SH, shape = bait_type)) + 
  geom_point() #use different point shapes based on a factor in the dataset, this time bait type

ggplot(canid_SR, aes(x= dist_to_city, y = SH, size = bait_type)) + 
  geom_point() #change point size based on a variable in the dataset

ggplot(canid_SR) + 
  geom_point(aes(dist_to_city,SH), col = "red", size = 8, alpha = 0.4) # if you change things outside the aes call when your aes call is inside the geometry call, then that action applies to all your points.

ggplot(canid_SR, aes(x= dist_to_city, y = SH, col = bait_type, size = actual_lat)) +
  geom_point() #You can add additional complexity by using sizes, shapes and colours but be careful of going too far and adding too much complexity

# USING COLOURS AND FACETS

ggplot(canid_SR, aes(x= dist_to_city, y = SH, size = actual_lat, col = Habitat)) +geom_point() +facet_wrap(~bait_type) #using facet wrap allows easier comparisons

ggplot(canid_SR, aes(x= dist_to_city, y = SH, size = bait_type, col = Habitat)) +geom_point() +facet_wrap(~sub_project_name) #having a large number of facets can become hard to read

# ADDING ADDITIONAL LAYERS

#adding a geom_line 
ggplot(canid_SR, aes(x= dist_to_city, y = SH, col = Habitat)) +
  geom_point() +
  geom_line()

#adding a geom_smooth# 
ggplot(canid_SR, aes(x= dist_to_city, y = SH, col = Habitat)) +
  geom_point() +
  geom_smooth()

# COMMONLY USED GEOMETRICS

ggplot(canid_SR)+
  geom_bar(aes(SH, Habitat), stat = "identity") # horizontal bar plots can be a nice alternative way to show data, and you need to give the stat information to ggplot to plot a bar chart correctly

ggplot(canid_SR)+
  geom_col(aes(SH, Habitat)) #u sing geom_col automatically produces the same plot as including stat = "identity" in geom_bar

ggplot(canid_SR)+
  geom_bar(aes(Habitat), stat = "count") #using stat = count gives an indication of how many times each variable appears in the dataset, and therefore does not need both an X and a Y

# ADDING TITLES AND LABELS

ggplot(canid_SR, aes(SH, Habitat, fill = bait_type, col = "red")) +
  geom_col() + 
  labs(title = "My Title here", 
       subtitle = "More information here", 
       x = "Shannon Diversity", 
       y = "Habitat type", 
       fill = "Whether camera trap was baited or not", 
       col = "I'm showing how col changes the box outline") 

# ADJUSTING THE SCALE OF A PLOT OR ADJUSTING THE AXIS

ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) + 
  geom_point() +   # Set x-axis limits   
  xlim(0, 1000) #

ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) + 
  geom_point() # scale_x_continuous(limits = c(0,5000))

# Y-axis modifications
ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +   
  geom_point() + ylim(0, 10)
  # Set y-axis limits  
  
ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +   
  geom_point() +   
  #use scale to adjust limits   
  scale_x_continuous(limits = c(0,400))

# Using breaks and lables: 
ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +   
  geom_point() +   
  #add in custom scaling 
  scale_x_continuous(breaks = seq(0, 1000, by = 100),  
                     #Custom tick marks   
                     labels = paste0(seq(0, 1000, by = 100), " units"))  # Custom labels 

# Scale transformations
ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +   
  geom_point() +   
  scale_x_log10()

# Exercise:
ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) # Defining the dataset to be used and the columns that plotted on each axis
+   
  geom_point() # PLotting a point plot (or scater plot)
+   
  #  Modify x-axis   
  scale_x_continuous(name = "Custom X Axis", # X-axis label
                     breaks = seq(0, 1000, by = 200), # 
                     limits = c(0, 1000),
                     expand = c(0.02, 0),
                     minor_breaks = seq(0, 1000, by = 100)) +   
  # Modify y-axis   
  scale_y_continuous(name = "Custom Y Axis",
                     breaks = seq(0, 10, by = 2),
                     limits = c(0, 10))

# USING THEMES INCLUDING CREATING YOUR OWN CUSTOM THEME

# two examples of built-in themes
ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +   
  geom_point() +   
  theme_minimal() +
  ggtitle("Minimal theme")

ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +   
  geom_point() +   
  theme_classic()+
  ggtitle("Classic theme")

ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +   
  geom_point() +   
  theme_bw()+
  ggtitle("Black and white theme")

#set up your custom theme 
theme_custom <- function(base_size = 12,
                         base_family = "",
                         axis_text_size = 10,
                         axis_title_size = 12,
                         axis_text_color = "dark blue",
                         axis_title_color = "dark green",
                         axis_text_angle = 45,
                         grid_color = "light gray",
                         background_color = "white" ) 
{   theme_minimal(base_size = base_size, base_family = base_family) %+replace%     
    theme(
      # Axis text customization
      axis.text = element_text(
        size = axis_text_size,
        color = axis_text_color,
        angle = axis_text_angle,
        hjust = 1,
        # Horizontal justification for angled text
        vjust = 1
        # Vertical justification for angled text
      ),
      # Axis title customization
      axis.title = element_text(
        size = axis_title_size,
        color = axis_title_color,
        face = "bold"
      ),
      # Grid customization
      panel.grid.major = element_line(color = grid_color, linetype = "dotted"),
      panel.grid.minor = element_line(color = grid_color, linetype = "dashed"),
      # Background customization
      panel.background = element_rect(fill = background_color),
      plot.background = element_rect(fill = "white"),
      # Legend customization
      legend.background = element_rect(fill = "white", color = NA),
      legend.key = element_rect(fill = "white", color = NA),
      # Adjust plot margins
      plot.margin = margin(10, 10, 10, 10)
    ) }

#now use your custom theme 

ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +
  geom_point()+
  theme_custom()

# or even edit it on the fly!
ggplot(canid_SR, aes(x = dist_to_city, y = SR_ND)) +
  geom_point()+
  theme_custom(
    axis_text_size = 12,
    axis_title_size = 14,
    axis_text_color = "darkred",
    axis_title_color = "darkblue",
    axis_text_angle = 60,
    grid_color = "lightblue",
    background_color = "snow"
  ) +
  labs(title = "Highly Customized Theme",
       x = "Custom Categories",
       y = "Modified Value Distribution")

ggplot(canid_SR, aes(Habitat, SR_ND)) + 
  geom_boxplot() + 
  theme_custom()

# CREATING FOREST PLOTS TO DISPLAY MODEL OUTPUTS

# run a model
model1 <- glm(SR_ND~Habitat, data = canid_SR, family = "poisson")

# get a summary of the model
summary_output <- summary(model1)  

# extract the different parts of the model output from the object 'summary_output' and put them into a dataframe - each column e.g. 'term' is populated with a value from the model object
model_parameters <- data.frame(term = rownames(summary_output$coefficients),
                               estimate = summary_output$coefficients[, "Estimate"],
                               std_error = summary_output$coefficients[, "Std. Error"],
                               z_value = summary_output$coefficients[, "z value"],
                               p_value = summary_output$coefficients[, "Pr(>|z|)"],
                               conf_low = confint(model1)[, 1],
                               conf_high = confint(model1)[, 2],
                               significant = summary_output$coefficients[, "Pr(>|z|)"] < 0.05 )

# have a look at what is in the dataframe
print(model_parameters)

# create the forest plot
ggplot(model_parameters, aes(x = term, y = estimate)) +
  geom_point() +
  geom_errorbar(aes(ymin = conf_low, ymax = conf_high), linewidth = 1, width = 0) +
  geom_hline(yintercept = 0, linetype = "dashed") + 
  coord_flip() +
  labs(title = "Poisson GLM Coefficient Estimates",
       x = "Predictors",
       y = "Log Rate Ratio Estimate") +
  geom_text(data = model_parameters[model_parameters$significant, ],
            aes(x = term, y = estimate),
            label = "*",
            color = "red",
            size = 10,
            nudge_x = 0.2) +
  theme_minimal()

# create the forest plot
ggplot(model_parameters, aes(x = term, y = estimate)) +
  geom_point() +
  geom_errorbar(aes(ymin = conf_low, ymax = conf_high), linewidth = 1, width = 0) +
  geom_hline(yintercept = 0, linetype = "dashed") + 
  coord_flip() +
  labs(title = "Poisson GLM Coefficient Estimates",
       x = "Predictors",
       y = "Log Rate Ratio Estimate") +
  scale_x_discrete(labels = c("Intercept (Large Forest)", "Open", "Small forest")) + # adjust x axis labels
  geom_text(data = model_parameters[model_parameters$significant, ],
            aes(x = term, y = estimate),
            label = "*",
            color = "red",
            size = 10,
            nudge_x = 0.2) +
  theme_minimal()

# PLOTTING LIKERT DATA

#likert model  
install.packages("likert")  
# Load the likert package 
library(likert)
## Loading required package: xtable
## 
## Attaching package: 'likert'
## The following object is masked from 'package:dplyr':
## 
##     recode
# Sample data (Likert scale responses from a conservation study) 
conservation_data <- data.frame(Species_Protection = factor(c(1, 2, 3, 4, 5, 1, 3, 4, 2, 5, 4, 3, 1)),
                                Habitat_Restoration = factor(c(4, 3, 2, 5, 4, 3, 3, 4, 3, 5, 4, 2, 3)),
                                Anti_Poaching = factor(c(5, 5, 3, 2, 4, 3, 3, 1, 2, 5, 5, 2, 4)), 
                                Community_Engagement = factor(c(3, 4, 4, 3, 2, 4, 3, 5, 1, 5, 4, 3, 2))
)  

# Define the levels and labels for Likert scale
levels(conservation_data$Species_Protection) <- c("Strongly Disagree", "Disagree", "Neutral", "Agree", "Strongly Agree") 
levels(conservation_data$Habitat_Restoration) <- levels(conservation_data$Species_Protection) 
levels(conservation_data$Anti_Poaching) <- levels(conservation_data$Species_Protection) 
levels(conservation_data$Community_Engagement) <- levels(conservation_data$Species_Protection)  

# Create likert object for analysis 
likert_data <- likert(conservation_data)  

# Plot diverging stacked bar plot 
plot(likert_data, centered = TRUE) +
  ggtitle("Conservation Strategies Evaluation on Likert Scale") +
  theme_minimal()

# LAYING OUT MULTIPLE PLOTS

plot1 <- plot(likert_data, centered = TRUE) + 
  ggtitle("Conservation Strategies Evaluation on Likert Scale") +
  theme_minimal()
plot1 # return the plot so you can see it

plot1 <- plot(likert_data, centered = TRUE) + 
  ggtitle("Conservation Strategies Evaluation on Likert Scale") +
  theme_minimal()
plot1 # return the plot so you can see it

plot2 <- ggplot(model_parameters, aes(x = term, y = estimate)) +
  geom_point() +
  geom_errorbar(aes(ymin = conf_low, ymax = conf_high), linewidth = 1, width = 0) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  coord_flip() +
  labs(
    title = "Poisson GLM Coefficient Estimates",
    x = "Predictors",
    y = "Log Rate Ratio Estimate"
  ) +
  geom_text(
    data = model_parameters[model_parameters$significant, ],
    aes(x = term, y = estimate),
    label = "*", 
    color = "red", 
    size = 10,
    nudge_x = 0.2
  ) +
  theme_minimal()
plot2

# Combine plots
library(gridExtra)

grid.arrange(plot1, plot2, ncol = 1)

grid.arrange(plot1, plot2, ncol = 2)

library(cowplot)

plot_grid(plot1, plot2, labels = c("A", "B"))

plot_grid(plot1, plot2, labels = "AUTO")

plot_grid(plot1, plot2, labels = "auto", ncol = 1)

