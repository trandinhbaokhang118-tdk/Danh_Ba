-- =============================================
-- SIMPLE CONTACTS TABLE SCHEMA
-- File: schema_contacts_simple.sql
-- Purpose: Basic contacts table with all required columns
-- Use this for initial setup or migration
-- =============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create simple contacts table
CREATE TABLE IF NOT EXISTS contacts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    
    -- Basic Info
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

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_contacts_user_id ON contacts(user_id);
CREATE INDEX IF NOT EXISTS idx_contacts_name ON contacts(user_id, name);
CREATE INDEX IF NOT EXISTS idx_contacts_favorite ON contacts(user_id, favorite) WHERE favorite = TRUE;
CREATE INDEX IF NOT EXISTS idx_contacts_emergency ON contacts(user_id, emergency) WHERE emergency = TRUE;
CREATE INDEX IF NOT EXISTS idx_contacts_blocked ON contacts(user_id, blocked) WHERE blocked = TRUE;
CREATE INDEX IF NOT EXISTS idx_contacts_deleted ON contacts(user_id, deleted) WHERE deleted = FALSE;
CREATE INDEX IF NOT EXISTS idx_contacts_updated_at ON contacts(user_id, updated_at DESC);

-- Enable Row Level Security
ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;

-- RLS Policies: Users can only access their own contacts
CREATE POLICY "Users can view own contacts" ON contacts
    FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can create own contacts" ON contacts
    FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own contacts" ON contacts
    FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own contacts" ON contacts
    FOR DELETE USING (auth.uid() = user_id);

-- Trigger to auto-update updated_at timestamp
CREATE OR REPLACE FUNCTION update_contacts_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_contacts_updated_at
    BEFORE UPDATE ON contacts
    FOR EACH ROW
    EXECUTE FUNCTION update_contacts_updated_at();

-- Add comments for documentation
COMMENT ON TABLE contacts IS 'Main contacts table with basic information and status flags';
COMMENT ON COLUMN contacts.favorite IS 'Marks contact as favorite';
COMMENT ON COLUMN contacts.emergency IS 'Marks contact as emergency contact';
COMMENT ON COLUMN contacts.blocked IS 'Marks contact as blocked';
COMMENT ON COLUMN contacts.deleted IS 'Soft delete flag - contact is hidden but not permanently removed';

-- =============================================
-- END OF FILE
-- =============================================
