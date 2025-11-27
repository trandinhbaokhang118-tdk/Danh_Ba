-- =============================================
-- SAFE MIGRATION: Drop old structure and create simple contacts table
-- File: migrate_to_simple_contacts.sql
-- ⚠️ WARNING: This will delete existing contacts data!
-- Only use this if you're starting fresh or can backup/restore data
-- =============================================

-- Step 1: Drop existing contacts table and related objects
DROP TABLE IF EXISTS public.contact_activities CASCADE;
DROP TABLE IF EXISTS public.contact_emails CASCADE;
DROP TABLE IF EXISTS public.contact_phones CASCADE;
DROP TABLE IF EXISTS public.contact_socials CASCADE;
DROP TABLE IF EXISTS public.contact_group_members CASCADE;
DROP TABLE IF EXISTS public.contact_tags CASCADE;
DROP TABLE IF EXISTS public.contacts CASCADE;

-- Step 2: Drop related types if they exist
DROP TYPE IF EXISTS activity_type CASCADE;
DROP TYPE IF EXISTS email_type CASCADE;
DROP TYPE IF EXISTS phone_type CASCADE;
DROP TYPE IF EXISTS social_platform CASCADE;

-- Step 3: Create simple contacts table
CREATE TABLE public.contacts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Basic Info (using single 'name' field instead of first_name/last_name)
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    email VARCHAR(255),
    note TEXT,
    avatar_url TEXT,
    
    -- Status Flags
    favorite BOOLEAN NOT NULL DEFAULT FALSE,
    emergency BOOLEAN NOT NULL DEFAULT FALSE,
    blocked BOOLEAN NOT NULL DEFAULT FALSE,
    deleted BOOLEAN NOT NULL DEFAULT FALSE,
    
    -- Timestamps
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Step 4: Create indexes for better performance
CREATE INDEX idx_contacts_user_id ON public.contacts(user_id);
CREATE INDEX idx_contacts_name ON public.contacts(user_id, name);
CREATE INDEX idx_contacts_favorite ON public.contacts(user_id, favorite) WHERE favorite = TRUE;
CREATE INDEX idx_contacts_emergency ON public.contacts(user_id, emergency) WHERE emergency = TRUE;
CREATE INDEX idx_contacts_blocked ON public.contacts(user_id, blocked) WHERE blocked = TRUE;
CREATE INDEX idx_contacts_deleted ON public.contacts(user_id, deleted) WHERE deleted = FALSE;
CREATE INDEX idx_contacts_updated_at ON public.contacts(user_id, updated_at DESC);

-- Step 5: Enable Row Level Security
ALTER TABLE public.contacts ENABLE ROW LEVEL SECURITY;

-- Step 6: Create RLS Policies
CREATE POLICY "Users can view own contacts" ON public.contacts
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can create own contacts" ON public.contacts
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own contacts" ON public.contacts
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own contacts" ON public.contacts
    FOR DELETE USING (auth.uid() = user_id);

-- Step 7: Create trigger for auto-update timestamp
CREATE OR REPLACE FUNCTION update_contacts_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_contacts_updated_at
    BEFORE UPDATE ON public.contacts
    FOR EACH ROW
    EXECUTE FUNCTION update_contacts_updated_at();

-- Step 8: Add comments
COMMENT ON TABLE public.contacts IS 'Simple contacts table with basic information';
COMMENT ON COLUMN public.contacts.name IS 'Full name of the contact (single field)';
COMMENT ON COLUMN public.contacts.favorite IS 'Marks contact as favorite';
COMMENT ON COLUMN public.contacts.emergency IS 'Marks contact as emergency contact';
COMMENT ON COLUMN public.contacts.blocked IS 'Marks contact as blocked';
COMMENT ON COLUMN public.contacts.deleted IS 'Soft delete flag';

-- =============================================
-- MIGRATION COMPLETE
-- Next: Run seed_contacts.sql to add sample data
-- =============================================
