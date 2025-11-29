# 🛠️ CURSOR BUILD GUIDE - Step-by-Step Prompts

This guide contains exact prompts to give Cursor to build your quiz app platform.

---

## 📋 PRE-REQUISITES (Do This First!)

### 1. Create These Free Accounts:

| Service | URL | What For |
|---------|-----|----------|
| **Supabase** | supabase.com | Database + Auth |
| **Unity Ads** | unity.com/products/unity-ads | Monetization |
| **Vercel** | vercel.com | Web hosting (free) |
| **GitHub** | github.com | Code storage |
| **Google Cloud** | console.cloud.google.com | Google Sign-In |

### 2. Install on Your Computer:
- **Node.js** - nodejs.org (Download LTS version)
- **VS Code** - code.visualstudio.com (Code editor)
- **Git** - git-scm.com

---

## 🚀 PHASE 1: PROJECT SETUP

### Prompt 1.1 - Create Project Structure
```
Create a new monorepo project for a quiz app platform with this structure:
- /packages/shared - Shared components and utilities
- /packages/web-app - React web application with Vite
- /packages/admin - Admin dashboard
- Use TypeScript everywhere
- Use pnpm workspaces for the monorepo
- Add Tailwind CSS for styling
- Include proper tsconfig for each package

Create all necessary config files (package.json, tsconfig.json, etc.)
```

### Prompt 1.2 - Set Up Supabase
```
Set up Supabase integration for the quiz app:

1. Create a supabase folder with migration files for these tables:

users:
- id (uuid, primary key)
- email (text, unique)
- username (text, unique)
- display_name (text)
- avatar_url (text)
- coins (integer, default 100)
- xp (integer, default 0)
- level (integer, default 1)
- lives (integer, default 5)
- max_lives (integer, default 5)
- lives_last_updated (timestamp)
- streak_days (integer, default 0)
- last_login (timestamp)
- is_premium (boolean, default false)
- created_at (timestamp)

games:
- id (uuid, primary key)
- slug (text, unique) -- 'lastwar', 'moviemania'
- name (text)
- description (text)
- logo_url (text)
- primary_color (text)
- secondary_color (text)
- is_active (boolean, default true)
- created_at (timestamp)

categories:
- id (uuid, primary key)
- game_id (uuid, foreign key to games)
- name (text)
- description (text)
- icon (text)
- question_count (integer, default 0)
- is_active (boolean, default true)

questions:
- id (uuid, primary key)
- game_id (uuid, foreign key)
- category_id (uuid, foreign key)
- question_text (text)
- question_type (text) -- 'mcq', 'true_false', 'image'
- options (jsonb) -- array of options
- correct_answer (text)
- difficulty (text) -- 'easy', 'medium', 'hard'
- points (integer, default 10)
- time_limit (integer, default 15)
- image_url (text, nullable)
- explanation (text, nullable)
- is_active (boolean, default true)

quiz_attempts:
- id (uuid, primary key)
- user_id (uuid, foreign key)
- game_id (uuid, foreign key)
- category_id (uuid, nullable)
- mode (text) -- 'quick', 'category', 'daily', 'battle'
- score (integer)
- correct_answers (integer)
- total_questions (integer)
- time_taken (integer) -- seconds
- coins_earned (integer)
- xp_earned (integer)
- created_at (timestamp)

leaderboards:
- id (uuid, primary key)
- user_id (uuid, foreign key)
- game_id (uuid, foreign key)
- period (text) -- 'daily', 'weekly', 'monthly', 'alltime'
- score (integer)
- rank (integer)
- updated_at (timestamp)

transactions:
- id (uuid, primary key)
- user_id (uuid, foreign key)
- type (text) -- 'earn', 'spend', 'purchase'
- amount (integer)
- description (text)
- metadata (jsonb)
- created_at (timestamp)

daily_challenges:
- id (uuid, primary key)
- game_id (uuid, foreign key)
- date (date, unique per game)
- question_ids (uuid array)
- reward_coins (integer, default 50)
- is_active (boolean)

user_daily_challenges:
- id (uuid, primary key)
- user_id (uuid, foreign key)
- daily_challenge_id (uuid, foreign key)
- completed (boolean, default false)
- score (integer)
- completed_at (timestamp)

2. Create RLS (Row Level Security) policies for each table
3. Create the Supabase client setup in packages/shared
4. Add environment variable templates
```

