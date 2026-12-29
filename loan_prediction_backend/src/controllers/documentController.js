const Document = require('../models/Document');
const Notification = require('../models/Notification');

const formatBytes = (bytes) => {
  if (!bytes || bytes <= 0) return '0 KB';
  if (bytes < 1024 * 1024) return `${Math.max(1, Math.round(bytes / 1024))} KB`;
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
};

// POST /api/documents/upload
const uploadDocument = async (req, res, next) => {
  try {
    const { title, category, fileName, fileSize, fileUrl, mimeType } = req.body;

    if (!req.file && (!title || !fileName)) {
      res.status(400);
      throw new Error('Either an uploaded file or title and fileName are required');
    }

    const doc = await Document.create({
      user: req.user._id,
      title: title || req.file.originalname,
      category: category || 'Other',
      fileName: req.file ? req.file.originalname : fileName,
      fileUrl: req.file ? `/uploads/${req.file.filename}` : fileUrl || '',
      mimeType: req.file ? req.file.mimetype : mimeType || '',
      fileSize: req.file ? formatBytes(req.file.size) : fileSize || '0 KB',
      status: 'Pending Review',
    });

    await Notification.create({
      user: req.user._id,
      title: 'Document Uploaded',
      message: `${doc.title} (${doc.category}) has been uploaded for review.`,
      category: 'Documents',
    });

    res.status(201).json({
      success: true,
      message: 'Document uploaded successfully',
      data: doc,
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/documents
const getDocuments = async (req, res, next) => {
  try {
    const documents = await Document.find({ user: req.user._id }).sort({
      createdAt: -1,
    });

    res.json({
      success: true,
      count: documents.length,
      data: documents,
    });
  } catch (error) {
    next(error);
  }
};

// GET /api/documents/:id
const getDocumentById = async (req, res, next) => {
  try {
    const document = await Document.findOne({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!document) {
      res.status(404);
      throw new Error('Document not found');
    }

    res.json({
      success: true,
      data: document,
    });
  } catch (error) {
    next(error);
  }
};

// PATCH /api/documents/:id/status
const updateDocumentStatus = async (req, res, next) => {
  try {
    const { status } = req.body;
    const document = await Document.findOneAndUpdate(
      { _id: req.params.id, user: req.user._id },
      { status },
      { new: true, runValidators: true }
    );

    if (!document) {
      res.status(404);
      throw new Error('Document not found');
    }

    res.json({
      success: true,
      message: 'Document status updated',
      data: document,
    });
  } catch (error) {
    next(error);
  }
};

// DELETE /api/documents/:id
const deleteDocument = async (req, res, next) => {
  try {
    const document = await Document.findOneAndDelete({
      _id: req.params.id,
      user: req.user._id,
    });

    if (!document) {
      res.status(404);
      throw new Error('Document not found');
    }

    res.json({
      success: true,
      message: 'Document deleted successfully',
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  uploadDocument,
  getDocuments,
  getDocumentById,
  updateDocumentStatus,
  deleteDocument,
};
