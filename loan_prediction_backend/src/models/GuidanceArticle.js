const mongoose = require('mongoose');

const guidanceArticleSchema = new mongoose.Schema(
  {
    type: {
      type: String,
      enum: ['financial_tip', 'debt_management'],
      required: true,
      index: true,
    },
    title: { type: String, required: true, trim: true },
    category: { type: String, required: true, trim: true },
    summary: { type: String, required: true },
    actionPoint: { type: String, required: true },
  },
  { timestamps: true }
);

module.exports = mongoose.model('GuidanceArticle', guidanceArticleSchema);
