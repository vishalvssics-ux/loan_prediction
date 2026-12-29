const express = require('express');
const {
  getSettings,
  updateSettings,
  changePassword,
  getPrivacyPolicy,
  getTermsAndConditions,
  createSupportTicket,
  getSupportTickets,
} = require('../controllers/settingsController');
const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.get('/privacy-policy', getPrivacyPolicy);
router.get('/terms', getTermsAndConditions);

router.use(protect);

router.get('/', getSettings);
router.put('/', updateSettings);
router.put('/change-password', changePassword);
router.post('/support', createSupportTicket);
router.get('/support', getSupportTickets);

module.exports = router;
