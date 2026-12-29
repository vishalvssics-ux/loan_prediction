const mongoose = require('mongoose');

const predictionFactorSchema = new mongoose.Schema(
  {
    title: { type: String, required: true },
    impact: { type: String, required: true },
    description: { type: String, required: true },
    isPositive: { type: Boolean, required: true },
  },
  { _id: false }
);

const loanPredictionSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    assessmentCode: { type: String, required: true, unique: true },
    loanAmount: { type: Number, required: true },
    tenureYears: { type: Number, required: true },
    interestRate: { type: Number, required: true },
    purpose: { type: String, default: 'Personal Loan' },
    estimatedEmi: { type: Number, required: true },
    totalInterest: { type: Number, default: 0 },
    totalPayment: { type: Number, default: 0 },
    approvalProbability: { type: Number, required: true, min: 0, max: 100 },
    isEligible: { type: Boolean, required: true },
    riskBand: {
      type: String,
      enum: ['Low Risk', 'Moderate Risk', 'High Risk'],
      required: true,
    },
    dtiRatio: { type: Number, required: true },
    creditScore: { type: Number, required: true },
    factors: { type: [predictionFactorSchema], default: [] },
    suggestions: { type: [String], default: [] },
  },
  { timestamps: true }
);

module.exports = mongoose.model('LoanPrediction', loanPredictionSchema);
