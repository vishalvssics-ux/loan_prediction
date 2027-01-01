const mongoose = require('mongoose');
const FinancialProfile = require('../models/FinancialProfile');
const LoanRequirement = require('../models/LoanRequirement');
const LoanPrediction = require('../models/LoanPrediction');
const Notification = require('../models/Notification');
const { evaluateLoanEligibilityWithML } = require('../utils/predictionEngine');

const buildPredictionQuery = (id, userId) => {
  if (id === 'latest') return { user: userId };
  if (mongoose.Types.ObjectId.isValid(id)) return { _id: id, user: userId };
  return { assessmentCode: id, user: userId };
};

// GET /api/predictions/confirmation
const getConfirmationPreview = async (req, res, next) => {
  try {
    let [financialProfile, loanRequirement] = await Promise.all([
      FinancialProfile.findOne({ user: req.user._id }),
      LoanRequirement.findOne({ user: req.user._id }),
    ]);

    if (!financialProfile) {
      financialProfile = await FinancialProfile.create({ user: req.user._id });
    }
    if (!loanRequirement) {
      loanRequirement = await LoanRequirement.create({ user: req.user._id });
    }

    res.json({
      success: true,
      data: {
        financialProfile,
        loanRequirement,
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/predictions/run
const runPrediction = async (req, res, next) => {
  try {
    let [financialProfile, loanRequirement] = await Promise.all([
      FinancialProfile.findOne({ user: req.user._id }),
      LoanRequirement.findOne({ user: req.user._id }),
    ]);

    if (!financialProfile) {
      financialProfile = await FinancialProfile.create({ user: req.user._id });
    }
    if (!loanRequirement) {
      loanRequirement = await LoanRequirement.create({ user: req.user._id });
    }

    const evaluation = await evaluateLoanEligibilityWithML({
      financialProfile: req.body.financialProfile || financialProfile,
      loanRequirement: req.body.loanRequirement || loanRequirement,
    });

    const assessmentCode = `PRED-${Date.now().toString().slice(-6)}`;
    const prediction = await LoanPrediction.create({
      user: req.user._id,
      assessmentCode,
      ...evaluation,
    });

    await Notification.create({
      user: req.user._id,
      title: prediction.isEligible
        ? `Loan Eligibility Approved (${prediction.approvalProbability}%)`
        : `Eligibility Needs Improvement (${prediction.approvalProbability}%)`,
      message: `Assessment ${assessmentCode} completed for ₹${prediction.loanAmount.toLocaleString('en-IN')}.`,
      category: 'Prediction',
    });

    res.status(201).json({
      success: true,
      message: 'AI loan eligibility prediction completed',
      data: prediction,
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/predictions/latest
const getLatestPrediction = async (req, res, next) => {
  try {
    const prediction = await LoanPrediction.findOne({
      user: req.user._id,
    }).sort({ createdAt: -1 });

    if (!prediction) {
      res.status(404);
      throw new Error('No predictions found yet');
    }

    res.json({ success: true, data: prediction });
  } catch (error) {
    next(error);
  }
};

// GET /api/predictions/:id/explanation
const getPredictionExplanation = async (req, res, next) => {
  try {
    const prediction = await LoanPrediction.findOne(
      buildPredictionQuery(req.params.id, req.user._id)
    ).sort({ createdAt: -1 });

    if (!prediction) {
      res.status(404);
      throw new Error('Prediction record not found');
    }

    res.json({
      success: true,
      data: {
        assessmentCode: prediction.assessmentCode,
        approvalProbability: prediction.approvalProbability,
        riskBand: prediction.riskBand,
        dtiRatio: prediction.dtiRatio,
        creditScore: prediction.creditScore,
        factors: prediction.factors,
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/predictions/:id/suggestions
const getImprovementSuggestions = async (req, res, next) => {
  try {
    const prediction = await LoanPrediction.findOne(
      buildPredictionQuery(req.params.id, req.user._id)
    ).sort({ createdAt: -1 });

    if (!prediction) {
      res.status(404);
      throw new Error('Prediction record not found');
    }

    res.json({
      success: true,
      data: {
        assessmentCode: prediction.assessmentCode,
        approvalProbability: prediction.approvalProbability,
        suggestions: prediction.suggestions,
      },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getConfirmationPreview,
  runPrediction,
  getLatestPrediction,
  getPredictionExplanation,
  getImprovementSuggestions,
};
