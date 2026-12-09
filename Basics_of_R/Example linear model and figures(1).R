library(tidyverse)
canid_SR <- read_csv("canid_SR.csv")

# run a model
canid_SR$Habitat <- as.character(canid_SR$Habitat)
mo1 <-glm(SR_ND ~ Habitat, data = canid_SR, family = "poisson")

# get a summary of the model
(summary_output <- summary(mo1)  )

# extract the different parts of the model output from the object 'summary_output' and put them into a dataframe - each column e.g. 'term' is populated with a value from the model object
model_parameters <- data.frame(term = rownames(summary_output$coefficients),
                               estimate = summary_output$coefficients[, "Estimate"],
                               std_error = summary_output$coefficients[, "Std. Error"],
                               z_value = summary_output$coefficients[, "z value"],
                               p_value = summary_output$coefficients[, "Pr(>|z|)"],
                               #conf_low = confint(mo1)[, 1],
                               #conf_high = confint(mo1)[, 2],
                               significant = summary_output$coefficients[, "Pr(>|z|)"] < 0.05 )

# have a look at what is in the dataframe
print(model_parameters)
#write.csv(model_parameters, "example_model_parameters_table.csv")

# calculate mean species richness
canid_summary <- canid_SR %>%
  group_by(Habitat) %>%
  summarise(mean = mean(SR_ND),
            median = median(SR_ND),
            sd = sd(SR_ND))

# predict from the model
new_pois <- data.frame(Habitat = unique(canid_SR$Habitat))
pred_pois <- predict(mo1, new_pois, type = "link", se.fit = T)
new_pois$fit <- exp(pred_pois$fit)
new_pois$lwr<-exp(pred_pois$fit - 1.96* pred_pois$se.fit)
new_pois$upr<-exp(pred_pois$fit + 1.96 * pred_pois$se.fit)

#library(multcomp)
#glht(mo1, linfct = mcp(Habitat = "Tukey"))


# Boxplots of species richness 
ggplot(canid_SR, aes(x = Habitat, y = SR_ND)) +
  geom_boxplot()

ggplot(canid_SR, aes(x = Habitat, y = SR_ND)) +
  geom_boxplot() +
  geom_jitter()

ggplot(canid_SR, aes(x = Habitat, y = SR_ND)) +
  geom_boxplot() +
  geom_jitter(shape = 16, size = 3, alpha = 0.3, width = 0.1) +
  theme_classic()

ggplot(canid_SR, aes(x = Habitat, y = SR_ND)) +
  geom_boxplot() +
  geom_jitter(aes(col = bait_type), shape = 16, size = 3, alpha = 0.3, width = 0.1) +
  theme_classic()

ggplot(canid_SR, aes(x = Habitat, y = SR_ND)) +
  geom_boxplot(width = 0.6) +
  geom_jitter(aes(col = bait_type), shape = 16, size = 3, alpha = 0.3, width = 0.1) +
  theme_classic() +
  labs(y = "Non-domestic species richness",
       col = "Bait type")

ggplot(canid_SR, aes(x = Habitat, y = SR_ND)) +
  geom_boxplot(width = 0.6) +
  geom_jitter(aes(col = bait_type), shape = 16, size = 3, alpha = 0.3,width = 0.1) +
  scale_y_continuous(limits = c(0,10), breaks = c(0,1,2,3,4,5,6,7,8,9,10)) +
  theme_classic() +
  labs(y = "Non-domestic species richness",
       col = "Bait type")

# create your own annotations in a new dataframw with an * for the significant differences
# with a value for  x and y for each annotation on your graph
# note you need to include a value for the 'small forest' category as well

annotation <- data.frame(
  x = c("Large Forest", "Open", "Small Forest" ),
  y = c(10,10,10),
  label = c("*", "*", "")
)

# Add text
ggplot(canid_SR, aes(x = Habitat, y = SR_ND)) +
  geom_boxplot(width = 0.6) +
  geom_jitter(aes(col = bait_type), shape = 16, size = 3, alpha = 0.3,width = 0.1) +
  scale_y_continuous(limits = c(0,10), breaks = c(0,1,2,3,4,5,6,7,8,9,10)) +
  theme_classic() +
  labs(y = "Non-domestic species richness",
       col = "Bait type") + 
  geom_text(data=annotation, aes(x=x, y=y, label=label),                 , 
              color="red", 
              size=7 , fontface="bold" )

