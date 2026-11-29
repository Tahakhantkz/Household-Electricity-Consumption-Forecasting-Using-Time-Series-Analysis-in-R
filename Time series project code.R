
# install.packages("sarima")
# install.packages("astsa")
# install.packages("ggplot2")
# install.packages("forecast")
# install.packages("tseries")

library(dplyr)
library(forecast)    
library(ggplot2)    
library(tseries)
library(astsa)
library(sarima)
library(lubridate)
library(zoo)

rm(list=ls())
setwd("C:\\Users\\PAKTECH.PK\\Desktop\\Time Series Project")
getwd()

dir()

dataset <- read.table("household_power_consumption dataset.txt",header = TRUE,sep = ";",na.strings = "?", stringsAsFactors = FALSE)


# Data preparation

dataset$datetime <- dmy(dataset$Date) + hms(dataset$Time)
View(dataset)


dataset$global_active_power <- as.numeric(dataset$Global_active_power)

# Ordering data by datetime
dataset <- dataset %>% arrange(datetime)

View(dataset)

na_before <- sum(is.na(dataset$global_active_power))
cat("NAs before interpolation:", na_before)


# Linear interpolation of missing values
dataset$global_active_power <- na.approx(
  dataset$global_active_power,
  na.rm = FALSE
)

na_after <- sum(is.na(dataset$global_active_power))
cat("NAs after interpolation:", na_after)

# Create monthly average series
print(floor_date(dataset$datetime, "month")) #doing this for aggregation

monthly_data <- dataset %>%
  mutate(month = floor_date(datetime, "month")) %>%  
  group_by(month) %>%
  summarise(global_active_power_monthly = mean(global_active_power, na.rm = TRUE))
View(monthly_data)

View(dataset)

#Creating time series 
?ts()
data_ts <- ts(
  monthly_data$global_active_power_monthly,
  start = c(2006, 12),
  frequency = 12
)


print(data_ts)
class(data_ts)
frequency(data_ts)



summary(data_ts)
sd(data_ts)



autoplot(data_ts) +
  ggtitle("Monthly Average Global Active Power") +
  xlab("Time") +
  ylab("Global Active Power (kW)") +
  theme_minimal()


ggplot(monthly_data, aes(x = global_active_power_monthly)) +
  geom_histogram(fill = "lightblue", color = "black", bins = 20) +
  ggtitle("Distribution of Monthly Global Active Power") +
  xlab("Global Active Power (kW)") +
  ylab("Frequency") +
  theme_minimal()



ggplot(monthly_data, aes(y = global_active_power_monthly)) +
  geom_boxplot(fill = "lightgreen") +
  ggtitle("Boxplot of Monthly Global Active Power") +
  ylab("Global Active Power (kW)") +
  theme_minimal()





# Additive decomposition
autoplot(decompose(data_ts, type = "additive"))

# Multiplicative decomposition
autoplot(decompose(data_ts, type = "multiplicative"))


# autoplot(stl(data_ts, s.window = "periodic"))
decomp_add <- decompose(data_ts, type = "additive")

# Extract residuals
res_add <- decomp_add$random

# Mean and SD
mean_add <- mean(res_add, na.rm = TRUE)
sd_add   <- sd(res_add, na.rm = TRUE)

mean_add
sd_add   # should be approx N(0, sigma^2)

# Standardised residuals
std_add <- (res_add - mean_add) / sd_add
summary(std_add)
sd(std_add, na.rm = TRUE)

# PLOTS – ADDITIVE RESIDUALS

dev.off()
par(mfrow = c(2,2))

# Histogram
hist(std_add,
     xlim = c(-4,4),
     freq = FALSE,
     main = "Additive Residuals: Histogram",
     xlab = "Standardised Residuals")
curve(dnorm(x, 0, 1), add = TRUE, col = 2, lwd = 2)

# Boxplot
boxplot(std_add,
        main = "Additive Residuals: Boxplot")

# Q-Q Plot
qqnorm(std_add,
       pch = 16,
       ylim = c(-5,5),
       main = "Additive Residuals: Q-Q Plot")

qqline(std_add, col = 2, lwd = 2)
abline(v = c(-1.96, 1.96), col = 8, lty = 2)

# Residuals over time
plot(std_add,
     type = "p",
     pch = 16,
     main = "Additive Residuals Over Time",
     ylim = c(-5,5))
