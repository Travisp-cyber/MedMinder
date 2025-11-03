# MedMinder 2.0 - Quick Start Guide

## 🚀 Get Started in 3 Steps

### Step 1: Get Your Gemini API Key

1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click **"Create API Key"**
4. Copy your API key (keep it secret!)

### Step 2: Configure Xcode

1. Open **MedMinder.xcodeproj** in Xcode
2. At the top of Xcode, click the **MedMinder** scheme (next to device selector)
3. Select **"Edit Scheme..."**
4. In the left panel, select **Run** → **Arguments** tab
5. Under **Environment Variables** section, click the **+** button
6. Add:
   - **Name:** `GEMINI_API_KEY`
   - **Value:** `paste_your_actual_api_key_here`
7. Click **Close**

### Step 3: Run the App

1. Select a device or simulator (iOS 17.0+)
2. Press **⌘ + R** or click the Run button
3. Done! Start generating medical mnemonics 🎉

---

## 📱 Using the App

### Generate Your First Mnemonic

1. Tap **"Generate Mnemonics"**
2. Enter a medical topic (e.g., "Cranial nerves")
3. Choose a style (Acronym, Story-based, Rhyme, Visual imagery)
4. Tap **"Generate with AI"**
5. Save your favorite mnemonics to the library

### Study Your Cards

1. Tap **"Study Today"**
2. Read the topic on the front of the card
3. **Tap the card** to flip and see the mnemonic
4. Rate your recall:
   - **Again** - Forgot completely
   - **Hard** - Struggled to remember
   - **Good** - Remembered correctly
   - **Easy** - Very easy!

### Organize with Decks

1. Go to **Library**
2. Tap the **folder +** icon
3. Create decks like "Cardiology", "Neurology", etc.
4. Save mnemonics to specific decks

---

## 🔧 Troubleshooting

### "API key not found" Error

**Solution:** Make sure you:
- Set the environment variable in Xcode scheme (not in code)
- Named it exactly `GEMINI_API_KEY` (case-sensitive)
- Pasted your actual API key (not the placeholder text)
- Restarted the app after setting it

### "Invalid response from API" Error

**Possible causes:**
- No internet connection
- Invalid or expired API key
- API rate limits exceeded
- Check [Google AI Studio](https://makersuite.google.com/app/apikey) for key status

### App Won't Build

1. Clean build folder: **⌘ + Shift + K**
2. Delete derived data: **Window → Organizer → Projects → Delete Derived Data**
3. Rebuild: **⌘ + B**

### Notifications Not Working

1. Check iOS Settings → **MedMinder** → Allow Notifications
2. In app, go to **Settings** → Enable **Daily Reminders**
3. Make sure Do Not Disturb is off

---

## 💡 Tips for Success

1. **Review Daily** - Consistency is key for spaced repetition
2. **Be Honest** - Rate cards accurately (use "Again" if you forgot)
3. **Create Context** - Generate multiple styles for difficult topics
4. **Trust the Algorithm** - The SM-2 algorithm optimizes your review schedule

---

## 📚 Example Topics to Try

- Cranial nerves
- ECG changes in myocardial infarction
- Branches of the brachial plexus
- Symptoms of hyperthyroidism
- Stages of wound healing
- Signs of compartment syndrome
- Layers of the scalp
- Carpal bones
- Kidney function tests
- Causes of metabolic acidosis

---

## 🎯 Study Tips

### For Best Results:

✅ **DO:**
- Study at the same time each day
- Focus on understanding, not just memorizing
- Use the app daily to build your streak
- Create mnemonics for your weak areas
- Review cards even if you know them

❌ **DON'T:**
- Skip reviews (breaks your streak and SRS schedule)
- Always press "Easy" (be honest about recall)
- Cram multiple decks in one session
- Ignore "Again" cards (they need more attention)

---

## 🏆 Building Your Streak

| Days | Achievement |
|------|------------|
| 1 | Great start! |
| 7 | One week strong! |
| 30 | Habit formed! 🔥 |
| 100 | Master level! 🎓 |
| 365 | Legendary! 👑 |

---

## 🆘 Need Help?

### Common Questions

**Q: How many cards should I review per day?**  
A: Start with 10-20 new cards per day. The app will automatically schedule reviews.

**Q: Can I edit mnemonics?**  
A: Currently, you can delete and regenerate. Editing feature coming soon!

**Q: Does this work offline?**  
A: Yes! Once mnemonics are saved, everything works offline. You only need internet to generate new mnemonics.

**Q: Where is my data stored?**  
A: All data is stored locally on your device using Core Data. Nothing is synced to the cloud.

**Q: Can I export my mnemonics?**  
A: Export feature is planned for a future update.

---

## 📈 Next Steps

Once you're comfortable with the basics:

1. Set up **Daily Reminders** in Settings
2. Create **Decks** for different subjects
3. Track your progress in **Statistics**
4. Build your study **Streak**

---

**Happy studying! 🎓**

Remember: Consistency beats intensity. Review a little bit every day and let the spaced repetition algorithm do its magic!