### Prompt 1.3 - Authentication System
```
Create a complete authentication system in packages/shared using Supabase Auth:

1. Create auth service with these methods:
   - signUpWithEmail(email, password, username)
   - signInWithEmail(email, password)
   - signInWithGoogle()
   - signOut()
   - resetPassword(email)
   - getCurrentUser()
   - onAuthStateChange(callback)

2. Create a useAuth hook that:
   - Manages auth state
   - Provides user object with profile data
   - Handles loading states
   - Auto-refreshes session

3. Create AuthContext and AuthProvider components

4. Create protected route wrapper component

5. Handle automatic profile creation on first sign-up

6. Include proper TypeScript types for User and Session
```

---

## 🎮 PHASE 2: CORE QUIZ FEATURES

### Prompt 2.1 - Quiz Game Engine
```
Create the core quiz game engine in packages/shared:

1. Create a useQuiz hook that manages:
   - Current question index
   - Score tracking
   - Timer (countdown per question)
   - Lives system
   - Answer selection and validation
   - Quiz completion state
   - Coins and XP calculation

2. Create quiz service with methods:
   - fetchQuestions(gameId, categoryId, count, difficulty)
   - fetchDailyChallenge(gameId)
   - submitQuizResult(attemptData)
   - fetchRandomQuestions(gameId, count)

3. Quiz logic should:
   - Deduct a life on wrong answer
   - Award coins based on difficulty (easy:5, medium:10, hard:15)
   - Award XP based on streak (bonus for consecutive correct)
   - Track time per question
   - Support different question types

4. Create TypeScript interfaces for:
   - Question
   - QuizState
   - QuizResult
   - Answer

Include all game mechanics like streak bonuses, time bonuses, etc.
```

### Prompt 2.2 - Quiz UI Components
```
Create beautiful quiz UI components in packages/shared/components:

1. QuizCard component:
   - Shows question text
   - Displays options as clickable cards
   - Highlights correct/wrong after selection
   - Animated transitions
   - Support for image questions

2. Timer component:
   - Circular countdown timer
   - Color changes as time runs low (green -> yellow -> red)
   - Pulse animation in last 5 seconds

3. ScoreDisplay component:
   - Shows current score
   - Animated score increment
   - Streak counter with fire emoji

4. LivesDisplay component:
   - Heart icons for lives
   - Animation when losing a life
   - Glow effect when full

5. ProgressBar component:
   - Shows question X of Y
   - Animated progress

6. ResultsScreen component:
   - Final score with animation
   - Correct/Wrong breakdown
   - Coins earned
   - XP earned
   - Share button
   - Play again button
   - Leaderboard position

Use Tailwind CSS with beautiful gradients and animations.
Make it mobile-responsive.
Use Framer Motion for animations.
```

### Prompt 2.3 - Coin & Lives System
```
Create the gamification system in packages/shared:

1. Create useCoin hook:
   - Get current balance
   - Add coins (with animation trigger)
   - Spend coins
   - Transaction history

2. Create useLives hook:
   - Get current lives
   - Lives regeneration logic (1 life per 30 minutes)
   - Deduct life
   - Add lives (from purchase or reward)
   - Max lives cap

3. Create coin service:
   - addCoins(userId, amount, reason)
   - spendCoins(userId, amount, reason)
   - getBalance(userId)
   - getTransactions(userId)

4. Create UI components:
   - CoinBalance - displays coins with icon
   - CoinAnimation - floating +coins effect
   - LivesBar - shows heart icons
   - RefillLivesModal - option to watch ad or buy

5. Implement rewards:
   - Daily login bonus (10, 20, 30... coins for streak)
   - First win of day bonus
   - Achievement unlocks
   - Referral bonus
```

