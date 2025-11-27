# Supabase Contacts Module

## Schema

See `schema_contacts.sql` for table creation & RLS policies.

## Realtime

Enable Realtime for table `contacts` in Supabase dashboard (Replication -> `public.contacts`).

## Storage

Create bucket `public` (public = true) for avatar storage.
Avatar path format: `avatars/<user_id>/<contact_id>.jpg`.

## Recommended Indexes

Already included for `user_id`, `updated_at`, `favorite`. Add trigram index for fuzzy search if needed.

```sql
create extension if not exists pg_trgm;
create index if not exists contacts_name_trgm_idx on public.contacts using gin (name gin_trgm_ops);
```

## Example Upsert

```sql
insert into public.contacts (id, user_id, name, phone, updated_at)
values (gen_random_uuid(), auth.uid(), 'Demo', '0123456789', now());
```

## Soft Delete

Setting `deleted = true` hides the row via policy.

## Security Notes

- Only owner (auth.uid() == user_id) can select/update.
- Avoid storing secrets in note.
- Validate phone/email on client.

## Future Enhancements

- Add group tagging table
- Add audit log trigger
- Implement server-side search function
