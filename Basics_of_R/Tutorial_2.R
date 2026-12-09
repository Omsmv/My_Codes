rm(list=ls())

#installing the packages
install.packages(c("tidyverse", "pwr")) # run once if needed
library(tidyverse) #package for easy syntax of functions
library(pwr)

#load the dataset
setwd("C:/SUFONAMA/Bangor/Data_Analysis_and_Management/Camera_trap_dataset") #set the working directory to the folder that you want
getwd() #check your working directory is properly set
list.files() #list all the files in your working directory

#read in your data:
# dataset <- read_csv("DATRAS_CA.csv")
# dataset <- read_csv("Observations.csv")
dataset <- read_csv("images.csv")
# dataset <- read_csv("HHS02_household_info.csv")

#explore the dataset
str(dataset) # check the structure of the dataset
glimpse(dataset)   # look at the structure in more detail
head(dataset)      # see the first rows
tail(dataset)      # see the last rows
view(dataset)

#exploring the variables
names(dataset)     # variable names aka name of each column
summary(dataset)   # summaries for each column
table(dataset$order) #change the "YourVariableName" for your variable of interest - note that this is for categorical variables. 
unique(dataset$order) #all the unique variable types in that variable
# Dependant varaible is the count of individuals while independant variable is the names of the orders

#Using piping
#DATRAS
#dataset%>%
#  filter(Species == "Clupea harengus", IndividualSex != -9)%>%
#  select(Species, IndividualSex, LengthClass)->newdata
#newdata
#SEABIRDS
#dataset %>%
#  filter(SpeciesEnglishName %in% c("Northern Gannet", "European Herring Gull"))->newdata
#newdata 
#CAMERATRAPS
dataset %>%
  filter(!is.na(number_of_objects), class %in% c("Mammalia", "Aves"))->newdata #1. 'filter' works on rows while 'select' works on columns #2. filtering out the data which has rows with NA in the number_of_objects and only selecting for the Mammal and Aves columns and then saving it as newdata. #3. c() is the concatnate function
newdata
#HOUSEHOLD POVERTY
#dataset%>%
#  filter(!is.na(hh_size), hhd_vborn %in% c(0,1))->newdata
newdata

#simple summaries
mean(newdata$number_of_objects, na.rm = TRUE) #calculate the mean of the variable
median(newdata$number_of_objects, na.rm = TRUE) #calcualte the median of the variable
sd(newdata$number_of_objects, na.rm = TRUE) #calculate the standard deviation of your variable. 

#Power Analysis
group1 <- newdata %>% filter(class == "Mammalia") %>% pull(number_of_objects)
group2 <- newdata %>% filter(class == "Aves") %>% pull(number_of_objects)
#calculate your effect size, d
d <- (mean(group1) - mean(group2)) / sd(c(group1, group2))
d
# A negative value of d means that Aves has a greater effect on number of objects than Mammalia

pwr.t.test(d = d, power = 0.8, sig.level = 0.05, type = "two.sample")

#For unknown d
pwr.t.test(d = 0.1, power = 0.8, sig.level = 0.05, type = "two.sample")
pwr.t.test(d = 0.2, power = 0.8, sig.level = 0.05, type = "two.sample")
pwr.t.test(d = 0.3, power = 0.8, sig.level = 0.05, type = "two.sample")

#ANOVA for more than two groups
pwr.anova.test(k = 3, f = 0.1, sig.level = 0.05, power = 0.8)
pwr.anova.test(k = 3, f = 0.2, sig.level = 0.05, power = 0.8)
pwr.anova.test(k = 3, f = 0.3, sig.level = 0.05, power = 0.8)
pwr.anova.test(k = 4, f = 0.3, sig.level = 0.05, power = 0.8)
