# Install tidyverse if not installed yet
install.packages("moments")
install.packages("ggplot2")
# install.packages("tidyverse")

library(tidyverse)
library(moments)
library(ggplot2)

# Load and inspect your data

setwd("C:/SUFONAMA/Bangor/Data_Analysis_and_Management/Camera_trap_dataset") #set the working directory to the folder that you want
getwd() #check your working directory is properly set
list.files() #list all the files in your working directory

# Load your dataset (choose one of the four)
dataset <- read_csv("dataset_summary.csv")

# Peek at the data
head(dataset)
glimpse(dataset)
names(dataset)
str(dataset)


# Summary statistics

summary(dataset$N) #replace NumericValue with your column header

mean(dataset$N) #If you had any NAs in your dataset, this would return NA
mean(dataset$N, na.rm = TRUE) #replace NumericValue with your column header. Now you have na.rm = T, even if there are NAs, R will correctly calculate the mean. 

median(dataset$N, na.rm = TRUE) #replace NumericValue with your column header

var(dataset$N, na.rm = TRUE) #replace NumericValue with your column header

range(dataset$N, na.rm = TRUE) #replace NumericValue with your column header, gives the min and the max

IQR(dataset$N, na.rm = TRUE) #replace NumericValue with your column header

skewness(dataset$N, na.rm = TRUE) #replace NumericValue with your column header

kurtosis(dataset$N, na.rm = TRUE) #replace NumericValue with your column header

#Calculate the mode
get_mode <- function(x) {
  ux <- na.omit(unique(x))  # Find the unique values in x while omitting the  NAs.   
  ux[which.max(tabulate(match(x, ux)))]  
}

get_mode(dataset$N) #replace with a numerical variable heading name
get_mode(dataset$class) #replace wtih a categorical / grouping variable

mode(dataset$N) #Unlike other inbuilt functions, mode cannot be used directly

#Calculating the standard error
st_err<-function(x){
  sterr<-sd(x, na.rm = TRUE)/sqrt(sum(!is.na(x))) # Definition of standard error
  return(sterr)
}

st_err(dataset$N)


# Summary statistics within groups
dataset%>%
  group_by(class)%>%
  summarise(Mean = mean(N), Median = median(N), Variance = var(N),  Standard_Deviation = sd(N), Min =  min(N), Max = max(N), IQR = IQR(N), Skewness = skewness(N), Kurtosis = kurtosis(N), Mode = get_mode(N), Std_Err = st_err(N))->summarised_dataset # repeat to calculate the other summary statistics.

# Using GGPlot
ggplot(dataset)+geom_point(aes(class, N))

#ggplot is flexible, you can write things different ways:

ggplot(dataset, aes(class, N))+geom_point() # this is the same command. 

ggplot(dataset)+geom_jitter(aes(class, N)) #IS this more informative? Whats a potential problem here?

ggplot(dataset)+geom_jitter(aes(class, N), width = 0.2) #what has changed here? 

ggsave("ggplot.png", height = 6, width = 4, dpi = 600) # Saving the plot

# Boxplots

ggplot(dataset)+geom_boxplot(aes(class, N))

ggplot(dataset)+geom_boxplot(aes(GroupingVariable, NumericVariable, group = GroupingVariable)) # if your grouping variable is a number, you need to tell ggplot explicitly to treat the numbers as separate categories by defining "group"

ggsave("boxplot.png", height = 6, width = 4, dpi = 600) # Saving the plot

# Histograms

ggplot(dataset)+geom_histogram(aes(N))

ggplot(dataset)+geom_histogram(aes(N, fill = class))

ggplot(dataset)+geom_histogram(aes(N, fill = as.factor(class))) #whats the difference between these lines of code? 

ggplot(dataset)+geom_histogram(aes(N, fill = class, group = class)) #whats the difference between these lines of code? 

#using geom_density

ggplot(dataset)+geom_density(aes(N))

ggplot(dataset)+geom_density(aes(N, fill = class), alpha = 0.4) #alpha adjusts the transparancy of the plots

ggplot(dataset)+geom_density(aes(N, fill = as.factor(class))) #whats the difference between these lines of code? 

ggplot(dataset)+geom_density(aes(N, fill = class, group = class)) #whats the difference between these lines of code? 

#Plot your hypothesis

ggplot(dataset)+geom_point(aes(N, class)) 

ggplot(dataset)+geom_jitter(aes(N, class), width = 0.2)
# ggplot(dataset)+geom_boxplot(aes(ExplanatoryVariable, ResponseVariable))

# Plotting spatial patterns

# ggplot(dataset)+geom_tile(aes(Longitude, Latitude, fill = ResponseVariable))

# ggplot(dataset)+geom_point(aes(Longitude, Latitude, size = ResponseVariable))

# Plotting temporal patterns

class(dataset$Dates)  #is your date column already recognised as a date? 

dataset %>%
  mutate(
    Dates = my(Dates)   # parse day-month-year into Date
  )-> dataset #Replace DATECOL with your Date column heading. Note that if your date is 01/12/2021 you use dmy which means day-month-year. If your date was in the format 2012-02-12 you would use ymd which means year-month-day. Check the lubridate cheat sheet for more detailed information on parsing time and date. 

ggplot(dataset)+geom_line(aes(Dates, N, class))