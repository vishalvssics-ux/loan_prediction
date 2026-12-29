const express = require('express');
const {
  getPredictionHistory,
  getPredictionDetails,
  deletePredictionRecord,
} = require('../controllers/historyController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.use(protect);

router.get('/', getPredictionHistory);
router.get('/:id', getPredictionDetails);
router.delete('/:id', deletePredictionRecord);

module.exports = router;
