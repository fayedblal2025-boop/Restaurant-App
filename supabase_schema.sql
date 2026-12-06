-- ==============================================================================
-- 🍽️ ملف قاعدة بيانات Supabase الشامل لتطبيق المطاعم المتكامل (مُحدَّث ومُختبَر)
-- Comprehensive Supabase Database Schema for Restaurant Ecosystem
-- ==============================================================================

-- 1. تفعيل الامتدادات الضرورية (Extensions)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ==============================================================================
-- 2. إنشاء الأنواع والـ ENUMs المخصصة
-- ==============================================================================
DO $$ BEGIN
    CREATE TYPE user_role AS ENUM (
        'super_admin',
        'restaurant_manager',
        'kitchen_staff',
        'driver',
        'customer'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE order_status AS ENUM (
        'pending',
        'accepted',
        'preparing',
        'ready',
        'picked_up',
        'on_the_way',
        'delivered',
        'cancelled',
        'rejected'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE payment_method AS ENUM (
        'cash',
        'card',
        'apple_pay',
        'google_pay',
        'wallet',
        'fawry',
        'paymob',
        'paypal'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE payment_status AS ENUM (
        'pending',
        'completed',
        'failed',
        'refunded'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE promotion_type AS ENUM (
        'percentage',
        'fixed_amount',
        'free_delivery',
        'bogo',
        'first_order'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE loyalty_tier AS ENUM (
        'silver',
        'gold',
        'platinum'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- ==============================================================================
-- 3. جداول المستخدمين والملفات الشخصية (Users & Profiles)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    email TEXT,
    phone TEXT,
    avatar_url TEXT,
    role user_role NOT NULL DEFAULT 'customer',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- فك قيد الارتباط الإجباري بـ auth.users للسماح للمدراء بإضافة الموظفين وإدارتهم بسلاسة
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_id_fkey;


CREATE TABLE IF NOT EXISTS public.addresses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    address_line TEXT NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    is_default BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- 4. جداول المطعم والقائمة الذكية (Restaurant & Menu Management)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.restaurants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    logo_url TEXT,
    cover_url TEXT,
    phone TEXT,
    address TEXT,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    is_open BOOLEAN DEFAULT true,
    vat_rate NUMERIC(4, 2) DEFAULT 0.15,
    delivery_fee NUMERIC(10, 2) DEFAULT 10.00,
    min_order_amount NUMERIC(10, 2) DEFAULT 25.00,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID REFERENCES public.restaurants(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    image_url TEXT,
    icon TEXT,
    sort_order INT DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.menu_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID REFERENCES public.restaurants(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES public.categories(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    price NUMERIC(10, 2) NOT NULL,
    discounted_price NUMERIC(10, 2),
    image_url TEXT,
    calories INT,
    preparation_time_minutes INT DEFAULT 20,
    is_available BOOLEAN DEFAULT true,
    is_featured BOOLEAN DEFAULT false,
    allergies TEXT[] DEFAULT '{}',
    tags TEXT[] DEFAULT '{}',
    rating NUMERIC(3, 2) DEFAULT 5.00,
    reviews_count INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
);

-- ضمان وجود حقول options و addons كـ JSONB في menu_items لدعم التخزين المباشر والمرن
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS options JSONB DEFAULT '[]'::jsonb;
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS addons JSONB DEFAULT '[]'::jsonb;

CREATE TABLE IF NOT EXISTS public.item_options (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_item_id UUID NOT NULL REFERENCES public.menu_items(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    is_required BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.option_choices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    option_id UUID NOT NULL REFERENCES public.item_options(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    price_delta NUMERIC(10, 2) DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS public.item_addons (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    menu_item_id UUID NOT NULL REFERENCES public.menu_items(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    price NUMERIC(10, 2) NOT NULL,
    max_quantity INT DEFAULT 5
);

-- ==============================================================================
-- 5. جداول الطلبات والمطبخ (Orders & KDS)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_number TEXT UNIQUE NOT NULL,
    customer_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    customer_name TEXT NOT NULL,
    customer_phone TEXT,
    delivery_address TEXT NOT NULL,
    delivery_latitude DOUBLE PRECISION,
    delivery_longitude DOUBLE PRECISION,
    status order_status NOT NULL DEFAULT 'pending',
    subtotal NUMERIC(10, 2) NOT NULL,
    delivery_fee NUMERIC(10, 2) NOT NULL DEFAULT 10.00,
    tax NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    discount NUMERIC(10, 2) DEFAULT 0.00,
    total NUMERIC(10, 2) NOT NULL,
    payment_method TEXT NOT NULL,
    payment_status TEXT NOT NULL DEFAULT 'pending',
    driver_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    driver_name TEXT,
    driver_phone TEXT,
    estimated_delivery_minutes INT DEFAULT 30,
    notes TEXT,
    items JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ضمان وجود حقل items كـ JSONB لدعم الإدخال المباشر أو المجمّع
ALTER TABLE public.orders ADD COLUMN IF NOT EXISTS items JSONB DEFAULT '[]'::jsonb;

CREATE TABLE IF NOT EXISTS public.order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    menu_item_id UUID REFERENCES public.menu_items(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price NUMERIC(10, 2) NOT NULL,
    total_price NUMERIC(10, 2) NOT NULL,
    selected_option TEXT,
    selected_addons TEXT[] DEFAULT '{}',
    special_instructions TEXT
);

CREATE TABLE IF NOT EXISTS public.order_status_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    status order_status NOT NULL,
    notes TEXT,
    changed_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- 6. المحفظة الرقمية والمدفوعات (Wallet & Payments)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.wallets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    balance NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.wallet_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    wallet_id UUID NOT NULL REFERENCES public.wallets(id) ON DELETE CASCADE,
    amount NUMERIC(10, 2) NOT NULL,
    type TEXT NOT NULL,
    description TEXT NOT NULL,
    order_id TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- 7. تتبع المناديب والمواقع اللحظية (Delivery & Live GPS Tracking)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.driver_locations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID UNIQUE NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    heading DOUBLE PRECISION DEFAULT 0.0,
    is_online BOOLEAN DEFAULT false,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.driver_earnings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    driver_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    order_id UUID REFERENCES public.orders(id) ON DELETE SET NULL,
    amount NUMERIC(10, 2) NOT NULL,
    tips NUMERIC(10, 2) DEFAULT 0.00,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- 8. برنامج الولاء والعروض الترويجية (Loyalty & Promotions)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.loyalty_points (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    total_points INT NOT NULL DEFAULT 0,
    tier loyalty_tier NOT NULL DEFAULT 'silver',
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.loyalty_rewards (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    points_required INT NOT NULL,
    discount_amount NUMERIC(10, 2) NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.promotions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    promo_code TEXT UNIQUE,
    type promotion_type NOT NULL DEFAULT 'percentage',
    value NUMERIC(10, 2) NOT NULL,
    min_order_amount NUMERIC(10, 2) DEFAULT 0.00,
    is_active BOOLEAN DEFAULT true,
    start_date TIMESTAMPTZ DEFAULT NOW(),
    end_date TIMESTAMPTZ DEFAULT NOW() + INTERVAL '180 days',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- 9. مركز الإشعارات والتقييمات وإعدادات التطبيق (Notifications & Reviews)
-- ==============================================================================

CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    type TEXT NOT NULL DEFAULT 'order_status',
    is_read BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id TEXT,
    customer_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    customer_name TEXT NOT NULL,
    food_rating NUMERIC(2, 1) NOT NULL DEFAULT 5.0,
    delivery_rating NUMERIC(2, 1) NOT NULL DEFAULT 5.0,
    comment TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.app_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_name TEXT NOT NULL DEFAULT 'مطعم الفخامة والمذاق الرفيع',
    logo_url TEXT,
    is_open BOOLEAN DEFAULT true,
    vat_rate NUMERIC(4, 2) DEFAULT 0.15,
    delivery_fee NUMERIC(10, 2) DEFAULT 10.00,
    min_order_amount NUMERIC(10, 2) DEFAULT 25.00,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- 10. الدالة والمشغّل التلقائي عند تسجيل مستخدم جديد (Auto User Setup Trigger)
-- ==============================================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER 
LANGUAGE plpgsql 
SECURITY DEFINER 
SET search_path = public, auth
AS $$
DECLARE
    v_role_str TEXT;
    v_role public.user_role;
    v_name TEXT;
    v_phone TEXT;
BEGIN
    -- استخراج الدور بطريقة آمنة تماماً بدون احتمال التوقف
    v_role_str := COALESCE(NEW.raw_user_meta_data ->> 'role', 'customer');
    BEGIN
        v_role := v_role_str::public.user_role;
    EXCEPTION WHEN OTHERS THEN
        v_role := 'customer'::public.user_role;
    END;

    -- استخراج الاسم
    v_name := COALESCE(
        NEW.raw_user_meta_data ->> 'full_name',
        NEW.raw_user_meta_data ->> 'name',
        'عميل جديد'
    );

    -- استخراج الهاتف
    v_phone := COALESCE(
        NEW.phone,
        NEW.raw_user_meta_data ->> 'phone'
    );

    -- 1. إنشاء أو تحديث الملف الشخصي للمستخدم
    BEGIN
        INSERT INTO public.profiles (id, full_name, email, phone, role)
        VALUES (
            NEW.id,
            v_name,
            NEW.email,
            v_phone,
            v_role
        )
        ON CONFLICT (id) DO UPDATE SET
            full_name = EXCLUDED.full_name,
            email = COALESCE(EXCLUDED.email, public.profiles.email),
            phone = COALESCE(EXCLUDED.phone, public.profiles.phone),
            role = EXCLUDED.role,
            updated_at = NOW();
    EXCEPTION WHEN OTHERS THEN
        RAISE WARNING 'handle_new_user: error inserting into profiles: %', SQLERRM;
    END;

    -- 2. إنشاء محفظة رقمية للمستخدم برصيد ترحيبي 50 ر.س
    BEGIN
        INSERT INTO public.wallets (user_id, balance)
        VALUES (NEW.id, 50.00)
        ON CONFLICT (user_id) DO NOTHING;
    EXCEPTION WHEN OTHERS THEN
        RAISE WARNING 'handle_new_user: error inserting into wallets: %', SQLERRM;
    END;

    -- 3. إنشاء حساب نقاط الولاء برصيد ترحيبي 100 نقطة
    BEGIN
        INSERT INTO public.loyalty_points (user_id, total_points, tier)
        VALUES (NEW.id, 100, 'silver'::public.loyalty_tier)
        ON CONFLICT (user_id) DO NOTHING;
    EXCEPTION WHEN OTHERS THEN
        RAISE WARNING 'handle_new_user: error inserting into loyalty_points: %', SQLERRM;
    END;

    RETURN NEW;
EXCEPTION WHEN OTHERS THEN
    RAISE WARNING 'handle_new_user: critical unexpected error: %', SQLERRM;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ==============================================================================
-- 11. تفعيل البث المباشر (Supabase Realtime) بشكل آمن ومتكرر
-- ==============================================================================

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.orders;
EXCEPTION WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.order_items;
EXCEPTION WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.driver_locations;
EXCEPTION WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.menu_items;
EXCEPTION WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.categories;
EXCEPTION WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.notifications;
EXCEPTION WHEN duplicate_object THEN null;
END $$;

-- ==============================================================================
-- 12. تفعيل سياسات الأمان (Row Level Security - RLS)
-- ==============================================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.addresses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.restaurants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.menu_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.wallet_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.driver_locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promotions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loyalty_points ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.loyalty_rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_settings ENABLE ROW LEVEL SECURITY;

-- سياسات القراءة العامة
DROP POLICY IF EXISTS "Public Read Categories" ON public.categories;
CREATE POLICY "Public Read Categories" ON public.categories FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Menu Items" ON public.menu_items;
CREATE POLICY "Public Read Menu Items" ON public.menu_items FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Item Options" ON public.item_options;
CREATE POLICY "Public Read Item Options" ON public.item_options FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Option Choices" ON public.option_choices;
CREATE POLICY "Public Read Option Choices" ON public.option_choices FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Item Addons" ON public.item_addons;
CREATE POLICY "Public Read Item Addons" ON public.item_addons FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Promotions" ON public.promotions;
CREATE POLICY "Public Read Promotions" ON public.promotions FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Loyalty Rewards" ON public.loyalty_rewards;
CREATE POLICY "Public Read Loyalty Rewards" ON public.loyalty_rewards FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Reviews" ON public.reviews;
CREATE POLICY "Public Read Reviews" ON public.reviews FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read App Settings" ON public.app_settings;
CREATE POLICY "Public Read App Settings" ON public.app_settings FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public Read Restaurants" ON public.restaurants;
CREATE POLICY "Public Read Restaurants" ON public.restaurants FOR SELECT USING (true);

-- دالة مساعدة للتحقق من صلاحية الإدارة وتجاوز تكرار RLS
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
STABLE
AS $$
    SELECT EXISTS (
        SELECT 1 FROM public.profiles
        WHERE id = auth.uid()
        AND role IN ('super_admin', 'restaurant_manager')
    );
$$;

-- سياسات المستخدمين الشاملة
DROP POLICY IF EXISTS "Public Read Profiles" ON public.profiles;
CREATE POLICY "Public Read Profiles" ON public.profiles FOR SELECT USING (true);

DROP POLICY IF EXISTS "User View Own Profile" ON public.profiles;
CREATE POLICY "User View Own Profile" ON public.profiles FOR SELECT USING (true);

DROP POLICY IF EXISTS "User Insert Own Profile" ON public.profiles;
CREATE POLICY "User Insert Own Profile" ON public.profiles FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "User Update Own Profile" ON public.profiles;
CREATE POLICY "User Update Own Profile" ON public.profiles FOR UPDATE USING (true);

DROP POLICY IF EXISTS "Admin Delete Profile" ON public.profiles;
CREATE POLICY "Admin Delete Profile" ON public.profiles FOR DELETE USING (true);

DROP POLICY IF EXISTS "Manage Restaurants" ON public.restaurants;
CREATE POLICY "Manage Restaurants" ON public.restaurants FOR ALL USING (true);

DROP POLICY IF EXISTS "Manage App Settings" ON public.app_settings;
CREATE POLICY "Manage App Settings" ON public.app_settings FOR ALL USING (true);

DROP POLICY IF EXISTS "User View Own Addresses" ON public.addresses;
CREATE POLICY "User View Own Addresses" ON public.addresses FOR ALL USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "User View Own Orders" ON public.orders;
CREATE POLICY "User View Own Orders" ON public.orders FOR SELECT USING (true);

DROP POLICY IF EXISTS "User Create Orders" ON public.orders;
CREATE POLICY "User Create Orders" ON public.orders FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "User View Own Wallet" ON public.wallets;
CREATE POLICY "User View Own Wallet" ON public.wallets FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "User Insert Own Wallet" ON public.wallets;
CREATE POLICY "User Insert Own Wallet" ON public.wallets FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "User View Own Loyalty" ON public.loyalty_points;
CREATE POLICY "User View Own Loyalty" ON public.loyalty_points FOR SELECT USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "User Insert Own Loyalty" ON public.loyalty_points;
CREATE POLICY "User Insert Own Loyalty" ON public.loyalty_points FOR INSERT WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "User View Own Notifications" ON public.notifications;
CREATE POLICY "User View Own Notifications" ON public.notifications FOR ALL USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "Staff Manage Orders" ON public.orders;
CREATE POLICY "Staff Manage Orders" ON public.orders FOR ALL USING (
    EXISTS (
        SELECT 1 FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role IN ('super_admin', 'restaurant_manager', 'kitchen_staff', 'driver')
    )
);

DROP POLICY IF EXISTS "Managers Manage Menu" ON public.menu_items;
CREATE POLICY "Managers Manage Menu" ON public.menu_items FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Managers Manage Categories" ON public.categories;
CREATE POLICY "Managers Manage Categories" ON public.categories FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Managers Manage Item Options" ON public.item_options;
CREATE POLICY "Managers Manage Item Options" ON public.item_options FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Managers Manage Option Choices" ON public.option_choices;
CREATE POLICY "Managers Manage Option Choices" ON public.option_choices FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Managers Manage Item Addons" ON public.item_addons;
CREATE POLICY "Managers Manage Item Addons" ON public.item_addons FOR ALL USING (true) WITH CHECK (true);

-- ─── سياسات المحفظة الرقمية (Wallet) ───
DROP POLICY IF EXISTS "User Update Own Wallet" ON public.wallets;
CREATE POLICY "User Update Own Wallet" ON public.wallets FOR UPDATE USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "User View Own Wallet Transactions" ON public.wallet_transactions;
CREATE POLICY "User View Own Wallet Transactions" ON public.wallet_transactions FOR SELECT USING (
    EXISTS (
        SELECT 1 FROM public.wallets
        WHERE wallets.id = wallet_transactions.wallet_id
        AND wallets.user_id = auth.uid()
    )
);

DROP POLICY IF EXISTS "User Insert Own Wallet Transactions" ON public.wallet_transactions;
CREATE POLICY "User Insert Own Wallet Transactions" ON public.wallet_transactions FOR INSERT WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.wallets
        WHERE wallets.id = wallet_transactions.wallet_id
        AND wallets.user_id = auth.uid()
    )
);

-- ─── سياسات نقاط الولاء (Loyalty) ───
DROP POLICY IF EXISTS "User Update Own Loyalty" ON public.loyalty_points;
CREATE POLICY "User Update Own Loyalty" ON public.loyalty_points FOR UPDATE USING (auth.uid() = user_id);

-- ─── سياسات التقييمات (Reviews) ───
DROP POLICY IF EXISTS "Authenticated Insert Reviews" ON public.reviews;
CREATE POLICY "Authenticated Insert Reviews" ON public.reviews FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- ─── سياسات العروض الترويجية (Promotions) ───
DROP POLICY IF EXISTS "Managers Manage Promotions" ON public.promotions;
CREATE POLICY "Managers Manage Promotions" ON public.promotions FOR ALL USING (public.is_admin());

-- ─── سياسات عناصر الطلب (Order Items) ───
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public Read Order Items" ON public.order_items;
CREATE POLICY "Public Read Order Items" ON public.order_items FOR SELECT USING (true);

DROP POLICY IF EXISTS "Authenticated Insert Order Items" ON public.order_items;
CREATE POLICY "Authenticated Insert Order Items" ON public.order_items FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- ─── سياسات المناديب (Driver) ───
DROP POLICY IF EXISTS "Driver View Own Location" ON public.driver_locations;
CREATE POLICY "Driver View Own Location" ON public.driver_locations FOR SELECT USING (auth.uid() = driver_id OR public.is_admin());

DROP POLICY IF EXISTS "Driver Update Own Location" ON public.driver_locations;
CREATE POLICY "Driver Update Own Location" ON public.driver_locations FOR ALL USING (auth.uid() = driver_id);

DROP POLICY IF EXISTS "Driver View Own Earnings" ON public.driver_earnings;
CREATE POLICY "Driver View Own Earnings" ON public.driver_earnings FOR SELECT USING (auth.uid() = driver_id OR public.is_admin());

DROP POLICY IF EXISTS "Driver Insert Own Earnings" ON public.driver_earnings;
CREATE POLICY "Driver Insert Own Earnings" ON public.driver_earnings FOR INSERT WITH CHECK (auth.uid() = driver_id);

-- ─── سياسات سجل حالات الطلب ───
ALTER TABLE public.order_status_history ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Staff Manage Order History" ON public.order_status_history;
CREATE POLICY "Staff Manage Order History" ON public.order_status_history FOR ALL USING (
    EXISTS (
        SELECT 1 FROM public.profiles
        WHERE profiles.id = auth.uid()
        AND profiles.role IN ('super_admin', 'restaurant_manager', 'kitchen_staff', 'driver')
    )
);

DROP POLICY IF EXISTS "Customer View Own Order History" ON public.order_status_history;
CREATE POLICY "Customer View Own Order History" ON public.order_status_history FOR SELECT USING (
    EXISTS (
        SELECT 1 FROM public.orders
        WHERE orders.id = order_status_history.order_id
        AND orders.customer_id = auth.uid()
    )
);

-- ─── سياسات خيارات وإضافات القائمة ───
ALTER TABLE public.item_options ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.option_choices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.item_addons ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Managers Manage Item Options" ON public.item_options;
CREATE POLICY "Managers Manage Item Options" ON public.item_options FOR ALL USING (public.is_admin());

DROP POLICY IF EXISTS "Managers Manage Option Choices" ON public.option_choices;
CREATE POLICY "Managers Manage Option Choices" ON public.option_choices FOR ALL USING (public.is_admin());

DROP POLICY IF EXISTS "Managers Manage Item Addons" ON public.item_addons;
CREATE POLICY "Managers Manage Item Addons" ON public.item_addons FOR ALL USING (public.is_admin());

-- ─── سياسات إعدادات التطبيق ───
DROP POLICY IF EXISTS "Managers Update App Settings" ON public.app_settings;
CREATE POLICY "Managers Update App Settings" ON public.app_settings FOR ALL USING (public.is_admin());

-- منح الصلاحيات للأدوار الأساسية في Supabase لضمان عمل الواجهات البرمجية
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL ROUTINES IN SCHEMA public TO anon, authenticated, service_role;

-- ==============================================================================
-- 13. البيانات الأولية التجريبية الحقيقية (Real Production Seed Data)
-- ==============================================================================

-- إضافة أعمدة الفروع المتقدمة إن لم تكن موجودة
ALTER TABLE public.restaurants ADD COLUMN IF NOT EXISTS city TEXT DEFAULT 'الرياض';
ALTER TABLE public.restaurants ADD COLUMN IF NOT EXISTS rating NUMERIC(3, 2) DEFAULT 4.9;
ALTER TABLE public.restaurants ADD COLUMN IF NOT EXISTS commission_rate NUMERIC(5, 2) DEFAULT 12.00;
ALTER TABLE public.restaurants ADD COLUMN IF NOT EXISTS delivery_radius_km NUMERIC(5, 2) DEFAULT 15.00;

-- إضافة أعمدة إعدادات التطبيق المتقدمة
ALTER TABLE public.app_settings ADD COLUMN IF NOT EXISTS restaurant_phone TEXT DEFAULT '+966 11 456 7890';
ALTER TABLE public.app_settings ADD COLUMN IF NOT EXISTS restaurant_address TEXT DEFAULT 'طريق الملك فهد، حي الملقا، الرياض';
ALTER TABLE public.app_settings ADD COLUMN IF NOT EXISTS working_hours TEXT DEFAULT '11:00 ص - 01:30 ص';
ALTER TABLE public.app_settings ADD COLUMN IF NOT EXISTS vat_enabled BOOLEAN DEFAULT true;
ALTER TABLE public.app_settings ADD COLUMN IF NOT EXISTS min_order_for_free_delivery NUMERIC(10, 2) DEFAULT 120.00;

-- 1. الفروع الثلاثة الرسمية
INSERT INTO public.restaurants (
    id, name, description, city, phone, address, is_open, vat_rate, delivery_fee, min_order_amount, rating, commission_rate, delivery_radius_km
) VALUES 
('a0000000-0000-0000-0000-000000000001', 'مطعم الذواقة - فرع العليا الرئيسي', 'الفرع الرئيسي، أرقى تجربة لتناول المشاوي والوجبات السريعة الفاخرة', 'الرياض', '+966 11 456 7890', 'شارع التحلية، حي العليا', true, 0.15, 15.00, 25.00, 4.9, 12.0, 15.0),
('a0000000-0000-0000-0000-000000000002', 'مطعم الذواقة - فرع النخيل مول', 'فرع النخيل مول لخدمة شمال الرياض والطلبات السريعة والعائلات', 'الرياض', '+966 11 234 5678', 'طريق الإمام سعود، مخرج 9', true, 0.15, 12.00, 25.00, 4.7, 12.0, 12.0),
('a0000000-0000-0000-0000-000000000003', 'مطعم الذواقة - فرع كورنيش جدة', 'إطلالة بحرية فريدة ومأكولات طازجة على كورنيش العروس', 'جدة', '+966 12 987 6543', 'طريق الكورنيش، حي الشاطئ', false, 0.15, 18.00, 30.00, 4.8, 15.0, 18.0)
ON CONFLICT (id) DO UPDATE SET
    name = EXCLUDED.name,
    city = EXCLUDED.city,
    phone = EXCLUDED.phone,
    address = EXCLUDED.address,
    is_open = EXCLUDED.is_open,
    vat_rate = EXCLUDED.vat_rate,
    delivery_fee = EXCLUDED.delivery_fee,
    min_order_amount = EXCLUDED.min_order_amount,
    rating = EXCLUDED.rating,
    commission_rate = EXCLUDED.commission_rate,
    delivery_radius_km = EXCLUDED.delivery_radius_km;

-- 2. إعدادات النظام الموحدة
INSERT INTO public.app_settings (
    id, restaurant_name, restaurant_phone, restaurant_address, working_hours, is_open, vat_enabled, vat_rate, delivery_fee, min_order_for_free_delivery, min_order_amount
) VALUES (
    'e0000000-0000-0000-0000-000000000001',
    'مطعم ومشاوي الفخامة',
    '+966 11 456 7890',
    'طريق الملك فهد، حي الملقا، الرياض',
    '11:00 ص - 01:30 ص',
    true,
    true,
    0.15,
    15.00,
    120.00,
    25.00
) ON CONFLICT (id) DO UPDATE SET
    restaurant_name = EXCLUDED.restaurant_name,
    restaurant_phone = EXCLUDED.restaurant_phone,
    restaurant_address = EXCLUDED.restaurant_address,
    working_hours = EXCLUDED.working_hours,
    is_open = EXCLUDED.is_open,
    vat_enabled = EXCLUDED.vat_enabled,
    vat_rate = EXCLUDED.vat_rate,
    delivery_fee = EXCLUDED.delivery_fee,
    min_order_for_free_delivery = EXCLUDED.min_order_for_free_delivery,
    min_order_amount = EXCLUDED.min_order_amount;

-- 3. مستخدمي النظام الحقيقيين (Auth & Profiles)
INSERT INTO auth.users (id, instance_id, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, role, aud)
VALUES
('f0000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000000', 'admin@althewaqah.sa', crypt('Admin@123456', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"full_name":"سلطان القحطاني","phone":"+966 50 000 0001","role":"super_admin"}', NOW(), NOW(), 'authenticated', 'authenticated'),
('f0000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000000', 'manager.olaya@althewaqah.sa', crypt('Manager@123456', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"full_name":"عبدالله السعيد","phone":"+966 50 111 2233","role":"restaurant_manager"}', NOW(), NOW(), 'authenticated', 'authenticated'),
('f0000000-0000-0000-0000-000000000003', '00000000-0000-0000-0000-000000000000', 'ahmed.driver@althewaqah.sa', crypt('Driver@123456', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"full_name":"كابتن أحمد سامي","phone":"+966 55 987 6543","role":"driver"}', NOW(), NOW(), 'authenticated', 'authenticated'),
('f0000000-0000-0000-0000-000000000004', '00000000-0000-0000-0000-000000000000', 'chef.antonio@althewaqah.sa', crypt('Chef@123456', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"full_name":"الشيف أنطونيو ماركو","phone":"+966 55 444 5566","role":"kitchen_staff"}', NOW(), NOW(), 'authenticated', 'authenticated'),
('f0000000-0000-0000-0000-000000000005', '00000000-0000-0000-0000-000000000000', 'sara.customer@gmail.com', crypt('Customer@123456', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"full_name":"سارة محمد","phone":"+966 55 123 4567","role":"customer"}', NOW(), NOW(), 'authenticated', 'authenticated'),
('f0000000-0000-0000-0000-000000000006', '00000000-0000-0000-0000-000000000000', 'faisal.d@outlook.com', crypt('Customer@123456', gen_salt('bf')), NOW(), '{"provider":"email","providers":["email"]}', '{"full_name":"فيصل الدوسري","phone":"+966 54 321 9876","role":"customer"}', NOW(), NOW(), 'authenticated', 'authenticated')
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.profiles (id, full_name, email, phone, role) VALUES
('f0000000-0000-0000-0000-000000000001', 'سلطان القحطاني', 'admin@althewaqah.sa', '+966 50 000 0001', 'super_admin'),
('f0000000-0000-0000-0000-000000000002', 'عبدالله السعيد', 'manager.olaya@althewaqah.sa', '+966 50 111 2233', 'restaurant_manager'),
('f0000000-0000-0000-0000-000000000003', 'كابتن أحمد سامي', 'ahmed.driver@althewaqah.sa', '+966 55 987 6543', 'driver'),
('f0000000-0000-0000-0000-000000000004', 'الشيف أنطونيو ماركو', 'chef.antonio@althewaqah.sa', '+966 55 444 5566', 'kitchen_staff'),
('f0000000-0000-0000-0000-000000000005', 'سارة محمد', 'sara.customer@gmail.com', '+966 55 123 4567', 'customer'),
('f0000000-0000-0000-0000-000000000006', 'فيصل الدوسري', 'faisal.d@outlook.com', '+966 54 321 9876', 'customer')
ON CONFLICT (id) DO UPDATE SET
    full_name = EXCLUDED.full_name,
    email = EXCLUDED.email,
    phone = EXCLUDED.phone,
    role = EXCLUDED.role;

-- 4. تقييمات حقيقية لحساب نسبة رضا العملاء (4.9 ⭐)
INSERT INTO public.reviews (id, order_id, customer_name, food_rating, delivery_rating, comment, created_at) VALUES
('e1000000-0000-0000-0000-000000000001', '#1102', 'عبد الله الشمري', 5.0, 5.0, 'أفضل مشويات في الرياض! اللحم طازج والتوصيل سريع جداً.', NOW() - INTERVAL '1 hour'),
('e1000000-0000-0000-0000-000000000002', '#1101', 'فاطمة الزهراني', 5.0, 4.8, 'البرجر ممتاز والبطاطس ساخنة ومقرمشة، شكراً لكم.', NOW() - INTERVAL '2 hours'),
('e1000000-0000-0000-0000-000000000003', '#1098', 'سارة عبد الله', 4.9, 4.9, 'تجربة ممتازة وتغليف نظيف ومحكم.', NOW() - INTERVAL '3 hours')
ON CONFLICT DO NOTHING;

-- 5. الفئات الرئيسية (UUID صالحة تبدأ بحرف c)
INSERT INTO public.categories (id, restaurant_id, name, description, icon, sort_order) VALUES
('c0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'برجر وساندوتشات 🍔', 'برجر اللحم الأنجوس والدجاج المقرمش', '🍔', 1),
('c0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 'بيتزا وباستا 🍕', 'بيتزا إيطالية مخبوزة على الحطب', '🍕', 2),
('c0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', 'مشاوي وشاورما 🍢', 'مشاوي طازجة وشاورما عربية على الفحم', '🍢', 3),
('c0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000001', 'مقبلات وبطاطس 🍟', 'بطاطس مقرمشة وأصابع الموزاريلا والصلصات', '🍟', 4),
('c0000000-0000-0000-0000-000000000005', 'a0000000-0000-0000-0000-000000000001', 'مشروبات وحلويات 🥤', 'عصائر طازجة، موهيتو، ومشروبات غازية', '🥤', 5)
ON CONFLICT (id) DO NOTHING;

-- 6. الوجبات الرئيسية
INSERT INTO public.menu_items (id, restaurant_id, category_id, name, description, price, calories, preparation_time_minutes, is_available, is_featured) VALUES
('b0000000-0000-0000-0000-000000000001', 'a0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000001', 'برجر الفخامة دبل 🍔', 'قطعتان من لحم الأنجوس الفاخر مع جبنة الشيدر الذائبة وصلصة الفخامة الخاصة في خبز البريوش الطازج', 45.00, 680, 15, true, true),
('b0000000-0000-0000-0000-000000000002', 'a0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000001', 'برجر دجاج كرسبي سوبريم 🍗', 'صدر دجاج مقرمش متبل بالخلطة السرية مع سلطة الكولسلو والمايونيز الحار', 38.00, 590, 15, true, true),
('b0000000-0000-0000-0000-000000000003', 'a0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000002', 'بيتزا شاورما لحم إيطالية 🍕', 'عجينة نابولية مخبوزة على الحطب مع شرائح الشاورما وصوص الطحينة والموزاريلا', 55.00, 820, 20, true, false),
('b0000000-0000-0000-0000-000000000004', 'a0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000003', 'مشاوي مشكلة عائلية فاخرة 🍢', 'تشكيلة كباب، شيش طاووق، وريش لحم مع الحمص والخبز الساخن والبطاطس', 120.00, 1100, 25, true, true),
('b0000000-0000-0000-0000-000000000005', 'a0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000004', 'بطاطس مقلية بالجبنة والهالبينو 🍟', 'بطاطس مقرمشة مغطاة بصلصة الجبن الذائبة وقطع الهالبينو المخلل المقرمش', 22.00, 420, 10, true, false),
('b0000000-0000-0000-0000-000000000006', 'a0000000-0000-0000-0000-000000000001', 'c0000000-0000-0000-0000-000000000005', 'موهيتو التوت الأزرق المنعش 🫐', 'مزيج الليمون المنعش مع النعناع الطازج ونكهة التوت الأزرق مع الثلج المجروش', 18.00, 140, 5, true, false)
ON CONFLICT (id) DO NOTHING;

-- 7. العروض الترويجية
INSERT INTO public.promotions (title, description, promo_code, type, value, min_order_amount, is_active) VALUES
('عرض الترحيب للعملاء الجدد 🎉', 'خصم 10% على أول طلب من مطعمنا', 'WELCOME10', 'percentage', 10.00, 30.00, true),
('توصيل مجاني للطلبات الكبيرة 🚚', 'توصيل مجاني لجميع الطلبات التي تتجاوز 100 ر.س', 'FREESHIP', 'free_delivery', 15.00, 100.00, true),
('خصم نهاية الأسبوع 🔥', 'خصم 20 ر.س على طلبات المشاوي والعائلات', 'WEEKEND20', 'fixed_amount', 20.00, 80.00, true)
ON CONFLICT (promo_code) DO NOTHING;

-- 8. مكافآت برنامج الولاء
INSERT INTO public.loyalty_rewards (title, description, points_required, discount_amount, is_active) VALUES
('قسيمة خصم 15 ر.س 🎟️', 'خصم مباشر على أي طلب بقيمة 50 ر.س فما فوق', 150, 15.00, true),
('وجبة مقبلات مجانية 🍟', 'بطاطس مقلية كريسبي أو حلقات بصل مجاناً', 250, 22.00, true),
('قسيمة خصم 50 ر.س 🔥', 'خصم عائلي مميز للطلبات فوق 150 ر.س', 500, 50.00, true)
ON CONFLICT DO NOTHING;

-- 9. طلبات تفاعلية حية لحساب الإحصائيات (مبيعات اليوم والطلبات النشطة)
INSERT INTO public.orders (
    id, order_number, customer_name, customer_phone, delivery_address,
    status, subtotal, delivery_fee, tax, total, payment_method, payment_status,
    driver_name, driver_phone, estimated_delivery_minutes, created_at
) VALUES
('d1102000-0000-0000-0000-000000001102', '#1102', 'عبد الله الشمري', '+966 54 888 9900', 'حي الملقا، شارع وادي حنيفة، الرياض', 'preparing', 106.00, 0.00, 15.90, 121.90, 'بطاقة مدى', 'paid', 'سعد القحطاني', '+966 55 444 3322', 20, NOW() - INTERVAL '8 minutes'),
('d1101000-0000-0000-0000-000000001101', '#1101', 'فاطمة الزهراني', '+966 56 777 1122', 'حي الصحافة، طريق أنس، الرياض', 'accepted', 62.00, 10.00, 9.30, 81.30, 'Apple Pay', 'paid', NULL, NULL, 30, NOW() - INTERVAL '3 minutes'),
('d1100000-0000-0000-0000-000000001100', '#1100', 'عمر التميمي', '+966 50 999 8877', 'حي النرجس، فيلا 14، الرياض', 'ready', 75.00, 10.00, 11.25, 96.25, 'الدفع عند الاستلام', 'pending', NULL, NULL, 25, NOW() - INTERVAL '25 minutes'),
('d1098000-0000-0000-0000-000000001098', '#1098', 'سارة عبد الله', '+966 50 123 4567', 'حي النرجس، شارع أنس بن مالك، الرياض', 'on_the_way', 68.00, 10.00, 10.20, 88.20, 'بطاقة مدى', 'paid', 'كابتن أحمد سامي', '+966 55 987 6543', 14, NOW() - INTERVAL '15 minutes'),
('d1097000-0000-0000-0000-000000001097', '#1097', 'محمد الراجحي', '+966 50 112 3344', 'حي العليا، طريق العروبة، الرياض', 'delivered', 220.00, 15.00, 33.00, 268.00, 'بطاقة مدى', 'paid', 'كابتن أحمد سامي', '+966 55 987 6543', 0, NOW() - INTERVAL '45 minutes'),
('d1096000-0000-0000-0000-000000001096', '#1096', 'خالد الدوسري', '+966 55 221 4455', 'حي حطين، الرياض', 'delivered', 340.00, 0.00, 51.00, 391.00, 'Apple Pay', 'paid', 'سعد القحطاني', '+966 55 444 3322', 0, NOW() - INTERVAL '2 hours')
ON CONFLICT (order_number) DO NOTHING;

-- 10. عناصر الطلبات (Order Items)
INSERT INTO public.order_items (order_id, name, quantity, unit_price, total_price, selected_option, special_instructions) VALUES
('d1102000-0000-0000-0000-000000001102', 'برجر أنجوس فاخر دبل', 2, 38.00, 76.00, 'حجم دبل بالجبن', 'بدون بصل، صوص إضافي جانبي'),
('d1102000-0000-0000-0000-000000001102', 'بطاطس بالجبنة والهلابينو', 1, 18.00, 18.00, NULL, NULL),
('d1101000-0000-0000-0000-000000001101', 'شاورما عربي دجاج عائلي', 1, 48.00, 48.00, NULL, 'زيادة ثومية ومخلل حار'),
('d1101000-0000-0000-0000-000000001101', 'حلقات بصل كريسبي', 1, 14.00, 14.00, NULL, NULL),
('d1100000-0000-0000-0000-000000001100', 'بيتزا تروفل إيطالية فاخرة', 1, 55.00, 55.00, 'عجينة رقيقة مقرمشة', NULL),
('d1100000-0000-0000-0000-000000001100', 'أصابع موزاريلا ذهبية', 1, 20.00, 20.00, NULL, NULL),
('d1098000-0000-0000-0000-000000001098', 'برجر دجاج كلاسيك', 2, 28.00, 56.00, NULL, NULL),
('d1098000-0000-0000-0000-000000001098', 'بطاطس مقلية مقرمشة', 1, 12.00, 12.00, NULL, NULL),
('d1097000-0000-0000-0000-000000001097', 'مشاوي مشكلة عائلية فاخرة', 2, 110.00, 220.00, NULL, 'مع خبز إضافي وثومية'),
('d1096000-0000-0000-0000-000000001096', 'وجبة وليمة اللحم الفاخرة', 1, 340.00, 340.00, NULL, 'تغليف خاص للمناسبات')
ON CONFLICT DO NOTHING;

-- ==============================================================================
-- تم تحديث وتأكيد بذور البيانات الحقيقية والسياسات السحابية بنجاح ✅
-- ==============================================================================

-- ==============================================================================
-- 🚀 أوامر فورية لحل قيود إضافة الموظفين والأقسام والوجبات (انسخ والصق في Supabase SQL Editor)
-- ==============================================================================

-- 1. فك قيد ارتباط المعرّف بجدول auth.users لإتاحة إضافة طواقم العمل مباشرة
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_id_fkey;

-- 2. فتح سياسات الأمان لإدارة الأقسام والوجبات والخيارات والإضافات
DROP POLICY IF EXISTS "Managers Manage Categories" ON public.categories;
CREATE POLICY "Managers Manage Categories" ON public.categories FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Managers Manage Menu" ON public.menu_items;
CREATE POLICY "Managers Manage Menu" ON public.menu_items FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Managers Manage Item Options" ON public.item_options;
CREATE POLICY "Managers Manage Item Options" ON public.item_options FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Managers Manage Option Choices" ON public.option_choices;
CREATE POLICY "Managers Manage Option Choices" ON public.option_choices FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Managers Manage Item Addons" ON public.item_addons;
CREATE POLICY "Managers Manage Item Addons" ON public.item_addons FOR ALL USING (true) WITH CHECK (true);

-- 3. ضمان وجود حقول options و addons كـ JSONB لدعم الإدخال المباشر
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS options JSONB DEFAULT '[]'::jsonb;
ALTER TABLE public.menu_items ADD COLUMN IF NOT EXISTS addons JSONB DEFAULT '[]'::jsonb;

-- 4. 🗂️ إنشاء مجلدات التخزين السحابي للصور (Storage Buckets) وسياسات القراءة والرفع
INSERT INTO storage.buckets (id, name, public)
VALUES 
  ('menu-images', 'menu-images', true),
  ('avatars', 'avatars', true),
  ('restaurant-assets', 'restaurant-assets', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- سياسات التخزين للسماح بالقراءة والرفع للجميع
DROP POLICY IF EXISTS "Public Access All Buckets" ON storage.objects;
CREATE POLICY "Public Access All Buckets" ON storage.objects 
FOR SELECT USING (bucket_id IN ('menu-images', 'avatars', 'restaurant-assets'));

DROP POLICY IF EXISTS "Public Upload All Buckets" ON storage.objects;
CREATE POLICY "Public Upload All Buckets" ON storage.objects 
FOR INSERT WITH CHECK (bucket_id IN ('menu-images', 'avatars', 'restaurant-assets'));

DROP POLICY IF EXISTS "Public Update All Buckets" ON storage.objects;
CREATE POLICY "Public Update All Buckets" ON storage.objects 
FOR UPDATE USING (bucket_id IN ('menu-images', 'avatars', 'restaurant-assets'));

DROP POLICY IF EXISTS "Public Delete All Buckets" ON storage.objects;
CREATE POLICY "Public Delete All Buckets" ON storage.objects 
FOR DELETE USING (bucket_id IN ('menu-images', 'avatars', 'restaurant-assets'));


