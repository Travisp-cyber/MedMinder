# Supabase Authentication Setup Guide

## Prerequisites

1. Create a Supabase account at [supabase.com](https://supabase.com)
2. Create a new project in Supabase

## Step 1: Set Up Database

Run this SQL in your Supabase SQL Editor (Database → SQL Editor):

```sql
-- Create profiles table
create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  email text not null,
  display_name text,
  created_at timestamptz not null default now()
);

-- Enable Row Level Security
alter table public.profiles enable row level security;

-- Create policies
create policy "users can select own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- Create trigger function to auto-create profile
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email);
  return new;
end;
$$ language plpgsql security definer;

-- Create trigger
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
```

## Step 2: Get Your Supabase Credentials

1. Go to your Supabase project dashboard
2. Click on Settings (gear icon) → API
3. Copy these values:
   - **Project URL** (under "Project URL")
   - **Anon/Public Key** (under "Project API keys" → "anon public")

## Step 3: Add Environment Variables to Xcode

1. In Xcode, click on the scheme selector next to the device selector (top center)
2. Select **"Edit Scheme..."**
3. In the left sidebar, select **Run**
4. Click the **Arguments** tab
5. Under **Environment Variables**, click the **+** button twice
6. Add these two variables:

   | Name | Value |
   |------|-------|
   | `SUPABASE_URL` | `your_project_url_here` |
   | `SUPABASE_ANON_KEY` | `your_anon_key_here` |

7. Click **Close**

## Step 4: Add Supabase Swift SDK

The Supabase Swift SDK needs to be added via Swift Package Manager:

1. In Xcode, go to **File → Add Packages...**
2. Paste this URL: `https://github.com/supabase-community/supabase-swift`
3. Click **Add Package**
4. Select **Supabase** from the product list
5. Click **Add Package**

## Step 5: Configure Email Authentication (Optional)

In your Supabase dashboard:

1. Go to **Authentication → Providers**
2. Make sure **Email** is enabled
3. Configure email templates under **Authentication → Email Templates** (optional)
4. For password reset, set your site URL under **Authentication → URL Configuration**

## Testing

1. Build and run the app (⌘ + R)
2. You should see the Sign In screen
3. Click "Create account" to register a new user
4. After signing up, you'll be automatically signed in
5. Check your Supabase dashboard → Authentication → Users to see the new user

## Troubleshooting

### "Missing SUPABASE_URL or SUPABASE_ANON_KEY" Error

- Make sure you added both environment variables in the Xcode scheme
- Restart Xcode after adding the variables
- Make sure there are no extra spaces in the values

### "Invalid credentials" Error

- Check that your Supabase project is active
- Verify the URL and anon key are correct
- Make sure you ran the SQL script to create the profiles table

### Password Reset Not Working

- Check that your site URL is configured in Supabase
- The default password reset link redirects to your site URL
- For testing, you can use `http://localhost:3000` as the site URL

## Security Notes

- The anon key is safe to use in client-side code
- Row Level Security (RLS) policies ensure users can only access their own data
- Never commit your Supabase credentials to version control
- The environment variables are only available during development
- For production, consider using Xcode configuration files or a secrets management solution

