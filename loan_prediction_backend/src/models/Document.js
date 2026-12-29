const mongoose = require('mongoose');

const documentSchema = new mongoose.Schema(
  {
    user: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    title: { type: String, required: true, trim: true },
    category: {
      type: String,
      enum: [
        'Identity Proof',
        'Address Proof',
        'Income Proof',
        'Financial Proof',
        'Other',
      ],
      default: 'Income Proof',
    },
    fileName: { type: String, required: true, trim: true },
    fileUrl: { type: String, default: '' },
    mimeType: { type: String, default: 'application/pdf' },
    fileSize: { type: String, default: '0 KB' },
    status: {
      type: String,
      enum: ['Pending Review', 'Verified', 'Rejected'],
      default: 'Pending Review',
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Document', documentSchema);
