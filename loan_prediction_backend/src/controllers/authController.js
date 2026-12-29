const User = require('../models/User');
const FinancialProfile = require('../models/FinancialProfile');
const LoanRequirement = require('../models/LoanRequirement');
const generateToken = require('../utils/generateToken');

const sanitizeUser = (user) => ({
  id: user._id,
  fullName: user.fullName,
  email: user.email,
  phone: user.phone,
  city: user.city,
  panNumber: user.panNumber,
  kycStatus: user.kycStatus,
  settings: user.settings,
  createdAt: user.createdAt,
});

// POST /api/auth/register
const register = async (req, res, next) => {
  try {
    const { fullName, email, phone, password, city, panNumber } = req.body;

    if (!fullName || !email || !password) {
      res.status(400);
      throw new Error('fullName, email, and password are required');
    }

    const existing = await User.findOne({ email: email.toLowerCase().trim() });
    if (existing) {
      res.status(409);
      throw new Error('An account with this email already exists');
    }

    const user = await User.create({
      fullName,
      email,
      phone: phone || '',
      password,
      city: city || '',
      panNumber: panNumber || '',
    });

    await Promise.all([
      FinancialProfile.create({ user: user._id }),
      LoanRequirement.create({ user: user._id }),
    ]);

    res.status(201).json({
      success: true,
      message: 'Registration successful',
      data: {
        user: sanitizeUser(user),
        token: generateToken(user._id),
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/login
const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      res.status(400);
      throw new Error('Email and password are required');
    }

    const user = await User.findOne({ email: email.toLowerCase().trim() });
    if (!user || !(await user.matchPassword(password))) {
      res.status(401);
      throw new Error('Invalid email or password');
    }

    res.json({
      success: true,
      message: 'Login successful',
      data: {
        user: sanitizeUser(user),
        token: generateToken(user._id),
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/forgot-password
const forgotPassword = async (req, res, next) => {
  try {
    const { email } = req.body;
    if (!email) {
      res.status(400);
      throw new Error('Email is required');
    }

    const user = await User.findOne({ email: email.toLowerCase().trim() });
    if (!user) {
      res.status(404);
      throw new Error('No account found with this email');
    }

    const otp = String(Math.floor(100000 + Math.random() * 900000));
    user.resetOtp = otp;
    user.resetOtpExpiresAt = new Date(Date.now() + 10 * 60 * 1000);
    user.isOtpVerified = false;
    await user.save();

    res.json({
      success: true,
      message: 'Verification OTP generated and sent',
      data: {
        email: user.email,
        expiresInMinutes: 10,
        ...(process.env.NODE_ENV !== 'production' ? { devOtp: otp } : {}),
      },
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/verify-otp
const verifyOtp = async (req, res, next) => {
  try {
    const { email, otp } = req.body;
    if (!email || !otp) {
      res.status(400);
      throw new Error('Email and OTP are required');
    }

    const user = await User.findOne({ email: email.toLowerCase().trim() });
    if (
      !user ||
      !user.resetOtp ||
      user.resetOtp !== String(otp).trim() ||
      !user.resetOtpExpiresAt ||
      user.resetOtpExpiresAt < new Date()
    ) {
      res.status(400);
      throw new Error('Invalid or expired OTP');
    }

    user.isOtpVerified = true;
    await user.save();

    res.json({
      success: true,
      message: 'OTP verified successfully',
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/reset-password
const resetPassword = async (req, res, next) => {
  try {
    const { email, newPassword } = req.body;
    if (!email || !newPassword || newPassword.length < 6) {
      res.status(400);
      throw new Error('Valid email and newPassword (min 6 chars) are required');
    }

    const user = await User.findOne({ email: email.toLowerCase().trim() });
    if (!user || !user.isOtpVerified) {
      res.status(400);
      throw new Error('OTP verification is required before resetting password');
    }

    user.password = newPassword;
    user.resetOtp = null;
    user.resetOtpExpiresAt = null;
    user.isOtpVerified = false;
    await user.save();

    res.json({
      success: true,
      message: 'Password reset successful. Please sign in.',
    });
  } catch (error) {
    next(error);
  }
};

// POST /api/auth/logout
const logout = async (req, res) => {
  res.json({
    success: true,
    message: 'Logged out successfully',
  });
};

module.exports = {
  register,
  login,
  forgotPassword,
  verifyOtp,
  resetPassword,
  logout,
};
