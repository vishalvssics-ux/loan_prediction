const express = require('express');
const {
  getConfirmationPreview,
  runPrediction,
  getLatestPrediction,
  getPredictionExplanation,
  getImprovementSuggestions,
} = require('../controllers/predictionController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(protect);

router.get('/confirmation', getConfirmationPreview);
router.post('/run', runPrediction);
router.get('/latest', getLatestPrediction);
router.get('/:id/explanation', getPredictionExplanation);
router.get('/:id/suggestions', getImprovementSuggestions);

module.exports = router;
