"""
Train and compare multiple ML algorithms on loan_dataset.csv,
select the highest-accuracy model, and save it in ml_model/.
"""

import json
from datetime import datetime, timezone
from pathlib import Path

import joblib
import numpy as np
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import (
    ExtraTreesClassifier,
    GradientBoostingClassifier,
    RandomForestClassifier,
)
from sklearn.impute import SimpleImputer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (
    accuracy_score,
    classification_report,
    confusion_matrix,
    f1_score,
    precision_score,
    recall_score,
    roc_auc_score,
)
from sklearn.model_selection import StratifiedKFold, cross_val_score, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler
from sklearn.tree import DecisionTreeClassifier

try:
    from xgboost import XGBClassifier
    HAS_XGBOOST = True
except ImportError:
    HAS_XGBOOST = False


NUMERIC_FEATURES = [
    "age",
    "dependents",
    "yearsOfExperience",
    "monthlySalary",
    "otherMonthlyIncome",
    "hasExistingLoans",
    "existingLoanCount",
    "existingMonthlyEmi",
    "creditScore",
    "creditUtilizationPercent",
    "missedPaymentsLastYear",
    "housingExpense",
    "livingExpense",
    "otherExpenses",
    "loanAmount",
    "tenureYears",
    "annualInterestRate",
    "totalMonthlyIncome",
    "totalMonthlyExpenses",
    "estimatedEmi",
    "dtiRatio",
    "expenseToIncomeRatio",
    "disposableIncome",
    "loanToAnnualIncomeRatio",
]

CATEGORICAL_FEATURES = [
    "maritalStatus",
    "education",
    "employmentType",
    "purpose",
]

TARGET_COLUMN = "isEligible"


def build_preprocessor() -> ColumnTransformer:
    numeric_pipeline = Pipeline(
        steps=[
            ("imputer", SimpleImputer(strategy="median")),
            ("scaler", StandardScaler()),
        ]
    )
    categorical_pipeline = Pipeline(
        steps=[
            ("imputer", SimpleImputer(strategy="most_frequent")),
            ("onehot", OneHotEncoder(handle_unknown="ignore")),
        ]
    )
    return ColumnTransformer(
        transformers=[
            ("num", numeric_pipeline, NUMERIC_FEATURES),
            ("cat", categorical_pipeline, CATEGORICAL_FEATURES),
        ]
    )


def get_candidate_models() -> dict:
    models = {
        "Logistic Regression": LogisticRegression(max_iter=2000, C=1.0, random_state=42),
        "Decision Tree": DecisionTreeClassifier(max_depth=8, min_samples_leaf=10, random_state=42),
        "Random Forest": RandomForestClassifier(
            n_estimators=250, max_depth=16, min_samples_leaf=4, random_state=42, n_jobs=-1
        ),
        "Extra Trees": ExtraTreesClassifier(
            n_estimators=250, max_depth=18, min_samples_leaf=3, random_state=42, n_jobs=-1
        ),
        "Gradient Boosting": GradientBoostingClassifier(
            n_estimators=200, learning_rate=0.06, max_depth=4, random_state=42
        ),
    }
    if HAS_XGBOOST:
        models["XGBoost"] = XGBClassifier(
            n_estimators=250,
            learning_rate=0.06,
            max_depth=4,
            subsample=0.85,
            colsample_bytree=0.85,
            eval_metric="logloss",
            random_state=42,
            n_jobs=-1,
        )
    return models


