const EmiCalculation = require('../models/EmiCalculation');
const FinancialProfile = require('../models/FinancialProfile');
const {
  calculateEmiMetrics,
  analyzeAffordability,
} = require('../utils/emiCalculator');

// POST /api/emi/calculate
const calculateEmi = async (req, res, next) => {
  try {
    const { principal, annualInterestRate, tenureYears } = req.body;
    const metrics = calculateEmiMetrics({
      principal,
      annualInterestRate,
      tenureYears,
    });

    const profile = await FinancialProfile.findOne({ user: req.user._id });
    let affordability = null;

    if (profile) {
      affordability = analyzeAffordability({
        monthlyIncome: profile.totalMonthlyIncome,
        monthlyExpenses: profile.totalMonthlyExpenses,
        existingMonthlyEmi: profile.hasExistingLoans
          ? profile.existingMonthlyEmi
          : 0,
        newLoanEmi: metrics.monthlyEmi,
      });
    }

    const saved = await EmiCalculation.create({
      user: req.user._id,
      ...metrics,
      dtiRatio: affordability ? affordability.dtiRatio : null,
      isAffordable: affordability ? affordability.isAffordable : null,
    });

    res.status(201).json({
      success: true,
      message: 'EMI calculated successfully',
      data: {
        calculation: saved,
        affordability,
      },
    });
  } catch (error) {
    res.status(400);
    next(error);
  }
};

// GET /api/emi/history
const getEmiHistory = async (req, res, next) => {
  try {
    const history = await EmiCalculation.find({ user: req.user._id })
      .sort({ createdAt: -1 })
      .limit(20);
    res.json({ success: true, data: history });
  } catch (error) {
    next(error);
  }
};

// POST /api/emi/affordability
const getAffordabilityAnalysis = async (req, res, next) => {
  try {
    const profile = await FinancialProfile.findOne({ user: req.user._id });
    const latestEmi = await EmiCalculation.findOne({
      user: req.user._id,
    }).sort({ createdAt: -1 });

    const monthlyIncome =
      req.body.monthlyIncome !== undefined
        ? req.body.monthlyIncome
        : profile
          ? profile.totalMonthlyIncome
          : 0;
    const monthlyExpenses =
      req.body.monthlyExpenses !== undefined
        ? req.body.monthlyExpenses
        : profile
          ? profile.totalMonthlyExpenses
          : 0;
    const existingMonthlyEmi =
      req.body.existingMonthlyEmi !== undefined
        ? req.body.existingMonthlyEmi
        : profile && profile.hasExistingLoans
          ? profile.existingMonthlyEmi
          : 0;
    const newLoanEmi =
      req.body.newLoanEmi !== undefined
        ? req.body.newLoanEmi
        : latestEmi
          ? latestEmi.monthlyEmi
          : 0;

    const analysis = analyzeAffordability({
      monthlyIncome,
      monthlyExpenses,
      existingMonthlyEmi,
      newLoanEmi,
    });

    res.json({
      success: true,
      data: analysis,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  calculateEmi,
  getEmiHistory,
  getAffordabilityAnalysis,
};
