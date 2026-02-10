# -----------------------------
# PART 1:  Data Setup and Visual EDA (splom)
# -----------------------------

library(tidyverse)
library(lattice)
library(corrplot)
library(ggplot2)
library(dplyr)
library(multcompView)
library(effectsize)
library(car)

battery <- read_csv("/Users/shwetanshudeshmukh/Documents/Fall_2025/INFO 6105/Final project/Final project/user_behavior_dataset.csv")

eda_numeric <- battery %>%
  select(
    `Battery Drain (mAh/day)`,
    `App Usage Time (min/day)`,
    `Screen On Time (hours/day)`,
    `Number of Apps Installed`,
    `Data Usage (MB/day)`,
    Age
  )

# Create scatterplot matrix (no grouping)
splom(
  eda_numeric,
  main = "Scatterplot Matrix of Mobile Usage Variables"
)

# -----------------------------
# PART 2: Correlation Analysis
# -----------------------------

# Correlation matrix for numeric variables
cor_matrix <- cor(eda_numeric)

# Print numeric results
round(cor_matrix, 3)

# Correlation plot
corrplot(
  cor_matrix,
  method = "circle",
  type   = "upper",
  tl.cex = 1
)

# -----------------------------
# Part 3.1 — Scatterplots
# ----------------------------

# Battery Drain vs App Usage
ggplot(battery, aes(
  x = `App Usage Time (min/day)`,
  y = `Battery Drain (mAh/day)`
)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(
    title = "Battery Drain vs App Usage Time",
    x = "App Usage Time (min/day)",
    y = "Battery Drain (mAh/day)"
  )

# Battery Drain vs Screen-On Time
ggplot(battery, aes(
  x = `Screen On Time (hours/day)`,
  y = `Battery Drain (mAh/day)`
)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(
    title = "Battery Drain vs Screen-On Time",
    x = "Screen-On Time (hours/day)",
    y = "Battery Drain (mAh/day)"
  )

# -----------------------------
# Part 3.2 — Correlation Matrix
# -----------------------------
corr_data <- battery %>%
  select(
    `Battery Drain (mAh/day)`,
    `App Usage Time (min/day)`,
    `Screen On Time (hours/day)`
  )

cor_matrix <- cor(corr_data)

round(cor_matrix, 3)

corrplot(
  cor_matrix,
  method = "circle",
  type = "upper",
  tl.cex = 1
)

# -----------------------------
# Part 3.3 — Fit MLR model
# -----------------------------

mlr_model <- lm(`Battery Drain (mAh/day)` ~ `App Usage Time (min/day)` + `Screen On Time (hours/day)`,data = battery)
summary(mlr_model)

# -----------------------------
# Part 3.4 — F-test (overall model)
# -----------------------------

anova(mlr_model)

# -----------------------------
# Part 3.5 — R² values
# -----------------------------

summary(mlr_model)$r.squared
summary(mlr_model)$adj.r.squared

# -----------------------------
# Part 3.6 — Diagnostic Plots
# -----------------------------

par(mfrow = c(2,2))
plot(mlr_model)
par(mfrow = c(1,1))

# -----------------------------
# Part 3.7 — Normality Test
# -----------------------------

shapiro.test(residuals(mlr_model))


# ----------------------------------
# PART 4A — Boxplot by Device Model
# ----------------------------------

ggplot(battery, aes(x = `Device Model`,
                    y = `Battery Drain (mAh/day)`)) +
  geom_boxplot(fill = "lightblue") +
  labs(
    title = "Battery Drain by Device Model",
    x = "Device Model",
    y = "Battery Drain (mAh/day)"
  ) +
  theme(axis.text.x = element_text(angle = 30, hjust = 1))

# -----------------------------
# PART 4.2 — Group summary table
# -----------------------------
battery %>%
  group_by(`Device Model`) %>%
  summarise(
    n = n(),
    mean_battery_drain = round(mean(`Battery Drain (mAh/day)`), 2),
    sd = round(sd(`Battery Drain (mAh/day)`), 2)
  ) %>%
  arrange(desc(mean_battery_drain))

# -----------------------------
# PART 4.3 — One-Way ANOVA
# -----------------------------
battery$Device_Model <- as.factor(battery$`Device Model`)

anova_model <- aov(
  `Battery Drain (mAh/day)` ~ Device_Model,
  data = battery
)
summary(anova_model)

# -----------------------------
# PART 4.4 — Tukey HSD
# -----------------------------

tukey <- TukeyHSD(anova_model)
tukey

# -----------------------------
# PART 4.4.2 — Compact Letter Display
# -----------------------------

pvals <- tukey$Device_Model[, "p adj"]
names(pvals) <- rownames(tukey$Device_Model)

cld <- multcompLetters(pvals)

cld

eta_squared(anova_model)

# ----------------------------------
# PART 5.1 — Interaction Plot
# ----------------------------------

ggplot(
  battery,
  aes(
    x = `User Behavior Class`,
    y = `Battery Drain (mAh/day)`,
    color = Gender,
    group = Gender
  )
) +
  stat_summary(fun = mean, geom = "line") +
  stat_summary(fun = mean, geom = "point", size = 3) +
  labs(
    title = "Interaction Plot: User Behavior Class × Gender",
    x = "User Behavior Class",
    y = "Mean Battery Drain (mAh/day)"
  )

# ----------------------------------
# PART 5.2 — Two-Way ANOVA
# ----------------------------------

battery$Gender_F <- as.factor(battery$Gender)
battery$Behavior_Class_F <- as.factor(battery$`User Behavior Class`)

twoway_model <- aov(
  `Battery Drain (mAh/day)` ~ Gender_F * Behavior_Class_F,
  data = battery
)

summary(twoway_model)

# ----------------------------------
# PART 5.3 — Tukey Post-hoc
# ----------------------------------

tukey_tw <- TukeyHSD(twoway_model)
tukey_tw

pvals <- tukey_tw$Behavior_Class_F[, "p adj"]
names(pvals) <- rownames(tukey_tw$Behavior_Class_F)

multcompLetters(pvals)

par(mfrow = c(2,2))
plot(twoway_model)
par(mfrow = c(1,1))

shapiro.test(residuals(twoway_model))

leveneTest(
  `Battery Drain (mAh/day)` ~ Gender_F * Behavior_Class_F,
  data = battery
)

