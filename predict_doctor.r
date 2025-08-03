# Load libraries
library(tidyverse)
library(lubridate)
library(janitor)
library(randomForest)

# Load model
model <- readRDS("doctor_engagement_model.rds")

# Load new data
new_data <- read_csv("new_data.csv") %>%
  clean_names()

# Feature Engineering
new_data <- new_data %>%
  mutate(
    login_time = ymd_hms(login_time),
    logout_time = ymd_hms(logout_time),
    login_hour = hour(login_time),
    logout_hour = hour(logout_time),
    day_part = case_when(
      login_hour < 12 ~ "Morning",
      login_hour < 18 ~ "Afternoon",
      TRUE ~ "Evening"
    )
  )

# Load training data just to get factor levels
train_data <- read_csv("dummy_npi_data.xlsx - Dataset.csv") %>%
  clean_names() %>%
  mutate(
    login_time = ymd_hms(login_time),
    login_hour = hour(login_time),
    state = as.factor(state),
    region = as.factor(region),
    speciality = as.factor(speciality),
    day_part = case_when(
      login_hour < 12 ~ "Morning",
      login_hour < 18 ~ "Afternoon",
      TRUE ~ "Evening"
    )
  )

# Set factors with training levels
new_data <- new_data %>%
  mutate(
    state = factor(state, levels = levels(as.factor(train_data$state))),
    region = factor(region, levels = levels(as.factor(train_data$region))),
    speciality = factor(speciality, levels = levels(as.factor(train_data$speciality))),
    day_part = factor(day_part, levels = levels(as.factor(train_data$day_part)))
  )

# Select features for prediction (must match training data exactly)
model_input <- new_data %>%
  select(
    usage_time_mins,
    login_hour,
    logout_hour,
    state,
    region,
    speciality,
    day_part
  )

# Ensure column types match model expectations
str(model_input)  # Optional debug line

# Predict
predictions <- predict(model, newdata = model_input, type = "response")

# Save with predictions
new_data$predicted_engagement <- predictions
write_csv(new_data, "doctor_predictions.csv")
cat("✅ Predictions saved to doctor_predictions.csv\n")