abline(h = c(-3, -1.96, 0, 1.96, 3),
       col = c(3, 4, 2, 4, 3),
       lwd = 2,
       lty = c(2,2,1,2,2))

# MULTIPLICATIVE DECOMPOSITION

decomp_mult <- decompose(data_ts, type = "multiplicative")

# Extract residuals
res_mult <- decomp_mult$random

# Mean and SD
mean_mult <- mean(res_mult, na.rm = TRUE)

sd_mult   <- sd(res_mult, na.rm = TRUE)

mean_mult
sd_mult

# Standardised residuals
std_mult <- (res_mult - mean_mult) / sd_mult
summary(std_mult)
sd(std_mult, na.rm = TRUE)

# PLOTTING – MULTIPLICATIVE RESIDUALS


par(mfrow = c(2,2))

# Histogram
hist(std_mult,
     xlim = c(-4,4),
     freq = FALSE,
     main = "Multiplicative Residuals: Histogram",
     xlab = "Standardised Residuals")
curve(dnorm(x, 0, 1), add = TRUE, col = 2, lwd = 2)

# Boxplot
boxplot(std_mult,
        main = "Multiplicative Residuals: Boxplot")

# Q-Q Plot
qqnorm(std_mult,
       pch = 16,
       ylim = c(-5,5),
       main = "Multiplicative Residuals: Q-Q Plot")
qqline(std_mult, col = 2, lwd = 2)
abline(v = c(-1.96, 1.96), col = 8, lty = 2)

# Residuals over time
plot(std_mult,
     type = "p",
     pch = 16,
     main = "Multiplicative Residuals Over Time",
     ylim = c(-5,5))
abline(h = c(-3, -1.96, 0, 1.96, 3),
       col = c(3, 4, 2, 4, 3),
       lwd = 2,
       lty = c(2,2,1,2,2))

ets_add <- ets(data_ts, model="AAA")   

checkresiduals(ets_add )

ets_mul <- ets(data_ts, model="MAM")    
checkresiduals(ets_mul)
autoplot(ets_mul)

hw_add<- hw(data_ts,seasonal = "additive",h = 12)
checkresiduals(hw_add)

autoplot(hw_add) +
  ggtitle("Holt–Winters Additive Model") +
  xlab("Year") +
  ylab("Global Active Power (kW)")



hw_mult <- hw(data_ts,seasonal = "multiplicative",h = 12)
checkresiduals(hw_mult)
autoplot(hw_mult) +
  ggtitle("Holt–Winters Multiplicative Model") +
  xlab("Year") +
  ylab("Global Active Power (kW)")


accuracy(hw_add)
accuracy(hw_mult)
print(hw_add)
autoplot(data_ts, series = "Observed") +
  autolayer(hw_add$fitted, series = "HW Additive") +
  autolayer(hw_mult$fitted, series = "HW Multiplicative") +
  ggtitle("Holt-Winters Model Fits") +
  xlab("Year") +
  ylab("Global Active Power (kW)") +
  theme_minimal()




dev.off()

var(log(data_ts))
# autoplot(data_ts)
# autoplot(diff(data_ts))
# autoplot(diff(log(data_ts)))
# autoplot(diff(diff(data_ts)),12)
# data_ts_transform= log(data_ts)
autoplot(data_ts)
acf2(data_ts)
autoplot(diff(data_ts,12))
acf2(data_ts, main="ACF of original series")

transformed_data=diff(data_ts,12)
autoplot(transformed_data)
acf2(transformed_data, main="ACF of transformed series")

adf.test(data_ts, alternative = "stationary")
kpss.test(data_ts)
dev.off()
acf(data_ts)
pacf(data_ts)


adf.test(transformed_data, alternative = "stationary")
kpss.test(transformed_data)
acf2(transformed_data)



#Best ARIMA-SARIMA
# MODEL COMPARISON



model_1 <- Arima(data_ts, order = c(0,0,0), seasonal = c(0,1,0)) #mymodel
model_2 <- Arima(data_ts, order = c(0,1,1), seasonal = c(0,1,0))
model_3 <- Arima(data_ts, order = c(0,1,1), seasonal = c(1,1,0))
model_4 <- Arima(data_ts, order = c(0,0,0), seasonal = c(0,1,1))
auto_model <- auto.arima(data_ts)

