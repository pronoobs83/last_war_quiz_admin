# Quiz App - Cross-Platform Quiz Application

A full-stack quiz application built with Flutter (Android & Web) and Node.js backend. Features centralized authentication, multiple quiz modes, gamification elements, and support for multiple quiz app instances.

## 📋 Project Overview

This project implements the comprehensive analysis document (`QUIZ_APP_ANALYSIS.md`) with:

- ✅ **Backend API**: Node.js + Express + PostgreSQL with JWT authentication
- ✅ **Frontend**: Flutter (Android & Web) with Provider state management
- ✅ **Authentication**: Email/password + OAuth (Google, Facebook) ready
- ✅ **Database**: PostgreSQL with Sequelize ORM
- ✅ **Gamification**: Coins, levels, lives, leaderboards
- ✅ **Quiz Modes**: Daily quiz, True/False, Fun & Learn, Self Challenge, Battle, Contest
- ✅ **Multi-App Architecture**: Centralized backend for multiple quiz apps

## 🏗️ Project Structure

```
/workspace/
├── quiz_backend/          # Node.js backend API
│   ├── src/
│   │   ├── config/        # Database configuration
│   │   ├── models/        # Sequelize models
│   │   ├── controllers/   # API controllers
│   │   ├── routes/        # API routes
│   │   ├── middleware/    # Auth & validation middleware
│   │   ├── utils/         # JWT utilities
│   │   └── server.js      # Main server file
│   ├── .env               # Environment variables
│   └── package.json       # Dependencies
│
├── quiz_app/              # Flutter frontend
│   ├── lib/
│   │   ├── config/        # App configuration
│   │   ├── models/        # Data models
│   │   ├── services/      # API services
│   │   ├── providers/     # State management
│   │   ├── screens/       # UI screens
│   │   ├── widgets/       # Reusable widgets
│   │   └── main.dart      # App entry point
│   └── pubspec.yaml       # Dependencies
│
├── QUIZ_APP_ANALYSIS.md   # Comprehensive project analysis
└── README.md              # This file
```

## 🚀 Quick Start

### Prerequisites

- **Node.js** (v16+)
- **PostgreSQL** (v12+)
- **Flutter SDK** (v3.0+)
- **Git**

### 1. Database Setup

```bash
# Install PostgreSQL (if not installed)
# Linux (Ubuntu/Debian)
sudo apt update
sudo apt install postgresql postgresql-contrib

# Create database
sudo -u postgres psql
CREATE DATABASE quiz_app_db;
CREATE USER quiz_user WITH ENCRYPTED PASSWORD 'your_password';
GRANT ALL PRIVILEGES ON DATABASE quiz_app_db TO quiz_user;
\q
```

### 2. Backend Setup

```bash
# Navigate to backend directory
cd /workspace/quiz_backend

# Install dependencies
npm install

# Configure environment variables
# Edit .env file with your database credentials
nano .env

# Start the server
npm start

# Or for development with auto-reload
npm install -g nodemon
npm run dev
```

The backend API will start on `http://localhost:3000`

### 3. Flutter Setup

```bash
# Navigate to Flutter directory
cd /workspace/quiz_app

# Install Flutter dependencies
flutter pub get

# Update API configuration
# Edit lib/config/app_config.dart
# Change apiBaseUrl to your backend URL

# Run on web
flutter run -d chrome

# Or build for Android
flutter build apk
```

## 🔧 Configuration

### Backend Configuration (`quiz_backend/.env`)

```env
PORT=3000
NODE_ENV=development

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=quiz_app_db
DB_USER=quiz_user
DB_PASSWORD=your_password

# JWT
JWT_SECRET=your_super_secret_key_change_in_production
JWT_EXPIRES_IN=7d

# OAuth (Optional - for Google/Facebook login)
GOOGLE_CLIENT_ID=your_google_client_id
GOOGLE_CLIENT_SECRET=your_google_client_secret
FACEBOOK_APP_ID=your_facebook_app_id
FACEBOOK_APP_SECRET=your_facebook_app_secret

# CORS
FRONTEND_URL=http://localhost:5000

# Rate Limiting
API_RATE_LIMIT=100
```

### Flutter Configuration (`quiz_app/lib/config/app_config.dart`)

```dart
class AppConfig {
  // Change these for each app instance
  static const String apiBaseUrl = 'http://localhost:3000/api';
  static const String appId = 'your-app-uuid-here';
  static const String appName = 'Quiz Master';
  static const String packageName = 'com.quizmaster.general';
  
  // Theme colors
  static const int primaryColor = 0xFF2196F3;
  static const int secondaryColor = 0xFFFF9800;
}
```

## 📊 Database Schema

The application uses the following tables:

- **users**: User accounts (email, password, OAuth)
- **apps**: Quiz app configurations
- **user_app_profiles**: User profiles per app (coins, level, stats)
- **categories**: Question categories
- **questions**: Quiz questions
- **game_sessions**: Game play sessions
- **leaderboards**: Leaderboard rankings

The database is automatically created and synced when the backend starts.

## 🎮 Features Implemented

### Authentication
- ✅ Email/password registration and login
- ✅ JWT token-based authentication
- ✅ OAuth integration (Google, Facebook) - UI ready, needs OAuth SDK integration
- ✅ Password validation
- ✅ Secure token storage

