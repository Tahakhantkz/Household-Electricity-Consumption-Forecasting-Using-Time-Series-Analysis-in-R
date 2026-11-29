# Household Electricity Consumption Forecasting Using Time Series Analysis in R

## About the Project

Electricity consumption changes over time, and understanding these patterns can help with energy planning, efficiency, and forecasting future demand. In this project, I explored household electricity consumption data using time series analysis techniques to identify trends, seasonal patterns, and develop forecasts for future consumption.

This project was completed as part of **STAT9005 – Time Series Analysis** for the MSc in Data Science and Analytics programme.

Using the Individual Household Electric Power Consumption dataset, I analysed monthly electricity consumption and compared classical forecasting methods with ARIMA and SARIMA models. The main objective was to identify a suitable model for forecasting electricity consumption over the next 12 months.

## Dataset

The project uses the **Individual Household Electric Power Consumption dataset** from the UCI Machine Learning Repository.

The dataset contains approximately 2 million measurements collected from a single household in Sceaux, France, between December 2006 and November 2010, recorded at one-minute intervals.

It includes several electrical measurements, such as:

- Global active power
- Global reactive power
- Voltage
- Current intensity
- Sub-metering measurements

For this analysis, the main variable of interest was `global_active_power`, which represents household active power consumption.

## Project Workflow

### 1. Data Cleaning and Preparation

The original dataset contained missing values represented by `?`. These were converted into missing values and handled using linear interpolation.

The data was also sorted by date and time, and the `global_active_power` variable was converted into numeric format.

### 2. Monthly Aggregation

The original minute-level measurements were aggregated into monthly average electricity consumption values.

This helped reduce short-term fluctuations and made it easier to explore longer-term trends and seasonal patterns. The resulting dataset was converted into a monthly time series with a frequency of 12.

### 3. Exploratory Data Analysis

I explored the data using descriptive statistics and visualizations, including:

- Time series plots
- Histograms
- Boxplots
- Summary statistics

This helped identify the overall consumption pattern, seasonal fluctuations, distribution of the data, and potential outliers.

### 4. Time Series Decomposition

The monthly time series was decomposed into trend, seasonal, and residual components using both additive and multiplicative decomposition.

The additive decomposition appeared more suitable for the data, as the seasonal variation was relatively consistent and the residuals showed more desirable characteristics.

### 5. Holt-Winters Forecasting

Holt-Winters exponential smoothing was used to model the data because it contains seasonal patterns.

Both additive and multiplicative seasonal models were fitted and compared using forecasting accuracy metrics, including:

- RMSE (Root Mean Squared Error)
- MAE (Mean Absolute Error)
- MAPE (Mean Absolute Percentage Error)

The additive Holt-Winters model performed slightly better than the multiplicative version based on RMSE.

### 6. Stationarity Analysis

Stationarity was investigated using the Augmented Dickey-Fuller (ADF) test and KPSS test.

ACF and PACF plots were also used to examine autocorrelation patterns and help guide the ARIMA/SARIMA model selection process.

Seasonal differencing was applied to address seasonal patterns in the series.

### 7. ARIMA and SARIMA Modelling

Several candidate ARIMA and SARIMA models were explored and compared with the model suggested by `auto.arima()`.

Model selection considered:

- AIC (Akaike Information Criterion)
- RMSE
- Residual analysis
- Ljung-Box test
- Forecasting performance

The selected SARIMA model was compared against alternative candidate models to identify a model with better forecasting performance.

### 8. Forecasting and Model Comparison

Forecasts were generated for the next 12 months using the selected ARIMA/SARIMA models and Holt-Winters approaches.

The models were also evaluated using training and testing data to compare how well their predictions matched actual observations.

## Results and Findings

The analysis revealed clear seasonal patterns in household electricity consumption, with consumption generally higher during winter months.

Key findings included:

- **Additive decomposition** was more appropriate than multiplicative decomposition for the observed seasonal pattern.
- **Holt-Winters additive** performed slightly better than Holt-Winters multiplicative in the classical forecasting comparison.
- Seasonal differencing helped address the recurring seasonal patterns in the series.
- Different ARIMA/SARIMA configurations were compared using AIC, RMSE, and residual diagnostics.
- The selected SARIMA model, particularly the candidate with seasonal MA structure, showed stronger test-set forecasting performance than the compared classical methods.

Overall, SARIMA provided the most promising forecasting performance in the final model comparison.

## Limitations and Future Improvements

The analysis used linear interpolation to handle missing values, which may introduce some bias into the data.

The modelling approach was also limited to classical time series methods and ARIMA/SARIMA models. Future work could explore machine learning-based forecasting approaches or other advanced time series methods to investigate whether forecasting accuracy could be improved.

## Tools and Packages

The analysis was conducted using **R and RStudio**.

Packages used:

- `dplyr` – data manipulation
- `lubridate` – date and time handling
- `zoo` – missing value interpolation
- `ggplot2` – data visualization
- `forecast` – time series modelling and forecasting
- `tseries` – stationarity testing
- `astsa` – time series analysis and correlograms
- `sarima` – ARIMA/SARIMA analysis

## Dataset Source

Individual Household Electric Power Consumption dataset – UCI Machine Learning Repository.

## Academic Context

**Module:** STAT9005 – Time Series Analysis  
**Programme:** MSc in Science in Data Science and Analytics  
**Institution:** Munster Technological University

**Author:** Taha Khan (R00260537)

