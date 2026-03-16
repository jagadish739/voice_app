# Contact Search App

A production-quality Flutter application for searching and finding similar contacts from your device's contact list.

## Features

- **Contact Access**: Securely access user's contacts with proper permission handling
- **Smart Search**: Search contacts by entering first name or full name
- **Similar Contact Matching**: Identifies the most similar contacts based on:
  - First name similarity (Jaro-Winkler algorithm)
  - Last name similarity (if provided in search or contact)
  - Weighted ranking combining both metrics
- **Intelligent Filtering**: Automatically filters contacts starting with the same letter as the search query
- **Top Results**: Displays the top 3 most similar matches with visual similarity scores

## Project Structure

```
lib/
├── main.dart                          # App entry point and routing setup
├── models/
│   └── contact_model.dart            # ContactModel and SearchResult data classes
├── services/
│   ├── contact_service.dart          # Handles contact access and filtering
│   ├── similarity_service.dart       # String similarity computation (Jaro-Winkler)
│   └── search_service.dart           # Contact search and ranking logic
├── providers/
│   └── contact_provider.dart         # State management using Provider package
├── ui/
│   ├── screens/
│   │   └── contact_search_screen.dart # Main search interface
│   └── widgets/
│       ├── search_bar_widget.dart    # Search input widget
│       └── search_result_card.dart   # Individual result display card
└── utils/                             # Utility functions (extensible)
```

## Architecture

The app follows a **clean architecture** pattern with clear separation of concerns:

### Layers

1. **Models Layer** (`models/`)
   - `ContactModel`: Represents a contact with first/last name
   - `SearchResult`: Encapsulates search results with similarity scores

2. **Services Layer** (`services/`)
   - `ContactService`: Manages contact access, permissions, and filtering
   - `SimilarityService`: Computes string similarity using Jaro-Winkler algorithm
   - `SearchService`: Orchestrates search, filtering, and ranking logic

3. **State Management** (`providers/`)
   - `ContactProvider`: Manages app state using Provider (ChangeNotifier)
   - Handles contact loading, search queries, and error states

4. **UI Layer** (`ui/`)
   - `ContactSearchScreen`: Main screen layout and state management
   - `SearchBarWidget`: Reusable search input component
   - `SearchResultCard`: Reusable result display component

## How It Works

### Search Algorithm

1. **Parse Input**: The search query is split into first name and optional last name
2. **Filter by First Letter**: Only contacts starting with the same letter as the first name are considered
3. **Calculate Similarity**: 
   - First name similarity is calculated using Jaro-Winkler algorithm
   - Last name similarity is calculated the same way (if provided)
4. **Rank Results**: 
   - If last name is provided: `Total Score = (First Name Score × 0.7) + (Last Name Score × 0.3)`
   - If only first name: `Total Score = First Name Score`
5. **Return Top 3**: Results are sorted by total score and top 3 are returned

### State Flow

```
User Input → ContactProvider.updateSearchQuery()
    ↓
SearchService.searchContacts()
    ↓
Filter by First Letter → Calculate Similarities → Rank → Return Top 3
    ↓
UI Updates with SearchResults
```

## Dependencies

- **flutter_contacts**: Access device contacts
- **provider**: State management
- **string_similarity**: String similarity computation (Jaro-Winkler algorithm)
- **cupertino_icons**: iOS-style icons

## Setup

### Prerequisites

- Flutter 3.11.0 or later
- iOS 12.0 or later (for iOS development)
- Android API level 21 or later (for Android development)

### Installation

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Update platform-specific permissions:
   - **iOS**: Already configured in `ios/Runner/Info.plist`
   - **Android**: Already configured in `android/app/src/main/AndroidManifest.xml`

### Running the App

```bash
# Development build
flutter run

# Release build (iOS)
flutter build ios

# Release build (Android)
flutter build apk
```

## Permissions

### iOS
- **NSContactsUsageDescription**: Required to access contacts (configured in Info.plist)

### Android
- **READ_CONTACTS**: Required to read device contacts (configured in AndroidManifest.xml)

The app will request permissions at runtime when the user first opens the app.

## Code Quality

- **Modular Design**: Each service has a single responsibility
- **Error Handling**: Comprehensive error handling with user-friendly messages
- **State Management**: Clean state management using Provider pattern
- **Constants**: Magic strings/numbers avoided where possible
- **Documentation**: Clear comments and docstrings for all major functions
- **Type Safety**: Full type safety with no dynamic types
- **Null Safety**: Full null-safety compliance

## Performance Considerations

- **Efficient Search**: Jaro-Winkler algorithm provides O(n) time complexity for each comparison
- **Lazy Loading**: Contacts are loaded once on app initialization
- **Reactive UI**: UI updates only when necessary using Provider's change notification system
- **Memory Efficient**: Contacts stored as simple data models without unnecessary overhead

## Future Enhancements

- Add contact images/avatars
- Implement search history
- Add sorting options (by name, by similarity score)
- Support for phone number search
- Add favorites feature
- Implement contact directory grouping (A-Z)
- Support for multiple similarity algorithms (Levenshtein, etc.)

## Testing

To add unit tests:

```bash
flutter test
```

Example test structure:
```dart
test('SimilarityService calculates correct similarity', () {
  final score = SimilarityService.calculateSimilarity('John', 'Jon');
  expect(score, greaterThan(0.8));
});
```

## Troubleshooting

### Contacts not showing
- Check if you granted contact permissions in app settings
- Ensure you have contacts saved on the device

### Search not working
- Clear the search box and try again
- Ensure contacts have at least a first name
- Check that the search query has at least 1 character

### Permission errors
- Check platform-specific permission configurations
- For iOS: Verify NSContactsUsageDescription in Info.plist
- For Android: Verify READ_CONTACTS permission in AndroidManifest.xml
- Restart the app after granting permissions

## License

This project is proprietary and confidential.

## Support

For issues or questions, please contact the development team.
