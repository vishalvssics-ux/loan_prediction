const express = require('express');
const {
  getLoanRequirement,
  updateLoanAmount,
  updateLoanTenure,
  updateInterestRate,
  saveFullLoanRequirement,
  getLoanSummary,
} = require('../controllers/loanRequirementController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(protect);

router.get('/', getLoanRequirement);
router.put('/', saveFullLoanRequirement);
router.put('/amount', updateLoanAmount);
router.put('/tenure', updateLoanTenure);
router.put('/interest-rate', updateInterestRate);
router.get('/summary', getLoanSummary);

module.exports = router;
