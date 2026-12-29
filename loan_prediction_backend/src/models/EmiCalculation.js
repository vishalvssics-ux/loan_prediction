const mongoose = require('mongoose');

const emiCalculationSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    principal: { type: Number, required: true },
    annualInterestRate: { type: Number, required: true },
    tenureYears: { type: Number, required: true },
    tenureMonths: { type: Number, required: true },
    monthlyEmi: { type: Number, required: true },
    totalInterest: { type: Number, required: true },
    totalPayment: { type: Number, required: true },
    dtiRatio: { type: Number, default: null },
    isAffordable: { type: Boolean, default: null },
  },
  { timestamps: true }
);

module.exports = mongoose.model('EmiCalculation', emiCalculationSchema);