---

## 🌐 PHASE 3: WEB APPLICATION

### Prompt 3.1 - Web App Setup
```
Set up the React web application in packages/web-app:

1. Create the following pages/routes:
   - / (Home - game selection or main game page)
   - /login
   - /signup
   - /play (main quiz game)
   - /categories
   - /leaderboard
   - /profile
   - /shop (coin purchases)
   - /daily-challenge
   - /results/:attemptId

2. Create a game configuration system:
   - Load game based on domain OR URL parameter
   - Apply theme colors dynamically
   - Load game-specific categories

3. Create responsive layouts:
   - Desktop: sidebar navigation
   - Mobile: bottom tab navigation

4. Set up React Router v6

5. Create loading skeletons for all pages

6. Add dark mode support

7. Create beautiful gradient backgrounds based on game theme
```

### Prompt 3.2 - Home Page
```
Create a beautiful home page for the quiz web app:

1. Hero section with:
   - Game logo
   - Animated tagline
   - Start Playing button
   - Daily challenge banner

2. Game modes section:
   - Quick Play card
   - Category Quiz card
   - Daily Challenge card (with countdown)
   - Battle Mode card (coming soon badge)

3. Stats section:
   - Total players
   - Questions answered today
   - Active now counter

4. Leaderboard preview:
   - Top 5 players this week
   - User's rank if logged in

5. User stats (if logged in):
   - Current coins
   - Current level
   - Daily streak
   - Lives remaining

Use glassmorphism effects, gradient cards, and smooth animations.
Make it feel like a mobile game but on web.
```

### Prompt 3.3 - Quiz Play Page
```
Create the main quiz gameplay page:

1. Pre-game screen:
   - Select category (or random)
   - Select difficulty
   - Show potential rewards
   - Start button with countdown

2. During game:
   - Question card (centered)
   - Timer (top)
   - Score and streak (top right)
   - Lives (top left)
   - Progress indicator
   - 50/50 hint button (costs coins)
   - Skip button (costs coins)

3. Between questions:
   - Correct/Wrong feedback
   - Explanation if available
   - Brief pause before next

4. Game over screen:
   - If out of lives: show results
   - Option to continue with ad or coins
   - Final results and rewards

5. Add sound effects:
   - Correct answer: cheerful
   - Wrong answer: soft buzz
   - Timer low: tick tock
   - Game complete: celebration

6. Keyboard shortcuts:
   - 1,2,3,4 for answer options
   - Space for next question
```

### Prompt 3.4 - Leaderboard Page
```
Create an engaging leaderboard page:

1. Leaderboard tabs:
   - Today
   - This Week
   - This Month
   - All Time

2. Top 3 players showcase:
   - Large cards with avatars
   - Gold, Silver, Bronze styling
   - Animated crown for #1

3. Full leaderboard list:
   - Rank number
   - Avatar
   - Username
   - Score
   - Level badge
   - Country flag (if available)

4. User's position:
   - Sticky card showing user's rank
   - Players around them (+/- 2)

5. Different leaderboard types:
   - By game
   - By category
   - Global (all games combined)

6. Add filtering options
7. Add search for specific user
8. Real-time updates when new scores come in
```

### Prompt 3.5 - Profile Page
```
Create a user profile page:

1. Profile header:
   - Avatar (with edit option)
   - Display name
   - Username
   - Level with XP progress bar
   - Member since date

2. Statistics section:
   - Total quizzes played
   - Correct answer rate
   - Best streak
   - Total coins earned
   - Total XP earned
   - Favorite category

3. Achievements section:
   - Grid of achievement badges
   - Locked vs unlocked
   - Progress on locked ones
   - Click to see details

4. Game history:
   - Recent quiz attempts
   - Score, category, date
   - Option to see details

5. Settings section:
   - Edit profile
   - Sound settings
   - Notification preferences
   - Theme preference
   - Language selection
   - Logout button

6. Premium badge if subscribed
```

---