def train_and_select_best():
    base_dir = Path(__file__).parent
    dataset_path = base_dir / "loan_dataset.csv"
    if not dataset_path.exists():
        raise FileNotFoundError(
            f"Dataset not found at {dataset_path}. Run generate_dataset.py first."
        )

    df = pd.read_csv(dataset_path)
    X = df[NUMERIC_FEATURES + CATEGORICAL_FEATURES]
    y = df[TARGET_COLUMN].astype(int)

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )

    cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=42)
    results = []
    fitted_pipelines = {}

    print(f"Training on {len(X_train)} rows, testing on {len(X_test)} rows...\n")
    print(f"{'Model':<22} {'CV Acc':>9} {'Test Acc':>10} {'Precision':>10} {'Recall':>9} {'F1':>9} {'ROC-AUC':>9}")
    print("-" * 84)

    for name, estimator in get_candidate_models().items():
        pipeline = Pipeline(
            steps=[
                ("preprocessor", build_preprocessor()),
                ("classifier", estimator),
            ]
        )
        cv_scores = cross_val_score(pipeline, X_train, y_train, cv=cv, scoring="accuracy", n_jobs=-1)
        pipeline.fit(X_train, y_train)

        y_pred = pipeline.predict(X_test)
        y_proba = pipeline.predict_proba(X_test)[:, 1]

        metrics = {
            "model": name,
            "cvAccuracy": round(float(cv_scores.mean()), 4),
            "cvStd": round(float(cv_scores.std()), 4),
            "testAccuracy": round(float(accuracy_score(y_test, y_pred)), 4),
            "precision": round(float(precision_score(y_test, y_pred)), 4),
            "recall": round(float(recall_score(y_test, y_pred)), 4),
            "f1Score": round(float(f1_score(y_test, y_pred)), 4),
            "rocAuc": round(float(roc_auc_score(y_test, y_proba)), 4),
            "confusionMatrix": confusion_matrix(y_test, y_pred).tolist(),
        }
        results.append(metrics)
        fitted_pipelines[name] = (pipeline, y_pred)

        print(
            f"{name:<22} "
            f"{metrics['cvAccuracy']*100:>8.2f}% "
            f"{metrics['testAccuracy']*100:>9.2f}% "
            f"{metrics['precision']*100:>9.2f}% "
            f"{metrics['recall']*100:>8.2f}% "
            f"{metrics['f1Score']*100:>8.2f}% "
            f"{metrics['rocAuc']:>9.4f}"
        )

    # Sort by Test Accuracy, then CV Accuracy, then ROC-AUC
    results.sort(key=lambda m: (m["testAccuracy"], m["cvAccuracy"], m["rocAuc"]), reverse=True)
    best = results[0]
    best_name = best["model"]
    best_pipeline, best_pred = fitted_pipelines[best_name]

    print("\n" + "=" * 84)
    print(
        f"BEST MODEL: {best_name} | Test Accuracy: {best['testAccuracy']*100:.2f}% | "
        f"CV Accuracy: {best['cvAccuracy']*100:.2f}% | ROC-AUC: {best['rocAuc']:.4f}"
    )
    print("=" * 84)
    print("\nClassification Report (Best Model):")
    print(classification_report(y_test, best_pred, target_names=["Not Eligible", "Eligible"]))

    model_path = base_dir / "best_loan_model.joblib"
    metrics_path = base_dir / "model_metrics.json"
    summary_path = base_dir / "model_info.txt"

    joblib.dump(
        {
            "pipeline": best_pipeline,
            "modelName": best_name,
            "numericFeatures": NUMERIC_FEATURES,
            "categoricalFeatures": CATEGORICAL_FEATURES,
            "metrics": best,
        },
        model_path,
    )

    payload = {
        "trainedAt": datetime.now(timezone.utc).isoformat(),
        "datasetRows": int(len(df)),
        "trainRows": int(len(X_train)),
        "testRows": int(len(X_test)),
        "eligibleRate": round(float(y.mean()), 4),
        "bestModel": best_name,
        "bestMetrics": best,
        "allModels": results,
        "numericFeatures": NUMERIC_FEATURES,
        "categoricalFeatures": CATEGORICAL_FEATURES,
    }
    metrics_path.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    summary_lines = [
        "CrediLens AI - Best Loan Eligibility ML Model",
        f"Trained At: {payload['trainedAt']}",
        f"Dataset Rows: {payload['datasetRows']} (Eligible: {payload['eligibleRate']*100:.2f}%)",
        f"Best Model: {best_name}",
        f"Test Accuracy: {best['testAccuracy']*100:.2f}%",
        f"5-Fold CV Accuracy: {best['cvAccuracy']*100:.2f}% (+/- {best['cvStd']*100:.2f}%)",
        f"Precision: {best['precision']*100:.2f}%",
        f"Recall: {best['recall']*100:.2f}%",
        f"F1 Score: {best['f1Score']*100:.2f}%",
        f"ROC-AUC: {best['rocAuc']:.4f}",
        "",
        "Saved Artifact: ml_model/best_loan_model.joblib",
    ]
    summary_path.write_text("\n".join(summary_lines) + "\n", encoding="utf-8")

    print(f"Saved model bundle to: {model_path}")
    print(f"Saved metrics report to: {metrics_path}")
    print(f"Saved summary to: {summary_path}")


if __name__ == "__main__":
    train_and_select_best()
