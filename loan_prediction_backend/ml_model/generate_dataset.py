"""
Generate a realistic synthetic dataset aligned with the CrediLens AI
FinancialProfile and LoanRequirement Mongoose schemas.
"""

from pathlib import Path
import numpy as np
import pandas as pd


def calculate_monthly_emi(principal: np.ndarray, annual_rate: np.ndarray, tenure_years: np.ndarray) -> np.ndarray:
    tenure_months = np.round(tenure_years * 12).astype(float)
    monthly_rate = annual_rate / 12.0 / 100.0
    factor = np.power(1.0 + monthly_rate, tenure_months)
    emi = np.where(
        monthly_rate == 0,
        principal / np.maximum(tenure_months, 1.0),
        (principal * monthly_rate * factor) / np.maximum(factor - 1.0, 1e-9),
    )
    return np.round(emi, 2)


def generate_dataset(n_samples: int = 10000, seed: int = 42) -> pd.DataFrame:
    rng = np.random.default_rng(seed)

    # Personal details (matches FinancialProfile.js enums)
    age = rng.integers(21, 63, size=n_samples)
    marital_status = rng.choice(
        ["Single", "Married", "Divorced", "Widowed"],
        size=n_samples,
        p=[0.38, 0.52, 0.06, 0.04],
    )
    dependents = np.where(
        marital_status == "Married",
        rng.choice([0, 1, 2, 3, 4], size=n_samples, p=[0.20, 0.30, 0.30, 0.14, 0.06]),
        rng.choice([0, 1, 2], size=n_samples, p=[0.68, 0.22, 0.10]),
    )
    education = rng.choice(
        ["Undergraduate", "Graduate", "Postgraduate", "Other"],
        size=n_samples,
        p=[0.18, 0.50, 0.26, 0.06],
    )

    # Employment details
    employment_type = rng.choice(
        ["Salaried", "Self-Employed", "Business Owner", "Freelancer"],
        size=n_samples,
        p=[0.62, 0.18, 0.12, 0.08],
    )
    max_exp = np.maximum(0, age - 21)
    years_of_experience = np.round(
        np.clip(rng.uniform(0.0, 1.0, size=n_samples) * max_exp * 0.9, 0, 40), 1
    )

    # Income (INR/month) correlated with education, experience, and employment type
    edu_mult = np.select(
        [education == "Postgraduate", education == "Graduate", education == "Undergraduate"],
        [1.30, 1.05, 0.85],
        default=0.80,
    )
    emp_mult = np.select(
        [employment_type == "Business Owner", employment_type == "Salaried", employment_type == "Self-Employed"],
        [1.25, 1.00, 1.08],
        default=0.90,
    )
    base_salary = rng.lognormal(mean=10.65, sigma=0.52, size=n_samples)
    monthly_salary = np.round(
        np.clip(base_salary * edu_mult * emp_mult * (1.0 + 0.025 * np.minimum(years_of_experience, 20)), 12000, 450000),
        -2,
    )
    has_other_income = rng.random(size=n_samples) < 0.35
    other_monthly_income = np.where(
        has_other_income,
        np.round(monthly_salary * rng.uniform(0.05, 0.45, size=n_samples), -2),
        0.0,
    )
    total_monthly_income = monthly_salary + other_monthly_income

    # Credit profile (CIBIL scale 300-900)
    raw_credit = (
        675
        + 4.5 * np.minimum(years_of_experience, 15)
        + np.where(employment_type == "Salaried", 18, -5)
        + rng.normal(0, 82, size=n_samples)
    )
    credit_score = np.round(np.clip(raw_credit, 320, 895)).astype(int)

    # Credit utilization negatively correlated with credit score
    util_base = 65 - (credit_score - 550) * 0.14 + rng.normal(0, 18, size=n_samples)
    credit_utilization_percent = np.round(np.clip(util_base, 2, 98), 1)

    # Missed payments negatively correlated with credit score
    miss_lambda = np.clip((760 - credit_score) / 140.0, 0.05, 2.8)
    missed_payments_last_year = np.clip(rng.poisson(lam=miss_lambda), 0, 6).astype(int)

    # Existing loans
    has_existing_loans = rng.random(size=n_samples) < 0.48
    existing_loan_count = np.where(
        has_existing_loans,
        rng.choice([1, 2, 3, 4], size=n_samples, p=[0.55, 0.28, 0.12, 0.05]),
        0,
    )
    existing_monthly_emi = np.where(
        has_existing_loans,
        np.round(total_monthly_income * rng.uniform(0.06, 0.42, size=n_samples), -2),
        0.0,
    )

    # Monthly expenses (proportional to income + dependents)
    housing_expense = np.round(total_monthly_income * rng.uniform(0.10, 0.30, size=n_samples), -2)
    living_expense = np.round(
        total_monthly_income * (rng.uniform(0.12, 0.26, size=n_samples) + 0.025 * dependents), -2
    )
    other_expenses = np.round(total_monthly_income * rng.uniform(0.03, 0.12, size=n_samples), -2)
    total_monthly_expenses = housing_expense + living_expense + other_expenses

    # Loan requirement (matches LoanRequirement.js)
    annual_income = total_monthly_income * 12.0
    loan_mult = rng.uniform(0.25, 3.8, size=n_samples)
    loan_amount = np.round(np.clip(annual_income * loan_mult, 25000, 5000000), -3)
    tenure_years = rng.choice([1, 2, 3, 4, 5, 6, 7, 10, 12, 15], size=n_samples, p=[0.08, 0.12, 0.18, 0.14, 0.20, 0.07, 0.08, 0.07, 0.03, 0.03])
    # Interest rate slightly reflects credit score risk
    base_rate = 10.5 + np.clip((750 - credit_score) * 0.022, -2.0, 9.5) + rng.normal(0, 1.1, size=n_samples)
    annual_interest_rate = np.round(np.clip(base_rate, 7.5, 24.0), 2)
    purpose = rng.choice(
        ["Personal Loan", "Debt Consolidation", "Home Renovation", "Medical", "Education", "Wedding", "Travel"],
        size=n_samples,
        p=[0.30, 0.18, 0.15, 0.10, 0.12, 0.09, 0.06],
    )

    # Derived financial ratios (matching emiCalculator.js / predictionEngine.js)
    estimated_emi = calculate_monthly_emi(loan_amount, annual_interest_rate, tenure_years)
    combined_emi = existing_monthly_emi + estimated_emi
    dti_ratio = np.round((combined_emi / np.maximum(total_monthly_income, 1.0)) * 100.0, 2)
    expense_to_income_ratio = np.round((total_monthly_expenses / np.maximum(total_monthly_income, 1.0)) * 100.0, 2)
    disposable_income = np.round(total_monthly_income - total_monthly_expenses - combined_emi, 2)
    loan_to_annual_income_ratio = np.round(loan_amount / np.maximum(annual_income, 1.0), 3)

    # Realistic underwriting log-odds model for ground truth target
    # Combines creditworthiness, repayment capacity (DTI, disposable income),
    # employment stability, credit utilization, missed payments, and loan sizing.
    logit = (
        0.0
        + (credit_score - 690) / 48.0
        - (dti_ratio - 38.0) / 11.0
        - (credit_utilization_percent - 35.0) / 28.0
        - 0.95 * missed_payments_last_year
        + 0.10 * np.minimum(years_of_experience, 12)
        - 0.35 * np.maximum(loan_to_annual_income_ratio - 1.5, 0.0)
        + np.where(disposable_income > 0, 0.65, -1.65)
        + np.where(employment_type == "Salaried", 0.35, -0.10)
        + np.where(education == "Postgraduate", 0.20, 0.0)
        - 0.12 * np.maximum(dependents - 2, 0)
        - 0.20 * np.maximum(existing_loan_count - 2, 0)
        + rng.normal(0, 0.45, size=n_samples)  # realistic lender variance
    )
    approval_prob = 1.0 / (1.0 + np.exp(-logit))
    is_eligible = (approval_prob >= 0.5).astype(int)

    df = pd.DataFrame(
        {
            "age": age,
            "maritalStatus": marital_status,
            "dependents": dependents,
            "education": education,
            "employmentType": employment_type,
            "yearsOfExperience": years_of_experience,
            "monthlySalary": monthly_salary,
            "otherMonthlyIncome": other_monthly_income,
            "hasExistingLoans": has_existing_loans.astype(int),
            "existingLoanCount": existing_loan_count,
            "existingMonthlyEmi": existing_monthly_emi,
            "creditScore": credit_score,
            "creditUtilizationPercent": credit_utilization_percent,
            "missedPaymentsLastYear": missed_payments_last_year,
            "housingExpense": housing_expense,
            "livingExpense": living_expense,
            "otherExpenses": other_expenses,
            "loanAmount": loan_amount,
            "tenureYears": tenure_years,
            "annualInterestRate": annual_interest_rate,
            "purpose": purpose,
            # Derived features
            "totalMonthlyIncome": total_monthly_income,
            "totalMonthlyExpenses": total_monthly_expenses,
            "estimatedEmi": estimated_emi,
            "dtiRatio": dti_ratio,
            "expenseToIncomeRatio": expense_to_income_ratio,
            "disposableIncome": disposable_income,
            "loanToAnnualIncomeRatio": loan_to_annual_income_ratio,
            # Target
            "isEligible": is_eligible,
        }
    )
    return df


if __name__ == "__main__":
    output_path = Path(__file__).parent / "loan_dataset.csv"
    df = generate_dataset(n_samples=10000, seed=42)
    df.to_csv(output_path, index=False)
    eligible_rate = df["isEligible"].mean() * 100
    print(f"Dataset generated: {output_path}")
    print(f"Shape: {df.shape[0]} rows x {df.shape[1]} columns")
    print(f"Eligible rate: {eligible_rate:.2f}% | Not eligible rate: {100 - eligible_rate:.2f}%")
