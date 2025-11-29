# Quiz App Backend

Backend API for the Quiz App - A multi-platform quiz application supporting Android and Web.

## Features

- 🔐 **Authentication**: Email/password and OAuth (Google, Facebook)
- 🎮 **Quiz System**: Multiple question types, categories, and difficulty levels
- 🏆 **Gamification**: Coins, levels, lives, leaderboards
- 🎯 **Game Modes**: Daily quiz, battles, contests, and more
- 🔄 **Multi-App Support**: Centralized backend for multiple quiz apps
- 📊 **Analytics**: Game sessions, statistics, and leaderboards

## Tech Stack

- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: PostgreSQL with Sequelize ORM
- **Authentication**: JWT + OAuth
- **Security**: Helmet, CORS, Rate Limiting

## Getting Started

### Prerequisites

- Node.js (v16 or higher)
- PostgreSQL (v12 or higher)
- npm or yarn

### Installation

1. Install dependencies:
```bash
npm install
```

2. Configure environment variables:
```bash
cp .env.example .env
# Edit .env with your database credentials and API keys
```

3. Create PostgreSQL database:
```sql
CREATE DATABASE quiz_app_db;
```

4. Start the server:
```bash
# Development
npm run dev

# Production
npm start
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login with email/password
- `POST /api/auth/oauth` - OAuth login (Google/Facebook)
- `GET /api/auth/profile` - Get user profile (protected)

### Quiz
- `GET /api/quiz/categories` - Get quiz categories
- `GET /api/quiz/questions` - Get quiz questions (protected)
- `POST /api/quiz/verify` - Verify answer (protected)

### Game
- `POST /api/game/start` - Start game session (protected)
- `POST /api/game/submit` - Submit game results (protected)
- `GET /api/game/history` - Get game history (protected)

### Leaderboard
- `GET /api/leaderboard` - Get leaderboard
- `GET /api/leaderboard/rank` - Get user rank (protected)

### Profile
- `GET /api/profile/:app_id` - Get app-specific profile (protected)
- `POST /api/profile/coins` - Update coins (protected)
- `POST /api/profile/lives/regenerate` - Regenerate lives (protected)
- `POST /api/profile/lives/use` - Use a life (protected)

## Environment Variables

```env
PORT=3000
NODE_ENV=development

DB_HOST=localhost
DB_PORT=5432
DB_NAME=quiz_app_db
DB_USER=postgres
DB_PASSWORD=your_password

JWT_SECRET=your_jwt_secret
JWT_EXPIRES_IN=7d

GOOGLE_CLIENT_ID=your_google_client_id
GOOGLE_CLIENT_SECRET=your_google_client_secret
FACEBOOK_APP_ID=your_facebook_app_id
FACEBOOK_APP_SECRET=your_facebook_app_secret

FRONTEND_URL=http://localhost:5000
API_RATE_LIMIT=100
```

## Database Schema

The application uses the following main tables:
- `users` - User accounts
- `apps` - Quiz app configurations
- `user_app_profiles` - User profiles per app
- `categories` - Question categories
- `questions` - Quiz questions
- `game_sessions` - Game play sessions
- `leaderboards` - Leaderboard rankings

## Development

```bash
# Install dev dependencies
npm install --save-dev nodemon

# Run in development mode with hot reload
npm run dev
```

## License

ISC
