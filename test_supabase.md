# Test Supabase Connection

## Checklist

### 1. Verify Supabase Credentials

```dart
// In main.dart or supabase initialization file
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```

### 2. Check User Authentication

```dart
final user = Supabase.instance.client.auth.currentUser;
print('User: ${user?.email}');
print('User ID: ${user?.id}');
```

### 3. Test Database Query

```dart
try {
  final response = await Supabase.instance.client
    .from('contacts')
    .select()
    .limit(1);
  print('Query success: $response');
} catch (e) {
  print('Query error: $e');
}
```

### 4. Check Table Schema

Go to Supabase Dashboard → Table Editor → contacts

Required columns:

- id (uuid, primary key)
- user_id (uuid, references auth.users)
- name (text)
- phone (text, nullable)
- email (text, nullable)
- note (text, nullable)
- avatar_url (text, nullable)
- favorite (boolean, default false)
- emergency (boolean, default false)
- blocked (boolean, default false)
- deleted (boolean, default false)
- created_at (timestamptz)
- updated_at (timestamptz)

### 5. Check RLS Policies

```sql
-- Enable RLS
ALTER TABLE contacts ENABLE ROW LEVEL SECURITY;

-- Select policy
CREATE POLICY "Users can select own contacts" ON contacts
FOR SELECT USING (auth.uid() = user_id);

-- Insert policy
CREATE POLICY "Users can insert own contacts" ON contacts
FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Update policy
CREATE POLICY "Users can update own contacts" ON contacts
FOR UPDATE USING (auth.uid() = user_id);

-- Delete policy
CREATE POLICY "Users can delete own contacts" ON contacts
FOR DELETE USING (auth.uid() = user_id);
```

### 6. Common Issues

**Issue: User is null**

- User not logged in
- Auth token expired
- Supabase not initialized

**Issue: Empty result**

- RLS blocking query
- Wrong user_id in data
- Table empty

**Issue: Column not found**

- Schema mismatch
- Need to run migration SQL

**Issue: Permission denied**

- RLS policy missing
- Wrong policy condition

---

## Quick Test Script

Run this in your app:

```dart
Future<void> testSupabase() async {
  final client = Supabase.instance.client;
  
  print('=== SUPABASE TEST ===');
  
  // 1. Auth
  final user = client.auth.currentUser;
  if (user == null) {
    print('❌ User not logged in');
    return;
  }
  print('✅ User: ${user.email} (${user.id})');
  
  // 2. Count
  try {
    final count = await client
      .from('contacts')
      .count(CountOption.exact);
    print('✅ Total contacts: $count');
  } catch (e) {
    print('❌ Count error: $e');
  }
  
  // 3. Select
  try {
    final data = await client
      .from('contacts')
      .select()
      .limit(5);
    print('✅ First 5 contacts: $data');
  } catch (e) {
    print('❌ Select error: $e');
  }
}
```
