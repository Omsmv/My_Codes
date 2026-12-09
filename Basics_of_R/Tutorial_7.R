
library(tidyverse)
library(MASS)
library(lme4)
library(ggplot2)
rm(list = ls())

setwd("C:/SUFONAMA/Bangor/Data_Analysis_and_Management")

canid_SR<-read_csv("canid_SR.csv")


mod_lmcat<-lm(SR_ND ~ Habitat, data = canid_SR)

summary(mod_lmcat)

new_cat<-data.frame(Habitat = unique(canid_SR$Habitat)) #create the new dataframe

pred_cat<-predict(mod_lmcat, new_cat, interval = "confidence")
pred_cat

pred_cat_df<-cbind(new_cat, pred_cat)

ggplot(canid_SR)+geom_jitter(aes(Habitat, SR_ND), width = 0.2, alpha = 0.4)+geom_point(data = pred_cat_df, aes(Habitat, fit), col = "red")+geom_errorbar(data=pred_cat_df, aes(Habitat, ymin = lwr, ymax = upr), width = 0.1, col = "red")


# Compared to Large Forest, richness was higher/lower in Open (β = __ ± __ SE, t = __, p = __) and in Small Forest (β = __ ± __ SE, t = __, p = __).




mod_cont <- lm(SR_ND ~ dist_to_city, data = canid_SR)
summary(mod_cont)

# Create a sequence of covariate values within the data range

new_cont <- data.frame(
  dist_to_city = seq(min(canid_SR$dist_to_city),
                     max(canid_SR$dist_to_city),
                     length.out = 100)
)

# Predict fitted values and confidence intervals
pred_cont <- predict(mod_cont, new_cont, interval = "confidence")
new_cont <- cbind(new_cont, pred_cont)
head(new_cont)

# We fitted a linear model to test whether non domestic species richness (SR_ND) changed with distance to the nearest city.
# Species richness showed a negative relationship with distance (β = 0.0025171 ± 0.0009838 SE, t = -2.558, p = 0.0118). This means that for each additional kilometre from the city, richness decreased by approximately 0.0025171 units.
# Model fit was modest/strong, explaining 4.639 % of the variation in richness (R² = 0.04639). These results suggest that there is a decrease in species richness with distance from the city.


lm_multi<-lm(SR_ND ~ Habitat + dist_to_city + bait_type, data = canid_SR)

new_multi<-data.frame(Habitat = unique(canid_SR$Habitat), dist_to_city =mean(canid_SR$dist_to_city), bait_type = "Meat")

head(new_multi)

pred_multi<- predict(lm_multi, new_multi, interval = "confidence")

head(pred_multi)

pred_multi_df<-cbind(new_multi, pred_multi)

ggplot(canid_SR)+geom_jitter(aes(Habitat, SR_ND), width = 0.2, alpha = 0.4)+geom_point(data = pred_multi_df, aes(Habitat, fit), col = "red")+geom_errorbar(data=pred_multi_df, aes(Habitat, ymin = lwr, ymax = upr), width = 0.1, col = "red")



new_multi2<-data.frame(dist_to_city = seq(min(canid_SR$dist_to_city),
                                          max(canid_SR$dist_to_city),
                                          length.out = 100), Habitat = "Large Forest", bait_type = "Meat")

head(new_multi2)

pred_multi2<- predict(lm_multi, new_multi2, interval = "confidence")

head(pred_multi2)

pred_multi_df2<-cbind(new_multi2, pred_multi2)

ggplot(canid_SR) +geom_point(aes(dist_to_city, SR_ND), alpha = 0.5) +
  geom_line(data = pred_multi_df2, aes(dist_to_city, fit), colour = "blue", linewidth = 1) +
  geom_ribbon(data = pred_multi_df2, aes(dist_to_city,ymin = lwr, ymax = upr), alpha = 0.2) 

# PREDICTING FROM A POISSON MODEL

mod_pois <- glm(SR_ND ~ dist_to_city + Habitat + bait_type, family = poisson, data = canid_SR)

new_pois <- data.frame(
  dist_to_city = seq(min(canid_SR$dist_to_city), max(canid_SR$dist_to_city), length.out = 100),
  Habitat = "Large Forest",
  bait_type = "Meat"
)

# Predict on the response scale
pred_pois <- predict(mod_pois, new_pois, type = "link", se.fit = T)
new_pois$fit <- exp(pred_pois$fit)
new_pois$lwr<-exp(pred_pois$fit - 1.96* pred_pois$se.fit)
new_pois$upr<-exp(pred_pois$fit + 1.96 * pred_pois$se.fit)

ggplot(canid_SR)  +geom_point(aes(x = dist_to_city, y = SR_ND)) +
  geom_line(data = new_pois, aes(dist_to_city, y = fit), colour = "blue", linewidth = 1)+geom_ribbon(data = new_pois, aes(dist_to_city, ymin = lwr, ymax = upr), alpha = 0.2)


