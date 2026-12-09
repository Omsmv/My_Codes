install.packages("lme4")
install.packages("DHARMa")
library(tidyverse) 
library(ggplot2)
#install.packages("MASS") 
library(MASS) # For binomial distribution 
#note you can already have an idea that the data is over dispersed just by comparing the mean and the variance of your response variable. If the variance is greater than the mean, you can already suspect some overdispersion. 
library(lme4)
library(DHARMa)

rm(list = ls()) 
canid_SR<-read_csv("canid_SR.csv")

mod_pois<-glm(SR_ND ~ Habitat, data = canid_SR, family = "poisson") # Running a GLM with the poisson distribution 
# Habitat is a categoriacal variable
summary(mod_pois)

ggplot(mod_pois)+geom_histogram(aes(resid(mod_pois)), binwidth = 1)
plot(mod_pois)

# Null Deviance = Explained variance using the degrees of freedom
# Residual Deviance = Unexplained variance using the degrees of freedom

# AIC = Compares two different models based on how many parameters you are using...but can only be compared when using the same data parameters...higher the AIC, shittier the model is.

# Dispersion parameter equals 1 -> Variance equals mean

# QQ Residuals graph is not fitting well with the line

mod_pois<-glm(SR_ND ~ dist_to_city, data = canid_SR, family = "poisson")
# dist_to_city is a continuous variable
summary(mod_pois)

# Conservation ecology data is generally overdispersed...becuase the vairance is v large compared to the mean.

mod_nb1<-glm.nb(SR_ND ~ Habitat, data = canid_SR) 
summary(mod_nb1) 

mod_nb2<-glm.nb(SR_ND ~ dist_to_city, data = canid_SR) 
summary(mod_nb2)
plot(mod_nb1) 

canid_SR %>% mutate(PresND = case_when(SR_ND > 0 ~1, TRUE ~ 0)) -> canid_SR

mod_bn1<-glm(PresND ~ Habitat, data = canid_SR, family = "binomial")  
summary(mod_bn1)
exp(coef(mod_bn1)) # Exponentiating the coefficients for odds of success

mod_bn2<-glm(cbind(SR_ND, SR-SR_ND) ~ Habitat, data = canid_SR, family = "binomial")  
summary(mod_bn2)
# The residual plot looks more dispersed, but there is still some clumping at the bottom right corner of the graph

mod1<-glm(SR_ND~Habitat + dist_to_city, data = canid_SR, family = "poisson")
summary(mod1)

mod0<-glm(SR_ND~1, data = canid_SR, family  = "poisson") #intercept only model
mod2<-glm(SR_ND~Habitat + dist_to_city + Month, data = canid_SR, family = "poisson")
summary(mod0)
summary(mod2)

mod3<-glm(SR_ND~Habitat + Month, data = canid_SR, family = "poisson")

AIC(mod2, mod3)
summary(mod3)

mod4<-glm(SR_ND~ Month, data = canid_SR, family = "poisson")
mod5<-glm(SR_ND~Habitat, data = canid_SR, family = "poisson")

AIC(mod2, mod3, mod4, mod5)

mod6<-glm(SR_ND~Habitat + Month + bait_type, data = canid_SR, family = "poisson")

AIC(mod2, mod3, mod4, mod5, mod6)
hist(resid(mod6))
summary(mod6)


glimpse(canid_SR)
ggplot(canid_SR)+geom_tile(aes(round(actual_lat,1), round(actual_long,1), fill = sub_project_name))

mod7<-glm(SR_ND~Habitat + Month + bait_type + sub_project_name, data = canid_SR, family = "poisson")
AIC(mod2, mod3, mod4, mod5, mod6, mod7)
summary(mod7)
plot(mod7)
hist(resid(mod7))


mod8<-glmer(SR_ND~Habitat+Month+ bait_type+ (1|sub_project_name), data = canid_SR, family = "poisson")
summary(mod8)


simulationOutput <- simulateResiduals(fittedModel = mod8, plot = F)
plot(simulationOutput)
plot(resid(mod8))


mod9<-glmer.nb(SR_ND~Habitat+Month+ bait_type+ (1|sub_project_name), data = canid_SR)
summary(mod9)
plot(resid(mod9))
