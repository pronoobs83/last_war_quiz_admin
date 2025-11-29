-- =============================================
-- QUIZ APP PLATFORM - DATABASE SCHEMA
-- For Supabase PostgreSQL
-- =============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- GAMES TABLE - Multiple quiz games/brands
-- =============================================
CREATE TABLE games (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    slug VARCHAR(50) UNIQUE NOT NULL, -- 'lastwar', 'moviemania'
    name VARCHAR(100) NOT NULL,
    description TEXT,
    logo_url TEXT,
    primary_color VARCHAR(20) DEFAULT '#6366f1',
    secondary_color VARCHAR(20) DEFAULT '#8b5cf6',
    background_gradient TEXT,
    is_active BOOLEAN DEFAULT true,
    settings JSONB DEFAULT '{}', -- Additional game-specific settings
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- USERS TABLE - Extended from Supabase Auth
-- =============================================
CREATE TABLE users (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255),
    username VARCHAR(50) UNIQUE,
    display_name VARCHAR(100),
    avatar_url TEXT,
    
    -- Gamification
    coins INTEGER DEFAULT 100 NOT NULL CHECK (coins >= 0),
    xp INTEGER DEFAULT 0 NOT NULL CHECK (xp >= 0),
    level INTEGER DEFAULT 1 NOT NULL CHECK (level >= 1),
    
    -- Lives system
    lives INTEGER DEFAULT 5 NOT NULL CHECK (lives >= 0),
    max_lives INTEGER DEFAULT 5 NOT NULL,
    lives_last_updated TIMESTAMPTZ DEFAULT NOW(),
    
    -- Engagement
    streak_days INTEGER DEFAULT 0 NOT NULL,
    last_login_date DATE,
    total_quizzes_played INTEGER DEFAULT 0,
    total_correct_answers INTEGER DEFAULT 0,
    best_streak INTEGER DEFAULT 0,
    
    -- Premium
    is_premium BOOLEAN DEFAULT false,
    premium_expires_at TIMESTAMPTZ,
    ads_removed BOOLEAN DEFAULT false,
    
    -- Meta
    country_code VARCHAR(2),
    timezone VARCHAR(50),
    language VARCHAR(10) DEFAULT 'en',
    push_token TEXT,
    settings JSONB DEFAULT '{}',
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- CATEGORIES TABLE
-- =============================================
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    game_id UUID REFERENCES games(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(50) NOT NULL,
    description TEXT,
    icon VARCHAR(50), -- Emoji or icon name
    image_url TEXT,
    question_count INTEGER DEFAULT 0,
    difficulty_avg DECIMAL(3,2) DEFAULT 0,
    play_count INTEGER DEFAULT 0,
    is_premium BOOLEAN DEFAULT false, -- Premium-only category
    is_active BOOLEAN DEFAULT true,
    sort_order INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(game_id, slug)
);

-- =============================================
-- QUESTIONS TABLE
-- =============================================
CREATE TABLE questions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    game_id UUID REFERENCES games(id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    
    question_text TEXT NOT NULL,
    question_type VARCHAR(20) DEFAULT 'mcq' CHECK (question_type IN ('mcq', 'true_false', 'image', 'audio', 'fill_blank')),
    
    -- Options as JSONB array: ["Option A", "Option B", "Option C", "Option D"]
    options JSONB NOT NULL,
    correct_answer VARCHAR(500) NOT NULL, -- Index (0,1,2,3) or actual answer for fill_blank
    
    difficulty VARCHAR(10) DEFAULT 'medium' CHECK (difficulty IN ('easy', 'medium', 'hard')),
    points INTEGER DEFAULT 10,
    time_limit INTEGER DEFAULT 15, -- Seconds
    
    -- Media
    image_url TEXT,
    audio_url TEXT,
    
    -- Additional info
    explanation TEXT, -- Shown after answering
    hint TEXT, -- For 50/50 or hint feature
    tags TEXT[], -- For filtering/search
    source VARCHAR(255), -- Attribution
    
    -- Stats (updated by triggers)
    times_shown INTEGER DEFAULT 0,
    times_correct INTEGER DEFAULT 0,
    times_wrong INTEGER DEFAULT 0,
    avg_time_to_answer DECIMAL(5,2),
    
    -- Moderation
    is_active BOOLEAN DEFAULT true,
    is_verified BOOLEAN DEFAULT false,
    reported_count INTEGER DEFAULT 0,
    created_by UUID REFERENCES users(id),
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- QUIZ ATTEMPTS TABLE
-- =============================================
CREATE TABLE quiz_attempts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    game_id UUID REFERENCES games(id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(id) ON DELETE SET NULL,
    
    mode VARCHAR(20) DEFAULT 'quick' CHECK (mode IN ('quick', 'category', 'daily', 'battle', 'tournament', 'practice')),
    
    -- Results
    score INTEGER DEFAULT 0,
    correct_answers INTEGER DEFAULT 0,
    wrong_answers INTEGER DEFAULT 0,
    total_questions INTEGER NOT NULL,
    max_streak INTEGER DEFAULT 0,
    
    -- Time
    time_taken INTEGER, -- Total seconds
    avg_time_per_question DECIMAL(5,2),
    
    -- Rewards
    coins_earned INTEGER DEFAULT 0,
    xp_earned INTEGER DEFAULT 0,
    bonus_multiplier DECIMAL(3,2) DEFAULT 1.0,
    
    -- Details
    answers JSONB, -- [{questionId, answer, isCorrect, timeTaken}]
    
    completed BOOLEAN DEFAULT false,
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- LEADERBOARDS TABLE
-- =============================================
CREATE TABLE leaderboards (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    game_id UUID REFERENCES games(id) ON DELETE CASCADE,
    category_id UUID REFERENCES categories(id) ON DELETE CASCADE,
    
    period VARCHAR(20) NOT NULL CHECK (period IN ('daily', 'weekly', 'monthly', 'alltime')),
    period_start DATE NOT NULL,
    
    score INTEGER DEFAULT 0,
    quizzes_played INTEGER DEFAULT 0,
    correct_rate DECIMAL(5,2) DEFAULT 0,
    
    rank INTEGER,
    
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(user_id, game_id, category_id, period, period_start)
);

-- =============================================
-- TRANSACTIONS TABLE - Coin history
-- =============================================
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    
    type VARCHAR(20) NOT NULL CHECK (type IN ('earn', 'spend', 'purchase', 'bonus', 'refund', 'admin')),
    amount INTEGER NOT NULL, -- Positive for earn, negative for spend
    balance_after INTEGER NOT NULL,
    
    description VARCHAR(255),
    category VARCHAR(50), -- 'quiz_reward', 'ad_reward', 'purchase', 'hint', 'life', etc.
    
    -- Reference to related entity
    reference_type VARCHAR(50),
    reference_id UUID,
    
    metadata JSONB DEFAULT '{}',
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- DAILY CHALLENGES TABLE
-- =============================================
CREATE TABLE daily_challenges (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    game_id UUID REFERENCES games(id) ON DELETE CASCADE,
    challenge_date DATE NOT NULL,
    
    title VARCHAR(100),
    description TEXT,
    
    question_ids UUID[] NOT NULL,
    question_count INTEGER GENERATED ALWAYS AS (array_length(question_ids, 1)) STORED,
    
    difficulty VARCHAR(10) DEFAULT 'medium',
    time_limit INTEGER, -- Total time for challenge
    
    reward_coins INTEGER DEFAULT 50,
    reward_xp INTEGER DEFAULT 100,
    bonus_reward JSONB, -- {type: 'badge', id: 'x'} or {type: 'coins', amount: 100}
    
    participation_count INTEGER DEFAULT 0,
    avg_score DECIMAL(5,2) DEFAULT 0,
    
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(game_id, challenge_date)
);

-- =============================================
-- USER DAILY CHALLENGES TABLE
-- =============================================
CREATE TABLE user_daily_challenges (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    daily_challenge_id UUID REFERENCES daily_challenges(id) ON DELETE CASCADE,
    
    attempt_count INTEGER DEFAULT 1,
    best_score INTEGER DEFAULT 0,
    latest_score INTEGER DEFAULT 0,
    
    coins_earned INTEGER DEFAULT 0,
    xp_earned INTEGER DEFAULT 0,
    bonus_claimed BOOLEAN DEFAULT false,
    
    first_attempt_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    
    UNIQUE(user_id, daily_challenge_id)
);

-- =============================================
-- ACHIEVEMENTS TABLE
-- =============================================
CREATE TABLE achievements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    slug VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    icon VARCHAR(50),
    
    category VARCHAR(50), -- 'quiz', 'social', 'streak', 'special'
    
    -- Requirements
    requirement_type VARCHAR(50) NOT NULL, -- 'quizzes_played', 'correct_answers', 'streak_days', etc.
    requirement_value INTEGER NOT NULL,
    requirement_game_id UUID REFERENCES games(id), -- NULL for global achievements
    
    -- Rewards
    reward_coins INTEGER DEFAULT 0,
    reward_xp INTEGER DEFAULT 0,
    
    is_secret BOOLEAN DEFAULT false, -- Hidden until unlocked
    is_active BOOLEAN DEFAULT true,
    sort_order INTEGER DEFAULT 0,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- USER ACHIEVEMENTS TABLE
-- =============================================
CREATE TABLE user_achievements (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    achievement_id UUID REFERENCES achievements(id) ON DELETE CASCADE,
    
    progress INTEGER DEFAULT 0, -- Current progress toward requirement
    completed BOOLEAN DEFAULT false,
    completed_at TIMESTAMPTZ,
    
    reward_claimed BOOLEAN DEFAULT false,
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    UNIQUE(user_id, achievement_id)
);

-- =============================================
-- PURCHASES TABLE - In-app purchases
-- =============================================
CREATE TABLE purchases (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    
    product_id VARCHAR(100) NOT NULL, -- 'coins_500', 'vip_weekly', etc.
    product_type VARCHAR(50) NOT NULL, -- 'consumable', 'subscription', 'non_consumable'
    
    amount_cents INTEGER NOT NULL,
    currency VARCHAR(3) DEFAULT 'USD',
    
    platform VARCHAR(20) NOT NULL, -- 'web', 'android', 'ios'
    payment_provider VARCHAR(50), -- 'stripe', 'google_play', 'apple_iap'
    payment_id VARCHAR(255), -- External payment reference
    
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
    
    -- For subscriptions
    subscription_starts_at TIMESTAMPTZ,
    subscription_ends_at TIMESTAMPTZ,
    is_auto_renew BOOLEAN DEFAULT true,
    
    metadata JSONB DEFAULT '{}',
    
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- AD VIEWS TABLE - Track ad engagement
-- =============================================
CREATE TABLE ad_views (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    
    ad_type VARCHAR(20) NOT NULL, -- 'rewarded', 'interstitial', 'banner'
    ad_network VARCHAR(50) DEFAULT 'unity',
    ad_placement VARCHAR(100), -- 'extra_life', 'double_coins', etc.
    
    platform VARCHAR(20), -- 'web', 'android'
    
    completed BOOLEAN DEFAULT false, -- For rewarded, did they watch full?
    reward_type VARCHAR(50),
    reward_amount INTEGER,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- REPORTS TABLE - User-reported issues
-- =============================================
CREATE TABLE reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    
    report_type VARCHAR(50) NOT NULL, -- 'question', 'user', 'bug', 'feedback'
    reference_type VARCHAR(50),
    reference_id UUID,
    
    reason VARCHAR(255),
    description TEXT,
    
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'reviewing', 'resolved', 'rejected')),
    admin_notes TEXT,
    resolved_by UUID REFERENCES users(id),
    resolved_at TIMESTAMPTZ,
    
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =============================================
-- INDEXES
-- =============================================

-- Users
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_level ON users(level DESC);
CREATE INDEX idx_users_coins ON users(coins DESC);

-- Questions
CREATE INDEX idx_questions_game ON questions(game_id);
CREATE INDEX idx_questions_category ON questions(category_id);
CREATE INDEX idx_questions_difficulty ON questions(difficulty);
CREATE INDEX idx_questions_active ON questions(is_active);

-- Quiz attempts
CREATE INDEX idx_quiz_attempts_user ON quiz_attempts(user_id);
CREATE INDEX idx_quiz_attempts_game ON quiz_attempts(game_id);
CREATE INDEX idx_quiz_attempts_created ON quiz_attempts(created_at DESC);

-- Leaderboards
CREATE INDEX idx_leaderboards_ranking ON leaderboards(game_id, period, period_start, score DESC);
CREATE INDEX idx_leaderboards_user ON leaderboards(user_id);

-- Transactions
CREATE INDEX idx_transactions_user ON transactions(user_id);
CREATE INDEX idx_transactions_created ON transactions(created_at DESC);

-- Daily challenges
CREATE INDEX idx_daily_challenges_date ON daily_challenges(game_id, challenge_date);

-- =============================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =============================================

-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_daily_challenges ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_achievements ENABLE ROW LEVEL SECURITY;
ALTER TABLE purchases ENABLE ROW LEVEL SECURITY;
ALTER TABLE ad_views ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;

-- Users policies
CREATE POLICY "Users can read own profile" ON users FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON users FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Public profiles visible" ON users FOR SELECT USING (true); -- For leaderboards

-- Quiz attempts policies
CREATE POLICY "Users can read own attempts" ON quiz_attempts FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own attempts" ON quiz_attempts FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Transactions policies
CREATE POLICY "Users can read own transactions" ON transactions FOR SELECT USING (auth.uid() = user_id);

-- User daily challenges policies
CREATE POLICY "Users can read own daily challenges" ON user_daily_challenges FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own daily challenges" ON user_daily_challenges FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own daily challenges" ON user_daily_challenges FOR UPDATE USING (auth.uid() = user_id);

-- User achievements policies
CREATE POLICY "Users can read own achievements" ON user_achievements FOR SELECT USING (auth.uid() = user_id);

-- Purchases policies
CREATE POLICY "Users can read own purchases" ON purchases FOR SELECT USING (auth.uid() = user_id);

-- Ad views policies
CREATE POLICY "Users can insert own ad views" ON ad_views FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Reports policies
CREATE POLICY "Users can insert reports" ON reports FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can read own reports" ON reports FOR SELECT USING (auth.uid() = user_id);

-- Public read access for games, categories, questions, achievements, daily challenges
CREATE POLICY "Games are public" ON games FOR SELECT USING (true);
CREATE POLICY "Categories are public" ON categories FOR SELECT USING (true);
CREATE POLICY "Active questions are public" ON questions FOR SELECT USING (is_active = true);
CREATE POLICY "Achievements are public" ON achievements FOR SELECT USING (is_active = true);
CREATE POLICY "Daily challenges are public" ON daily_challenges FOR SELECT USING (is_active = true);
CREATE POLICY "Leaderboards are public" ON leaderboards FOR SELECT USING (true);

-- =============================================
-- FUNCTIONS & TRIGGERS
-- =============================================

-- Function to update user stats after quiz
CREATE OR REPLACE FUNCTION update_user_stats_after_quiz()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE users SET
        total_quizzes_played = total_quizzes_played + 1,
        total_correct_answers = total_correct_answers + NEW.correct_answers,
        coins = coins + NEW.coins_earned,
        xp = xp + NEW.xp_earned,
        best_streak = GREATEST(best_streak, NEW.max_streak),
        updated_at = NOW()
    WHERE id = NEW.user_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_user_stats
AFTER INSERT ON quiz_attempts
FOR EACH ROW
WHEN (NEW.completed = true)
EXECUTE FUNCTION update_user_stats_after_quiz();

-- Function to handle lives regeneration
CREATE OR REPLACE FUNCTION regenerate_lives(p_user_id UUID)
RETURNS INTEGER AS $$
DECLARE
    v_user users%ROWTYPE;
    v_minutes_passed INTEGER;
    v_lives_to_add INTEGER;
    v_new_lives INTEGER;
BEGIN
    SELECT * INTO v_user FROM users WHERE id = p_user_id;
    
    IF v_user.lives >= v_user.max_lives THEN
        RETURN v_user.lives;
    END IF;
    
    v_minutes_passed := EXTRACT(EPOCH FROM (NOW() - v_user.lives_last_updated)) / 60;
    v_lives_to_add := v_minutes_passed / 30; -- 1 life per 30 minutes
    
    IF v_lives_to_add > 0 THEN
        v_new_lives := LEAST(v_user.lives + v_lives_to_add, v_user.max_lives);
        
        UPDATE users SET
            lives = v_new_lives,
            lives_last_updated = NOW()
        WHERE id = p_user_id;
        
        RETURN v_new_lives;
    END IF;
    
    RETURN v_user.lives;
END;
$$ LANGUAGE plpgsql;

-- Function to update level based on XP
CREATE OR REPLACE FUNCTION calculate_level(p_xp INTEGER)
RETURNS INTEGER AS $$
BEGIN
    -- Level formula: level = floor(sqrt(xp / 100)) + 1
    RETURN FLOOR(SQRT(p_xp / 100.0)) + 1;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-update level
CREATE OR REPLACE FUNCTION update_user_level()
RETURNS TRIGGER AS $$
BEGIN
    NEW.level := calculate_level(NEW.xp);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_level
BEFORE UPDATE OF xp ON users
FOR EACH ROW
EXECUTE FUNCTION update_user_level();

-- Function to update question stats
CREATE OR REPLACE FUNCTION update_question_stats()
RETURNS TRIGGER AS $$
DECLARE
    v_answer JSONB;
BEGIN
    IF NEW.answers IS NOT NULL THEN
        FOR v_answer IN SELECT * FROM jsonb_array_elements(NEW.answers)
        LOOP
            UPDATE questions SET
                times_shown = times_shown + 1,
                times_correct = times_correct + CASE WHEN (v_answer->>'isCorrect')::boolean THEN 1 ELSE 0 END,
                times_wrong = times_wrong + CASE WHEN (v_answer->>'isCorrect')::boolean THEN 0 ELSE 1 END,
                updated_at = NOW()
            WHERE id = (v_answer->>'questionId')::UUID;
        END LOOP;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_question_stats
AFTER INSERT ON quiz_attempts
FOR EACH ROW
EXECUTE FUNCTION update_question_stats();

-- Function to update category question count
CREATE OR REPLACE FUNCTION update_category_question_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' OR TG_OP = 'UPDATE' THEN
        UPDATE categories SET
            question_count = (SELECT COUNT(*) FROM questions WHERE category_id = NEW.category_id AND is_active = true)
        WHERE id = NEW.category_id;
    END IF;
    
    IF TG_OP = 'DELETE' THEN
        UPDATE categories SET
            question_count = (SELECT COUNT(*) FROM questions WHERE category_id = OLD.category_id AND is_active = true)
        WHERE id = OLD.category_id;
    END IF;
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_category_count
AFTER INSERT OR UPDATE OR DELETE ON questions
FOR EACH ROW
EXECUTE FUNCTION update_category_question_count();

-- =============================================
-- SEED DATA - Sample game
-- =============================================

-- Insert a sample game
INSERT INTO games (slug, name, description, primary_color, secondary_color) VALUES
('lastwar', 'Last War Quiz', 'Test your knowledge about wars, battles, and military history', '#1a1a2e', '#e94560'),
('moviemania', 'Movie Mania', 'How well do you know movies? Find out!', '#2d132c', '#ee4540'),
('sportstrivia', 'Sports Trivia', 'Challenge yourself with sports questions', '#1b4332', '#40916c');

-- Insert sample categories for Last War Quiz
INSERT INTO categories (game_id, name, slug, description, icon) 
SELECT id, 'World Wars', 'world-wars', 'Questions about WWI and WWII', '⚔️' FROM games WHERE slug = 'lastwar'
UNION ALL
SELECT id, 'Modern Warfare', 'modern-warfare', 'Questions about recent conflicts', '🎖️' FROM games WHERE slug = 'lastwar'
UNION ALL
SELECT id, 'Military Weapons', 'weapons', 'Know your tanks, planes, and ships', '💣' FROM games WHERE slug = 'lastwar'
UNION ALL
SELECT id, 'Ancient Battles', 'ancient-battles', 'From Rome to Medieval times', '🏰' FROM games WHERE slug = 'lastwar';

-- Insert sample categories for Movie Mania
INSERT INTO categories (game_id, name, slug, description, icon)
SELECT id, 'Hollywood Classics', 'hollywood', 'Classic American cinema', '🎬' FROM games WHERE slug = 'moviemania'
UNION ALL
SELECT id, 'Marvel Universe', 'marvel', 'MCU and Marvel comics', '🦸' FROM games WHERE slug = 'moviemania'
UNION ALL
SELECT id, 'Oscar Winners', 'oscars', 'Academy Award trivia', '🏆' FROM games WHERE slug = 'moviemania';

-- Insert sample achievements
INSERT INTO achievements (slug, name, description, icon, category, requirement_type, requirement_value, reward_coins, reward_xp) VALUES
('first_quiz', 'First Steps', 'Complete your first quiz', '🎯', 'quiz', 'quizzes_played', 1, 50, 100),
('quiz_master', 'Quiz Master', 'Complete 100 quizzes', '👑', 'quiz', 'quizzes_played', 100, 500, 1000),
('perfect_score', 'Perfect!', 'Get 100% on any quiz', '💯', 'quiz', 'perfect_quiz', 1, 100, 200),
('streak_7', 'Week Warrior', 'Login 7 days in a row', '🔥', 'streak', 'streak_days', 7, 200, 300),
('streak_30', 'Monthly Champion', 'Login 30 days in a row', '💪', 'streak', 'streak_days', 30, 1000, 2000),
('correct_1000', 'Knowledge Seeker', 'Answer 1000 questions correctly', '🧠', 'quiz', 'correct_answers', 1000, 500, 1000);

-- =============================================
-- VIEWS FOR COMMON QUERIES
-- =============================================

-- Leaderboard view
CREATE OR REPLACE VIEW v_leaderboard_weekly AS
SELECT 
    u.id,
    u.username,
    u.display_name,
    u.avatar_url,
    u.level,
    u.country_code,
    SUM(qa.score) as total_score,
    COUNT(qa.id) as quizzes_played,
    SUM(qa.correct_answers) as correct_answers,
    ROW_NUMBER() OVER (ORDER BY SUM(qa.score) DESC) as rank
FROM users u
JOIN quiz_attempts qa ON u.id = qa.user_id
WHERE qa.created_at >= date_trunc('week', NOW())
AND qa.completed = true
GROUP BY u.id, u.username, u.display_name, u.avatar_url, u.level, u.country_code
ORDER BY total_score DESC;

-- User stats view
CREATE OR REPLACE VIEW v_user_stats AS
SELECT 
    u.id,
    u.username,
    u.display_name,
    u.coins,
    u.xp,
    u.level,
    u.lives,
    u.streak_days,
    u.total_quizzes_played,
    u.total_correct_answers,
    u.best_streak,
    CASE WHEN u.total_quizzes_played > 0 
        THEN ROUND(u.total_correct_answers * 100.0 / NULLIF((
            SELECT SUM(total_questions) FROM quiz_attempts WHERE user_id = u.id
        ), 0), 1)
        ELSE 0 
    END as accuracy_rate,
    (SELECT COUNT(*) FROM user_achievements WHERE user_id = u.id AND completed = true) as achievements_count
FROM users u;

-- =============================================
-- DONE!
-- =============================================
-- Run this SQL in Supabase SQL Editor to set up your database
