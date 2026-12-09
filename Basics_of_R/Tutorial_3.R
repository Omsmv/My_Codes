# Install tidyverse if not installed yet
# install.packages("tidyverse")

library(tidyverse)
library(lubridate)

# Load and inspect your data

setwd("C:/SUFONAMA/Bangor/Data_Analysis_and_Management/Camera_trap_dataset") #set the working directory to the folder that you want
getwd() #check your working directory is properly set
list.files() #list all the files in your working directory

# Load your dataset (choose one of the four)
dataset <- read_csv("images.csv")

# Peek at the data
head(dataset)     # Gives first 6 rows of the dataset
glimpse(dataset)  # Lists the rows in the dataset as columns and gives row types
names(dataset)    # Gives column names

# Understanding your data

# Number of rows and columns
dim(dataset)
# Check column types
glimpse(dataset)
# Look for missing values
colSums(is.na(dataset))

# Select the Data

# Select specific columns
#dat_reduced <- dataset %>% select(1:4) #select columns 1 - 4

# Select by name
dataset_reduced <- dataset %>% select(deployment_id, class, order, family, genus, species, timestamp, number_of_objects) #select certain columns by name
dataset_reduced

#dat_names <- dataset %>% select(!Variable1) #select all columns apart from Variable1


#Filter Data

nrow(dataset_reduced) #how many rows does your dataset have?

summary(dataset_reduced) #will tell you the variables which have NAs


#dat_reduced%>%filter(!is.na(location))->data_reduced#create a separate !is.na for each variable. The ! negates the is.na
dataset_reduced%>%filter(!is.na(class))->dataset_reduced

nrow(dataset_reduced) #if there are nas, it should be smaller

#more advanced coding approach - use if_any to search across your vector of column names
#dataset%>%filter(!if_any(c(Variable1, Variable2, Variable3), is.na))->dataset_reduced


summary(dataset_reduced) #any nas remaining?

# Filter for one site
#dataset_reduced <- dataset_reduced %>% filter(Site == "SiteNAME") #filter for only sites that match "North Sea"

# filter away a problematic variable
#deployments%>%filter(longitude != 38)->deployments

# Converting time and dates in R

names(dataset_reduced) #identify the column with date and time information

# dataset_reduced %>% mutate(timestamp = dmy(timestamp)   # parse day-month-year into Date
# )-> dataset_reduced #Replace DATECOL with your Date column heading. Note that if your date is 01/12/2021 you use dmy which means day-month-year. If your date was in the format 2012-02-12 you would use ymd which means year-month-day. Check the lubridate cheat sheet for more detailed information on parsing time and date. 

# dataset_reduced %>% mutate(Date = ymd(paste(Year, Month, Day, sep = "-")))->dataset_reduced  # combine year column, month column, day colum using paste, and convert
str(dataset_reduced)
#camera trap dataset example

#full_data %>% mutate(DateTime = ymd_hms(TimeDateCol),DateTime = if_else(is.na(DateTime), ymd(timestamp), DateTime))->full_data

# Decision: Do you need the TIME information or just the DATE?
# If you need time: keep DateTime column and filter away NAs
# If you only need date: extract date (see below)

dataset_reduced%>%mutate(Date = as_date(timestamp))->dataset_reduced #For extracting the date from a mixture of date and time
dataset_reduced$Date <- as.Date(dataset_reduced$Date, format = "%Y/%m/%d")
dataset_reduced$Dates <- format(dataset_reduced$Date, "%m/%Y")
dataset_reduced$Year <- format(dataset_reduced$Date, "%Y")

# Filter for year after 2004
dataset_2004_2008 <- dataset_reduced %>% filter(Year >= 2004) #filter and keep only rows that contain data after the year 2004
dataset_2004_2008 <- dataset_2004_2008 %>% filter(Year <= 2008)

# Mutate

#dataset_reduced <- dataset_reduced %>% mutate(across(c(Column1, Column2, Column3), ~na_if(., -9))) #the across function indicates that you want to apply the operation across the three columns, and the ~na.if means make this value na. the ., means apply to the dataset I provided at the beginning of the piping chain. 

#dataset_reduced%>%drop_na()->dataset_reduced #drop_na() removes all the nas across the whole dataset.

# Grouping and Summarizing

dataset_2004_2008%>%group_by(class)%>%summarise(N = sum(number_of_objects), Mean = mean(number_of_objects), SD = sd(number_of_objects))->dataset_summary # Calculating the summary statistics for the grouping variable:class and the value:number_of_objects
dataset_2004_2008%>%group_by(Dates, class)%>%summarise(N = sum(number_of_objects)) -> dataset_summary #Grouping data by month
# dataset_reduced%>%group_by(Location, Year)%>%summarise(Rich=n_distinct(Species))->dataset_grouped
# length(site)

# Removing a column
dataset_2004_2008 <- dataset_2004_2008 %>% select(1:9)

# Moving between wide and long formats

dataset_2004_2008%>%pivot_wider(names_from = class, values_from = number_of_objects, values_fill = 0)->dataset_wide
str(dataset_2004_2008)
dataset_wide%>%pivot_longer(cols = -c(deployment_id, location, order, family, genus, species, timestamp), names_to = "Class of the animals", values_to = "Count of the animals" )->dataset_long
dataset_long

# Joining multiple datasets

data_images <- dataset_2004_2008

#import new data into new_data object
data_deployments<-read_csv("deployments.csv") #load in here your other file of interest, eg deployments or campaigns.

#select only the columns of interest
data_deployments%>%select(deployment_id, longitude, latitude, start_date, end_date) -> data_deployments#choose here the columns you want to keep, e.g. longitude, latitude and your identifier that will join the datasets

#filter out NAs or any rows you dont want to include
data_deployments%>%filter(longitude != 38)->data_deployments #remove data you do not want, for example in the camera trap data, replace column name with longitude and variable with 38, and you will see it removes all the deployments that do not have good spatial data

#join your datasets.

data_images%>%left_join(data_deployments, by= "deployment_id")->dataset_left_joined #keep everything from dataset_reduced, and only add the rows from data_deployments if they match

data_images%>%right_join(data_deployments, by= "deployment_id")->dataset_right_joined #keep everything from new_data, and only add the rows from data_images if they match

# Chaining the above commands

#new_data%>%
#  select(IdentifierColumn, AdditionalColumn1, AdditionalColumn2)%>%
#  drop_na()%>%
#  left_join(dataset_reduced)->full_data

#whats the difference if you run the below code?
#new_data%>%
# select(IdentifierColumn, AdditionalColumn1, AdditionalColumn2)%>%
# drop_na()%>%
#right_join(dataset_reduced)->full_data

#joining the commands for the camera trap dataset as an example
#new_data%>%select(deployment_id, longitude, latitude)%>%filter(longitude != 38)%>%left_join(dataset)->full_data 

write_csv(dataset_left_joined, "dataset_full.csv")
write_csv(dataset_summary, "dataset_summary.csv")

rm(dat_names) # Removing a dataset from the global environment
