-- Dream Interpreter AI - Initial Database Schema
-- Created: 2026-01-21

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- PROFILES TABLE
-- Stores user profile information
-- ============================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT,
  display_name TEXT,
  birth_date DATE,
  zodiac_sign TEXT CHECK (zodiac_sign IN (
    'ราศีเมษ', 'ราศีพฤษภ', 'ราศีเมถุน', 'ราศีกรกฎ',
    'ราศีสิงห์', 'ราศีกันย์', 'ราศีตุลย์', 'ราศีพิจิก',
    'ราศีธนู', 'ราศีมังกร', 'ราศีกุมภ์', 'ราศีมีน'
  )),
  is_premium BOOLEAN DEFAULT false,
  premium_until TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================
-- DREAMS TABLE
-- Stores dream interpretations
-- ============================================
CREATE TABLE IF NOT EXISTS dreams (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  dream_text TEXT NOT NULL,
  interpretation TEXT,
  lucky_numbers TEXT[] DEFAULT '{}',
  lucky_numbers_meaning JSONB DEFAULT '{}',
  mood TEXT CHECK (mood IN ('ดี', 'ไม่ดี', 'เฉยๆ')),
  category TEXT CHECK (category IN ('สัตว์', 'คน', 'สิ่งของ', 'ธรรมชาติ', 'อื่นๆ')),
  is_favorite BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================
-- DAILY NUMBERS TABLE
-- Stores precomputed daily lucky numbers
-- ============================================
CREATE TABLE IF NOT EXISTS daily_numbers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  date DATE NOT NULL,
  zodiac_sign TEXT NOT NULL CHECK (zodiac_sign IN (
    'ราศีเมษ', 'ราศีพฤษภ', 'ราศีเมถุน', 'ราศีกรกฎ',
    'ราศีสิงห์', 'ราศีกันย์', 'ราศีตุลย์', 'ราศีพิจิก',
    'ราศีธนู', 'ราศีมังกร', 'ราศีกุมภ์', 'ราศีมีน'
  )),
  lucky_numbers TEXT[] DEFAULT '{}',
  lucky_color TEXT,
  lucky_direction TEXT,
  advice TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(date, zodiac_sign)
);

-- ============================================
-- INDEXES
-- ============================================
CREATE INDEX IF NOT EXISTS idx_dreams_user_id ON dreams(user_id);
CREATE INDEX IF NOT EXISTS idx_dreams_created_at ON dreams(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_dreams_is_favorite ON dreams(is_favorite);
CREATE INDEX IF NOT EXISTS idx_daily_numbers_date ON daily_numbers(date);
CREATE INDEX IF NOT EXISTS idx_daily_numbers_zodiac ON daily_numbers(zodiac_sign);
CREATE INDEX IF NOT EXISTS idx_profiles_is_premium ON profiles(is_premium);

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE dreams ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_numbers ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view own profile"
  ON profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Dreams policies
CREATE POLICY "Users can view own dreams"
  ON dreams FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own dreams"
  ON dreams FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own dreams"
  ON dreams FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own dreams"
  ON dreams FOR DELETE
  USING (auth.uid() = user_id);

-- Daily numbers policies (public read)
CREATE POLICY "Anyone can view daily numbers"
  ON daily_numbers FOR SELECT
  TO public
  USING (true);

-- Only service role can insert/update daily numbers
CREATE POLICY "Service role can manage daily numbers"
  ON daily_numbers FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

-- ============================================
-- TRIGGERS
-- ============================================

-- Auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Auto-create profile on user signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, created_at, updated_at)
  VALUES (NEW.id, NEW.email, now(), now());
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION handle_new_user();

-- ============================================
-- INITIAL DATA
-- ============================================

-- No initial data needed - daily numbers are generated dynamically