# Mean species richness plots
ggplot(canid_summary, aes(x = Habitat, y = mean)) +
  geom_col()

# mean species richness also grouped by bait type
canid_summary2 <- canid_SR %>%
  group_by(Habitat, bait_type) %>%
  summarise(mean = mean(SR_ND),
            median = median(SR_ND),
            se = sd(SR_ND) / sqrt(length(SR_ND)))

ggplot(canid_summary2, aes(x = Habitat, y = mean, fill = bait_type)) +
  geom_col()

ggplot(canid_summary2, aes(x = Habitat, y = mean, fill = bait_type)) +
  geom_col(position = "dodge") +
  geom_errorbar(aes(ymin = (mean - se), ymax = (mean + se)), position = "dodge")

ggplot(canid_summary2, aes(x = Habitat, y = mean, fill = bait_type)) +
  geom_col(width= 0.3, position = "dodge") +
  geom_errorbar(aes(ymin = (mean - se), ymax = (mean + se)),
                width = 0.3, position = "dodge")

ggplot(canid_summary2, aes(x = Habitat, y = mean, fill = bait_type)) +
  geom_col(width= 0.3, position = "dodge") +
  geom_errorbar(aes(ymin = (mean - se), ymax = (mean + se)),
                 width = 0.3, position = "dodge") +
  labs(y = "Mean non-domestic species richness",
       fill = "Bait type") +
  theme_classic()

ggplot(canid_summary2, aes(x = Habitat, y = mean, fill = bait_type)) +
  geom_col(width= 0.3, position = "dodge") +
  geom_errorbar(aes(ymin = (mean - se), ymax = (mean + se)),
                width = 0.3, position = "dodge") +
  labs(y = "Mean non-domestic species richness",
       fill = "Bait type") +
  scale_fill_manual(values = c("#EE6A50", "#EEDC82"))+ 
  theme_classic() 

# plotting results of a regression
# code from Tutorial 7

mod_int_cont<-glm(SR_ND~dist_to_city * bait_type, data = canid_SR, family = "poisson")  


# All combinations with categorical variable
newdat_int <- expand.grid(
  dist_to_city = seq(min(canid_SR$dist_to_city), max(canid_SR$dist_to_city), length.out = 100),
  bait_type = unique(canid_SR$bait_type)
)

preds_int <- predict(mod_int_cont, newdata = newdat_int, type = "link", se.fit = TRUE)

newdat_int$fit <- exp(preds_int$fit)
newdat_int$lwr <- exp(preds_int$fit - 1.96 * preds_int$se.fit)
newdat_int$upr <- exp(preds_int$fit + 1.96 * preds_int$se.fit)

ggplot() +
  geom_point(data = canid_SR, aes(x = dist_to_city, y = SR_ND, colour = bait_type), alpha = 0.5) +
  geom_line(data = newdat_int, aes(x = dist_to_city, y = fit, colour = bait_type), linewidth = 1) +
  geom_ribbon(data = newdat_int, aes(x = dist_to_city, ymin = lwr, ymax = upr, fill = bait_type), 
              alpha = 0.2, colour = NA) 

# improve plot appearance!
ggplot() +
  geom_point(data = canid_SR, aes(x = dist_to_city, y = SR_ND, colour = bait_type), alpha = 0.5) +
  geom_line(data = newdat_int, aes(x = dist_to_city, y = fit, colour = bait_type), linewidth = 1) +
  geom_ribbon(data = newdat_int, aes(x = dist_to_city, ymin = lwr, ymax = upr, fill = bait_type), 
              alpha = 0.2, colour = NA) +
  labs(y = "Non-domestic species richness", # add labels
       x = "Distance to city in km",
       fill = "Bait type") +
  scale_y_continuous(limits = c(0,10)) + # set axis limits
  scale_x_continuous(limits = c(0,1000)) +
  guides(col = "none") + # remove duplicate legend for colour as we already have one for 'fill'
  theme_minimal()

# variable treated as a character variable in canid_SR, but as a factor variable in newdat_int
# R treats these differently in terms of which one it puts first!

