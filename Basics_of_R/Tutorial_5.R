install.packages("rcompanion")
install.packages("FSA") 
library(tidyverse)
library(rcompanion) 
library(FSA) 

setwd("C:/SUFONAMA/Bangor/Data_Analysis_and_Management")

canid_SR<-read_csv("canid_SR.csv")

glimpse(canid_SR)

canid_SR%>%group_by(bait_type)%>%summarise(Mean = mean(SR_ND), SD = sd(SR_ND))->summarised_data # Testing whether baiting had any effect on the species richness. Null hypothesis = No difference
summarised_data

# Set parameters

mean_value <- summarised_data%>%filter(bait_type == "No Bait")%>%pull(Mean) # Extract the null hypothesis mean for the simulation 
sd_value <- summarised_data%>%filter(bait_type == "No Bait")%>%pull(SD)  # Set a standard deviation for the simulation
sample_size <- 1000  # Size of the population to simulate
h1_mean<-summarised_data%>%filter(bait_type == "Meat")%>%pull(Mean)


# Simulate data from a normal distribution
sim_data <- data.frame(value = rnorm(sample_size, mean = mean_value, sd = sd_value))

# Plot the density of the simulated data with ggplot
ggplot(sim_data, aes(x = value)) +
  geom_histogram(aes(y = after_stat(density)),bins = 30, fill = "skyblue", color = "white", alpha = 0.7) +
  geom_density(color = "blue", linewidth = 1) +
  geom_vline(xintercept = h1_mean, color = "red", linetype = "dashed", size = 1) +
  labs(title = "Simulated Normal Distribution", x = "Value", y = "Density") +
  theme_minimal()

dev.off() # forces the plots to force off in case it was stuck midway

# Parametric Testing

#Run an independent t-test
t.test(SR_ND~bait_type, data = canid_SR, alternative = "two.sided") 

# Run an ANOVA
summary(aov(SR_ND~Habitat, data = canid_SR))
TukeyHSD(aov(SR_ND~Habitat, data = canid_SR), "Habitat")

# Run a Pearsons Correlation
cor(canid_SR$SR_ND, canid_SR$dist_to_city)
cor.test(canid_SR$SR_ND, canid_SR$dist_to_city)

# Run an LM
summary(mod1<-lm(SR_ND~Habitat, data = canid_SR))
summary(mod2<-lm(SR_ND~dist_to_city, data = canid_SR))
# Checking Residuals
plot(mod1)
hist(resid(mod1))

# Non-parametric Testing

# Chi-squared test
canid_SR%>%   
  count(Habitat, SR_ND)%>%   
  pivot_wider(names_from = SR_ND, values_from = n, values_fill = 0)%>%
  column_to_rownames("Habitat")->dat_chi   
chisq.test(dat_chi)

pairwiseNominalIndependence(as.matrix(dat_chi), chisq = T, fisher = F, gtest = F, method = "fdr") #this function expects a matrix so need to change the data type

# Mann-whitney U / Wilcoxon rank-sum test
wilcox.test(SR_ND~bait_type, data = canid_SR, exact = FALSE)

kruskal.test(SR_ND~Habitat, data = canid_SR)

dunnTest(SR_ND~Habitat, data = canid_SR, method = "bh") 

# Spearmans Rank Correlation
cor.test(canid_SR$SR_ND, canid_SR$dist_to_city, method = "spearman") 