## 📢 PHASE 4: MONETIZATION

### Prompt 4.1 - Unity Ads Integration
```
Integrate Unity Ads for web and prepare for mobile:

1. Create ad service in packages/shared:
   - Initialize Unity Ads SDK
   - Load rewarded video
   - Show rewarded video
   - Load interstitial
   - Show interstitial
   - Handle ad completion callbacks
   - Handle ad failure/unavailable

2. Create useAds hook:
   - Check if ad is ready
   - Show rewarded ad with callback
   - Show interstitial
   - Track ad views for analytics

3. Create ad trigger points:
   - After every 3 quiz completions: interstitial
   - Watch ad for extra life: rewarded
   - Watch ad for double coins: rewarded
   - Watch ad to continue quiz: rewarded
   - Watch ad for hint: rewarded

4. Create UI components:
   - WatchAdButton (shows loading state)
   - AdRewardModal (shows what user will get)
   - AdLoadingOverlay

5. For web: Use Unity Ads Web SDK
   Create proper fallbacks when ad not available

6. Include test mode configuration for development

Environment variables needed:
- VITE_UNITY_GAME_ID
- VITE_UNITY_TEST_MODE
```

### Prompt 4.2 - In-App Purchases Shop
```
Create a shop page for in-app purchases:

1. Coin packs section:
   - Small: 500 coins - $0.99
   - Medium: 3000 coins - $4.99 (best value badge)
   - Large: 7500 coins - $9.99

2. Lives section:
   - 5 Lives - $0.99
   - Unlimited lives (24h) - $1.99

3. Special items:
   - Remove ads forever - $2.99
   - 10 Hint pack - $1.99
   - Avatar bundle - $0.99

4. Subscription section:
   - VIP Weekly: $1.99/week
     - Unlimited lives
     - 2x coins on all quizzes
     - No ads
     - Exclusive avatar
   - VIP Monthly: $4.99/month
     - Same benefits, better value

5. For web: Integrate Stripe for payments
   Create payment service with:
   - Create checkout session
   - Handle webhook for payment confirmation
   - Grant items after successful payment

6. Show clear pricing
7. Add purchase confirmation modals
8. Show purchase history

Note: For Android, we'll use Google Play Billing later
```

---

## 🔧 PHASE 5: ADMIN PANEL

### Prompt 5.1 - Admin Dashboard
```
Create an admin dashboard in packages/admin:

1. Login page (admin only)

2. Dashboard home:
   - Total users (today, week, month)
   - Active users right now
   - Revenue (if applicable)
   - Quizzes played today
   - Popular categories chart
   - User growth chart

3. Question management:
   - List all questions with filters
   - Add new question form
   - Edit question
   - Bulk import from CSV
   - Bulk export to CSV
   - Enable/disable questions

4. Category management:
   - List categories
   - Add/edit categories
   - Reorder categories
   - Assign to games

5. Game management:
   - List games
   - Configure game settings
   - Theme customization
   - Enable/disable games

6. User management:
   - Search users
   - View user details
   - Ban/suspend users
   - Adjust coins (for support)
   - View user quiz history

7. Daily challenge management:
   - Create daily challenges
   - Schedule challenges
   - Set rewards

8. Analytics:
   - Quiz completion rates
   - Average scores
   - User retention
   - Revenue reports

Use a clean, professional design with charts (use Chart.js or Recharts)
```

### Prompt 5.2 - Question Bulk Import
```
Create a question import system in admin panel:

1. CSV import feature:
   - Download template CSV
   - Upload CSV file
   - Preview questions before import
   - Validation with error highlighting
   - Import with progress bar

2. CSV template format:
   question_text,option_a,option_b,option_c,option_d,correct_answer,difficulty,category,explanation

3. JSON import option:
   - Same validation
   - Bulk paste JSON

4. AI question generation (optional):
   - Enter topic
   - Select difficulty
   - Generate X questions using AI
   - Review and approve

5. Duplicate detection:
   - Warn if similar question exists

6. Create question statistics view:
   - Most answered wrong
   - Most skipped
   - Average time to answer
```