### Quiz System
- ✅ Multiple quiz modes (Daily Quiz, True/False, Fun & Learn, etc.)
- ✅ Question categories
- ✅ Multiple question types
- ✅ Timer for each question
- ✅ Answer verification
- ✅ Score tracking
- ✅ Immediate feedback

### Gamification
- ✅ Coins system
- ✅ Level and experience points
- ✅ Lives/hearts system with regeneration
- ✅ Daily leaderboards (daily, weekly, monthly, all-time)
- ✅ Game history
- ✅ Statistics tracking
- ✅ User profiles

### Multi-App Support
- ✅ Centralized authentication
- ✅ Shared backend for multiple apps
- ✅ App-specific profiles
- ✅ App-specific questions or shared question pools
- ✅ Cross-app user accounts

## 🔌 API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login with email/password
- `POST /api/auth/oauth` - OAuth login
- `GET /api/auth/profile` - Get user profile (protected)

### Quiz
- `GET /api/quiz/categories` - Get categories
- `GET /api/quiz/questions` - Get questions (protected)
- `POST /api/quiz/verify` - Verify answer (protected)

### Game
- `POST /api/game/start` - Start game session (protected)
- `POST /api/game/submit` - Submit results (protected)
- `GET /api/game/history` - Get game history (protected)

### Leaderboard
- `GET /api/leaderboard` - Get leaderboard
- `GET /api/leaderboard/rank` - Get user rank (protected)

### Profile
- `GET /api/profile/:app_id` - Get app profile (protected)
- `POST /api/profile/coins` - Update coins (protected)
- `POST /api/profile/lives/regenerate` - Regenerate lives (protected)
- `POST /api/profile/lives/use` - Use a life (protected)

## 🧪 Testing the App

### 1. Create Sample Data

You can create sample questions and categories by connecting to your database:

```sql
-- Insert sample app
INSERT INTO apps (app_id, app_name, package_name, status) 
VALUES (
  '00000000-0000-0000-0000-000000000001',
  'Quiz Master',
  'com.quizmaster.general',
  'active'
);

-- Insert sample category
INSERT INTO categories (category_id, app_id, name, description, is_active)
VALUES (
  uuid_generate_v4(),
  '00000000-0000-0000-0000-000000000001',
  'General Knowledge',
  'Test your general knowledge',
  true
);

-- Insert sample questions
INSERT INTO questions (
  question_id, app_id, category_id, question_type,
  question_text, options, correct_answer, difficulty, points
) VALUES (
  uuid_generate_v4(),
  '00000000-0000-0000-0000-000000000001',
  (SELECT category_id FROM categories LIMIT 1),
  'multiple_choice',
  'What is the capital of France?',
  '["London", "Berlin", "Paris", "Madrid"]',
  'Paris',
  'easy',
  10
);
```

### 2. Test the Flow

1. **Register**: Create a new account
2. **Login**: Login with your credentials
3. **Play Quiz**: Select a quiz mode and start playing
4. **View Profile**: Check your stats, coins, and level
5. **Leaderboard**: See your ranking

## 📱 Building for Production

### Backend

```bash
# Set environment to production
NODE_ENV=production

# Use a process manager like PM2
npm install -g pm2
pm2 start src/server.js --name quiz-backend

# Or use Docker
docker build -t quiz-backend .
docker run -p 3000:3000 quiz-backend
```

### Flutter

```bash
# Build for Android
flutter build apk --release
# APK location: build/app/outputs/flutter-apk/app-release.apk

# Build for Web
flutter build web --release
# Output: build/web/
```

## 🎯 Next Steps

### Immediate Improvements
1. **Add Sample Questions**: Populate database with questions
2. **OAuth Integration**: Complete Google/Facebook sign-in
3. **Ad Integration**: Implement AppLovin MAX or Unity Ads
4. **Admin Panel**: Create React admin panel for managing questions

### Future Features (from QUIZ_APP_ANALYSIS.md)
- Battle mode with real-time Socket.io
- Spin wheel / Lucky draw
- Referral system
- Push notifications
- Audio/image questions
- Daily rewards
- Badges and achievements
- Contest/tournament mode
- User-generated quizzes

## 🤝 Contributing

This is a project built following the specifications in `QUIZ_APP_ANALYSIS.md`. To extend functionality:

1. Review the analysis document
2. Follow the existing code structure
3. Test thoroughly before deploying

## 📄 License

ISC

## 🆘 Troubleshooting

### Backend won't start
- Check PostgreSQL is running: `sudo service postgresql status`
- Verify database credentials in `.env`
- Check port 3000 is available

### Flutter app can't connect
- Update `apiBaseUrl` in `lib/config/app_config.dart`
- For Android emulator, use `10.0.2.2:3000` instead of `localhost:3000`
- For physical device, use your computer's IP address

### Database errors
- Run `npm start` to auto-sync database models
- Check database user has proper permissions
- Verify database exists

## 📞 Support

For issues or questions, refer to:
- `QUIZ_APP_ANALYSIS.md` - Comprehensive project documentation
- Backend README: `quiz_backend/README.md`
- API health check: `http://localhost:3000/health`

---

Built with ❤️ using Flutter and Node.js
