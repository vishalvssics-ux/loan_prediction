const path = require('path');
const fs = require('fs');
const { spawn } = require('child_process');
const { calculateEmiMetrics } = require('./emiCalculator');

const ML_MODEL_DIR = path.join(__dirname, '..', '..', 'ml_model');
const ML_PREDICT_SCRIPT = path.join(ML_MODEL_DIR, 'predict.py');
const ML_MODEL_FILE = path.join(ML_MODEL_DIR, 'best_loan_model.joblib');
const VENV_PYTHON_WIN = path.join(__dirname, '..', '..', 'venv', 'Scripts', 'python.exe');
const VENV_PYTHON_UNIX = path.join(__dirname, '..', '..', 'venv', 'bin', 'python');

const resolvePythonExecutable = () => {
  if (process.env.PYTHON_PATH) return process.env.PYTHON_PATH;
  if (fs.existsSync(VENV_PYTHON_WIN)) return VENV_PYTHON_WIN;
  if (fs.existsSync(VENV_PYTHON_UNIX)) return VENV_PYTHON_UNIX;
  return process.platform === 'win32' ? 'python' : 'python3';
};

const toPlainObject = (doc) => {
  if (!doc) return {};
  return typeof doc.toObject === 'function' ? doc.toObject() : doc;
};

const runPythonMlPrediction = ({ financialProfile, loanRequirement }) => {
  return new Promise((resolve, reject) => {
    if (!fs.existsSync(ML_PREDICT_SCRIPT) || !fs.existsSync(ML_MODEL_FILE)) {
      return reject(new Error('Saved ML model artifact not found in ml_model/'));
    }

    const pythonBin = resolvePythonExecutable();
    const proc = spawn(pythonBin, [ML_PREDICT_SCRIPT], {
      cwd: ML_MODEL_DIR,
      stdio: ['pipe', 'pipe', 'pipe'],
    });

    let stdout = '';
    let stderr = '';
    const timer = setTimeout(() => {
      proc.kill('SIGTERM');
      reject(new Error('ML prediction timed out'));
    }, 30000);

    proc.stdout.on('data', (chunk) => {
      stdout += chunk.toString();
    });
    proc.stderr.on('data', (chunk) => {
      stderr += chunk.toString();
    });
    proc.on('error', (err) => {
      clearTimeout(timer);
      reject(err);
    });
    proc.on('close', (code) => {
      clearTimeout(timer);
      if (code !== 0) {
        return reject(new Error(stderr.trim() || `Python exited with code ${code}`));
      }
      try {
        const parsed = JSON.parse(stdout.trim());
        resolve(parsed);
      } catch (err) {
        reject(new Error(`Invalid JSON from ML predictor: ${err.message}`));
      }
    });

    const payload = JSON.stringify({
      financialProfile: toPlainObject(financialProfile),
      loanRequirement: toPlainObject(loanRequirement),
    });
    proc.stdin.write(payload);
    proc.stdin.end();
  });
};

