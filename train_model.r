# Load necessary libraries
library(tidyverse)
library(lubridate)
library(janitor)
library(randomForest)

# Load and clean data
npi_data <- read_csv("dummy_npi_data.xlsx - Dataset.csv") %>%
  clean_names()

# Feature Engineering
npi_data <- npi_data %>%
  mutate(
    login_time = ymd_hms(login_time),
    logout_time = ymd_hms(logout_time),
    login_hour = hour(login_time),
    logout_hour = hour(logout_time),
    day_part = case_when(
      login_hour < 12 ~ "Morning",
      login_hour < 18 ~ "Afternoon",
      TRUE ~ "Evening"
    ),
    high_engagement = ifelse(count_of_survey_attempts >= 6, 1, 0)
  )

# Convert categorical variables
npi_data <- npi_data %>%
  mutate(across(c(state, region, speciality, day_part), as.factor))

# Ensure high_engagement is a factor (classification problem)
npi_data$high_engagement <- as.factor(npi_data$high_engagement)

# Select relevant features for modeling
model_data <- npi_data %>%
  select(
    usage_time_mins,
    login_hour,
    logout_hour,
    state,
    region,
    speciality,
    day_part,
    high_engagement
  ) %>%
  drop_na()

# Train-test split
set.seed(123)
split <- sample(c(TRUE, FALSE), nrow(model_data), replace = TRUE, prob = c(0.8, 0.2))
train <- model_data[split, ]
test <- model_data[!split, ]

# Train model (classification)
model <- randomForest(
  high_engagement ~ .,
  data = train,
  ntree = 100,
  importance = TRUE
)

# Save model
saveRDS(model, "doctor_engagement_model.rds")
