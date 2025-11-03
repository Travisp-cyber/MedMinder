# MedMinder 2.0 - Setup Checklist

## 📋 Required Setup Steps

### 1. Add Supabase Swift SDK
- [ ] Open Xcode
- [ ] Go to File → Add Packages...
- [ ] Paste URL: `https://github.com/supabase-community/supabase-swift`
- [ ] Click "Add Package"
- [ ] Select "Supabase" from product list
- [ ] Click "Add Package"

### 2. Create Supabase Project
- [ ] Go to [supabase.com](https://supabase.com) and sign up/log in
- [ ] Click "New Project"
- [ ] Fill in project details (name, database password, region)
- [ ] Wait for project to finish setting up (1-2 minutes)

### 3. Run Database Setup Script
- [ ] In Supabase dashboard, go to "SQL Editor"
- [ ] Click "New Query"
- [ ] Copy the entire SQL script from `SUPABASE_SETUP.md`
- [ ] Paste into the SQL editor
- [ ] Click "Run" or press Cmd/Ctrl + Enter
- [ ] Verify success message (should see "Success. No rows returned")

### 4. Get Supabase Credentials
- [ ] In Supabase dashboard, click Settings (gear icon)
- [ ] Go to "API" section
- [ ] Copy "Project URL" (looks like: https://xxxxx.supabase.co)
- [ ] Copy "anon public" key from "Project API keys" section

### 5. Configure Xcode Environment Variables
- [ ] In Xcode, click scheme selector (next to device, shows "MedMinder")
- [ ] Select "Edit Scheme..."
- [ ] In left sidebar, select "Run"
- [ ] Click "Arguments" tab
- [ ] Under "Environment Variables", click + button
- [ ] Add first variable:
  - Name: `SUPABASE_URL`
  - Value: (paste your Project URL)
- [ ] Click + button again
- [ ] Add second variable:
  - Name: `SUPABASE_ANON_KEY`
  - Value: (paste your anon public key)
- [ ] Click "Close"

### 6. Configure Gemini API (Existing)
- [ ] In same "Edit Scheme" → "Run" → "Arguments" → "Environment Variables"
- [ ] Verify `GEMINI_API_KEY` is present
- [ ] If not, add it with your Gemini API key

### 7. Test the App
- [ ] Build and run the app (⌘ + R)
- [ ] You should see the Sign In screen (not the main app)
- [ ] Click "Create account"
- [ ] Fill in email, password, and optional name
- [ ] Click "Create Account"
- [ ] You should be signed in and see the main app
- [ ] Go to Settings tab to verify your email is shown
- [ ] Click "Sign Out" to test sign out
- [ ] Sign back in with your credentials

## ✅ Verification Checklist

### Authentication Working
- [ ] Sign Up creates new account
- [ ] Sign In works with created account
- [ ] "Forgot password?" sends reset email
- [ ] Sign Out returns to auth screen
- [ ] App remembers login after closing and reopening
- [ ] Settings shows user email and name
- [ ] Sign out confirmation alert appears

### Supabase Dashboard Checks
- [ ] Go to Authentication → Users in Supabase dashboard
- [ ] Verify your test user appears in the list
- [ ] Go to Database → Tables
- [ ] Click "profiles" table
- [ ] Verify your profile row exists with correct email

### Error Handling
- [ ] Try signing in with wrong password (should show error)
- [ ] Try signing up with existing email (should show error)
- [ ] Try weak password < 6 chars (should show error)
- [ ] Try mismatched passwords in sign up (should show error)

## 🔧 Troubleshooting

### App crashes on launch with "Missing SUPABASE_URL" error
**Solution**: You forgot step 5. Add the environment variables in Xcode scheme.

### "Supabase" module not found
**Solution**: You forgot step 1. Add the Supabase Swift SDK via Swift Package Manager.

### Sign up/sign in shows "Invalid credentials" error
**Solution**: 
- Check that you ran the SQL script (step 3)
- Verify your Supabase project is active (not paused)
- Double-check the URL and key are correct (step 5)

### Sign up works but profile doesn't appear in Settings
**Solution**: 
- The database trigger might not have run
- Check Supabase → Database → Tables → profiles
- If no profile exists, the trigger isn't working
- Re-run the SQL script from step 3

### Password reset email not received
**Solution**: 
- Check spam folder
- In Supabase → Authentication → Providers, verify Email is enabled
- For testing, you can check Supabase → Authentication → Logs to see if email was sent

## 📚 Additional Resources

- **Full Setup Guide**: See `SUPABASE_SETUP.md`
- **Implementation Details**: See `AUTH_IMPLEMENTATION_SUMMARY.md`
- **Supabase Docs**: https://supabase.com/docs
- **Supabase Swift SDK**: https://github.com/supabase-community/supabase-swift

## 🎉 Success!

Once all checkboxes are marked, your authentication system is fully set up and ready to use!

