# Quiz App - Setup Guide

## 🎯 Complete Setup Instructions

This guide will walk you through setting up the entire quiz application from scratch.

## Prerequisites Installation

### 1. Install PostgreSQL

#### On Ubuntu/Debian:
```bash
sudo apt update
sudo apt install postgresql postgresql-contrib
sudo systemctl start postgresql
sudo systemctl enable postgresql
```

#### On macOS:
```bash
brew install postgresql
brew services start postgresql
```

#### On Windows:
Download and install from: https://www.postgresql.org/download/windows/

### 2. Install Node.js

```bash
# Using Node Version Manager (recommended)
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.0/install.sh | bash
nvm install 18
nvm use 18

# Or download from: https://nodejs.org/
```

### 3. Install Flutter

```bash
# Download Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# Verify installation
flutter doctor

# For permanent PATH (add to ~/.bashrc or ~/.zshrc)
echo 'export PATH="$PATH:/path/to/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
```

## Step-by-Step Setup

### Step 1: Database Configuration

```bash
# Connect to PostgreSQL
sudo -u postgres psql

# Create database and user
CREATE DATABASE quiz_app_db;
CREATE USER quiz_user WITH ENCRYPTED PASSWORD 'SecurePassword123!';
GRANT ALL PRIVILEGES ON DATABASE quiz_app_db TO quiz_user;

# Exit PostgreSQL
\q
```

### Step 2: Backend Setup

```bash
# Navigate to backend
cd /workspace/quiz_backend

# Install dependencies
npm install

# Install nodemon for development (optional)
npm install --save-dev nodemon
```

**Configure Environment Variables:**

Edit `/workspace/quiz_backend/.env`:

```env
PORT=3000
NODE_ENV=development

# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=quiz_app_db
DB_USER=quiz_user
DB_PASSWORD=SecurePassword123!

# JWT Configuration (change in production)
JWT_SECRET=super_secret_jwt_key_change_this_in_production_12345
JWT_EXPIRES_IN=7d

# OAuth Configuration (optional - leave blank for now)
GOOGLE_CLIENT_ID=
GOOGLE_CLIENT_SECRET=
FACEBOOK_APP_ID=
FACEBOOK_APP_SECRET=

# Frontend URL
FRONTEND_URL=http://localhost:5000

# API Rate Limiting
API_RATE_LIMIT=100
```

**Start the backend:**

```bash
# Development mode with auto-reload
npm run dev

# Or production mode
npm start
```

**Expected output:**
```
✅ Database connection established successfully.
✅ Database models synchronized.

🚀 Quiz App Backend Server Started
📍 Server running on port 3000
🔗 API URL: http://localhost:3000
🏥 Health check: http://localhost:3000/health
📚 Environment: development

✅ Ready to accept connections!
```

**Test the backend:**

Open browser and visit: `http://localhost:3000/health`

You should see:
```json
{
  "success": true,
  "message": "Quiz App API is running",
  "timestamp": "2024-..."
}
```

### Step 3: Create Initial App Record

Before using the Flutter app, create an app record in the database:

```bash
# Connect to database
psql -U quiz_user -d quiz_app_db

# Insert app record
INSERT INTO apps (app_id, app_name, package_name, domain, status)
VALUES (
  '00000000-0000-0000-0000-000000000001',
  'Quiz Master',
  'com.quizmaster.general',
  'quizmaster.local',
  'active'
);

# Verify
SELECT * FROM apps;

# Exit
\q
```

### Step 4: Add Sample Categories and Questions

```sql
-- Connect to database
psql -U quiz_user -d quiz_app_db

-- Add categories
INSERT INTO categories (category_id, app_id, name, description, is_active, sort_order)
VALUES
  (gen_random_uuid(), '00000000-0000-0000-0000-000000000001', 'General Knowledge', 'Test your general knowledge', true, 1),
  (gen_random_uuid(), '00000000-0000-0000-0000-000000000001', 'Science', 'Science questions', true, 2),
  (gen_random_uuid(), '00000000-0000-0000-0000-000000000001', 'History', 'Historical questions', true, 3);

-- Add sample questions (replace CATEGORY_ID with actual UUID from above)
INSERT INTO questions (
  question_id, app_id, category_id, question_type,
  question_text, options, correct_answer, difficulty, points, time_limit, is_active
) VALUES
  (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000001',
    (SELECT category_id FROM categories WHERE name = 'General Knowledge' LIMIT 1),
    'multiple_choice',
    'What is the capital of France?',
    '["London", "Berlin", "Paris", "Madrid"]',
    'Paris',
    'easy',
    10,
    30,
    true
  ),
  (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000001',
    (SELECT category_id FROM categories WHERE name = 'Science' LIMIT 1),
    'multiple_choice',
    'What is the chemical symbol for water?',
    '["H2O", "CO2", "O2", "N2"]',
    'H2O',
    'easy',
    10,
    30,
    true
  ),
  (
    gen_random_uuid(),
    '00000000-0000-0000-0000-000000000001',
    (SELECT category_id FROM categories WHERE name = 'General Knowledge' LIMIT 1),
    'true_false',
    'The Great Wall of China is visible from space.',
    '["True", "False"]',
    'False',
    'medium',
    10,
    20,
    true
  );

-- Verify
SELECT COUNT(*) FROM questions;

-- Exit
\q
```