# turn the factor back into a character to match the original data
newdat_int$bait_type <- as.character(newdat_int$bait_type)

ggplot() +
  geom_point(data = canid_SR, aes(x = dist_to_city, y = SR_ND, colour = bait_type), alpha = 0.5) +
  geom_line(data = newdat_int, aes(x = dist_to_city, y = fit, colour = bait_type), linewidth = 1) +
  geom_ribbon(data = newdat_int, aes(x = dist_to_city, ymin = lwr, ymax = upr, fill = bait_type), 
              alpha = 0.2, colour = NA) +
  labs(y = "Non-domestic species richness", # add labels
       x = "Distance to city in km",
       fill = "Bait type") +
  scale_y_continuous(limits = c(0,10)) + # set axis limits
  scale_x_continuous(limits = c(0,1000)) +
  guides(col = "none") + # remove duplicate legend for colour as we already have one for 'fill'
  theme_minimal()

# using the viridis package to create a beautiful and interpretable colourscheme for your plot
library(viridis)

# create summary of species richness by feature type and habitat
feature_summary <- canid_SR %>%
  group_by(Habitat, feature) %>%
  summarise(mean = mean(SR),
            median = median(SR),
            se = sd(SR) / sqrt(length(SR)))

# default colours
ggplot(feature_summary, aes(x = feature, y = mean, fill = feature)) +
  geom_col(position = "dodge") +
  geom_errorbar(aes(ymin = (mean - se), ymax = (mean + se)),
                width = 0.3, position = "dodge") +
  facet_grid(~Habitat) +
  labs(x = "Feature type", 
       y = "Mean mammal species richness",
       fill = "Habitat") +
  theme_classic() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1))

# default viridis theme
ggplot(feature_summary, aes(x = feature, y = mean, fill = feature)) +
  geom_col(position = "dodge") +
  geom_errorbar(aes(ymin = (mean - se), ymax = (mean + se)),
                width = 0.3, position = "dodge") +
  facet_grid(~Habitat) +
  labs(x = "Feature type", 
       y = "Mean mammal species richness",
       fill = "Habitat") +
  scale_fill_viridis(discrete = T) +
  theme_classic() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1))

# magma option
ggplot(feature_summary, aes(x = feature, y = mean, fill = feature)) +
  geom_col(position = "dodge") +
  geom_errorbar(aes(ymin = (mean - se), ymax = (mean + se)),
                width = 0.3, position = "dodge") +
  facet_grid(~Habitat) +
  labs(x = "Feature type", 
       y = "Mean mammal species richness",
       fill = "Habitat") +
  scale_fill_viridis(discrete = T, option="magma") +
  theme_classic() +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust=1))

# example on a scatterplot (note, still need to use discrete = T)
ggplot() +
  geom_point(data = canid_SR, aes(x = dist_to_city, y = SR_ND, colour = bait_type), alpha = 0.5) +
  geom_line(data = newdat_int, aes(x = dist_to_city, y = fit, colour = bait_type), linewidth = 1) +
  geom_ribbon(data = newdat_int, aes(x = dist_to_city, ymin = lwr, ymax = upr, fill = bait_type), 
              alpha = 0.2, colour = NA) +
  labs(y = "Non-domestic species richness", # add labels
       x = "Distance to city in km",
       fill = "Bait type") +
  scale_y_continuous(limits = c(0,10)) + # set axis limits
  scale_x_continuous(limits = c(0,1000)) +
  scale_colour_viridis(discrete = T) +
  scale_fill_viridis(discrete = T) +
  guides(col = "none") + # remove duplicate legend for colour as we already have one for 'fill'
  theme_minimal()


# example of using viridis on a scatterplot for a continuous variable
# this isn't informative in this case, it's just for illustration!
ggplot() +
  geom_point(data = canid_SR, aes(x = dist_to_city, y = SR_ND, colour = dist_to_city),
              width = 0, height = 0.2, alpha = 0.8, size = 4) +
  labs(y = "Non-domestic species richness", # add labels
       x = "Distance to city in km",
       fill = "Bait type") +
  scale_y_continuous(limits = c(0,10)) + # set axis limits
  scale_x_continuous(limits = c(0,1000)) +
  scale_colour_viridis() +
  theme_minimal()
