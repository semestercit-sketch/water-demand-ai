# Water Demand AI - Flutter Application

Beautiful, responsive Flutter app for water demand prediction powered by machine learning.

## Directory Structure

```
flutter_app/
├── lib/
│   ├── main.dart                  # App entry point
│   ├── screens/
│   │   └── home_screen.dart       # Main prediction screen
│   ├── services/
│   │   └── api_service.dart       # Backend API communication
│   └── widgets/
│       ├── input_card.dart        # Input field widget
│       └── prediction_card.dart    # Result display widget
├── pubspec.yaml                   # Dependencies
├── pubspec.lock                   # Locked dependency versions
└── README.md                       # This file
```

## Setup & Installation

### 1. Prerequisites

- Flutter SDK (3.0+)
- Dart (included with Flutter)
- A device/emulator or Chrome

### 2. Install Dependencies

```bash
flutter pub get
```

This installs:
- `http` - For REST API calls
- `shared_preferences` - For local history storage

### 3. Run the App

#### On Chrome/Web
```bash
flutter run -d chrome
```

#### On Windows Desktop
```bash
flutter config --enable-windows-desktop
flutter run -d windows
```

#### On Android/iOS
```bash
flutter run           # Uses default device
```

## Features

### 🎯 Input Form
- Population (numeric input)
- Temperature in °C
- Rainfall in mm
- Humidity percentage
- Day of week (dropdown)

### 📊 Predictions
- Real-time ML predictions from backend
- Beautiful result card with predicted MLD
- Success/error status indicator
- Loading spinner during API call

### 📝 History
- Automatic tracking of last 10 predictions
- Local in-memory storage
- Shows timestamp, inputs, and result

### ℹ️ Information
- Project details section
- About section explaining the system
- Technology stack information

### 📱 Responsive Design
- Desktop optimized (max width 600px centered)
- Mobile friendly (full width, vertical stack)
- Tablet compatible
- Works on Chrome, Windows, Android, iOS

## API Configuration

The app connects to the backend at:

```dart
static const String baseUrl = 'http://127.0.0.1:5000';
```

### Changing the API URL

Edit `lib/services/api_service.dart`:

```dart
// Local development (Chrome)
static const String baseUrl = 'http://127.0.0.1:5000';

// Cloud deployment
static const String baseUrl = 'https://your-api-domain.com';
```

## File Explanations

### main.dart
Entry point of the app. Configures:
- Material theme
- Navigation
- Color scheme
- Typography

### screens/home_screen.dart
Main screen containing:
- Header with title and subtitle
- Input form with validation
- Prediction button
- Result display
- Project info section
- Prediction history

### services/api_service.dart
Handles all backend communication:
- Health check endpoint
- Prediction requests
- Error handling
- JSON serialization/deserialization
- Timeout management (10 seconds)

### widgets/input_card.dart
Reusable text input widget:
- Label text
- Hint text
- Text controller
- Keyboard type customization
- Input validation

### widgets/prediction_card.dart
Result display widget:
- Success/error indicators
- Formatted prediction value
- Status messages
- Color-coded feedback

## User Flow

```
1. User Opens App
   ↓
2. Sees Pre-filled Form (Demo Data)
   ↓
3. User Modifies Values (Optional)
   ↓
4. Clicks "PREDICT WATER DEMAND"
   ↓
5. Loading Spinner Shows
   ↓
6. Backend API Called (/predict)
   ↓
7. Result Card Displays
   ↓
8. Entry Saved to History
   ↓
9. User Can Make Another Prediction
```

## Error Handling

The app handles multiple error scenarios:

| Error | Cause | User Sees |
|-------|-------|-----------|
| Connection failed | Backend not running | "Unable to connect..." |
| Invalid input | Non-numeric values | "Please enter valid values" |
| API error | Backend validation failed | Specific error message from API |
| Timeout | API took > 10 seconds | "Connection timeout" |
| JSON error | Malformed response | "An error occurred..." |

## Testing Locally

### Step 1: Start Backend
```bash
cd backend
python app.py
```

### Step 2: Run Flutter App
```bash
cd flutter_app
flutter run -d chrome
```

### Step 3: Test Prediction
1. Keep default values: Population 906500, Temp 35, Rain 5, Humidity 65, Monday
2. Click "PREDICT WATER DEMAND"
3. Should show result card with prediction (e.g., 138.24 MLD)

### Step 4: Check History
After multiple predictions, scroll down to see "Prediction History" section

## Building for Release

### Web Build
```bash
flutter build web
```
Output: `build/web/` - Deploy to Firebase Hosting, Netlify, etc.

### Windows EXE
```bash
flutter build windows
```
Output: `build/windows/runner/Release/water_demand_ai.exe`

### Android APK
```bash
flutter build apk
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### iOS App
```bash
flutter build ios
```
Requires macOS and Xcode

## Configuration

### Theme Colors

Edit `main.dart` to change colors:

```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: Colors.blue,  // Change this to any color
  brightness: Brightness.light,
),
```

### API Timeout

Edit `api_service.dart`:

```dart
.timeout(const Duration(seconds: 10))  // Change to 5, 15, etc.
```

### Demo Data

Edit `home_screen.dart` initState():

```dart
populationController.text = '906500';  // Change demo values
temperatureController.text = '35';
```

## Troubleshooting

### "Unable to connect to prediction server"
- Verify backend is running: `python app.py`
- Check URL is `http://127.0.0.1:5000` (not localhost)
- Check firewall isn't blocking port 5000

### "Please enter valid values"
- Make sure all fields have numbers
- Don't leave any field empty
- Day dropdown must have a selection

### "Flutter: No devices found"
- Run `flutter devices` to see available devices
- Use `flutter run -d chrome` to explicitly run on Chrome

### App crashes on startup
- Run `flutter clean`
- Run `flutter pub get`
- Run `flutter run -d chrome` again

### Slow predictions
- Check backend is running smoothly
- Network latency - test with smaller delays
- Backend might be training a new model

## Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0                 # HTTP client
  shared_preferences: ^2.2.0  # Local storage (future use)
```

## State Management

Currently uses `StatefulWidget` with `setState()`. For larger apps, consider:
- Provider
- Bloc
- Riverpod
- GetX

## Performance Tips

- Predictions are shown immediately after response
- History is stored in memory (survives app session)
- No unnecessary rebuilds (only setState on change)
- Timeout is 10 seconds to avoid long waits

## Deployment

### Firebase Hosting (Free)

```bash
flutter build web
firebase init
firebase deploy
```

### Netlify (Free)

```bash
flutter build web
# Drag build/web/ folder to Netlify
```

### Custom Server

```bash
flutter build web
# Upload build/web/ to your web server
```

### Google Play Store (Android APK)

```bash
# Follow: https://flutter.dev/deployment/android
flutter build appbundle
# Upload to Google Play Console
```

## Future Enhancements

- [ ] Persist history to SQLite database
- [ ] Add charts showing prediction trends
- [ ] Export history as CSV
- [ ] User authentication
- [ ] Multiple location support
- [ ] Real-time API websocket updates
- [ ] Offline mode with cached predictions
- [ ] Dark theme support

## Code Style

- Follows Flutter style guide
- Uses camelCase for variables
- Uses PascalCase for classes
- Comments on complex logic
- Proper error handling throughout

---

**Status:** ✅ Production Ready  
**Last Updated:** August 2026  
**Flutter Version:** 3.0+  
**Dart Version:** 3.0+
