const GuidanceArticle = require('../models/GuidanceArticle');

// GET /api/guidance/tips
const getFinancialTips = async (req, res, next) => {
  try {
    const tips = await GuidanceArticle.find({ type: 'financial_tip' }).sort({
      createdAt: 1,
    });
    res.json({ success: true, count: tips.length, data: tips });
  } catch (error) {
    next(error);
  }
};

// GET /api/guidance/debt-management
const getDebtManagementSuggestions = async (req, res, next) => {
  try {
    const suggestions = await GuidanceArticle.find({
      type: 'debt_management',
    }).sort({ createdAt: 1 });
    res.json({ success: true, count: suggestions.length, data: suggestions });
  } catch (error) {
    next(error);
  }
};

// POST /api/guidance
const createGuidanceArticle = async (req, res, next) => {
  try {
    const { type, title, category, summary, actionPoint } = req.body;
    if (!type || !title || !category || !summary || !actionPoint) {
      res.status(400);
      throw new Error(
        'type, title, category, summary, and actionPoint are required'
      );
    }

    const article = await GuidanceArticle.create({
      type,
      title,
      category,
      summary,
      actionPoint,
    });

    res.status(201).json({
      success: true,
      message: 'Guidance article created',
      data: article,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getFinancialTips,
  getDebtManagementSuggestions,
  createGuidanceArticle,
};
