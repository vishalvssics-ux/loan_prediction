const mongoose = require('mongoose');

const financialProfileSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      unique: true,
      index: true,
    },
    // Personal Details
    age: { type: Number, default: 0, min: 0, max: 100 },
    maritalStatus: {
      type: String,
      enum: ['Single', 'Married', 'Divorced', 'Widowed'],
      default: 'Single',
    },
    dependents: { type: Number, default: 0, min: 0 },
    education: {
      type: String,
      enum: ['Undergraduate', 'Graduate', 'Postgraduate', 'Other'],
      default: 'Graduate',
    },
    // Employment Details
    employmentType: {
      type: String,
      enum: ['Salaried', 'Self-Employed', 'Business Owner', 'Freelancer'],
      default: 'Salaried',
    },
    employerName: { type: String, default: '', trim: true },
    yearsOfExperience: { type: Number, default: 0, min: 0 },
    // Monthly Income Details
    monthlySalary: { type: Number, default: 0, min: 0 },
    otherMonthlyIncome: { type: Number, default: 0, min: 0 },
    // Existing Loan Details
    hasExistingLoans: { type: Boolean, default: false },
    existingLoanCount: { type: Number, default: 0, min: 0 },
    existingMonthlyEmi: { type: Number, default: 0, min: 0 },
    // Credit Score Details
    creditScore: { type: Number, default: 650, min: 300, max: 900 },
    creditUtilizationPercent: { type: Number, default: 0, min: 0, max: 100 },
    missedPaymentsLastYear: { type: Number, default: 0, min: 0 },
    // Monthly Expenses
    housingExpense: { type: Number, default: 0, min: 0 },
    livingExpense: { type: Number, default: 0, min: 0 },
    otherExpenses: { type: Number, default: 0, min: 0 },
  },
  {
    timestamps: true,
    toJSON: { virtuals: true },
    toObject: { virtuals: true },
  }
);

financialProfileSchema.virtual('totalMonthlyIncome').get(function () {
  return (this.monthlySalary || 0) + (this.otherMonthlyIncome || 0);
});

financialProfileSchema.virtual('totalMonthlyExpenses').get(function () {
  return (
    (this.housingExpense || 0) +
    (this.livingExpense || 0) +
    (this.otherExpenses || 0)
  );
});

module.exports = mongoose.model('FinancialProfile', financialProfileSchema);
