# MedMinder 2.0 🧠

An offline-first, AI-powered spaced repetition flashcard app for medical students. Generate memorable medical mnemonics using Gemini 2.5 Flash AI and master them with the proven SM-2 algorithm.

## Features

✨ **AI-Powered Generation** - Create medical mnemonics instantly with Gemini 2.5 Flash  
📚 **Offline-First** - All data stored locally with Core Data  
🔄 **Spaced Repetition** - Full SM-2 algorithm implementation (Again/Hard/Good/Easy)  
📱 **Native iOS** - Built with SwiftUI for iOS 17+  
🌓 **Dark Mode** - Full light and dark mode support  
🔔 **Daily Reminders** - Local notifications to keep your streak alive  
📊 **Progress Tracking** - Monitor your learning with detailed statistics  

## Tech Stack

- **Language:** Swift 5
- **UI Framework:** SwiftUI
- **Architecture:** MVVM
- **Persistence:** Core Data
- **AI Model:** Gemini 2.5 Flash
- **Concurrency:** Async/Await
- **iOS Version:** 17.0+

## Project Structure

```
MedMinder/
├── MedMinderApp.swift              # App entry point
├── ContentView.swift               # Main navigation hub
├── PersistenceController.swift     # Core Data stack
├── MedMinder.xcdatamodeld/        # Core Data model
│
├── Models/
│   ├── Mnemonic.swift             # Mnemonic model + SRS properties
│   ├── Deck.swift                 # Deck organization
│   └── ReviewStats.swift          # Statistics tracking
│
├── Services/
│   ├── SRSLogic.swift             # SM-2 algorithm implementation
│   ├── GeminiService.swift        # Gemini API integration
│   └── NotificationManager.swift  # Local notifications
│
├── ViewModels/
│   ├── GeminiViewModel.swift      # AI generation logic
│   ├── DeckViewModel.swift        # Deck CRUD operations
│   ├── MnemonicViewModel.swift    # Mnemonic management + SRS
│   └── ReviewSessionViewModel.swift # Study session control
│
└── Views/
    ├── GenerateView.swift         # AI mnemonic generation
    ├── ResultsView.swift          # Display generated mnemonics
    ├── LibraryView.swift          # Browse all mnemonics & decks
    ├── StudyView.swift            # Flashcard review interface
    ├── StatsView.swift            # Progress & statistics
    └── SettingsView.swift         # App settings
```

## Setup Instructions

### 1. Prerequisites

