# SEBI MCQ Practice App

An offline-first MCQ (Multiple Choice Questions) practice application for SEBI Grade A IT exam preparation, built with Flutter. The app features offline functionality with local database support, Firebase integration, and ad monetization via AppLovin MAX.

## 📋 Project Overview

This is a comprehensive Flutter application designed to help users prepare for the SEBI Grade A IT examination through interactive MCQ practice. The app follows Clean Architecture principles with proper separation of concerns.

**Key Features:**
- ✅ Offline-first approach with local database (Hive)
- ✅ Firebase authentication & Firestore integration
- ✅ MCQ practice with real-time answer validation
- ✅ Performance analytics and weak topic tracking
- ✅ Ad monetization with AppLovin MAX
- ✅ Responsive design supporting all platforms
- ✅ State management with Riverpod

## 🏗️ Architecture

The project follows **Clean Architecture** with three main layers:

### Directory Structure

```
lib/
├── core/                    # Core utilities and constants
│   ├── constants/          # App-wide constants
│   ├── errors/             # Error handling
│   ├── network/            # Network utilities
│   ├── utils/              # Utility functions
│   └── widgets/            # Reusable widgets
├── data/                   # Data layer
│   ├── datasources/        # Remote & local data sources
│   ├── db/                 # Database management (Hive)
│   ├── models/             # Data models with JSON serialization
│   └── repositories/       # Repository implementations
├── domain/                 # Domain layer (Business logic)
│   ├── entities/           # Domain entities
│   ├── repos/              # Abstract repository contracts
│   └── usecases/           # Use cases
├── presentation/           # Presentation layer
│   ├── screens/            # UI screens
│   ├── viewmodels/         # ViewModel providers
│   ├── widgets/            # UI components
│   └── providers.dart      # Riverpod providers
└── services/               # External services
    ├── ads/                # Ad service (AppLovin MAX)
    ├── analytics/          # Analytics service
    ├── auth/               # Authentication service
    ├── connectivity/       # Connectivity monitoring
    └── sync/               # Data synchronization
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK: **>=3.0.0 <4.0.0**
- Dart: **>=3.0.0**
- Android: Minimum API 21
- iOS: Minimum iOS 11.0

### Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd flutter_app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate code (for Hive, Freezed, JSON serialization):**
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. **Configure Firebase:**
   - Place `google-services.json` in `android/app/src/`
   - Ensure `GoogleService-Info.plist` is in the iOS Runner project
   - Update `firebase_options.dart` if needed

5. **Configure AppLovin MAX:**
   - Replace `YOUR_APPLOVIN_SDK_KEY_HERE` in `android/app/src/main/AndroidManifest.xml`
   - Set up your ad unit IDs in the ad service

6. **Run the app:**
   ```bash
   flutter run
   ```

## 📦 Dependencies

### State Management
- **flutter_riverpod** ^2.5.1 - Reactive state management

### Database
- **hive** ^2.2.3 - Lightweight local database
- **hive_flutter** ^1.1.0 - Flutter integration for Hive

### Networking
- **dio** ^5.4.0 - HTTP client
- **connectivity_plus** ^5.0.2 - Network connectivity monitoring

### Firebase
- **firebase_core** ^3.6.0
- **firebase_auth** ^5.3.1
- **cloud_firestore** ^5.4.4
- **firebase_analytics** ^11.3.3
- **google_sign_in** ^6.2.1

### Code Generation
- **freezed_annotation** ^2.4.1
- **json_annotation** ^4.8.1

### Monetization
- **applovin_max** ^3.11.0 - Ad network integration

### Storage
- **shared_preferences** ^2.2.3 - Local preferences storage
- **uuid** ^4.3.3 - Unique ID generation

### Development
- **build_runner** ^2.4.8
- **hive_generator** ^2.0.1
- **freezed** ^2.4.6
- **json_serializable** ^6.7.1

## 🔑 Key Features

### 1. **Authentication**
- Firebase authentication integration
- Google Sign-In support
- Session management

### 2. **MCQ Practice**
- Questions organized by subject, topic, and subtopic
- Multiple difficulty levels
- Detailed explanations for each answer
- Tags and categorization

### 3. **Offline Functionality**
- Local Hive database for question caching
- Works without internet connection
- Automatic sync when online

### 4. **Performance Tracking**
- User results and scores
- Weak topics identification
- Practice history

### 5. **Ad Monetization**
- AppLovin MAX integration
- Banner, interstitial, and rewarded ads
- Ad frequency management

### 6. **Analytics**
- Firebase Analytics integration
- User engagement tracking
- Custom event logging

## 📱 Screens

- **Home Screen** - Main navigation and dashboard
- **Login Screen** - Authentication
- **Quiz Screen** - MCQ practice interface
- **Results Screen** - Performance summary
- **Weak Topics Screen** - Areas needing improvement
- **Settings Screen** - User preferences
- **History Screen** - Practice history

## 🛠️ Configuration

### Firebase Setup
1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Add Android and iOS apps
3. Download configuration files and place them in the appropriate directories
4. Update `firebase_options.dart` with your configuration

### AppLovin MAX Setup
1. Sign up at [AppLovin Console](https://dash.applovin.com)
2. Create ad units for your app
3. Replace the SDK key in `AndroidManifest.xml`
4. Update ad unit IDs in the ad service

## 🧪 Testing

Run unit tests:
```bash
flutter test
```

Run widget tests:
```bash
flutter test --verbose
```

## 📝 Code Generation

To regenerate code models and adapters:

```bash
# Clean previous builds
flutter clean
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs
```

## 🔒 Permissions

### Android Permissions
- `INTERNET` - Network access
- `ACCESS_NETWORK_STATE` - Check network status
- `FOREGROUND_SERVICE` - Background sync service
- `WAKE_LOCK` - Keep device awake during operations

### iOS Permissions
- Network access
- Camera (if applicable)
- Microphone (if applicable)

## 📊 Project Statistics

- **Questions Database**: 1000+ MCQ questions
- **Platforms**: Android, iOS, Web, Windows, macOS, Linux
- **Package Size**: Optimized with tree-shaking

## 🤝 Contributing

1. Create a feature branch (`git checkout -b feature/amazing-feature`)
2. Commit changes (`git commit -m 'Add amazing feature'`)
3. Push to branch (`git push origin feature/amazing-feature`)
4. Open a Pull Request

## 🐛 Troubleshooting

### Build Issues
- Run `flutter clean && flutter pub get`
- Delete `.dart_tool` folder
- Run `flutter pub run build_runner clean && flutter pub run build_runner build`

### Firebase Issues
- Verify Firebase configuration files are in place
- Check Firebase console for proper app registration
- Ensure Google Services plugin is applied correctly

### Ad Issues
- Verify AppLovin SDK key in manifest
- Check ad unit IDs are correctly configured
- Ensure app is registered on AppLovin dashboard

## 📄 License

This project is proprietary software. All rights reserved.

## 📧 Contact

For questions or support, please contact the development team.

---

**Last Updated**: November 2025
**Version**: 1.0.0
**Flutter Version**: >= 3.0.0

## Quick Commands

```bash
# Get dependencies
flutter pub get

# Run the app
flutter run

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Format code
dart format lib/

# Analyze code
dart analyze lib/
```
