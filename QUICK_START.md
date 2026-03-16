# Quick Start Guide

## 📱 Running the App

### Prerequisites
- Flutter SDK 3.11.0 or later
- Dart SDK (included with Flutter)
- Xcode 14+ (for iOS)
- Android Studio or Android SDK (for Android)

### Step 1: Navigate to Project
```bash
cd /Users/mj/programs/FE/mobile/voice_app
```

### Step 2: Install Dependencies
```bash
flutter pub get
```

### Step 3: Run the App

**On iOS Simulator:**
```bash
flutter run
```

**On Android Emulator:**
```bash
flutter run
```

**On Specific Device:**
```bash
# List available devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

### Step 4: Test the App

Once the app loads:

1. **Allow Permissions**: Tap "Allow" when prompted for contact access
2. **Search Contacts**: Type a contact name in the search bar
   - Try: "John" (first name only)
   - Try: "John Smith" (first and last name)
3. **View Results**: See up to 3 most similar contacts
4. **Check Scores**: View similarity percentages for first and last name matches

---

## 🎯 Example Searches

### Search Examples
| Input | Expected Behavior |
|-------|-------------------|
| "john" | Shows contacts with names starting with 'j', ranked by similarity |
| "John Smith" | Shows 'j' names ranked by similarity to "John Smith" |
| "J" | Shows all contacts starting with 'j' |
| "xyz" | Shows "No matches found" if no contacts start with 'x', 'y', or 'z' |
| "" | Shows "Enter a name to search" prompt |

---

## 🔍 Understanding the Results

Each search result displays:

1. **Contact Name**: Full name of the matching contact
2. **First Name Match**: Percentage of similarity with first name
3. **Last Name Match**: Percentage of similarity with last name (if provided)
4. **Overall Match**: Weighted combination of both (70% first, 30% last)

**Color Legend:**
- 🟢 **Green** (80%+): Excellent match
- 🟠 **Orange** (60-80%): Good match
- 🔴 **Red** (<60%): Partial match

---

## 📝 Troubleshooting

### Contacts not appearing?
1. Check if you have contacts saved on your device
2. Make sure you granted contact permissions
3. Some systems may have no contacts - add test contacts first

### Search not returning results?
- Ensure the search starts with a letter that exists in your contacts
- The algorithm filters by first letter for performance

### Permission denied?
1. Go to device Settings
2. Find the app
3. Grant contact permission
4. Restart the app

### App crashes?
1. Run `flutter clean`
2. Run `flutter pub get`
3. Run `flutter run` again

---

## 🛠️ Development Commands

### Build Commands
```bash
# Development build
flutter build apk

# Production APK (Android)
flutter build apk --release

# Production IPA (iOS)
flutter build ios --release

# Web build
flutter build web
```

### Analysis Commands
```bash
# Check code quality
flutter analyze

# Get test coverage
flutter test --coverage
```

### Other Commands
```bash
# List available devices
flutter devices

# View app logs
flutter logs

# Hot reload (while app is running)
# Press 'r' in terminal

# Hot restart (while app is running)
# Press 'R' in terminal
```

---

## 📚 Documentation

- **README.md**: Features and troubleshooting
- **DEVELOPER_GUIDE.md**: Architecture and code explanation
- **PROJECT_SUMMARY.md**: Project overview and statistics

---

## 💡 Tips

1. **Search Optimization**: The app automatically filters by first letter for faster search
2. **Similarity Algorithm**: Uses Jaro-Winkler which handles typos well
3. **Top 3 Results**: Shows only the most similar matches for clarity
4. **Real-time Search**: Results update as you type

---

## 🎓 Learning the Code

### For Understanding Architecture
1. Read `lib/main.dart` - Entry point
2. Read `lib/providers/contact_provider.dart` - State management
3. Read `DEVELOPER_GUIDE.md` - Detailed architecture

### For Understanding Services
1. `lib/services/contact_service.dart` - Device contact integration
2. `lib/services/similarity_service.dart` - String matching algorithm
3. `lib/services/search_service.dart` - Search orchestration

### For Understanding UI
1. `lib/ui/screens/contact_search_screen.dart` - Main screen
2. `lib/ui/widgets/search_bar_widget.dart` - Input component
3. `lib/ui/widgets/search_result_card.dart` - Result display

---

## 🚀 Next Steps

1. **Run the App**: Follow the steps above to get running
2. **Explore Code**: Open each file and understand the implementation
3. **Add Features**: Extend with your own features
4. **Deploy**: Build and release to app stores

---

## 📞 Support

If you encounter issues:

1. Check the troubleshooting section above
2. Run `flutter doctor` to verify setup
3. Check `DEVELOPER_GUIDE.md` for detailed help
4. Consult Flutter documentation: https://flutter.dev/docs

---

Enjoy using the Contact Search App! 🎉