---

## 📱 PHASE 6: ANDROID APP (React Native)

### Prompt 6.1 - React Native Setup
```
Set up React Native app in packages/mobile-app using Expo:

1. Initialize Expo project with TypeScript

2. Configure to share code with packages/shared:
   - Set up metro bundler for monorepo
   - Configure path aliases

3. Set up navigation with React Navigation:
   - Bottom tab navigator (Home, Play, Leaderboard, Profile)
   - Stack navigators for each tab

4. Configure app.json for:
   - App name
   - Package name (com.yourcompany.quizapp)
   - Version
   - Icons
   - Splash screen

5. Install and configure:
   - Supabase React Native
   - Expo Auth Session (for Google login)
   - React Native Reanimated (animations)
   - Expo AV (sounds)

6. Create native equivalents of web components:
   - Use React Native components
   - Adapt Tailwind to NativeWind or StyleSheet

7. Set up environment variables with expo-constants
```

### Prompt 6.2 - Mobile Ads Integration
```
Integrate Unity Ads into React Native app:

1. Install react-native-unity-ads or expo-ads-unity

2. Create mobile ad service:
   - Initialize ads
   - Load/show rewarded video
   - Load/show interstitial
   - Handle callbacks

3. Same trigger points as web:
   - After 3 quizzes: interstitial
   - Extra life: rewarded
   - Double coins: rewarded
   - Continue quiz: rewarded

4. Add ad mediation (optional):
   - AppLovin MAX as mediation
   - Add multiple networks

5. Test with test ads before going live

6. Handle cases when ads not available
```

### Prompt 6.3 - Push Notifications
```
Set up push notifications for the mobile app:

1. Configure Expo Push Notifications

2. Create notification types:
   - Daily challenge available
   - Lives refilled
   - Friend challenge received
   - Streak about to break
   - Weekly tournament starting
   - Special event announcement

3. Store push tokens in Supabase

4. Create notification preferences in settings

5. Create backend function to send notifications:
   - Scheduled notifications (daily challenge)
   - Triggered notifications (friend challenge)

6. Handle notification taps:
   - Deep link to relevant screen
```

---

## 🎯 PHASE 7: MULTI-GAME SYSTEM

### Prompt 7.1 - Game Configuration System
```
Create a multi-game configuration system:

1. Create game config loader:
   - For web: detect game from domain or URL param
   - For mobile: use bundled config or fetch from API

2. Game config structure:
   {
     id: 'lastwar',
     name: 'Last War Quiz',
     description: 'Test your war knowledge',
     logo: '/games/lastwar/logo.png',
     theme: {
       primary: '#1a1a2e',
       secondary: '#e94560',
       accent: '#f39c12',
       background: 'linear-gradient(...)'
     },
     features: {
       dailyChallenge: true,
       battleMode: false,
       tournaments: true
     },
     categories: ['weapons', 'battles', 'strategy'],
     monetization: {
       adsEnabled: true,
       iapEnabled: true
     }
   }

3. Create CSS variable injection for themes

4. Create GameContext to provide config throughout app

5. Support for:
   - Hot-swapping games in hub mode
   - Loading game-specific assets
   - Game-specific leaderboards
```

### Prompt 7.2 - Master Portal / Game Hub
```
Create a master portal page for game selection:

1. Create hub page (/hub or hub.domain.com):
   - Logo: "Quiz Universe" or similar
   - User info bar (if logged in)

2. Game grid showing all available games:
   - Game card with logo
   - Game name
   - Player count
   - "Play Now" button

3. When user clicks a game:
   - Option A: Redirect to game domain
   - Option B: Load game in same app (SPA mode)
   - Store preference

4. Cross-game features:
   - Global coin balance
   - Combined achievements
   - Master leaderboard
   - Total XP and level

5. Search and filter games

6. Featured game banner

7. Coming soon games section

8. Recently played games (if logged in)
```

---

## 🧪 PHASE 8: TESTING & DEPLOYMENT

