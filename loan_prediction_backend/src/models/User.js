const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSettingsSchema = new mongoose.Schema(
  {
    pushNotifications: { type: Boolean, default: true },
    emailAlerts: { type: Boolean, default: true },
    biometricLogin: { type: Boolean, default: false },
    aiInsightsSharing: { type: Boolean, default: true },
  },
  { _id: false }
);

const userSchema = new mongoose.Schema(
  {
    fullName: { type: String, required: true, trim: true },
    email: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
    },
    phone: { type: String, default: '', trim: true },
    password: { type: String, required: true, minlength: 6 },
    city: { type: String, default: 'Bengaluru', trim: true },
    panNumber: { type: String, default: '', uppercase: true, trim: true },
    kycStatus: {
      type: String,
      enum: ['Pending', 'Verified', 'Rejected'],
      default: 'Verified',
    },
    resetOtp: { type: String, default: null },
    resetOtpExpiresAt: { type: Date, default: null },
    isOtpVerified: { type: Boolean, default: false },
    settings: { type: userSettingsSchema, default: () => ({}) },
  },
  { timestamps: true }
);

userSchema.pre('save', async function hashPassword(next) {
  if (!this.isModified('password')) return next();
  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
  next();
});

userSchema.methods.matchPassword = async function matchPassword(enteredPassword) {
  return bcrypt.compare(enteredPassword, this.password);
};

module.exports = mongoose.model('User', userSchema);
