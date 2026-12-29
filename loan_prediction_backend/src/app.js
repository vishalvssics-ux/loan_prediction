const path = require('path');
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');

const authRoutes = require('./routes/authRoutes');
const dashboardRoutes = require('./routes/dashboardRoutes');
const financialInfoRoutes = require('./routes/financialInfoRoutes');
const loanRequirementRoutes = require('./routes/loanRequirementRoutes');
const predictionRoutes = require('./routes/predictionRoutes');
const emiRoutes = require('./routes/emiRoutes');
const historyRoutes = require('./routes/historyRoutes');
const documentRoutes = require('./routes/documentRoutes');
const guidanceRoutes = require('./routes/guidanceRoutes');
const settingsRoutes = require('./routes/settingsRoutes');
const { notFound, errorHandler } = require('./middleware/errorMiddleware');

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
if (process.env.NODE_ENV !== 'test') {
  app.use(morgan('dev'));
}

// Serve uploaded documents
app.use('/uploads', express.static(path.join(__dirname, '..', 'uploads')));

// Health check
app.get('/api/health', (req, res) => {
  res.json({
    success: true,
    service: 'loan_prediction_backend',
    status: 'OK',
    timestamp: new Date().toISOString(),
  });
});

// Mount all 10 module routes
app.use('/api/auth', authRoutes);
app.use('/api/dashboard', dashboardRoutes);
app.use('/api/financial-info', financialInfoRoutes);
app.use('/api/loan-requirement', loanRequirementRoutes);
app.use('/api/predictions', predictionRoutes);
app.use('/api/emi', emiRoutes);
app.use('/api/history', historyRoutes);
app.use('/api/documents', documentRoutes);
app.use('/api/guidance', guidanceRoutes);
app.use('/api/settings', settingsRoutes);

app.use(notFound);
app.use(errorHandler);

module.exports = app;
