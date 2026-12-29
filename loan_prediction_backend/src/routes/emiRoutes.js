const express = require('express');
const {
  calculateEmi,
  getEmiHistory,
  getAffordabilityAnalysis,
} = require('../controllers/emiController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(protect);

router.post('/calculate', calculateEmi);
router.get('/history', getEmiHistory);
router.post('/affordability', getAffordabilityAnalysis);

module.exports = router;