# Create comparison table
model_comparison <- data.frame(
  Model = c("SARIMA(0,0,0)(0,1,0)[12] (MY Model)",
            "SARIMA(0,1,1)(0,1,0)[12]",
            "SARIMA(0,1,1)(1,1,0)[12]",
            "SARIMA(0,0,0)(0,1,1)[12]",
            "auto.arima"),
AIC = c(AIC(model_1),
          AIC(model_2),
          AIC(model_3),
          AIC(model_4),
          AIC(auto_model)),
BIC= c(BIC(model_1),
       BIC(model_2),
       BIC(model_3),
       BIC(model_4),
       BIC(auto_model)),
  RMSE = c(accuracy(model_1)[1,"RMSE"],
           accuracy(model_2)[1,"RMSE"],
           accuracy(model_3)[1,"RMSE"],
           accuracy(model_4)[1,"RMSE"],
           accuracy(auto_model)[1,"RMSE"])
)

# Print comparison
print(model_comparison)


# Candidate models
models <- list(
  "SARIMA(0,0,0)(0,1,0)[12] (MY Model)" = model_1,
  "SARIMA(0,1,1)(0,1,0)[12]" = model_2,
  "SARIMA(0,1,1)(1,1,0)[12]" = model_3,
  "SARIMA(0,0,0)(0,1,1)[12]" = model_4,
  "auto.arima" = auto_model
)

# tHIS IS OUR Function to calculate Ljung-Box p-value
ljung_p <- function(model) {
  lb <- Box.test(residuals(model), type = "Ljung-Box", lag = 12)
  return(lb$p.value)
}

# Creating  table of Ljung-Box p-values
ljung_table <- data.frame(
  Model = names(models),
  Ljung_Box_p = sapply(models, ljung_p)
)





print(ljung_table)

print(model_1)
checkresiduals(model_1)
checkresiduals(model_2)
checkresiduals(model_3)
checkresiduals(model_4)
checkresiduals(auto_model)


#Forecasting



# Forecasting next 12 months using Holt-Winters additive model
fc_hw_add <- forecast(hw_add, h = 12)
# Forecasting next 12 months using Holt-Winters multiplicative model
fc_hw_mult <- forecast(hw_mult, h = 12)

# Plotting HW additive forecast
autoplot(fc_hw_add) +
  ggtitle("12-Months Forecast – Holt Winters (Additive)") +
  xlab("Year") + ylab("Global Active Power Monthly(kW)")

# Plotting HW multiplicative forecast
autoplot(fc_hw_mult) +
  ggtitle("12-Months Forecast – Holt Winters (Multiplicative)") +
  xlab("Year") + ylab("Global Active Power Monthly (kW)")



# CLASSICAL vs ARIMA COMPARISON

# Classical models
hw_add  <- hw(data_ts, seasonal = "additive", h = 12)
hw_mult <- hw(data_ts, seasonal = "multiplicative", h = 12)

# ARIMA models
arima_manual <- model_4        # chosen SARIMA model
arima_auto   <- auto_model

# This is our Accuracy comparison table
accuracy_comparison <- data.frame(
  Model = c("HW Additive", "HW Multiplicative", 
            "Selected SARIMA", "auto.arima"),
  RMSE = c(
    accuracy(hw_add)[,"RMSE"],
    accuracy(hw_mult)[,"RMSE"],
    accuracy(arima_manual)[,"RMSE"],
    accuracy(arima_auto)[,"RMSE"]
  ),
  MAE = c(
    accuracy(hw_add)[,"MAE"],
    accuracy(hw_mult)[,"MAE"],
    accuracy(arima_manual)[,"MAE"],
    accuracy(arima_auto)[,"MAE"]
  ),
  MAPE = c(
    accuracy(hw_add)[,"MAPE"],
    accuracy(hw_mult)[,"MAPE"],
    accuracy(arima_manual)[,"MAPE"],
    accuracy(arima_auto)[,"MAPE"]
  )
)

print(accuracy_comparison)


# CREATING 12-MONTH FORECASTS – ARIMA MODELS
# Forecasting next 12 months using best SARIMA model doing this because
#my choosen model and auto arima is same.Therefore i am choosing best model
fc_model <- forecast(model_4, h = 12)
# Forecasting next 12 months using auto.arima recommended model.
#This is also my selected model that i choose based on transformed correlogram.
fc_auto  <- forecast(auto_model, h = 12)