mod_pois <- glm(SR_ND ~ dist_to_city + Habitat + bait_type, family = poisson, data = canid_SR)

new_pois_cat <- data.frame(Habitat = unique(canid_SR$Habitat), 
                           dist_to_city =mean(canid_SR$dist_to_city), 
                           bait_type = "Meat")

# Predict and back transform  
pred_pois_cat <- predict(mod_pois, new_pois_cat, type = "link", se.fit = T)
new_pois_cat$fit <- exp(pred_pois_cat$fit)
new_pois_cat$lwr<-exp(pred_pois_cat$fit - 1.96 * pred_pois_cat$se.fit)
new_pois_cat$upr<-exp(pred_pois_cat$fit + 1.96 * pred_pois_cat$se.fit)


ggplot(canid_SR)+geom_jitter(aes(Habitat, SR_ND), width = 0.2, alpha = 0.4)+geom_point(data = new_pois_cat, aes(Habitat, fit), col = "red")+geom_errorbar(data=new_pois_cat, aes(Habitat, ymin = lwr, ymax = upr), width = 0.1, col = "red")


# PREDICTING FROM A NEGATIVE BINOMIAL MODEL

mod_nb<-glm.nb(SR_ND ~ dist_to_city + Habitat, data = canid_SR)

new_dat_nb<-data.frame(Habitat = unique(canid_SR$Habitat), dist_to_city = mean(canid_SR$dist_to_city))

predict(mod_nb, newdata = new_dat_nb, type = "link", se.fit = T)->pred_nb


data.frame(Habitat = levels(as.factor(canid_SR$Habitat)), Preds = exp(pred_nb$fit), SE = exp(1.96*pred_nb$se.fit))->modnb_cat_pred 


#predict using the continuous variable 

new_dat_nb<-data.frame(Habitat = "Large Forest", dist_to_city = seq(min(canid_SR$dist_to_city), max(canid_SR$dist_to_city), length.out = 100))

predict(mod_nb, newdata = new_dat_nb, type = "link", se.fit = T)->pred_nb



data.frame(dist_to_city = seq(min(canid_SR$dist_to_city), max(canid_SR$dist_to_city), length.out = 100), Preds = exp(pred_nb$fit), SE = exp(1.96*pred_nb$se.fit))->modnb_cont_pred 


# CAREGORICAL BINOMIAL MODEL

canid_SR%>%mutate(PresND = case_when(SR_ND == 0 ~ 0, TRUE ~1))->canid_SR 

#Predicting with presence absence data:
mod_bn1<-glm(PresND ~ Habitat + dist_to_city, data = canid_SR, family = "binomial")  

new_dat_bn = data.frame(Habitat = unique(canid_SR$Habitat), dist_to_city = mean(canid_SR$dist_to_city))

preds_bn_cat<-predict(mod_bn1, newdata =new_dat_bn, type = "link", se.fit = T ) 



data.frame(Habitat = unique(canid_SR$Habitat), Preds = plogis(preds_bn_cat$fit), lwr = plogis(preds_bn_cat$fit-1.96*preds_bn_cat$se.fit), upr = plogis(preds_bn_cat$fit+1.96*preds_bn_cat$se.fit))->modbn1_predictions  

ggplot()+geom_jitter(data = canid_SR, aes(Habitat, PresND),width = 0.2, alpha = 0.4, col = "blue")+geom_point(data = modbn1_predictions, aes(Habitat, Preds))+geom_errorbar(data = modbn1_predictions, aes(Habitat, ymin = lwr, ymax = upr))


# CONTINUOUS BINOMIAL MODEL

new_dat_bn = data.frame(Habitat = "Large Forest", dist_to_city = seq(min(canid_SR$dist_to_city), max(canid_SR$dist_to_city), length.out = 100))


preds_bn_cont<-predict(mod_bn1, newdata =new_dat_bn, type = "link", se.fit = T ) 



data.frame(dist_to_city = seq(min(canid_SR$dist_to_city), max(canid_SR$dist_to_city), length.out = 100), Preds = plogis(preds_bn_cont$fit), lwr = plogis(preds_bn_cont$fit-1.96*preds_bn_cont$se.fit), upr = plogis(preds_bn_cont$fit+1.96*preds_bn_cont$se.fit))->modbn1_cont_predictions  

ggplot()+geom_jitter(data = canid_SR, aes(dist_to_city, PresND),width = 0.2, alpha = 0.4, col = "blue")+geom_line(data = modbn1_cont_predictions, aes(dist_to_city, Preds))+geom_ribbon(data = modbn1_cont_predictions, aes(dist_to_city, ymin = lwr, ymax = upr), alpha = 0.2)


# PREDICTING WITH (G)LM INTERACTIONS

