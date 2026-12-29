const User = require('../models/User');
const FinancialProfile = require('../models/FinancialProfile');
const LoanPrediction = require('../models/LoanPrediction');
const Document = require('../models/Document');
const Notification = require('../models/Notification');

// GET /api/dashboard
const getDashboardSummary = async (req, res, next) => {
  try {
    const userId = req.user._id;

    const [
      financialProfile,
      latestPrediction,
      predictionCount,
      documentCount,
      unreadNotifications,
    ] = await Promise.all([
      FinancialProfile.findOne({ user: userId }),
      LoanPrediction.findOne({ user: userId }).sort({ createdAt: -1 }),
      LoanPrediction.countDocuments({ user: userId }),
      Document.countDocuments({ user: userId }),
      Notification.countDocuments({ user: userId, isRead: false }),
    ]);

    res.json({
      success: true,
      data: {
        user: req.user,
        creditScore: financialProfile ? financialProfile.creditScore : null,
        latestPrediction,
        counts: {
          assessments: predictionCount,
          documents: documentCount,
          unreadNotifications,
        },
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/dashboard/profile
const getProfile = async (req, res, next) => {
  try {
    const financialProfile = await FinancialProfile.findOne({
      user: req.user._id,
    });

    res.json({
      success: true,
      data: {
        user: req.user,
        creditScore: financialProfile ? financialProfile.creditScore : null,
      },
    });
  } catch (error) {
    next(error);
  }
};

// PUT /api/dashboard/profile
const updateProfile = async (req, res, next) => {
  try {
    const { fullName, email, phone, city, panNumber } = req.body;
    const user = await User.findById(req.user._id);

    if (!user) {
      res.status(404);
      throw new Error('User not found');
    }

    if (fullName !== undefined) user.fullName = fullName.trim();
    if (email !== undefined) user.email = email.toLowerCase().trim();
    if (phone !== undefined) user.phone = phone.trim();
    if (city !== undefined) user.city = city.trim();
    if (panNumber !== undefined) user.panNumber = panNumber.toUpperCase().trim();

    await user.save();

    res.json({
      success: true,
      message: 'Profile updated successfully',
      data: {
        id: user._id,
        fullName: user.fullName,
        email: user.email,
        phone: user.phone,
        city: user.city,
        panNumber: user.panNumber,
        kycStatus: user.kycStatus,
      },
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/dashboard/notifications
const getNotifications = async (req, res, next) => {
  try {
    const notifications = await Notification.find({ user: req.user._id }).sort({
      createdAt: -1,
    });
    const unreadCount = notifications.filter((n) => !n.isRead).length;

    res.json({
      success: true,
      data: {
        unreadCount,
        notifications,
      },
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/dashboard/notifications/:id/read
const markNotificationRead = async (req, res, next) => {
  try {
    const notification = await Notification.findOneAndUpdate(
      { _id: req.params.id, user: req.user._id },
      { isRead: true },
      { new: true }
    );

    if (!notification) {
      res.status(404);
      throw new Error('Notification not found');
    }

    res.json({
      success: true,
      data: notification,
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/dashboard/notifications/read-all
const markAllNotificationsRead = async (req, res, next) => {
  try {
    await Notification.updateMany(
      { user: req.user._id, isRead: false },
      { isRead: true }
    );

    res.json({
      success: true,
      message: 'All notifications marked as read',
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getDashboardSummary,
  getProfile,
  updateProfile,
  getNotifications,
  markNotificationRead,
  markAllNotificationsRead,
};
