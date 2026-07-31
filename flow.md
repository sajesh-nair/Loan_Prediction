# ML Project Blueprint (Two-Stage Architecture)

Blueprint for end-to-end tabular machine learning execution.

---

## Stage 1: Data Ingestion & Schema Definition
* **Load Raw Data:** Import raw dataset into standard data structures (`pandas.DataFrame`).
* **Audit Columns & Schema:** Explicitly categorize features:
  * **Numerical Features:** Continuous, discrete, or financial variables.
  * **Categorical Features:** Nominal or ordinal text labels.
  * **Target Label(s):** Primary classification target ($y_{\text{clf}}$) and regression target ($y_{\text{reg}}$).
* **Initial Data Quality Audit:**
  * Quantify missing values (`null` / `NaN` counts per column).
  * Compute baseline summary statistics (mean, median, standard deviation, skewness).
  * Assess target class balance to determine sampling strategy and metric selection.

---

## Stage 2: Train-Test Splitting (Before Preprocessing)
* **Feature/Target Separation:** Isolate predictors ($X$) from target vectors ($y$).
* **Prevent Data Leakage:** Perform train-test splitting **prior** to fitting scalers, imputers, or encoders.
* **Stratified Splitting:** Apply `stratify=y` on classification splits to preserve identical class ratios across train/test splits.

---

## Stage 3: Modular Preprocessing Construction
Construct an un-fitted `ColumnTransformer` binding isolated sub-pipelines for different data types:

* **Numerical Sub-Pipeline:**
  1. **Imputation:** Handle missing values using robust methods (`SimpleImputer(strategy='median')`).
  2. **Scaling:** Standardize feature distributions (`StandardScaler()`).
* **Categorical Sub-Pipeline:**
  1. **Imputation:** Fill missing entries with modal values (`SimpleImputer(strategy='most_frequent')`).
  2. **Encoding:** Convert categories into numerical vectors (`OneHotEncoder(handle_unknown='ignore')`).
* **Deferred Fitting:** Retain preprocessing transformers in an un-fitted state until executed inside unified pipeline calls.

---

## Stage 4: Stage-1 Classification Pipeline (Screening / Gating)
* **Pipeline Construction:** Combine `ColumnTransformer` and estimator (`RandomForestClassifier`) into an `sklearn.pipeline.Pipeline`.
* **Model Fitting:** Execute `.fit(X_train, y_train)` on the training partition.
* **Model Evaluation:** Evaluate predictions on test set using comprehensive metrics:
  * Precision, Recall, and $F_1$-Score
  * Confusion Matrix
  * Receiver Operating Characteristic Area Under Curve (ROC-AUC)

---

## Stage 5: Stage-2 Dataset Filtering & Regression Pipeline
* **Dataset Filtering:** Slice dataset to contain **only approved/qualified records** ($y_{\text{clf}} = 1$) for downstream estimation.
* **Pipeline Construction:** Bind preprocessor and regression estimator (`RandomForestRegressor`) into a second pipeline.
* **Hyperparameter Grid Setup:** Define search space (`param_grid`) targeting parameters like tree depth (`max_depth`), estimator count (`n_estimators`), or split criteria (`min_samples_split`).
* **Cross-Validation Execution:** Run $K$-Fold Cross-Validation (`GridSearchCV` or `RandomizedSearchCV`) optimizing for $R^2$ or Negated RMSE.
* **Test Set Evaluation:** Extract `best_estimator_` and evaluate test performance:
  * Root Mean Squared Error (RMSE)
  * Mean Absolute Error (MAE)
  * Coefficient of Determination ($R^2$)

---

## Stage 6: Feature Importance Analysis & Model Inspection
* **Extract Feature Names:** Retrieve post-transformation column names via `get_feature_names_out()`.
* **Extract Model Importances:** Pull feature weight importances/coefficients (`feature_importances_` / `coef_`).
* **Feature Mapping & Ranking:** Pair feature names with weight scores, sort descending, and isolate top signal drivers for Stage 1 and Stage 2 models.

---

## Stage 7: Production Inference Function Construction
Create an isolated inference function (e.g., `two_stage_predict(input_df, clf_model, reg_model)`):

1. **Stage 1 Execution:** Pass raw input DataFrame to Stage 1 Classifier.
2. **Conditional Decision Routing:**
   * **If Rejected ($0$):** Return structured rejection output immediately and halt execution.
   * **If Approved ($1$):** Route record to Stage 2 Regressor, execute prediction, and return approval status alongside numerical estimate.

---

## Stage 8: Serialization & Artifact Export
* **Pipeline Export:** Save both complete fitted pipelines (`stage_1_classifier_pipeline.pkl` and `stage_2_regression_pipeline.pkl`) using `joblib.dump()`.
* **Inference Verification:** Load saved artifacts in a fresh session and verify prediction consistency using a test dictionary or interactive user prompt.


STAYS CONSTANT (The Blueprint)          CHANGES (The Implementation)
┌────────────────────────────────┐       ┌────────────────────────────────┐
│ 1. Schema Definition           │       │ • Algorithm Selection          │
│ 2. Pre-split Separation        │       │   (RandomForest ➔ XGBoost,     │
│ 3. Preprocessing Pipelines     │  ➔    │    LogisticReg, LightGBM, etc.)│
│ 4. Stage-1 Classifier          │       │ • Preprocessing Details        │
│ 5. Stage-2 Regressor           │       │   (StandardScaler ➔ RobustScaler)│
│ 6. Inspection & Importances    │       │ • Hyperparameter Grids         │
│ 7. Production Predictor        │       │ • Specific Metrics             │
│ 8. Artifact Serialization      │       │   (LogLoss vs. ROC-AUC)        │
└────────────────────────────────┘       └────────────────────────────────┘