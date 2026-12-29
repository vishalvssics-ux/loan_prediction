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
    loanAmount: { type: Number, default: 0, min: 0 },
    tenureYears: { type: Number, default: 0, min: 0, max: 30 },
    annualInterestRate: { type: Number, default: 0, min: 0, max: 50 },
    purpose: { type: String, default: '', trim: true },
  },
  { timestamps: true }
);

module.exports = mongoose.model('LoanRequirement', loanRequirementSchema);
