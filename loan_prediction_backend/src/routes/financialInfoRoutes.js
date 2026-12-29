const express = require('express');
const {
  getFinancialProfile,
  updatePersonalDetails,
  updateEmploymentDetails,
  updateMonthlyIncome,
  updateExistingLoans,
  updateCreditScore,
  updateMonthlyExpenses,
  saveFullFinancialProfile,
} = require('../controllers/financialInfoController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(protect);

router.get('/', getFinancialProfile);
router.put('/', saveFullFinancialProfile);
router.put('/personal-details', updatePersonalDetails);
router.put('/employment-details', updateEmploymentDetails);
router.put('/monthly-income', updateMonthlyIncome);
router.put('/existing-loans', updateExistingLoans);
router.put('/credit-score', updateCreditScore);
router.put('/monthly-expenses', updateMonthlyExpenses);

module.exports = router;