# Be very cautious when using interactions...not all variables interact with each other and therefore it is not mandatory to to it...you mist have a good justification when using interactions

#first run an interaction model

mod_int<-glm(SR_ND~Habitat * bait_type, data = canid_SR, family = "poisson")  

summary(mod_int)

newdat_int <- expand.grid(
  Habitat = unique(canid_SR$Habitat),
  bait_type = unique(canid_SR$bait_type)
)

preds_int <- predict(mod_int, newdata = newdat_int, type = "link", se.fit = TRUE)

newdat_int$fit <- exp(preds_int$fit)
newdat_int$lwr <- exp(preds_int$fit - 1.96 * preds_int$se.fit)
newdat_int$upr <- exp(preds_int$fit + 1.96 * preds_int$se.fit)

ggplot() +
  geom_jitter(data = canid_SR, aes(x = Habitat, y = SR_ND, colour = bait_type),
              width = 0.2, alpha = 0.5) +
  geom_col(data = newdat_int, aes(x = Habitat, y = fit, fill = bait_type),
           position = position_dodge(width = 0.8), alpha = 0.6) +
  geom_errorbar(data = newdat_int, aes(x = Habitat, ymin = lwr, ymax = upr, group = bait_type),
                position = position_dodge(width = 0.8), width = 0.2) +
  labs(y = "SR_ND", x = "Habitat") +
  theme_minimal()

# INTERACTION BETWEEN CONTINUOUS AND CATEGORICAL VARIABLES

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
  geom_jitter(data = canid_SR, aes(x = dist_to_city, y = SR_ND, colour = bait_type),
              width = 0, height = 0.2, alpha = 0.5) +
  geom_line(data = newdat_int, aes(x = dist_to_city, y = fit, colour = bait_type), linewidth = 1) +
  geom_ribbon(data = newdat_int, aes(x = dist_to_city, ymin = lwr, ymax = upr, fill = bait_type), 
              alpha = 0.2, colour = NA)


# PREDICTING FROM A MIXED EFFECTS MODEL

mod_mixed<-glmer(SR_ND~Habitat+Month+ bait_type+ (1|sub_project_name), data = canid_SR, family = "poisson")

# Example: hold Month at 6 (mid-year) and bait_type at reference level
newdat_glmm <- data.frame(
  Habitat = unique(canid_SR$Habitat),
  Month = 6,
  bait_type = unique(canid_SR$bait_type)[1]  # choose reference
)

pred_glmm <- predict(mod_mixed, newdata = newdat_glmm, type = "link", re.form = NA, se.fit = TRUE)


newdat_glmm$fit <- exp(pred_glmm$fit)
newdat_glmm$lwr <- exp(pred_glmm$fit - 1.96 * pred_glmm$se.fit)
newdat_glmm$upr <- exp(pred_glmm$fit + 1.96 * pred_glmm$se.fit)

ggplot() +
  geom_jitter(data = canid_SR, aes(x = Habitat, y = SR_ND), width = 0.2, alpha = 0.4, col = "blue") +
  geom_col(data = newdat_glmm, aes(x = Habitat, y = fit), fill = "skyblue", alpha = 0.6) +
  geom_errorbar(data = newdat_glmm, aes(x = Habitat, ymin = lwr, ymax = upr), width = 0.2) +
  labs(y = "SR_ND", x = "Habitat") +
  theme_minimal()



# Example: predict SR_ND for each Habitat *for every sub_project_name*
newdat_cond <- expand.grid(
  Habitat = unique(canid_SR$Habitat),
  Month = 6,
  bait_type = unique(canid_SR$bait_type)[1],
  sub_project_name = unique(canid_SR$sub_project_name)   # all random-effect levels
)

# Predict on link scale including random effects (conditional)
pred_link <- predict(mod_mixed, newdata = newdat_cond, type = "link", se.fit = TRUE, re.form = NULL) #re.form = NULL is how you tell the model to predict across your random effects

# Attach predictions to newdat_cond
newdat_cond$fit <- exp(pred_link$fit)                     # predicted counts
newdat_cond$lwr <- exp(pred_link$fit - 1.96 * pred_link$se.fit)  # lower 95% CI
newdat_cond$upr <- exp(pred_link$fit + 1.96 * pred_link$se.fit)  # upper 95% CI

#plot with the raw data included
ggplot() +
  geom_jitter(data = canid_SR, aes(x = Habitat, y = SR_ND, colour = sub_project_name),
              width = 0.2, alpha = 0.4) +
  geom_line(data = newdat_cond, aes(x = Habitat, y = fit, group = sub_project_name, colour = sub_project_name), linewidth = 1) +
  geom_ribbon(data = newdat_cond, aes(x = Habitat, ymin = lwr, ymax = upr, fill = sub_project_name),
              alpha = 0.2, colour = NA) +
  labs(y = "SR_ND", x = "Habitat") +
  theme_minimal()
