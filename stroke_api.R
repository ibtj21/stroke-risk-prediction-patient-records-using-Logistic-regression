library(plumber)

# Load the saved model once when the API starts
model_bundle <- readRDS("stroke_model.rds")
model <- model_bundle$model

#* @apiTitle Stroke Risk Prediction API

#* Predict the probability of stroke for a patient
#* @param age Age in years
#* @param hypertension 1 = yes, 0 = no
#* @param heart_disease 1 = yes, 0 = no
#* @param avg_glucose_level Average glucose level (mg/dL)
#* @param bmi Body mass index (kg/m2)
#* @param smoking_status formerly smoked, never smoked, smokes or Unknown
#* @post /predict
function(age, hypertension, heart_disease, avg_glucose_level, bmi, smoking_status) {
  
  # Prepare BMI in the same way as the training data
  bmi <- suppressWarnings(as.numeric(bmi))
  if (is.na(bmi)) bmi <- model_bundle$bmi_median
  bmi <- min(max(bmi, model_bundle$bmi_lower), model_bundle$bmi_upper)
  
  # Define input data frame
  new_data <- data.frame(
    age = as.numeric(age),
    hypertension = factor(hypertension, levels = c("0", "1")),
    heart_disease = factor(heart_disease, levels = c("0", "1")),
    glucose_log = log(as.numeric(avg_glucose_level)),
    bmi = bmi,
    smoking_status = smoking_status
  )
  
  prob <- unname(predict(model, new_data, type = "response")[1])
  
  list(stroke_probability = round(prob, 3),
       risk = ifelse(prob >= 0.5, "High risk", "Low risk"))
}