# Plotting selected SARIMA forecast
autoplot(fc_model) +
  ggtitle("12-Month Forecast – Best SARIMA Model #04")


# Plotting auto.arima forecast
autoplot(fc_auto) +
  ggtitle("12-Month Forecast – auto.arima/ my model")


# CHECKING PREDICTION POWER – TRAIN/TEST SPLIT

# Creating training set (up to Nov 2009)
train_ts <- window(data_ts, end = c(2009, 11))

# Creating testing set (from Dec 2009)
test_ts  <- window(data_ts, start = c(2009, 12))

# Forecasting using Classical Holt–Winters models
hw_add_train  <- hw(train_ts, seasonal = "additive", h = length(test_ts))
hw_mult_train <- hw(train_ts, seasonal = "multiplicative", h = length(test_ts))

# Forecasting using ARIMA models
arima_train <- auto.arima(train_ts)
arima_fc    <- forecast(arima_train, h = length(test_ts))

# Forecasting using selected SARIMA model (Model 4)
model4_train     <- Arima(train_ts, order = c(0,0,0), seasonal = c(0,1,1))
fc_model4_train  <- forecast(model4_train, h = length(test_ts))

# ACCURACY COMPARISON (TEST SET)

# TRAINING ACCURACY TABLE

train_accuracy <- data.frame(
  Model = c("HW Additive",
            "HW Multiplicative",
            "Selected SARIMA (0,0,0)(0,1,1)[12]",
            "auto.arima"),
  
  RMSE = c(
    accuracy(hw_add_train)[1,"RMSE"],
    accuracy(hw_mult_train)[1,"RMSE"],
    accuracy(fc_model4_train)[1,"RMSE"],
    accuracy(arima_fc)[1,"RMSE"]
  ),
  
  MAE = c(
    accuracy(hw_add_train)[1,"MAE"],
    accuracy(hw_mult_train)[1,"MAE"],
    accuracy(fc_model4_train)[1,"MAE"],
    accuracy(arima_fc)[1,"MAE"]
  ),
  
  MAPE = c(
    accuracy(hw_add_train)[1,"MAPE"],
    accuracy(hw_mult_train)[1,"MAPE"],
    accuracy(fc_model4_train)[1,"MAPE"],
    accuracy(arima_fc)[1,"MAPE"]
  )
)

print(train_accuracy)

# TESTING ACCURACY TABLE


test_accuracy <- data.frame(
  Model = c("HW Additive",
            "HW Multiplicative",
            "Selected SARIMA (0,0,0)(0,1,1)[12]",
            "auto.arima"),
  
  RMSE = c(
    accuracy(hw_add_train, test_ts)[2,"RMSE"],
    accuracy(hw_mult_train, test_ts)[2,"RMSE"],
    accuracy(fc_model4_train, test_ts)[2,"RMSE"],
    accuracy(arima_fc, test_ts)[2,"RMSE"]
  ),
  
  MAE = c(
    accuracy(hw_add_train, test_ts)[2,"MAE"],
    accuracy(hw_mult_train, test_ts)[2,"MAE"],
    accuracy(fc_model4_train, test_ts)[2,"MAE"],
    accuracy(arima_fc, test_ts)[2,"MAE"]
  ),
  
  MAPE = c(
    accuracy(hw_add_train, test_ts)[2,"MAPE"],
    accuracy(hw_mult_train, test_ts)[2,"MAPE"],
    accuracy(fc_model4_train, test_ts)[2,"MAPE"],
    accuracy(arima_fc, test_ts)[2,"MAPE"]
  )
)

print(test_accuracy)

# COMPARING ALL MODELS VISUALLY

# Plotting observed test set against HW and ARIMA forecasts
autoplot(test_ts, series="Observed") +
  autolayer(hw_add_train$mean, series="HW Additive") +
  autolayer(hw_mult_train$mean, series="HW Multiplicative") +
  autolayer(arima_fc$mean, series="ARIMA") +
  ggtitle("Forecast Comparison on Test Set") +
  xlab("Year") + ylab("Global Active Power (kW)") +
  theme_minimal()

