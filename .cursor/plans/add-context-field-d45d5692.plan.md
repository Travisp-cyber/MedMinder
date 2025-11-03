<!-- d45d5692-3db5-49cf-956b-6ef1d3015806 814073e3-6ebe-422e-8b6c-41b94ea7c5ef -->
# Fix Keyboard Dismissal, Deck Section, and Stats Size

## Issues to Address

### Issue 1: Keyboard Not Dismissing

**Problem**: Keyboard remains visible after clicking Generate button or tapping outside text fields in GenerateView.

**Solution**: Add keyboard dismissal functionality using:

- `.onTapGesture` on the ScrollView to dismiss keyboard when tapping empty areas
- Dismiss keyboard programmatically when Generate button is pressed
- Use `@FocusState` to manage text field focus

### Issue 2: Deck Section Not Always Visible

**Problem**: Decks section only appears in Library after adding a deck from Generate view. Should always be visible.

**Solution**: Remove conditional `if !deckViewModel.decks.isEmpty` check and always show Decks section with:

- Show section header with "Add Deck" button regardless of deck count
- Display empty state message when no decks exist
- Keep existing functionality when decks are present

### Issue 3: Stats Cards Too Large

**Problem**: Total mnemonic and deck count cards are unnecessarily large, taking up too much space.

**Solution**: Redesign `StatsCardView` to be more compact:

- Change from vertical to horizontal layout
- Show just "Mnemonics: #" and "Decks: #" format
- Reduce overall size and padding
- Make them simpler and less prominent

## Implementation Plan

### 1. Fix Keyboard Dismissal in GenerateView.swift

**Add FocusState**:

```swift
@FocusState private var isTopicFieldFocused: Bool
```

**Modify TextField**:

```swift
TextField("e.g., Cranial nerves, ECG changes", text: $topic)
    .textFieldStyle(GlassInputFieldStyle())
    .focused($isTopicFieldFocused)
    .submitLabel(.done)
    .onSubmit {
        isTopicFieldFocused = false
    }
```

**Add tap gesture to ScrollView**:

```swift
ScrollView {
    // ... existing content
}
.onTapGesture {
    isTopicFieldFocused = false
    hideKeyboard()
}
```

**Add hideKeyboard() helper**:

```swift
private func hideKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}
```

**Dismiss in generateMnemonics()**:

```swift
private func generateMnemonics() {
    isTopicFieldFocused = false
    hideKeyboard()
    Task {
        await viewModel.generateMnemonics(topic: topic, context: selectedContext.rawValue)
    }
}
```

### 2. Always Show Deck Section in LibraryView.swift

**Current code (lines ~134-162)**:

```swift
// Decks Section
if !deckViewModel.decks.isEmpty {
    VStack(alignment: .leading, spacing: 12) {
        HStack {
            Text("Decks")
                .font(.mmHeadingSmall)
                .foregroundStyle(.primary)
            
            Spacer()
            
            Button(action: { showingAddDeck = true }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(Color.primaryAccent)
            }
        }
        
        ForEach(deckViewModel.decks) { deck in
            // ... deck cards
        }
    }
}
```

**Change to**:

```swift
// Decks Section (Always visible)
VStack(alignment: .leading, spacing: 12) {
    HStack {
        Text("Decks")
            .font(.mmHeadingSmall)
            .foregroundStyle(.primary)
        
        Spacer()
        
        Button(action: { showingAddDeck = true }) {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 22))
                .foregroundStyle(Color.primaryAccent)
        }
    }
    
    if deckViewModel.decks.isEmpty {
        VStack(spacing: 12) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 40))
                .foregroundStyle(.secondary.opacity(0.5))
            
            Text("No decks yet")
                .font(.mmBodyMedium)
                .foregroundStyle(.secondary)
            
            Text("Create your first deck to organize mnemonics")
                .font(.mmBodySmall)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    } else {
        ForEach(deckViewModel.decks) { deck in
            // ... existing deck cards
        }
    }
}
```

### 3. Redesign StatsCardView to be Compact

**Current StatsCardView (lines ~284-320)**:

Large vertical layout with icon, value, and subtitle.

**New Compact Design**:

```swift
struct StatsCardView: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
            
            Text("\(title): ")
                .font(.mmBodyMedium)
                .foregroundStyle(.secondary)
            +
            Text(value)
                .font(.mmBodyMedium)
                .fontWeight(.semibold)
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}
```

**Update usage in LibraryView**:

```swift
HStack(spacing: 16) {
    StatsCardView(
        title: "Mnemonics",
        value: "\(mnemonicViewModel.mnemonics.count)",
        icon: "brain.head.profile",
        color: .primaryAccent
    )
    
    StatsCardView(
        title: "Decks",
        value: "\(deckViewModel.decks.count)",
        icon: "folder.fill",
        color: .secondaryAccent
    )
}
```

## Files to Modify

1. **MedMinder/Views/GenerateView.swift**

   - Add `@FocusState` for keyboard management
   - Add `.focused()` modifier to TextField
   - Add `.onTapGesture` to ScrollView
   - Add `hideKeyboard()` helper function
   - Update `generateMnemonics()` to dismiss keyboard

2. **MedMinder/Views/LibraryView.swift**

   - Remove `if !deckViewModel.decks.isEmpty` condition
   - Add empty state UI for when no decks exist
   - Keep Decks section always visible
   - Update StatsCardView usage with new compact format
   - Redesign StatsCardView component

## Expected Results

- **Keyboard**: Dismisses when tapping outside fields or pressing Generate
- **Decks Section**: Always visible with "Add Deck" button and empty state message
- **Stats Cards**: Compact horizontal layout showing "Mnemonics: #" and "Decks: #"

### To-dos

- [ ] Update Mnemonic model to use context instead of style
- [ ] Update GenerateView to save context instead of style
- [ ] Replace 'Acronym' with hashtag in StudyView flashcard
- [ ] Add filter button and filter sheet UI to StudyView
- [ ] Implement filtering logic by deck and context