const mongoose = require('mongoose');
const LoanPrediction = require('../models/LoanPrediction');

const buildPredictionLookup = (id, userId) => {
  if (mongoose.Types.ObjectId.isValid(id)) {
    return { _id: id, user: userId };
  }
  return { assessmentCode: id, user: userId };
};

// GET /api/history
const getPredictionHistory = async (req, res, next) => {
  try {
    const records = await LoanPrediction.find({ user: req.user._id }).sort({
      createdAt: -1,
    });

    res.json({
      success: true,
      count: records.length,
      data: records,
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/history/:id
const getPredictionDetails = async (req, res, next) => {
  try {
    const record = await LoanPrediction.findOne(
      buildPredictionLookup(req.params.id, req.user._id)
    );

    if (!record) {
      res.status(404);
      throw new Error('Assessment history record not found');
    }

    res.json({
      success: true,
      data: record,
    });
  } catch (error) {
    next(error);
  }
};

// DELETE /api/history/:id
const deletePredictionRecord = async (req, res, next) => {
  try {
    const record = await LoanPrediction.findOneAndDelete(
      buildPredictionLookup(req.params.id, req.user._id)
    );

    if (!record) {
      res.status(404);
      throw new Error('Assessment history record not found');
    }

    res.json({
      success: true,
      message: 'Assessment record deleted',
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getPredictionHistory,
  getPredictionDetails,
  deletePredictionRecord,
};
