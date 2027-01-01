const LoanRequirement = require('../models/LoanRequirement');
const { calculateEmiMetrics } = require('../utils/emiCalculator');

const upsertRequirement = async (userId, fields) => {
  return LoanRequirement.findOneAndUpdate(
    { user: userId },
    { $set: fields },
    { new: true, upsert: true, runValidators: true }
  );
};

const normalizeLoanRequirement = async (requirement) => {
  let changed = false;
  if (!requirement.loanAmount || requirement.loanAmount < 50000) {
    requirement.loanAmount = 500000;
    changed = true;
  }
  if (!requirement.tenureYears || requirement.tenureYears < 1 || requirement.tenureYears > 7) {
    requirement.tenureYears = Math.min(7, Math.max(1, requirement.tenureYears || 3));
    changed = true;
  }
  if (!requirement.annualInterestRate || requirement.annualInterestRate < 8 || requirement.annualInterestRate > 24) {
    requirement.annualInterestRate = Math.min(24, Math.max(8, requirement.annualInterestRate || 11.5));
    changed = true;
  }
  if (!requirement.purpose) {
    requirement.purpose = 'Personal Loan';
    changed = true;
  }
  if (changed) {
    await requirement.save();
  }
  return requirement;
};

// GET /api/loan-requirement
const getLoanRequirement = async (req, res, next) => {
  try {
    let requirement = await LoanRequirement.findOne({ user: req.user._id });
    if (!requirement) {
      requirement = await LoanRequirement.create({ user: req.user._id });
    } else {
      requirement = await normalizeLoanRequirement(requirement);
    }
    res.json({ success: true, data: requirement });
  } catch (error) {
    next(error);
  }
};

// PUT /api/loan-requirement/amount
const updateLoanAmount = async (req, res, next) => {
  try {
    const { loanAmount, purpose } = req.body;
    const requirement = await upsertRequirement(req.user._id, {
      ...(loanAmount !== undefined && { loanAmount }),
      ...(purpose !== undefined && { purpose }),
    });
    res.json({
      success: true,
      message: 'Loan amount updated',
      data: requirement,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/loan-requirement/tenure
const updateLoanTenure = async (req, res, next) => {
  try {
    const { tenureYears } = req.body;
    const requirement = await upsertRequirement(req.user._id, {
      ...(tenureYears !== undefined && { tenureYears }),
    });
    res.json({
      success: true,
      message: 'Loan tenure updated',
      data: requirement,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/loan-requirement/interest-rate
const updateInterestRate = async (req, res, next) => {
  try {
    const { annualInterestRate } = req.body;
    const requirement = await upsertRequirement(req.user._id, {
      ...(annualInterestRate !== undefined && { annualInterestRate }),
    });
    res.json({
      success: true,
      message: 'Interest rate updated',
      data: requirement,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/loan-requirement
const saveFullLoanRequirement = async (req, res, next) => {
  try {
    const { loanAmount, tenureYears, annualInterestRate, purpose } = req.body;
    const requirement = await upsertRequirement(req.user._id, {
      ...(loanAmount !== undefined && { loanAmount }),
      ...(tenureYears !== undefined && { tenureYears }),
      ...(annualInterestRate !== undefined && { annualInterestRate }),
      ...(purpose !== undefined && { purpose }),
    });
    res.json({
      success: true,
      message: 'Loan requirement saved',
      data: requirement,
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/loan-requirement/summary
const getLoanSummary = async (req, res, next) => {
  try {
    let requirement = await LoanRequirement.findOne({ user: req.user._id });
    if (!requirement) {
      requirement = await LoanRequirement.create({ user: req.user._id });
    } else {
      requirement = await normalizeLoanRequirement(requirement);
    }

    const emiSummary =
      requirement.loanAmount > 0 && requirement.tenureYears > 0
        ? calculateEmiMetrics({
            principal: requirement.loanAmount,
            annualInterestRate: requirement.annualInterestRate,
            tenureYears: requirement.tenureYears,
          })
        : null;

    res.json({
      success: true,
      data: {
        requirement,
        emiSummary,
      },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getLoanRequirement,
  updateLoanAmount,
  updateLoanTenure,
  updateInterestRate,
  saveFullLoanRequirement,
  getLoanSummary,
};
