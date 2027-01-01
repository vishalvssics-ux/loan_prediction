const mongoose = require('mongoose');

const loanRequirementSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      unique: true,
      index: true,
    },
    loanAmount: { type: Number, default: 500000, min: 0 },
    tenureYears: { type: Number, default: 3, min: 1, max: 30 },
    annualInterestRate: { type: Number, default: 11.5, min: 0, max: 50 },
    purpose: { type: String, default: 'Personal Loan', trim: true },
  },
  { timestamps: true }
);

module.exports = mongoose.model('LoanRequirement', loanRequirementSchema);