const evaluateLoanEligibility = ({ financialProfile, loanRequirement }) => {
  const emiData = calculateEmiMetrics({
    principal: loanRequirement.loanAmount,
    annualInterestRate: loanRequirement.annualInterestRate,
    tenureYears: loanRequirement.tenureYears,
  });

  const totalIncome =
    (financialProfile.monthlySalary || 0) +
    (financialProfile.otherMonthlyIncome || 0);
  const safeIncome = totalIncome > 0 ? totalIncome : 1;

  const existingEmi = financialProfile.hasExistingLoans
    ? financialProfile.existingMonthlyEmi || 0
    : 0;
  const totalEmiBurden = existingEmi + emiData.monthlyEmi;
  const dtiRatio = Number(((totalEmiBurden / safeIncome) * 100).toFixed(2));

  const creditScore = financialProfile.creditScore || 650;
  const creditUtilization = financialProfile.creditUtilizationPercent || 0;
  const experience = financialProfile.yearsOfExperience || 0;
  const missedPayments = financialProfile.missedPaymentsLastYear || 0;

  let score = 50;
  if (creditScore >= 750) score += 24;
  else if (creditScore >= 700) score += 14;
  else if (creditScore >= 650) score += 4;
  else score -= 18;

  if (dtiRatio <= 35) score += 18;
  else if (dtiRatio <= 50) score += 6;
  else score -= 20;

  if (experience >= 3) score += 6;
  if (creditUtilization <= 30) score += 5;
  else score -= 8;

  if (missedPayments > 0) {
    score -= missedPayments * 8;
  }

  const approvalProbability = Math.max(12, Math.min(97, Math.round(score)));
  const isEligible = approvalProbability >= 60;
  const riskBand =
    approvalProbability >= 75
      ? 'Low Risk'
      : approvalProbability >= 55
        ? 'Moderate Risk'
        : 'High Risk';

  const factors = [
    {
      title: `Credit Score (${creditScore})`,
      impact: creditScore >= 720 ? '+24% weight' : '-12% weight',
      description:
        creditScore >= 720
          ? 'Strong repayment history boosts lender confidence.'
          : 'Improving credit score above 720 significantly raises approval odds.',
      isPositive: creditScore >= 720,
    },
    {
      title: `Debt-to-Income Ratio (${dtiRatio}%)`,
      impact: dtiRatio <= 40 ? '+18% weight' : '-18% weight',
      description:
        dtiRatio <= 40
          ? 'Combined EMI burden stays safely within the 40% threshold.'
          : 'Total EMIs consume a high share of monthly income.',
      isPositive: dtiRatio <= 40,
    },
    {
      title: `Employment Stability (${experience} yrs)`,
      impact: experience >= 2 ? '+6% weight' : 'Neutral',
      description: `${financialProfile.employmentType || 'Salaried'} profile with ${financialProfile.employerName || 'Current Employer'}.`,
      isPositive: experience >= 2,
    },
    {
      title: `Credit Utilization (${creditUtilization}%)`,
      impact: creditUtilization <= 30 ? '+5% weight' : '-8% weight',
      description:
        creditUtilization <= 30
          ? 'Healthy credit card utilization below 30%.'
          : 'High credit card utilization lowers eligibility score.',
      isPositive: creditUtilization <= 30,
    },
  ];

  const suggestions = [];
  if (dtiRatio > 40) {
    suggestions.push(
      'Extend loan tenure by 1–2 years or reduce requested amount to bring DTI below 40%.'
    );
  }
  if (creditScore < 750) {
    suggestions.push(
      'Maintain 100% on-time bill payments for 6 months to push your CIBIL score past 750.'
    );
  }
  if (creditUtilization > 30) {
    suggestions.push(
      'Pay down revolving credit card balances to keep utilization under 30%.'
    );
  }
  suggestions.push(
    'Upload verified income proofs (Form 16 / 3-month salary slips) to unlock preferential interest rates.'
  );
  suggestions.push(
    'Avoid submitting multiple loan inquiries within 90 days to protect your credit profile.'
  );

  return {
    loanAmount: loanRequirement.loanAmount,
    tenureYears: loanRequirement.tenureYears,
    interestRate: loanRequirement.annualInterestRate,
    purpose: loanRequirement.purpose || 'Personal Loan',
    estimatedEmi: emiData.monthlyEmi,
    totalInterest: emiData.totalInterest,
    totalPayment: emiData.totalPayment,
    approvalProbability,
    isEligible,
    riskBand,
    dtiRatio,
    creditScore,
    factors,
    suggestions,
  };
};

const evaluateLoanEligibilityWithML = async ({ financialProfile, loanRequirement }) => {
  try {
    return await runPythonMlPrediction({ financialProfile, loanRequirement });
  } catch (error) {
    console.warn(`ML model unavailable, falling back to rule-based engine: ${error.message}`);
    const fallback = evaluateLoanEligibility({ financialProfile, loanRequirement });
    return {
      ...fallback,
      modelInfo: {
        modelName: 'Rule-Based Fallback',
        testAccuracy: null,
        source: 'rule_based_fallback',
      },
    };
  }
};

module.exports = { evaluateLoanEligibility, evaluateLoanEligibilityWithML };
