const FinancialProfile = require('../models/FinancialProfile');

const upsertFields = async (userId, fields) => {
  return FinancialProfile.findOneAndUpdate(
    { user: userId },
    { $set: fields },
    { new: true, upsert: true, runValidators: true }
  );
};

// GET /api/financial-info
const getFinancialProfile = async (req, res, next) => {
  try {
    let profile = await FinancialProfile.findOne({ user: req.user._id });
    if (!profile) {
      profile = await FinancialProfile.create({ user: req.user._id });
    } else if (!profile.creditScore || profile.creditScore < 300) {
      profile.creditScore = 650;
      await profile.save();
    }
    res.json({ success: true, data: profile });
  } catch (error) {
    next(error);
  }
};

// PUT /api/financial-info/personal-details
const updatePersonalDetails = async (req, res, next) => {
  try {
    const { age, maritalStatus, dependents, education } = req.body;
    const profile = await upsertFields(req.user._id, {
      ...(age !== undefined && { age }),
      ...(maritalStatus !== undefined && { maritalStatus }),
      ...(dependents !== undefined && { dependents }),
      ...(education !== undefined && { education }),
    });
    res.json({
      success: true,
      message: 'Personal details saved',
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/financial-info/employment-details
const updateEmploymentDetails = async (req, res, next) => {
  try {
    const { employmentType, employerName, yearsOfExperience } = req.body;
    const profile = await upsertFields(req.user._id, {
      ...(employmentType !== undefined && { employmentType }),
      ...(employerName !== undefined && { employerName }),
      ...(yearsOfExperience !== undefined && { yearsOfExperience }),
    });
    res.json({
      success: true,
      message: 'Employment details saved',
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/financial-info/monthly-income
const updateMonthlyIncome = async (req, res, next) => {
  try {
    const { monthlySalary, otherMonthlyIncome } = req.body;
    const profile = await upsertFields(req.user._id, {
      ...(monthlySalary !== undefined && { monthlySalary }),
      ...(otherMonthlyIncome !== undefined && { otherMonthlyIncome }),
    });
    res.json({
      success: true,
      message: 'Monthly income details saved',
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/financial-info/existing-loans
const updateExistingLoans = async (req, res, next) => {
  try {
    const { hasExistingLoans, existingLoanCount, existingMonthlyEmi } =
      req.body;
    const profile = await upsertFields(req.user._id, {
      ...(hasExistingLoans !== undefined && { hasExistingLoans }),
      ...(existingLoanCount !== undefined && {
        existingLoanCount: hasExistingLoans === false ? 0 : existingLoanCount,
      }),
      ...(existingMonthlyEmi !== undefined && {
        existingMonthlyEmi: hasExistingLoans === false ? 0 : existingMonthlyEmi,
      }),
    });
    res.json({
      success: true,
      message: 'Existing loan details saved',
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/financial-info/credit-score
const updateCreditScore = async (req, res, next) => {
  try {
    const { creditScore, creditUtilizationPercent, missedPaymentsLastYear } =
      req.body;
    const profile = await upsertFields(req.user._id, {
      ...(creditScore !== undefined && { creditScore }),
      ...(creditUtilizationPercent !== undefined && {
        creditUtilizationPercent,
      }),
      ...(missedPaymentsLastYear !== undefined && { missedPaymentsLastYear }),
    });
    res.json({
      success: true,
      message: 'Credit score details saved',
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/financial-info/monthly-expenses
const updateMonthlyExpenses = async (req, res, next) => {
  try {
    const { housingExpense, livingExpense, otherExpenses } = req.body;
    const profile = await upsertFields(req.user._id, {
      ...(housingExpense !== undefined && { housingExpense }),
      ...(livingExpense !== undefined && { livingExpense }),
      ...(otherExpenses !== undefined && { otherExpenses }),
    });
    res.json({
      success: true,
      message: 'Monthly expenses saved',
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/financial-info
const saveFullFinancialProfile = async (req, res, next) => {
  try {
    const allowed = [
      'age',
      'maritalStatus',
      'dependents',
      'education',
      'employmentType',
      'employerName',
      'yearsOfExperience',
      'monthlySalary',
      'otherMonthlyIncome',
      'hasExistingLoans',
      'existingLoanCount',
      'existingMonthlyEmi',
      'creditScore',
      'creditUtilizationPercent',
      'missedPaymentsLastYear',
      'housingExpense',
      'livingExpense',
      'otherExpenses',
    ];
    const payload = {};
    for (const key of allowed) {
      if (req.body[key] !== undefined) payload[key] = req.body[key];
    }
    const profile = await upsertFields(req.user._id, payload);
    res.json({
      success: true,
      message: 'Financial profile updated',
      data: profile,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getFinancialProfile,
  updatePersonalDetails,
  updateEmploymentDetails,
  updateMonthlyIncome,
  updateExistingLoans,
  updateCreditScore,
  updateMonthlyExpenses,
  saveFullFinancialProfile,
};