- Xcode 15.0 or later
- iOS 17.0+ deployment target
- Gemini API key from [Google AI Studio](https://makersuite.google.com/app/apikey)

### 2. Get Your Gemini API Key

1. Visit [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Create API Key"
4. Copy your API key

### 3. Configure Environment Variable

**In Xcode:**

1. Open `MedMinder.xcodeproj`
2. Select the MedMinder scheme (next to the device selector)
3. Click **Edit Scheme**
4. Select **Run** → **Arguments** tab
5. Under **Environment Variables**, click **+**
6. Add:
   - **Name:** `GEMINI_API_KEY`
   - **Value:** `your_actual_api_key_here`

**Important:** Replace `your_actual_api_key_here` with your actual Gemini API key.

### 4. Build and Run

1. Select a target device or simulator (iOS 17+)
2. Press `Cmd + R` or click the Run button
3. Grant notification permissions when prompted (optional)

## Core Data Entities

### MnemonicEntity
- `id`: UUID (primary key)
- `topic`: String - Medical topic
- `mnemonic`: String - The mnemonic itself
- `explanation`: String - Detailed explanation
- `style`: String - Acronym/Story/Rhyme/Visual
- `deckID`: UUID? - Optional deck reference
- `easeFactor`: Double - SM-2 ease factor (default 2.5)
- `interval`: Int32 - Days until next review
- `repetitions`: Int32 - Number of successful reviews
- `nextReviewDate`: Date - When to review next
- `createdDate`: Date - Creation timestamp

### DeckEntity
- `id`: UUID (primary key)
- `name`: String - Deck name
- `createdDate`: Date - Creation timestamp
- `mnemonicCount`: Int32 - Number of mnemonics
- `mnemonics`: Relationship to MnemonicEntity

## SM-2 Algorithm

The app uses a full SM-2 spaced repetition algorithm:

- **Again** (Forgot): Reset interval to 1 day, decrease ease factor
- **Hard** (Difficult): Slight interval increase (×1.2), minor ease decrease
- **Good** (Correct): Standard progression based on ease factor
- **Easy** (Very Easy): Longer interval (×1.3 × ease), increase ease factor

Intervals progress: 1d → 6d → 6×EF days → progressively longer

## API Configuration

**Endpoint:** `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent`

**Prompt Template:**
```
You are a medical educator specializing in creating memorable, medically accurate 
mnemonics for medical students. Create exactly 3 SHORT mnemonics for the topic: 
[topic] using the [style] style. Keep each mnemonic concise and easy to recall. 
Each mnemonic must be medically accurate and clinically relevant.

Return ONLY a valid JSON array with this exact format:
[{"mnemonic": "...", "explanation": "..."}]
```

**Response Structure:**
```json
{
  "candidates": [{
    "content": {
      "parts": [{
        "text": "[{\"mnemonic\": \"...\", \"explanation\": \"...\"}]"
      }]
    }
  }]
}
```

## Mnemonic Styles

1. **Acronym** - First letter mnemonics (e.g., "FAST" for stroke)
2. **Story-based** - Narrative mnemonics
3. **Rhyme** - Rhyming phrases
4. **Visual imagery** - Visualization-based mnemonics

## Usage Guide

### Generating Mnemonics

1. Tap **Generate Mnemonics**
2. Enter a medical topic (e.g., "Cranial nerves")
3. Select a mnemonic style
4. Tap **Generate with AI**
5. Review the 3 generated mnemonics
6. Save individual or all mnemonics to your library

### Studying

1. Tap **Study Today**
2. Read the topic on the card front
3. Tap to flip and see the mnemonic + explanation
4. Rate your recall:
   - **Again**: Completely forgot
   - **Hard**: Struggled to remember
   - **Good**: Remembered correctly
   - **Easy**: Very easy to recall

### Library Management

- Browse all mnemonics and decks
- Create custom decks to organize cards
- Search by topic or mnemonic text
- Swipe to delete unwanted cards

### Statistics

- Track your daily review count
- Monitor your study streak
- View total cards reviewed
- Get motivational feedback

## Troubleshooting

### API Key Issues

**Error: "API key not found"**
- Verify the environment variable is set in Xcode scheme
- Check the key name is exactly `GEMINI_API_KEY`
- Ensure there are no extra spaces

**Error: "Invalid response from API"**
- Check your internet connection
- Verify your API key is valid
- Check quota limits on Google AI Studio

### Core Data Issues

**App crashes on launch:**
- Delete the app from simulator/device
- Clean build folder (Cmd + Shift + K)
- Rebuild and run

### Notification Issues

**Reminders not working:**
- Check notification permissions in iOS Settings
- Verify notifications are enabled in app Settings
- Check Do Not Disturb mode

## Privacy & Data

- All mnemonics stored locally on device
- No data synced to cloud
- API calls only sent when generating new mnemonics
- Notifications processed locally

## Development Notes

### Adding New Mnemonic Styles

1. Add case to `MnemonicStyle` enum in `Models/Mnemonic.swift`
2. Update prompt in `GeminiService.swift` if needed
3. Style automatically appears in picker

### Customizing SRS Algorithm

Modify intervals in `Services/SRSLogic.swift`:
- Adjust ease factor changes
- Modify graduating intervals
- Change "Again" behavior

### Theming

Colors and styles defined inline in views using:
- Adaptive colors for dark/light mode
- SF Symbols for icons
- System fonts for consistency

## Future Enhancements

- [ ] iCloud sync across devices
- [ ] Custom deck colors/icons
- [ ] Image support in mnemonics
- [ ] Audio pronunciation
- [ ] Deck sharing/export
- [ ] Advanced statistics & charts
- [ ] Widget support
- [ ] Apple Watch companion app

## License

This project is for educational purposes. Please ensure you comply with Gemini API terms of service.

## Credits

Built with ❤️ for medical students worldwide.

- **AI Model:** Google Gemini 2.5 Flash
- **SRS Algorithm:** SuperMemo SM-2
- **Icons:** SF Symbols
- **Framework:** SwiftUI

---

**Version:** 2.0  
**Last Updated:** October 21, 2025  
**iOS Requirement:** 17.0+

