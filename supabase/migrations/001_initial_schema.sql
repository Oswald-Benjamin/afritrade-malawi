-- AfriTrade Malawi — Initial Database Schema
-- Supabase PostgreSQL Migration

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ─── Custom Types ─────────────────────────────────────────────

CREATE TYPE kyc_status AS ENUM ('pending', 'verified', 'rejected', 'expired');
CREATE TYPE order_type AS ENUM ('market', 'limit');
CREATE TYPE order_side AS ENUM ('buy', 'sell');
CREATE TYPE order_status AS ENUM ('pending', 'submitted', 'partially_filled', 'filled', 'cancelled', 'rejected', 'expired');
CREATE TYPE transaction_type AS ENUM ('deposit', 'withdrawal', 'trade_buy', 'trade_sell', 'commission', 'dividend');
CREATE TYPE transaction_status AS ENUM ('pending', 'completed', 'failed', 'reversed');
CREATE TYPE momo_provider AS ENUM ('airtel', 'tnm');
CREATE TYPE momo_status AS ENUM ('initiated', 'pending_confirmation', 'completed', 'failed', 'timed_out');
CREATE TYPE user_type AS ENUM ('domestic', 'diaspora');

-- ─── Profiles ─────────────────────────────────────────────────

CREATE TABLE public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT,
    phone TEXT NOT NULL,
    full_name TEXT NOT NULL DEFAULT '',
    national_id TEXT,
    user_type user_type NOT NULL DEFAULT 'domestic',
    kyc_status kyc_status NOT NULL DEFAULT 'pending',
    kyc_verified_at TIMESTAMPTZ,
    display_name TEXT,
    avatar_url TEXT,
    preferred_language TEXT NOT NULL DEFAULT 'en',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─── Portfolios ──────────────────────────────────────────────

CREATE TABLE public.portfolios (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    cash_balance DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    invested_value DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    is_demo BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, is_demo)
);

-- ─── Positions ───────────────────────────────────────────────

CREATE TABLE public.positions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    ticker TEXT NOT NULL,
    quantity DECIMAL(12, 4) NOT NULL DEFAULT 0, -- fractional shares supported
    average_cost DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(user_id, ticker)
);

-- ─── Orders ──────────────────────────────────────────────────

CREATE TABLE public.orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    ticker TEXT NOT NULL,
    type order_type NOT NULL,
    side order_side NOT NULL,
    quantity DECIMAL(12, 4) NOT NULL,
    price DECIMAL(10, 2),
    status order_status NOT NULL DEFAULT 'pending',
    filled_quantity DECIMAL(12, 4) NOT NULL DEFAULT 0,
    filled_price DECIMAL(10, 2),
    commission DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    broker_reference TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─── Transactions ────────────────────────────────────────────

CREATE TABLE public.transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    type transaction_type NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    currency TEXT NOT NULL DEFAULT 'MWK',
    status transaction_status NOT NULL DEFAULT 'pending',
    reference TEXT,
    metadata JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─── Mobile Money Transactions ───────────────────────────────

CREATE TABLE public.momo_transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    provider momo_provider NOT NULL,
    type TEXT NOT NULL CHECK (type IN ('deposit', 'withdrawal')),
    amount DECIMAL(12, 2) NOT NULL,
    phone TEXT NOT NULL,
    reference TEXT NOT NULL UNIQUE,
    external_reference TEXT,
    status momo_status NOT NULL DEFAULT 'initiated',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

-- ─── Price Alerts ────────────────────────────────────────────

CREATE TABLE public.price_alerts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    ticker TEXT NOT NULL,
    condition TEXT NOT NULL CHECK (condition IN ('above', 'below')),
    target_price DECIMAL(10, 2) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    triggered_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─── Market Data Cache ───────────────────────────────────────

CREATE TABLE public.market_data_cache (
    ticker TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    sector TEXT NOT NULL,
    current_price DECIMAL(10, 2) NOT NULL,
    previous_close DECIMAL(10, 2),
    change DECIMAL(10, 2),
    change_percent DECIMAL(6, 2),
    volume BIGINT,
    market_cap DECIMAL(15, 2),
    last_updated TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- ─── Indexes ─────────────────────────────────────────────────

CREATE INDEX idx_orders_user_id ON public.orders(user_id);
CREATE INDEX idx_orders_status ON public.orders(status);
CREATE INDEX idx_positions_user_id ON public.positions(user_id);
CREATE INDEX idx_transactions_user_id ON public.transactions(user_id);
CREATE INDEX idx_momo_txn_user ON public.momo_transactions(user_id);
CREATE INDEX idx_momo_txn_ref ON public.momo_transactions(reference);
CREATE INDEX idx_price_alerts_user ON public.price_alerts(user_id);

-- ─── Row Level Security ──────────────────────────────────────

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.portfolios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.positions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.momo_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.price_alerts ENABLE ROW LEVEL SECURITY;

CREATE POLICY profiles_select ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY profiles_update ON public.profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY portfolios_select ON public.portfolios FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY portfolios_update ON public.portfolios FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY positions_all ON public.positions FOR ALL USING (auth.uid() = user_id);
CREATE POLICY orders_select ON public.orders FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY orders_insert ON public.orders FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY transactions_select ON public.transactions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY transactions_insert ON public.transactions FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY momo_txn_select ON public.momo_transactions FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY momo_txn_insert ON public.momo_transactions FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY price_alerts_all ON public.price_alerts FOR ALL USING (auth.uid() = user_id);
CREATE POLICY market_data_public ON public.market_data_cache FOR SELECT USING (TRUE);

-- ─── Helper Functions ────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();
CREATE TRIGGER update_portfolios_updated_at BEFORE UPDATE ON public.portfolios FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();
CREATE TRIGGER update_positions_updated_at BEFORE UPDATE ON public.positions FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();
CREATE TRIGGER update_orders_updated_at BEFORE UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION public.update_updated_at();

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name, phone)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
        COALESCE(NEW.raw_user_meta_data->>'phone', '')
    );
    INSERT INTO public.portfolios (user_id, is_demo, cash_balance)
    VALUES (NEW.id, TRUE, 100000.00);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
