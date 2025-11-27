-- =============================================
-- SUPABASE CONTACTS APP - SAMPLE CONTACT SEEDING
-- File: seed_contacts.sql
-- Purpose: Provide reusable RPC functions to add sample contacts
--          and a helper to add a single contact with phone & email.
-- =============================================

-- NOTE: Run these statements in the Supabase SQL editor.
-- After creation, you can call:
--   select seed_sample_contacts();            -- One-time bulk seed (idempotent)
--   select add_contact('Hoang','Le','+84901234567','hoang.le@example.com', true);
-- from your client using Supabase's RPC interface.

-- =============================================
-- 1. FUNCTION: seed_sample_contacts()
--    Inserts a starter set of contacts (ONLY if the user has none).
-- =============================================
CREATE OR REPLACE FUNCTION seed_sample_contacts()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    existing_count INT;
BEGIN
    -- Check if current user already has contacts
    SELECT COUNT(*) INTO existing_count FROM contacts WHERE user_id = auth.uid();
    IF existing_count > 0 THEN
        -- Do nothing if user already has data
        RETURN;
    END IF;

    -- Insert sample contacts
    WITH inserted AS (
        INSERT INTO contacts (
            user_id, first_name, last_name, nickname, company, job_title, department,
            address_city, address_country, website, notes, is_favorite
        ) VALUES
        (auth.uid(), 'An',    'Nguyen', 'An',    'FPT Software', 'Kỹ sư phần mềm', 'R&D', 'Hà Nội',    'Việt Nam', 'https://fpt.com', 'Bạn học đại học', true),
        (auth.uid(), 'Bình',  'Trần',   NULL,    'VNG',          'Thiết kế UI',    'Design', 'TP.HCM', 'Việt Nam', NULL, 'Gặp ở sự kiện công nghệ', false),
        (auth.uid(), 'Chi',   'Phạm',   'Chi',   'Viettel',      'Quản lý dự án',  'PMO', 'Đà Nẵng',    'Việt Nam', NULL, 'Liên hệ doanh nghiệp', true),
        (auth.uid(), 'Dũng',  'Lê',     NULL,    'VinGroup',     'Phân tích dữ liệu', 'Data', 'TP.HCM', 'Việt Nam', 'https://vingroup.net', 'Quan hệ đối tác', false),
        (auth.uid(), 'Em',    'Hoàng',  'Mí',    'Freelance',    'Marketing',     NULL, 'Huế',        'Việt Nam', NULL, 'Bạn thân', true)
        RETURNING id, first_name
    )
    -- Primary phones
    INSERT INTO contact_phones (contact_id, phone_number, phone_type, is_primary)
    SELECT i.id,
           CASE i.first_name
               WHEN 'An'   THEN '+84901234567'
               WHEN 'Bình' THEN '+84908889999'
               WHEN 'Chi'  THEN '+84882223344'
               WHEN 'Dũng' THEN '+84907776655'
               WHEN 'Em'   THEN '+84770001122'
           END,
           'mobile', true
    FROM inserted i;

    -- Primary emails
    INSERT INTO contact_emails (contact_id, email, email_type, is_primary)
    SELECT i.id,
           LOWER(i.first_name) || '.contact@example.com',
           'personal', true
    FROM inserted i;

    -- Sample social handles (only favorites)
    INSERT INTO contact_socials (contact_id, platform, username, url)
    SELECT i.id, 'facebook', LOWER(i.first_name)||'_fb', 'https://facebook.com/'||LOWER(i.first_name)||'_fb'
    FROM inserted i
    WHERE i.first_name IN ('An','Chi','Em');
END;
$$;

-- =============================================
-- 2. FUNCTION: add_contact(first, last, phone, email, favorite)
--    Adds a single contact + primary phone + primary email.
--    Returns the new contact UUID.
-- =============================================
CREATE OR REPLACE FUNCTION add_contact(
    _first TEXT,
    _last TEXT,
    _phone TEXT,
    _email TEXT,
    _favorite BOOLEAN DEFAULT FALSE
) RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    new_id UUID;
BEGIN
    INSERT INTO contacts (user_id, first_name, last_name, is_favorite)
    VALUES (auth.uid(), _first, _last, _favorite)
    RETURNING id INTO new_id;

    IF _phone IS NOT NULL THEN
        INSERT INTO contact_phones (contact_id, phone_number, phone_type, is_primary)
        VALUES (new_id, _phone, 'mobile', true);
    END IF;

    IF _email IS NOT NULL THEN
        INSERT INTO contact_emails (contact_id, email, email_type, is_primary)
        VALUES (new_id, _email, 'personal', true);
    END IF;

    RETURN new_id;
END;
$$;

-- =============================================
-- 3. OPTIONAL: bulk_add_contacts(json array)
--    Accepts JSON array of objects: [{first_name, last_name, phone, email, favorite}]
-- =============================================
CREATE OR REPLACE FUNCTION bulk_add_contacts(payload JSONB)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
    item JSONB;
    added_count INT := 0;
    new_id UUID;
BEGIN
    FOR item IN SELECT * FROM jsonb_array_elements(payload) LOOP
        INSERT INTO contacts (user_id, first_name, last_name, is_favorite)
        VALUES (
            auth.uid(),
            COALESCE(item->>'first_name',''),
            NULLIF(item->>'last_name',''),
            COALESCE((item->>'favorite')::BOOLEAN, FALSE)
        ) RETURNING id INTO new_id;

        IF item ? 'phone' THEN
            INSERT INTO contact_phones (contact_id, phone_number, phone_type, is_primary)
            VALUES (new_id, item->>'phone', 'mobile', true);
        END IF;
        IF item ? 'email' THEN
            INSERT INTO contact_emails (contact_id, email, email_type, is_primary)
            VALUES (new_id, item->>'email', 'personal', true);
        END IF;
        added_count := added_count + 1;
    END LOOP;
    RETURN added_count;
END;
$$;

-- Example payload call:
-- select bulk_add_contacts('[
--   {"first_name":"Lan","last_name":"Pham","phone":"+84901112233","email":"lan.pham@example.com","favorite":true},
--   {"first_name":"Minh","phone":"+84903334455"},
--   {"first_name":"Huy","email":"huy@example.com"}
-- ]'::jsonb);

-- =============================================
-- END OF FILE
-- =============================================
