"""
Inference script called by the Node.js backend to run predictions
using the saved ML model in ml_model/best_loan_model.joblib.

Reads JSON from stdin:
  { "financialProfile": {...}, "loanRequirement": {...} }
Writes JSON to stdout matching LoanPrediction schema.
"""

import json
import sys
from pathlib import Path

import joblib
import pandas as pd


MODEL_PATH = Path(__file__).parent / "best_loan_model.joblib"


def calculate_emi_metrics(principal: float, annual_interest_rate: float, tenure_years: float) -> dict:
    p = float(principal or 0)
    r = float(annual_interest_rate or 0)
    y = float(tenure_years or 1)
    if p <= 0:
        raise ValueError("Principal amount must be greater than 0")
    if r < 0:
        raise ValueError("Annual interest rate must be 0 or greater")
    if y <= 0:
        raise ValueError("Loan tenure (years) must be greater than 0")

    tenure_months = max(1, int(round(y * 12)))
    monthly_rate = r / 12.0 / 100.0
    if monthly_rate == 0:
        monthly_emi = p / tenure_months
    else:
        factor = (1.0 + monthly_rate) ** tenure_months
        monthly_emi = (p * monthly_rate * factor) / (factor - 1.0)

    total_payment = monthly_emi * tenure_months
    total_interest = total_payment - p
    return {
        "monthlyEmi": round(monthly_emi, 2),
        "totalInterest": round(total_interest, 2),
        "totalPayment": round(total_payment, 2),
    }


def build_feature_row(fp: dict, lr: dict) -> tuple[pd.DataFrame, dict]:
    loan_amount = float(lr.get("loanAmount") or 0)
    tenure_years = float(lr.get("tenureYears") or 1)
    annual_interest_rate = float(lr.get("annualInterestRate") or 0)
    purpose = (lr.get("purpose") or "Personal Loan").strip() or "Personal Loan"

    emi_data = calculate_emi_metrics(loan_amount, annual_interest_rate, tenure_years)

    monthly_salary = float(fp.get("monthlySalary") or 0)
    other_monthly_income = float(fp.get("otherMonthlyIncome") or 0)
    total_monthly_income = monthly_salary + other_monthly_income
    safe_income = total_monthly_income if total_monthly_income > 0 else 1.0

    has_existing = bool(fp.get("hasExistingLoans", False))
    existing_loan_count = int(fp.get("existingLoanCount") or 0) if has_existing else 0
    existing_monthly_emi = float(fp.get("existingMonthlyEmi") or 0) if has_existing else 0.0

    housing_expense = float(fp.get("housingExpense") or 0)
    living_expense = float(fp.get("livingExpense") or 0)
    other_expenses = float(fp.get("otherExpenses") or 0)
    total_monthly_expenses = housing_expense + living_expense + other_expenses

    combined_emi = existing_monthly_emi + emi_data["monthlyEmi"]
    dti_ratio = round((combined_emi / safe_income) * 100.0, 2)
    expense_to_income_ratio = round((total_monthly_expenses / safe_income) * 100.0, 2)
    disposable_income = round(total_monthly_income - total_monthly_expenses - combined_emi, 2)
    loan_to_annual_income_ratio = round(loan_amount / max(total_monthly_income * 12.0, 1.0), 3)

    credit_score = int(fp.get("creditScore") or 650)
    credit_util = float(fp.get("creditUtilizationPercent") or 0)
    experience = float(fp.get("yearsOfExperience") or 0)
    missed_payments = int(fp.get("missedPaymentsLastYear") or 0)

    row = {
        "age": float(fp.get("age") or 30),
        "maritalStatus": fp.get("maritalStatus") or "Single",
        "dependents": int(fp.get("dependents") or 0),
        "education": fp.get("education") or "Graduate",
        "employmentType": fp.get("employmentType") or "Salaried",
        "yearsOfExperience": experience,
        "monthlySalary": monthly_salary,
        "otherMonthlyIncome": other_monthly_income,
        "hasExistingLoans": int(has_existing),
        "existingLoanCount": existing_loan_count,
        "existingMonthlyEmi": existing_monthly_emi,
        "creditScore": credit_score,
        "creditUtilizationPercent": credit_util,
        "missedPaymentsLastYear": missed_payments,
        "housingExpense": housing_expense,
        "livingExpense": living_expense,
        "otherExpenses": other_expenses,
        "loanAmount": loan_amount,
        "tenureYears": tenure_years,
        "annualInterestRate": annual_interest_rate,
        "purpose": purpose,
        "totalMonthlyIncome": total_monthly_income,
        "totalMonthlyExpenses": total_monthly_expenses,
        "estimatedEmi": emi_data["monthlyEmi"],
        "dtiRatio": dti_ratio,
        "expenseToIncomeRatio": expense_to_income_ratio,
        "disposableIncome": disposable_income,
        "loanToAnnualIncomeRatio": loan_to_annual_income_ratio,
    }

    context = {
        "loanAmount": loan_amount,
        "tenureYears": tenure_years,
        "interestRate": annual_interest_rate,
        "purpose": purpose,
        "estimatedEmi": emi_data["monthlyEmi"],
        "totalInterest": emi_data["totalInterest"],
        "totalPayment": emi_data["totalPayment"],
        "dtiRatio": dti_ratio,
        "creditScore": credit_score,
        "creditUtilization": credit_util,
        "experience": experience,
        "missedPayments": missed_payments,
        "disposableIncome": disposable_income,
        "employmentType": row["employmentType"],
        "employerName": fp.get("employerName") or "Current Employer",
    }
    return pd.DataFrame([row]), context


