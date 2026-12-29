const calculateEmiMetrics = ({ principal, annualInterestRate, tenureYears }) => {
  const p = Number(principal);
  const r = Number(annualInterestRate);
  const y = Number(tenureYears);

  if (!Number.isFinite(p) || p <= 0) {
    throw new Error('Principal amount must be greater than 0');
  }
  if (!Number.isFinite(r) || r < 0) {
    throw new Error('Annual interest rate must be 0 or greater');
  }
  if (!Number.isFinite(y) || y <= 0) {
    throw new Error('Loan tenure (years) must be greater than 0');
  }

  const tenureMonths = Math.round(y * 12);
  const monthlyRate = r / 12 / 100;

  let monthlyEmi;
  if (monthlyRate === 0) {
    monthlyEmi = p / tenureMonths;
  } else {
    const factor = Math.pow(1 + monthlyRate, tenureMonths);
    monthlyEmi = (p * monthlyRate * factor) / (factor - 1);
  }

  const totalPayment = monthlyEmi * tenureMonths;
  const totalInterest = totalPayment - p;

  return {
    principal: Number(p.toFixed(2)),
    annualInterestRate: Number(r.toFixed(2)),
    tenureYears: y,
    tenureMonths,
    monthlyEmi: Number(monthlyEmi.toFixed(2)),
    totalInterest: Number(totalInterest.toFixed(2)),
    totalPayment: Number(totalPayment.toFixed(2)),
  };
};

const analyzeAffordability = ({
  monthlyIncome,
  monthlyExpenses,
  existingMonthlyEmi,
  newLoanEmi,
}) => {
  const income = Number(monthlyIncome) > 0 ? Number(monthlyIncome) : 1;
  const expenses = Number(monthlyExpenses) || 0;
  const existingEmi = Number(existingMonthlyEmi) || 0;
  const emi = Number(newLoanEmi) || 0;

  const combinedEmi = existingEmi + emi;
  const dtiRatio = Number(((combinedEmi / income) * 100).toFixed(2));
  const projectedMonthlySurplus = Number(
    (income - expenses - combinedEmi).toFixed(2)
  );
  const isAffordable = dtiRatio <= 40 && projectedMonthlySurplus > 0;

  let status = 'Comfortably Affordable';
  if (!isAffordable && dtiRatio <= 50) {
    status = 'Stretched Monthly Budget';
  } else if (!isAffordable) {
    status = 'High Financial Strain';
  }

  return {
    totalMonthlyIncome: Number(income.toFixed(2)),
    totalMonthlyExpenses: Number(expenses.toFixed(2)),
    existingMonthlyEmi: Number(existingEmi.toFixed(2)),
    newLoanEmi: Number(emi.toFixed(2)),
    combinedEmi: Number(combinedEmi.toFixed(2)),
    dtiRatio,
    projectedMonthlySurplus,
    isAffordable,
    status,
  };
};

module.exports = { calculateEmiMetrics, analyzeAffordability };