### Step 5: Flutter Setup

```bash
# Navigate to Flutter app
cd /workspace/quiz_app

# Get dependencies
flutter pub get

# Verify Flutter installation
flutter doctor
```

**Configure API endpoint:**

Edit `/workspace/quiz_app/lib/config/app_config.dart`:

```dart
class AppConfig {
  // IMPORTANT: Change this based on your setup
  static const String apiBaseUrl = 'http://localhost:3000/api';
  
  // Use this for Android emulator:
  // static const String apiBaseUrl = 'http://10.0.2.2:3000/api';
  
  // Use this for physical device (replace with your computer's IP):
  // static const String apiBaseUrl = 'http://192.168.1.100:3000/api';
  
  static const String appId = '00000000-0000-0000-0000-000000000001';
  static const String appName = 'Quiz Master';
  static const String packageName = 'com.quizmaster.general';
  
  // ... rest of the config
}
```

**Run the app:**

```bash
# For Web (Chrome)
flutter run -d chrome

# For Android (emulator or device)
flutter run

# For production build
flutter build apk --release
```

### Step 6: Test the Complete Flow

1. **Register a new account**
   - Open the app
   - Click "Don't have an account? Register"
   - Fill in email, username, and password
   - Click "Register"

2. **Login**
   - Enter your credentials
   - Click "Login"

3. **Explore the app**
   - View your profile (coins, level, lives)
   - Select a quiz mode (e.g., "Daily Quiz")
   - Answer questions
   - See your score and rewards
   - Check the leaderboard

## 🔧 Troubleshooting

### Backend Issues

**Error: "Unable to connect to the database"**
```bash
# Check PostgreSQL is running
sudo systemctl status postgresql

# Start PostgreSQL if stopped
sudo systemctl start postgresql

# Check database exists
psql -U postgres -l
```

**Error: "Port 3000 is already in use"**
```bash
# Find process using port 3000
lsof -i :3000

# Kill the process
kill -9 <PID>

# Or change port in .env
PORT=3001
```

**Error: "JWT_SECRET is required"**
- Make sure `.env` file exists in `quiz_backend/`
- Verify `JWT_SECRET` is set in `.env`

### Flutter Issues

**Error: "Failed to connect to /localhost:3000"**

For Android emulator, use:
```dart
static const String apiBaseUrl = 'http://10.0.2.2:3000/api';
```

For physical device, use your computer's IP:
```bash
# Find your IP
ifconfig | grep inet  # Linux/Mac
ipconfig               # Windows

# Use in app_config.dart
static const String apiBaseUrl = 'http://192.168.1.100:3000/api';
```

**Error: "No questions available"**
- Make sure you added sample questions to the database
- Check backend logs for errors
- Verify the app_id matches in both backend database and Flutter config

### CORS Issues

If you see CORS errors in browser console:

Edit `quiz_backend/src/server.js`:
```javascript
app.use(cors({
  origin: '*', // Allow all origins (for development only)
  credentials: true
}));
```

## 📊 Verify Everything Works

### Check Backend Health
```bash
curl http://localhost:3000/health
```

### Check Database
```bash
psql -U quiz_user -d quiz_app_db -c "SELECT COUNT(*) FROM questions;"
```

### Check Flutter Connection
```bash
# From Flutter app directory
flutter run -d chrome
# Try registering and logging in
```

## 🎉 Success!

If you can:
1. ✅ Register a new account
2. ✅ Login successfully
3. ✅ See your profile with stats
4. ✅ Start a quiz and answer questions
5. ✅ See your score and earn coins
6. ✅ View the leaderboard

**Congratulations! Your quiz app is fully functional!**

## 🚀 Next Steps

1. **Add More Questions**: Populate your database with more questions
2. **Customize Theme**: Edit colors in `app_config.dart`
3. **Add OAuth**: Integrate Google/Facebook sign-in
4. **Deploy**: Host on VPS or cloud provider
5. **Monetize**: Integrate ad networks (AppLovin MAX, Unity Ads)

## 📚 Additional Resources

- Backend API Documentation: `quiz_backend/README.md`
- Full Project Analysis: `QUIZ_APP_ANALYSIS.md`
- Flutter Documentation: https://docs.flutter.dev
- Node.js Documentation: https://nodejs.org/docs

---

Need help? Review the `QUIZ_APP_ANALYSIS.md` for comprehensive details!