def build_factors_and_suggestions(ctx: dict, model_name: str, accuracy: float) -> tuple[list, list]:
    cs = ctx["creditScore"]
    dti = ctx["dtiRatio"]
    exp = ctx["experience"]
    util = ctx["creditUtilization"]
    missed = ctx["missedPayments"]

    factors = [
        {
            "title": f"Credit Score ({cs})",
            "impact": "Positive impact" if cs >= 720 else "Needs improvement",
            "description": (
                "Strong repayment history boosts lender confidence."
                if cs >= 720
                else "Improving credit score above 720 significantly raises approval odds."
            ),
            "isPositive": cs >= 720,
        },
        {
            "title": f"Debt-to-Income Ratio ({dti}%)",
            "impact": "Within safe zone" if dti <= 40 else "High EMI burden",
            "description": (
                "Combined EMI burden stays safely within the 40% threshold."
                if dti <= 40
                else "Total EMIs consume a high share of monthly income."
            ),
            "isPositive": dti <= 40,
        },
        {
            "title": f"Employment Stability ({exp:g} yrs)",
            "impact": "Stable profile" if exp >= 2 else "Limited tenure",
            "description": f"{ctx['employmentType']} profile with {ctx['employerName']}.",
            "isPositive": exp >= 2,
        },
        {
            "title": f"Credit Utilization ({util:g}%)",
            "impact": "Healthy usage" if util <= 30 else "Elevated usage",
            "description": (
                "Healthy credit card utilization below 30%."
                if util <= 30
                else "High credit card utilization lowers eligibility score."
            ),
            "isPositive": util <= 30,
        },
    ]

    if missed > 0:
        factors.append(
            {
                "title": f"Missed Payments ({missed} last year)",
                "impact": "Negative impact",
                "description": "Recent missed payments reduce ML-predicted approval probability.",
                "isPositive": False,
            }
        )

    factors.append(
        {
            "title": f"ML Model ({model_name})",
            "impact": f"{accuracy * 100:.1f}% accuracy",
            "description": f"Scored by trained {model_name} classifier on financial and repayment features.",
            "isPositive": True,
        }
    )

    suggestions = []
    if dti > 40:
        suggestions.append(
            "Extend loan tenure by 1–2 years or reduce requested amount to bring DTI below 40%."
        )
    if cs < 750:
        suggestions.append(
            "Maintain 100% on-time bill payments for 6 months to push your CIBIL score past 750."
        )
    if util > 30:
        suggestions.append(
            "Pay down revolving credit card balances to keep utilization under 30%."
        )
    if missed > 0:
        suggestions.append(
            "Enable auto-pay for all existing EMIs and credit cards to eliminate missed payments."
        )
    if ctx["disposableIncome"] <= 0:
        suggestions.append(
            "Reduce monthly recurring expenses or lower the loan amount so your net monthly surplus stays positive."
        )
    suggestions.append(
        "Upload verified income proofs (Form 16 / 3-month salary slips) to unlock preferential interest rates."
    )
    suggestions.append(
        "Avoid submitting multiple loan inquiries within 90 days to protect your credit profile."
    )

    return factors, suggestions


def main():
    raw_input = sys.stdin.read()
    payload = json.loads(raw_input)
    fp = payload.get("financialProfile") or {}
    lr = payload.get("loanRequirement") or {}

    if not MODEL_PATH.exists():
        raise FileNotFoundError(f"Saved model not found at {MODEL_PATH}")

    bundle = joblib.load(MODEL_PATH)
    pipeline = bundle["pipeline"]
    model_name = bundle.get("modelName", "ML Model")
    accuracy = float((bundle.get("metrics") or {}).get("testAccuracy", 0.0))

    features_df, ctx = build_feature_row(fp, lr)
    proba = float(pipeline.predict_proba(features_df)[0][1])
    approval_probability = max(0, min(100, int(round(proba * 100))))
    is_eligible = approval_probability >= 50

    if approval_probability >= 75:
        risk_band = "Low Risk"
    elif approval_probability >= 50:
        risk_band = "Moderate Risk"
    else:
        risk_band = "High Risk"

    factors, suggestions = build_factors_and_suggestions(ctx, model_name, accuracy)

    result = {
        "loanAmount": ctx["loanAmount"],
        "tenureYears": ctx["tenureYears"],
        "interestRate": ctx["interestRate"],
        "purpose": ctx["purpose"],
        "estimatedEmi": ctx["estimatedEmi"],
        "totalInterest": ctx["totalInterest"],
        "totalPayment": ctx["totalPayment"],
        "approvalProbability": approval_probability,
        "isEligible": is_eligible,
        "riskBand": risk_band,
        "dtiRatio": ctx["dtiRatio"],
        "creditScore": ctx["creditScore"],
        "factors": factors,
        "suggestions": suggestions,
        "modelInfo": {
            "modelName": model_name,
            "testAccuracy": round(accuracy, 4),
            "source": "python_ml_model",
        },
    }
    print(json.dumps(result))


if __name__ == "__main__":
    main()
