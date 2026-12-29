const express = require('express');
const {
  getFinancialTips,
  getDebtManagementSuggestions,
  createGuidanceArticle,
} = require('../controllers/guidanceController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.get('/tips', getFinancialTips);
router.get('/debt-management', getDebtManagementSuggestions);
router.post('/', protect, createGuidanceArticle);

module.exports = router;
