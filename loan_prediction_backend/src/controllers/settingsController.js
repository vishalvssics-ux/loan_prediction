const User = require('../models/User');
const SupportTicket = require('../models/SupportTicket');

// GET /api/settings
const getSettings = async (req, res, next) => {
  try {
    const user = await User.findById(req.user._id).select('settings');
    res.json({ success: true, data: user.settings });
  } catch (error) {
    next(error);
  }
};

// PUT /api/settings
const updateSettings = async (req, res, next) => {
  try {
    const {
      pushNotifications,
      emailAlerts,
      biometricLogin,
      aiInsightsSharing,
    } = req.body;

    const user = await User.findById(req.user._id);
    if (!user) {
      res.status(404);
      throw new Error('User not found');
    }

    if (pushNotifications !== undefined) {
      user.settings.pushNotifications = pushNotifications;
    }
    if (emailAlerts !== undefined) user.settings.emailAlerts = emailAlerts;
    if (biometricLogin !== undefined) {
      user.settings.biometricLogin = biometricLogin;
    }
    if (aiInsightsSharing !== undefined) {
      user.settings.aiInsightsSharing = aiInsightsSharing;
    }

    await user.save();

    res.json({
      success: true,
      message: 'Settings updated',
      data: user.settings,
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/settings/change-password
const changePassword = async (req, res, next) => {
  try {
    const { currentPassword, newPassword } = req.body;
    if (!currentPassword || !newPassword || newPassword.length < 6) {
      res.status(400);
      throw new Error(
        'currentPassword and newPassword (min 6 chars) are required'
      );
    }

    const user = await User.findById(req.user._id);
    if (!user || !(await user.matchPassword(currentPassword))) {
      res.status(401);
      throw new Error('Current password is incorrect');
    }

    user.password = newPassword;
    await user.save();

    res.json({
      success: true,
      message: 'Password changed successfully',
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/settings/privacy-policy
const getPrivacyPolicy = (req, res) => {
  res.json({
    success: true,
    data: {
      title: 'Privacy Policy',
      updatedAt: '2026-01-01',
      sections: [
        'CrediLens AI collects only the financial and profile attributes you explicitly submit to compute personal loan eligibility predictions and EMI affordability analyses.',
        'All sensitive KYC documents are encrypted in transit and at rest.',
        'We never sell your personal or credit data to third-party brokers.',
        'You may delete your uploaded documents and account data at any time.',
      ],
    },
  });
};

// GET /api/settings/terms
const getTermsAndConditions = (req, res) => {
  res.json({
    success: true,
    data: {
      title: 'Terms and Conditions',
      updatedAt: '2026-01-01',
      sections: [
        'Eligibility probability, risk band, and EMI estimates are informational AI predictions based on user-supplied inputs.',
        'Final loan approval and interest rates are determined solely by the lending institution.',
        'Users are responsible for providing accurate income, expense, and credit information.',
      ],
    },
  });
};

// POST /api/settings/support
const createSupportTicket = async (req, res, next) => {
  try {
    const { subject, message } = req.body;
    if (!subject || !message) {
      res.status(400);
      throw new Error('subject and message are required');
    }

    const ticketNumber = `SUP-${Date.now().toString().slice(-5)}`;
    const ticket = await SupportTicket.create({
      user: req.user._id,
      ticketNumber,
      subject,
      message,
    });

    res.status(201).json({
      success: true,
      message: `Support ticket ${ticketNumber} created`,
      data: ticket,
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/settings/support
const getSupportTickets = async (req, res, next) => {
  try {
    const tickets = await SupportTicket.find({ user: req.user._id }).sort({
      createdAt: -1,
    });
    res.json({ success: true, count: tickets.length, data: tickets });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getSettings,
  updateSettings,
  changePassword,
  getPrivacyPolicy,
  getTermsAndConditions,
  createSupportTicket,
  getSupportTickets,
};