### Prompt 8.1 - Testing
```
Set up testing for the quiz app:

1. Unit tests for:
   - Quiz game logic (scoring, lives, timers)
   - Coin transactions
   - Auth helpers
   Use Vitest

2. Component tests for:
   - QuizCard interactions
   - Timer countdown
   - Form validations
   Use React Testing Library

3. E2E tests for:
   - Full quiz gameplay flow
   - Login/signup flow
   - Purchase flow (mock)
   Use Playwright

4. Create test utilities:
   - Mock Supabase client
   - Mock ad SDK
   - Test fixtures for questions

5. Add test scripts to package.json
```

### Prompt 8.2 - Web Deployment
```
Set up deployment for the web app:

1. Configure for Vercel deployment:
   - Add vercel.json
   - Configure environment variables
   - Set up domains

2. Create deployment scripts

3. Configure domain mapping:
   - lastwarquiz.com -> web-app with ?game=lastwar
   - moviemania.com -> web-app with ?game=moviemania
   OR
   - Use Vercel custom domains

4. Set up preview deployments for PRs

5. Configure caching and CDN

6. Add security headers

7. Set up error tracking (Sentry)

8. Create production checklist:
   - Environment variables set
   - Supabase RLS enabled
   - Ads in production mode
   - Analytics tracking
```

### Prompt 8.3 - Android Build & Release
```
Prepare Android app for release:

1. Configure EAS Build:
   - Create eas.json
   - Set up build profiles (development, preview, production)

2. Create app signing:
   - Generate keystore
   - Configure in eas.json

3. Prepare store listing:
   - Screenshots
   - Feature graphic
   - Description
   - Privacy policy

4. Create build for different games:
   - Each game needs different package name
   - Different app icons
   - Different app name
   - Same codebase

5. Configure app versioning

6. Create release checklist

7. Submit to Google Play:
   - Internal testing first
   - Closed testing
   - Production release
```

---

## 📝 SAMPLE CURSOR CONVERSATION FLOW

Here's how to actually use these prompts:

### Day 1 - Setup
```
You: "Create a new monorepo project for a quiz app platform..."
[Wait for Cursor to create files]
You: "Set up Supabase integration..."
[Wait for Cursor]
You: "Create authentication system..."
```

### Day 2 - Core Quiz
```
You: "Create the core quiz game engine..."
You: "Create quiz UI components..."
You: "Create coin and lives system..."
```

### Day 3-4 - Web App
```
You: "Set up the React web application..."
You: "Create the home page..."
You: "Create the quiz play page..."
```

### Day 5 - Remaining Features
```
You: "Create leaderboard page..."
You: "Create profile page..."
You: "Integrate Unity Ads..."
```

### Day 6-7 - Admin & Testing
```
You: "Create admin dashboard..."
You: "Set up testing..."
You: "Deploy to Vercel..."
```

### Week 2 - Mobile App
```
You: "Set up React Native app..."
You: "Integrate mobile ads..."
You: "Build for Android..."
```

---

## ⚠️ IMPORTANT TIPS

1. **Don't rush** - Give Cursor one prompt at a time and verify it works

2. **Fix errors immediately** - If something breaks, tell Cursor to fix it

3. **Test frequently** - Run the app after each major change

4. **Commit often** - Save your progress with Git

5. **Ask for explanations** - "Explain what this code does"

6. **Iterate** - "Make the design more colorful" or "Add animation to this"

---

## 🆘 TROUBLESHOOTING PROMPTS

### If something breaks:
```
"I'm getting this error: [paste error]. Fix it."
```

### If design looks bad:
```
"The home page looks basic. Make it more visually appealing with gradients, animations, and modern styling like a gaming app."
```

### If feature doesn't work:
```
"The quiz timer is not counting down. Debug and fix the timer functionality."
```

### If you need to understand code:
```
"Explain how the quiz scoring system works in simple terms."
```

---

*Start with Prompt 1.1 and work your way through!*
*Estimated time: 2-3 weeks if working daily*
