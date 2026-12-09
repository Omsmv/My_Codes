print("Hello World")
print(Hello World)
print("1410")

# Hi there! I am using R
print("a # is used to indicate when text is a comment and is ignored")

MyName<-"Om"
print(MyName)

# Numeric examples
num1 <- 42        # Integer
num2 <- 3.14159   # Decimal or real number
num3 <- "A"
# Check data type
is.numeric(num1)  # TRUE
is.numeric(num2)  # TRUE
is.numeric(num3)  # FALSE

# Create an integer
int_num1 <- 7L   # The 'L' forces it to be an integer
int_num2 <- 7.11L
int_num3 <- 7.11
# Check type
is.integer(int_num1)  # TRUE
is.integer(int_num2)  # FALSE
is.integer(int_num3)  # FALSE

# Character examples
name <- "Alice"
greeting <- 420
# Check type
is.character(name)       # TRUE
is.character(greeting)   # FALSE

#Logical examples
flag1 <- TRUE
flag2 <- FALSE
flag3 <- 420
# Check type
is.logical(flag1)
is.logical(flag2)
is.logical(flag3)

# Factor example
colour_scheme <- factor(c("red", "blue", "green", "red"))
# Check type
is.factor(colour_scheme)  # TRUE
as.character(colour_scheme)->colour_scheme #change it to a character
str(colour_scheme)
is.factor(colour_scheme)  # TRUE
colour_scheme<-as.factor(colour_scheme) # change back to a factor
# View the factor levels
levels(colour_scheme)     # "blue" "green" "red"

# Numeric vector
numeric_vec <- c(1, 2, 3, 4)

# Character vector
char_vec <- c("apple", "banana", "cherry")

# Logical vector
logical_vec <- c(TRUE, FALSE, TRUE)

str(numeric_vec) # check the structure of your object - a very useful check!

# Element-wise addition
v1 <- c(1, 2, 3)
v2 <- c(4, 5, 6)
v1 + v2   # Result: 5 7 9

# Create a data frame
df <- data.frame(
  Species = c("Plecotus", "Myotis", "Pipistrellus"),
  WingSpan = c(25, 30, 35),
  MothsEaten = c(90, 85, 88)
)

# View the data frame
print(df)

# Access specific columns
df$Species    # Access the 'Name' column. NB  you can use the "Tab" key to call up the different columns in the table 

str(df) # provides structure of the dataframe

summary(df) #provides a summary of each column depending on the datatype (for numeric data, gives min, max and quartiles)

nrow(df); ncol(df) #gives number of elements in each row/column

# Subsetting vectors
v <- c(10, 20, 30, 40)

# Access second element
v[2]    # 20

# Access multiple elements
v[c(1, 3)]   # 10, 30

#subsetting data frames
# Subsetting by row and column
df[1, ]    # First row
df[, "Species"]  # "Name" column

# Replace an element in the vector
v[2] <- 25
print(v)  # 10, 25, 30, 40

names(df)[1]<-"NewName" #can change column headers for example

# Add a new column to a data frame
df$Sex <- c("F", "M", "M")

# View the modified data frame
print(df)

x<-10
y<-32
x+y
x*y

x+sqrt(y)
x>y
x<y
x<=y
x==y #in R as = assigns, if you want to know whether two objects are equal you need to use == instead of =

names(df)[2]<-"Wing Span" # this will cause issues so avoid having whitespace
names(df)[2]<-"WingSpan"
