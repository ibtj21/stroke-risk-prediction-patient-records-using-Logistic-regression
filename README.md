# Stroke-Risk Prediction from Patient Health Records

Logistic regression on imbalanced patient records to identify factors associated with stroke and to screen for stroke risk, following the 10 stages of the Data Science Methodology and ending with a deployed REST API (R Plumber).

Sole-author project for **DSA 2050: Data Science Methodology**, USIU-Africa (November 2026).

📄 **Full report:** [`stroke_risk_report.pdf`](stroke_risk_report.pdf)

## Highlights

| Metric (test data) | Value |
|---|---|
| Sensitivity | **83.7%** (41 of 49 stroke patients identified) |
| Specificity | **74.2%** |
| AUC-ROC | **0.87** |

- Stroke cases were rare (249 of 5,110 patients, 4.9%), so a naive "no stroke" benchmark reached 95.2% accuracy while identifying **no** stroke patients. The model was therefore judged on sensitivity and AUC, not accuracy.
- Age was the strongest predictor; hypertension, heart disease, glucose, BMI and smoking status were also significantly associated with stroke.
- The trained model is served through a Plumber API that returns a stroke probability and a risk label for a new patient.

## Data

Healthcare stroke dataset (5,110 patients) from Kaggle: [healthcare-dataset-stroke-data.csv](https://www.kaggle.com/datasets/douperlim881/healthcare-dataset-stroke-data-csv). A copy is included so the analysis runs without a Kaggle account.

## Method

1. **Data preparation.** Types converted; missing BMI imputed with the training median; outliers checked with the IQR rule and BMI capped; glucose log-transformed. All fill and cap values were computed on the training data only, to avoid leakage.
2. **Train/test split.** Stratified 80/20 split with a fixed seed (123).
3. **Class imbalance.** Stroke cases were over-sampled in the training data only; the test data keep the true stroke rate.
4. **Model.** Logistic regression:
   `stroke ~ age + hypertension + heart_disease + log(glucose) + bmi + smoking_status`
5. **Assumption checks.** Multicollinearity (GVIF), linearity of the logit and influential points (Cook's distance).
6. **Cut-off choice.** Youden's index suggested 0.568; the default 0.5 was kept, since a higher cut-off would miss more stroke patients in a screening setting.
7. **Evaluation and benchmark.** Confusion matrix, sensitivity, specificity, AUC, and comparison with a naive "no stroke" baseline.
8. **Deployment.** The model and its preprocessing values (BMI median and capping limits) were saved together in `stroke_model.rds` and served with Plumber.

## Repository structure

```
├── README.md
├── stroke_risk_report.pdf              # full report
├── stroke_risk_analysis.Rmd            # all analysis code with explanations
├── stroke_api.R                        # Plumber API
├── stroke_model.rds                    # trained model + preprocessing values
├── healthcare-dataset-stroke-data.csv  # dataset (copy from Kaggle)
├── install_packages.R                  # R packages used
├── api_high_risk.jpeg, api_high_risk2.png   # API demonstration screenshots
└── report_source/                      # LaTeX source and figures of the report
```

## How to run

Requires R 4.x (RStudio recommended).

```r
# 1. Install packages (once)
source("install_packages.R")

# 2. Run the analysis: open stroke_risk_analysis.Rmd in RStudio and click Knit
#    (or run the chunks in order). The fixed seed makes results reproducible.

# 3. Start the API
library(plumber)
api <- plumb("stroke_api.R")
api$run(port = 8000)
```

Then open `http://127.0.0.1:8000/__docs__/`, choose **/predict**, click **Try it out**, enter patient details and click **Execute**.

Optional: to download the data directly from Kaggle instead of using the included CSV, save a Kaggle API token in `.Renviron` as `KAGGLE_API_TOKEN=<token>`. Never commit this file.

## Limitations

- The dataset is a historical snapshot from an unknown setting, so the model is a screening prototype, not a clinical tool; external validation on local patient data is needed.
- Over-sampling to 50% stroke cases inflates predicted probabilities relative to the true rate (about 5%). They are suitable for ranking and classifying patients, but should be recalibrated before being read as actual risk.
- About 30% of smoking-status values were unknown, and the BMI–stroke relationship was not linear.
