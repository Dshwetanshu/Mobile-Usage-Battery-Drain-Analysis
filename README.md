# Mobile Usage & Battery Drain Analysis

A statistical analysis project investigating the factors that influence smartphone battery drain using real-world mobile usage data.

## Project Overview

Mobile users often experience rapid battery drain without understanding the real factors behind it. While smartphones collect extensive usage data, the relationship between app usage, screen time, and battery consumption is not always clear. This project identifies the key drivers of daily battery drain using a comprehensive mobile usage dataset.

### Why It Matters

- **For Users**: Optimize device settings and habits to extend battery life
- **For Developers**: Improve app efficiency and reduce power consumption
- **For Manufacturers**: Design smarter battery management systems
- **For Everyone**: Reduce energy consumption and improve device longevity

---

## Dataset

**Source**: [Mobile Device Usage Dataset](https://www.kaggle.com/code/uchechukwuclement/mobile-device-usage/input) from Kaggle

| Attribute | Value |
|-----------|-------|
| Observations | 700 |
| Variables | 11 |
| Missing Values | None |

### Variables

| Variable | Type | Description |
|----------|------|-------------|
| Battery Drain (mAh/day) | Quantitative | **Response variable** – total daily battery usage |
| App Usage Time (min/day) | Quantitative | Daily time spent using apps |
| Screen On Time (hours/day) | Quantitative | Total daily screen usage duration |
| Number of Apps Installed | Quantitative | Count of apps on the device |
| Data Usage (MB/day) | Quantitative | Daily mobile data consumption |
| Age | Quantitative | User age in years |
| Gender | Categorical | Male / Female |
| Device Model | Categorical | Device type (5 models) |
| Operating System | Categorical | OS type (Android / iOS) |
| User Behavior Class | Categorical | User activity classification (1-5 scale) |

---

## Results

### Part 1: Exploratory Data Analysis

#### Scatterplot Matrix

<p align="center">
  <img src="plots/01_scatterplot_matrix.png" alt="Scatterplot Matrix" width="700">
</p>

The scatterplot matrix reveals strong positive linear relationships between most usage variables (Battery Drain, App Usage Time, Screen On Time, Number of Apps Installed, and Data Usage). Age shows no correlation with any other variable, appearing as random scatter patterns.

#### Correlation Matrix

<p align="center">
  <img src="plots/02_correlation_heatmap.png" alt="Correlation Heatmap" width="600">
</p>

| Variable | Battery Drain | App Usage | Screen Time | Apps Installed | Data Usage | Age |
|----------|---------------|-----------|-------------|----------------|------------|-----|
| Battery Drain | 1.000 | 0.956 | 0.949 | 0.962 | 0.932 | -0.003 |
| App Usage Time | 0.956 | 1.000 | 0.950 | 0.955 | 0.942 | 0.004 |
| Screen On Time | 0.949 | 0.950 | 1.000 | 0.947 | 0.941 | 0.017 |
| Apps Installed | 0.962 | 0.955 | 0.947 | 1.000 | 0.935 | 0.004 |
| Data Usage | 0.932 | 0.942 | 0.941 | 0.935 | 1.000 | 0.004 |
| Age | -0.003 | 0.004 | 0.017 | 0.004 | 0.004 | 1.000 |

**Key Findings:**
- All usage-related variables are highly correlated (r > 0.93)
- Battery Drain has the strongest correlation with Number of Apps Installed (r = 0.962) and App Usage Time (r = 0.956)
- Age has virtually no correlation with any variable (r ≈ 0)

---

### Part 2: Multiple Linear Regression (MLR)

**Research Question**: Can daily battery drain be predicted using app usage time and screen-on time?

#### Scatterplots

<p align="center">
  <img src="plots/03_battery_vs_app_usage.png" alt="Battery Drain vs App Usage Time" width="600">
</p>

<p align="center">
  <img src="plots/04_battery_vs_screen_time.png" alt="Battery Drain vs Screen-On Time" width="600">
</p>

Both scatterplots show strong positive linear relationships, supporting the use of linear regression.

#### Correlation Matrix (MLR Variables)

<p align="center">
  <img src="plots/05_mlr_correlation.png" alt="MLR Correlation" width="500">
</p>

| Variable | Battery Drain | App Usage | Screen Time |
|----------|---------------|-----------|-------------|
| Battery Drain | 1.000 | 0.956 | 0.949 |
| App Usage Time | 0.956 | 1.000 | 0.950 |
| Screen On Time | 0.949 | 0.950 | 1.000 |

#### Model Results

**Regression Equation:**
```
Battery Drain = 236.89 + 2.60 × App Usage Time + 110.50 × Screen On Time
```

| Coefficient | Estimate | Std. Error | t-value | p-value |
|-------------|----------|------------|---------|---------|
| (Intercept) | 236.89 | 16.39 | 14.45 | < 2e-16 *** |
| App Usage Time (min/day) | 2.60 | 0.15 | 17.65 | < 2e-16 *** |
| Screen On Time (hours/day) | 110.50 | 8.52 | 12.97 | < 2e-16 *** |

**Model Fit:**

| Metric | Value |
|--------|-------|
| R² | 0.9313 |
| Adjusted R² | 0.9311 |
| F-statistic | 4722 (df = 2, 697) |
| p-value | < 2.2e-16 |

**ANOVA Table:**

| Source | Df | Sum Sq | Mean Sq | F value | Pr(>F) |
|--------|----|---------| --------|---------|--------|
| App Usage Time | 1 | 428,997,845 | 428,997,845 | 9276.01 | < 2.2e-16 *** |
| Screen On Time | 1 | 7,785,358 | 7,785,358 | 168.34 | < 2.2e-16 *** |
| Residuals | 697 | 32,234,938 | 46,248 | | |

#### Diagnostic Plots

<p align="center">
  <img src="plots/06_mlr_diagnostics.png" alt="MLR Diagnostics" width="700">
</p>

- **Residuals vs Fitted**: Shows a roughly horizontal band around zero with some clustering due to discrete user behavior classes
- **Q-Q Plot**: Points follow the diagonal line closely, indicating approximately normal residuals
- **Scale-Location**: Relatively constant spread suggesting homoscedasticity
- **Residuals vs Leverage**: No points exceed Cook's distance threshold, indicating no highly influential outliers

#### Normality Test

**Shapiro-Wilk Test:**
- W = 0.9914
- p-value = 0.0004

The p-value < 0.05 suggests a slight deviation from normality, but with n = 700, the model is robust to this minor violation.

#### Interpretation

- **App Usage Time**: For every additional minute of daily app usage, battery drain increases by **2.60 mAh** (holding screen time constant)
- **Screen On Time**: For every additional hour of screen-on time, battery drain increases by **110.50 mAh** (holding app usage constant)
- The model explains **93.1%** of the variance in battery drain
- Both predictors are highly significant (p < 0.001)

---

### Part 3: One-Way ANOVA

**Research Question**: Does average battery drain differ across device models?

#### Boxplot by Device Model

<p align="center">
  <img src="plots/07_boxplot_device_model.png" alt="Battery Drain by Device Model" width="600">
</p>

The boxplot shows similar distributions across all five device models, with comparable medians, quartiles, and ranges.

#### Group Summary Statistics

| Device Model | n | Mean Battery Drain | SD |
|--------------|---|-------------------|-----|
| iPhone 12 | 146 | 1590.12 | 817 |
| Xiaomi Mi 11 | 146 | 1529.20 | 821 |
| OnePlus 9 | 133 | 1524.17 | 835 |
| Samsung Galaxy S21 | 133 | 1504.90 | 821 |
| Google Pixel 5 | 142 | 1476.00 | 809 |

#### ANOVA Results

| Source | Df | Sum Sq | Mean Sq | F value | Pr(>F) |
|--------|----|---------| --------|---------|--------|
| Device Model | 4 | 1,010,976 | 252,744 | 0.375 | 0.826 |
| Residuals | 695 | 468,007,165 | 673,392 | | |

**Result**: F(4, 695) = 0.375, p = 0.826

#### Tukey HSD Post-hoc Test

| Comparison | Difference | 95% CI Lower | 95% CI Upper | Adj. p-value |
|------------|-----------|--------------|--------------|--------------|
| iPhone 12 - Google Pixel 5 | 113.84 | -150.68 | 378.36 | 0.765 |
| OnePlus 9 - Google Pixel 5 | 48.17 | -222.65 | 318.99 | 0.989 |
| Samsung Galaxy S21 - Google Pixel 5 | 28.90 | -241.92 | 299.71 | 0.998 |
| Xiaomi Mi 11 - Google Pixel 5 | 53.20 | -211.32 | 317.72 | 0.982 |
| OnePlus 9 - iPhone 12 | -65.66 | -334.68 | 203.36 | 0.963 |
| Samsung Galaxy S21 - iPhone 12 | -84.94 | -353.96 | 184.08 | 0.910 |
| Xiaomi Mi 11 - iPhone 12 | -60.64 | -323.31 | 202.04 | 0.970 |
| Samsung Galaxy S21 - OnePlus 9 | -19.28 | -294.49 | 255.94 | 1.000 |
| Xiaomi Mi 11 - OnePlus 9 | 5.03 | -263.99 | 274.05 | 1.000 |
| Xiaomi Mi 11 - Samsung Galaxy S21 | 24.31 | -244.71 | 293.32 | 0.999 |

#### Compact Letter Display

All devices share the same letter group:
```
iPhone 12: a    OnePlus 9: a    Samsung Galaxy S21: a    Xiaomi Mi 11: a    Google Pixel 5: a
```

#### Effect Size

| Parameter | Eta² | 95% CI |
|-----------|------|--------|
| Device Model | 0.00216 | [0.00, 1.00] |

#### Interpretation

- **No significant difference** in battery drain across device models (p = 0.826)
- The effect size (η² = 0.002) is negligible
- All pairwise comparisons are non-significant (all adjusted p-values > 0.05)
- **Conclusion**: Device model does not significantly affect battery drain; user behavior is the dominant factor

---

### Part 4: Two-Way ANOVA

**Research Question**: How do user behavior class and gender interact in influencing daily battery drain?

#### Interaction Plot

<p align="center">
  <img src="plots/08_interaction_plot.png" alt="Interaction Plot" width="600">
</p>

The interaction plot shows nearly parallel lines for Male and Female across all User Behavior Classes, suggesting **no interaction effect**. Battery drain increases steadily from Class 1 (light users) to Class 5 (heavy users) for both genders.

#### Two-Way ANOVA Results

| Source | Df | Sum Sq | Mean Sq | F value | Pr(>F) |
|--------|----|---------| --------|---------|--------|
| Gender | 1 | 18,447 | 18,447 | 0.698 | 0.404 |
| User Behavior Class | 4 | 450,734,142 | 112,683,536 | 4262.25 | < 2e-16 *** |
| Gender × Behavior Class | 4 | 23,612 | 5,903 | 0.223 | 0.925 |
| Residuals | 690 | 18,241,940 | 26,438 | | |

**Key Findings:**
- **Gender**: F(1, 690) = 0.698, p = 0.404 (Not significant)
- **User Behavior Class**: F(4, 690) = 4262.25, p < 2e-16 (Highly significant ***)
- **Interaction**: F(4, 690) = 0.223, p = 0.925 (Not significant)

#### Tukey HSD Post-hoc Test (User Behavior Class)

| Comparison | Difference | p-value |
|------------|-----------|---------|
| 2 - 1 | 428.57 | < 0.001 *** |
| 3 - 1 | 1061.21 | < 0.001 *** |
| 4 - 1 | 1651.02 | < 0.001 *** |
| 5 - 1 | 2245.81 | < 0.001 *** |
| 3 - 2 | 632.64 | < 0.001 *** |
| 4 - 2 | 1222.45 | < 0.001 *** |
| 5 - 2 | 1817.24 | < 0.001 *** |
| 4 - 3 | 589.81 | < 0.001 *** |
| 5 - 3 | 1184.60 | < 0.001 *** |
| 5 - 4 | 594.79 | < 0.001 *** |

#### Compact Letter Display

```
Class 1: e    Class 2: a    Class 3: b    Class 4: c    Class 5: d
```

Each behavior class is significantly different from all others.

#### Diagnostic Plots

<p align="center">
  <img src="plots/09_twoway_diagnostics.png" alt="Two-Way ANOVA Diagnostics" width="700">
</p>

- **Residuals vs Fitted**: Shows distinct vertical bands corresponding to the 5 behavior classes
- **Q-Q Plot**: Some deviation at the tails from the diagonal line
- **Scale-Location**: Shows increasing spread at higher fitted values
- **Residuals vs Leverage**: No highly influential points

#### Assumption Tests

**Shapiro-Wilk Normality Test:**
- W = 0.9733
- p-value = 5.275e-10

**Levene's Test for Homogeneity of Variance:**
- F(9, 690) = 10.602
- p-value = 1.771e-15

Both tests indicate violations of assumptions. However, ANOVA is robust to these violations with large sample sizes (n = 700) and balanced groups.

#### Interpretation

- **User Behavior Class is the dominant factor** explaining battery drain differences (F = 4262.25, p < 0.001)
- **Gender has no significant effect** on battery drain (p = 0.404)
- **No interaction** between Gender and User Behavior Class (p = 0.925)
- Mean battery drain increases approximately 500-600 mAh/day between each consecutive behavior class
- The difference between Class 1 (lightest users) and Class 5 (heaviest users) is approximately **2246 mAh/day**

---

## Summary of Findings

| Analysis | Key Finding | Statistical Evidence |
|----------|-------------|---------------------|
| **MLR** | App usage and screen time strongly predict battery drain | R² = 0.931, both predictors p < 0.001 |
| **One-Way ANOVA** | Device model does NOT affect battery drain | F = 0.375, p = 0.826 |
| **Two-Way ANOVA** | User behavior class is the primary driver; gender has no effect | Behavior: F = 4262, p < 0.001; Gender: p = 0.404 |

### Practical Recommendations

1. **For Users**: Focus on reducing app usage time and screen-on time to conserve battery, regardless of device model
2. **For Developers**: Optimize apps for power efficiency, especially for heavy users (Class 4-5)
3. **For Manufacturers**: Battery drain is behavior-driven, not device-driven—focus on software optimization over hardware differences
4. **Key Insight**: A user's behavior class is far more predictive of battery drain than their device or demographic characteristics

---

## Project Structure

```
Final_project/
├── Final_Project.R           # Main R analysis script
├── Final_project.Rproj       # RStudio project file
├── user_behavior_dataset.csv # Raw dataset
├── plots/                    # Generated visualizations
│   ├── 01_scatterplot_matrix.png
│   ├── 02_correlation_heatmap.png
│   ├── 03_battery_vs_app_usage.png
│   ├── 04_battery_vs_screen_time.png
│   ├── 05_mlr_correlation.png
│   ├── 06_mlr_diagnostics.png
│   ├── 07_boxplot_device_model.png
│   ├── 08_interaction_plot.png
│   └── 09_twoway_diagnostics.png
└── README.md                 # This file
```

## Requirements

### R Packages

```r
install.packages(c(
  "tidyverse",
  "lattice",
  "corrplot",
  "ggplot2",
  "dplyr",
  "multcompView",
  "effectsize",
  "car"
))
```

## How to Run

1. Clone or download this repository
2. Open `Final_project.Rproj` in RStudio
3. Update the file path in line 14 of `Final_Project.R` to match your local directory:
   ```r
   battery <- read_csv("path/to/your/user_behavior_dataset.csv")
   ```
4. Run the entire script or execute sections sequentially

---

## Author

**Shwetanshu Deshmukh**  
Student ID: 002034124  
Course: INFO 6105 - Data Science Engineering Methods and Tools - Fall 2025

## License

This project is for educational purposes as part of the INFO 6105 Final Project.

## Acknowledgments

- Dataset provided by [Kaggle - Mobile Device Usage](https://www.kaggle.com/code/uchechukwuclement/mobile-device-usage/input)
- Course: INFO 6105 - Data Science Engineering Methods and Tools
