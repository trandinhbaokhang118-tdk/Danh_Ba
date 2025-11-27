-- =============================================
-- ADD MISSING COLUMNS TO CONTACTS TABLE
-- File: add_missing_columns.sql
-- Purpose: Add emergency and blocked columns to existing contacts table
-- =============================================

-- Run this in Supabase SQL Editor to fix the schema

-- Add emergency column (for emergency contacts marking)
ALTER TABLE contacts 
ADD COLUMN IF NOT EXISTS emergency BOOLEAN DEFAULT FALSE;

-- Add blocked column (for blocked contacts)
ALTER TABLE contacts 
ADD COLUMN IF NOT EXISTS blocked BOOLEAN DEFAULT FALSE;

-- Add deleted column if not exists (soft delete flag)
ALTER TABLE contacts 
ADD COLUMN IF NOT EXISTS deleted BOOLEAN DEFAULT FALSE;

-- Create index for better query performance
CREATE INDEX IF NOT EXISTS idx_contacts_emergency ON contacts(user_id, emergency) WHERE emergency = TRUE;
CREATE INDEX IF NOT EXISTS idx_contacts_blocked ON contacts(user_id, blocked) WHERE blocked = TRUE;
CREATE INDEX IF NOT EXISTS idx_contacts_deleted ON contacts(user_id, deleted) WHERE deleted = FALSE;

-- Update existing records to have default values
UPDATE contacts SET emergency = FALSE WHERE emergency IS NULL;
UPDATE contacts SET blocked = FALSE WHERE blocked IS NULL;
UPDATE contacts SET deleted = FALSE WHERE deleted IS NULL;

-- Add NOT NULL constraints after setting defaults
ALTER TABLE contacts ALTER COLUMN emergency SET NOT NULL;
ALTER TABLE contacts ALTER COLUMN blocked SET NOT NULL;
ALTER TABLE contacts ALTER COLUMN deleted SET NOT NULL;

-- Add comment for documentation
COMMENT ON COLUMN contacts.emergency IS 'Marks this contact as an emergency contact';
COMMENT ON COLUMN contacts.blocked IS 'Marks this contact as blocked';
COMMENT ON COLUMN contacts.deleted IS 'Soft delete flag - contact is hidden but not removed';

-- =============================================
-- END OF FILE
-- =============================================
