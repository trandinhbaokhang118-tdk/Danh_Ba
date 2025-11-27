-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.contact_activities (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  contact_id uuid NOT NULL,
  user_id uuid NOT NULL,
  activity_type USER-DEFINED NOT NULL,
  description text,
  metadata jsonb,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT contact_activities_pkey PRIMARY KEY (id),
  CONSTRAINT contact_activities_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.contacts(id),
  CONSTRAINT contact_activities_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.contact_emails (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  contact_id uuid NOT NULL,
  email character varying NOT NULL,
  email_type USER-DEFINED DEFAULT 'personal'::email_type,
  is_primary boolean DEFAULT false,
  label character varying,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT contact_emails_pkey PRIMARY KEY (id),
  CONSTRAINT contact_emails_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.contacts(id)
);
CREATE TABLE public.contact_group_members (
  contact_id uuid NOT NULL,
  group_id uuid NOT NULL,
  added_at timestamp with time zone DEFAULT now(),
  CONSTRAINT contact_group_members_pkey PRIMARY KEY (contact_id, group_id),
  CONSTRAINT contact_group_members_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.contacts(id),
  CONSTRAINT contact_group_members_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.contact_groups(id)
);
CREATE TABLE public.contact_groups (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  name character varying NOT NULL,
  description text,
  color character varying DEFAULT '#3B82F6'::character varying,
  icon character varying,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT contact_groups_pkey PRIMARY KEY (id),
  CONSTRAINT contact_groups_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.contact_phones (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  contact_id uuid NOT NULL,
  phone_number character varying NOT NULL,
  phone_type USER-DEFINED DEFAULT 'mobile'::phone_type,
  is_primary boolean DEFAULT false,
  label character varying,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT contact_phones_pkey PRIMARY KEY (id),
  CONSTRAINT contact_phones_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.contacts(id)
);
CREATE TABLE public.contact_socials (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  contact_id uuid NOT NULL,
  platform USER-DEFINED NOT NULL,
  username character varying,
  url text,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT contact_socials_pkey PRIMARY KEY (id),
  CONSTRAINT contact_socials_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.contacts(id)
);
CREATE TABLE public.contact_tags (
  contact_id uuid NOT NULL,
  tag_id uuid NOT NULL,
  CONSTRAINT contact_tags_pkey PRIMARY KEY (contact_id, tag_id),
  CONSTRAINT contact_tags_contact_id_fkey FOREIGN KEY (contact_id) REFERENCES public.contacts(id),
  CONSTRAINT contact_tags_tag_id_fkey FOREIGN KEY (tag_id) REFERENCES public.tags(id)
);
CREATE TABLE public.contacts (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  first_name character varying NOT NULL,
  last_name character varying,
  nickname character varying,
  avatar_url text,
  company character varying,
  job_title character varying,
  department character varying,
  address_street character varying,
  address_city character varying,
  address_state character varying,
  address_postal_code character varying,
  address_country character varying,
  birthday date,
  website character varying,
  notes text,
  is_favorite boolean DEFAULT false,
  is_archived boolean DEFAULT false,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  last_contacted_at timestamp with time zone,
  CONSTRAINT contacts_pkey PRIMARY KEY (id),
  CONSTRAINT contacts_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);
CREATE TABLE public.profiles (
  id uuid NOT NULL,
  full_name character varying,
  avatar_url text,
  phone character varying,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT profiles_pkey PRIMARY KEY (id),
  CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id)
);
CREATE TABLE public.tags (
  id uuid NOT NULL DEFAULT uuid_generate_v4(),
  user_id uuid NOT NULL,
  name character varying NOT NULL,
  color character varying DEFAULT '#6B7280'::character varying,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT tags_pkey PRIMARY KEY (id),
  CONSTRAINT tags_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id)
);