# CrediLens AI – Loan Prediction Backend (`loan_prediction_backend`)

Node.js, Express, and MongoDB (Mongoose) REST API backend for the **CrediLens AI Personal Loan Eligibility Prediction** Flutter app.

## Setup

```bash
cd loan_prediction_backend
cp .env.example .env
npm install
npm run dev
```

## API Modules

- **Auth (`/api/auth`)**: `POST /register`, `POST /login`, `POST /forgot-password`, `POST /verify-otp`, `POST /reset-password`, `POST /logout`
- **Dashboard (`/api/dashboard`)**: `GET /`, `GET /profile`, `PUT /profile`, `GET /notifications`, `PATCH /notifications/read-all`, `PATCH /notifications/:id/read`
- **Financial Info (`/api/financial-info`)**: `GET /`, `PUT /`, `PUT /personal-details`, `PUT /employment-details`, `PUT /monthly-income`, `PUT /existing-loans`, `PUT /credit-score`, `PUT /monthly-expenses`
- **Loan Requirement (`/api/loan-requirement`)**: `GET /`, `PUT /`, `PUT /amount`, `PUT /tenure`, `PUT /interest-rate`, `GET /summary`
- **AI Prediction (`/api/predictions`)**: `GET /confirmation`, `POST /run`, `GET /latest`, `GET /:id/explanation`, `GET /:id/suggestions`
- **EMI Calculator (`/api/emi`)**: `POST /calculate`, `GET /history`, `POST /affordability`
- **Assessment History (`/api/history`)**: `GET /`, `GET /:id`, `DELETE /:id`
- **Documents (`/api/documents`)**: `POST /upload`, `GET /`, `GET /:id`, `PATCH /:id/status`, `DELETE /:id`
- **Financial Guidance (`/api/guidance`)**: `GET /tips`, `GET /debt-management`
- **Settings (`/api/settings`)**: `GET /`, `PUT /`, `PUT /change-password`, `GET /privacy-policy`, `GET /terms`, `POST /support`, `GET /support`
