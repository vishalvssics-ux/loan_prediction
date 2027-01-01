# How to Run CrediLens AI (Complete Setup Guide)

This guide walks a **new user** through setting up the environment, installing all Node.js, Python ML, and Flutter packages, configuring `.env`, and running the entire application.

---

## Prerequisites

Install these before starting:

1. **Node.js** (v18+ recommended, LTS) — [nodejs.org](https://nodejs.org/)
2. **Python** (v3.10 – v3.12 recommended) — [python.org](https://www.python.org/downloads/) *(check **"Add Python to PATH"** on Windows)*
3. **MongoDB** — either:
   - **Local:** MongoDB Community Server ([mongodb.com/try/download/community](https://www.mongodb.com/try/download/community)), **or**
   - **Cloud:** Free MongoDB Atlas cluster ([mongodb.com/cloud/atlas](https://www.mongodb.com/cloud/atlas))
4. **Flutter SDK** (Dart `^3.14.0` for the frontend) — [docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install)

---

## Step 1: Open the Backend Folder & Create `.env`

```powershell
cd loan_prediction_backend
```

Copy `.env.example` to `.env`:

- **Windows PowerShell:**
  ```powershell
  Copy-Item .env.example .env
  ```
- **Windows CMD:**
  ```cmd
  copy .env.example .env
  ```
- **macOS / Linux:**
  ```bash
  cp .env.example .env
  ```

Open `.env` and configure your values:

```env
PORT=5000
NODE_ENV=development
MONGO_URI=mongodb://127.0.0.1:27017/loan_prediction_db
JWT_SECRET=replace_with_a_strong_random_secret
JWT_EXPIRES_IN=7d
```

> **Using MongoDB Atlas?** Replace `MONGO_URI` with your Atlas connection string:
> ```env
> MONGO_URI=mongodb+srv://<username>:<password>@cluster0.xxxxx.mongodb.net/loan_prediction_db?retryWrites=true&w=majority
> ```
>
> **Using Local MongoDB on Windows?** Make sure the service is running:
> ```powershell
> Get-Service MongoDB
> ```

---

## Step 2: Install Node.js Backend Packages

Inside `loan_prediction_backend/`:

- **Windows PowerShell (recommended if `npm.ps1` is blocked):**
  ```powershell
  npm.cmd install
  ```
- **CMD / macOS / Linux:**
  ```bash
  npm install
  ```

---

## Step 3: Set Up Python Virtual Environment (`venv`) & Install ML Packages

The backend uses a trained **XGBoost** ML model (`ml_model/best_loan_model.joblib`) via Python (`ml_model/predict.py`). Create a virtual environment inside `loan_prediction_backend/venv` and install all dependencies from `ml_model/requirements.txt`.

### Windows (PowerShell)
```powershell
python -m venv venv
.\venv\Scripts\python.exe -m pip install --upgrade pip
.\venv\Scripts\python.exe -m pip install -r ml_model\requirements.txt
```

> **Note:** Using `.\venv\Scripts\python.exe` directly avoids PowerShell script execution policy errors (you don't even need to run `Activate.ps1`).

### Windows (Command Prompt / CMD)
```cmd
python -m venv venv
venv\Scripts\activate.bat
pip install -r ml_model\requirements.txt
```

### macOS / Linux
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r ml_model/requirements.txt
```

Packages installed from `ml_model/requirements.txt`:
- `numpy`
- `pandas`
- `scikit-learn`
- `joblib`
- `xgboost`


---

## Step 4: Verify (or Retrain) the ML Model

The trained model is already included at `ml_model/best_loan_model.joblib`, so you **do not** need to retrain to run the app.

If you ever want to regenerate the dataset (`10,000 rows`) and retrain all 6 ML algorithms from scratch:

```powershell
# From loan_prediction_backend/
.\venv\Scripts\python.exe ml_model\generate_dataset.py
.\venv\Scripts\python.exe ml_model\train_model.py
```

This updates:
- `ml_model/loan_dataset.csv`
- `ml_model/best_loan_model.joblib`
- `ml_model/model_metrics.json`
- `ml_model/model_info.txt`

*(Tip: The backend automatically looks for `loan_prediction_backend/venv`. If your Python executable is elsewhere, you can set `PYTHON_PATH=/path/to/python` in `.env`.)*

---

## Step 5: Start the Backend Server

Inside `loan_prediction_backend/`:

```powershell
# Development (auto-reload with nodemon)
npm.cmd run dev

# Or production / standard start
node src/server.js
```

You should see:
```text
MongoDB connected: 127.0.0.1
CrediLens AI Backend running on http://localhost:5000
```

Verify in your browser:
- `http://localhost:5000/api/health` → returns `{"success": true, "service": "loan_prediction_backend", "status": "OK", ...}`

---

## Step 6: Run the Flutter Frontend (`loan-prediction-master`)

Open a **second terminal**:

```powershell
cd loan-prediction-master
flutter pub get
```

Run on your preferred device:

- **Chrome (Web — fastest preview):**
  ```powershell
  flutter run -d chrome
  ```
- **Windows Desktop:**
  ```powershell
  flutter run -d windows
  ```
- **Edge (Web):**
  ```powershell
  flutter run -d edge
  ```
- **Android Emulator:**
  ```powershell
  flutter run
  ```
- **Physical Phone (use your PC's local IP address):**
  ```powershell
  flutter run --dart-define=API_BASE_URL=http://<YOUR_PC_LAN_IP>:5000/api
  ```

---

## Quick Troubleshooting

| Issue | Fix |
| :--- | :--- |
| `npm.ps1 cannot be loaded because running scripts is disabled` | Use `npm.cmd` instead of `npm` in PowerShell (or run commands in CMD). |
| `MongoDB connection error` | Start the local `MongoDB` service, or check your `MONGO_URI` username, password, and IP whitelist in MongoDB Atlas. |
| `ML model unavailable, falling back to rule-based engine` | Make sure `venv` exists and `pip install -r ml_model\requirements.txt` completed without errors. |
| `flutter is not recognized` | Close and reopen your terminal after installing Flutter so it picks up the updated `PATH`. |
| First prediction takes ~10–15 seconds | Normal cold-start import time for `xgboost`/`scikit-learn` on Windows (backend uses a 30s timeout). |
| `Don't push venv/ or .env to GitHub` | Keep `venv/` and `.env` local — every user creates their own `.env` and `venv` using Steps 1 & 3. |

---

## Quick Summary (Copy-Paste)

**Terminal 1 — Backend + ML Env:**
```powershell
cd loan_prediction_backend
Copy-Item .env.example .env
npm.cmd install
python -m venv venv
.\venv\Scripts\python.exe -m pip install -r ml_model\requirements.txt
npm.cmd run dev
```

**Terminal 2 — Frontend:**
```powershell
cd loan-prediction-master
flutter pub get
flutter run -d chrome
```
