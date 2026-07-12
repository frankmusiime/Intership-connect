# ALU Internship Connect

A production-ready Flutter mobile application that connects **African Leadership University (ALU)** students seeking internship experience with verified student-led startups and early-stage ventures within the ALU ecosystem.

> **Tech Stack**: Flutter 3.19+, Riverpod 2.5.1, GoRouter 13.2.0, Firebase (Auth, Firestore, Storage, Messaging, Analytics, Crashlytics), Material Design 3, Clean Architecture

---

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Database Schema](#database-schema)
- [Installation](#installation)
- [Configuration](#configuration)
- [Running the App](#running-the-app)
- [Testing](#testing)
- [Deployment](#deployment)
- [Project Structure](#project-structure)
- [Technical Decisions](#technical-decisions)
- [Future Enhancements](#future-enhancements)
- [Contributing](#contributing)
- [License](#license)

---

## 🎯 Overview

ALU Internship Connect addresses a critical gap in the ALU ecosystem where many students struggle to secure internships at established organizations while student entrepreneurs need support in software development, design, marketing, operations, research, and other domains. This platform bridges that gap by enabling verified startups to post opportunities and students to discover and apply for meaningful experiences.

### Key Objectives

- **Connect students with student-led startups** for practical internship experiences
- **Ensure platform integrity** through startup verification by ALU admins
- **Streamline the application process** with intuitive workflows
- **Enable real-time communication** between students and founders
- **Provide skill-based recommendations** to match students with relevant opportunities

---

## ✨ Features

### For Students

- 🔐 **Secure Authentication**: Email/password and Google sign-in with email verification
- 👤 **Comprehensive Profiles**: Skills, experience, projects, CV, portfolio, LinkedIn, GitHub
- 🔍 **Smart Discovery**: Browse, search, and filter internships by category, work mode, payment type, and skills
- 🎯 **Personalized Recommendations**: Skill-based matching using Firestore queries
- 📝 **Easy Applications**: One-tap apply with cover letter and status tracking
- 📊 **Application Tracking**: Real-time status updates (Applied → Reviewed → Interview → Accepted/Rejected)
- 💬 **Real-time Chat**: Direct messaging with startup founders
- 🔔 **Notifications**: In-app notifications for application updates and messages
- 📌 **Bookmarks**: Save interesting internships for later

### For Startup Founders

- 🏢 **Startup Registration**: Register your startup with detailed information
- ✅ **Verification Process**: Submit verification requests with ALU email and supporting documents
- 📢 **Internship Management**: Post, edit, and delete internship opportunities
- 👥 **Applicant Review**: Review applications, change status, and message students
- 📈 **Analytics Dashboard**: Track applicant statistics and engagement metrics
- 🔒 **Access Control**: Only approved startups can post internships

### For Admins

- 🛡️ **Verification Management**: Review and approve/reject startup verification requests
- ⚠️ **Content Moderation**: Suspend startups and remove fake organizations
- 📊 **Platform Oversight**: Monitor platform activity and user engagement

---

## 🏗️ Architecture

The application follows **Clean Architecture** principles with clear separation of concerns:

```
┌────────────────────────── UI (Widgets) ──────────────────────────┐
│  features/*/presentation  +  shared/widgets                      │
└──────────────────────────────┬───────────────────────────────────┘
                               │ watch / read
┌──────────────────────────────▼───────────────────────────────────┐
│  Controllers / Notifiers  (Riverpod)                             │
│  features/*/auth_controller, *_provider, *_controller            │
└──────────────────────────────┬───────────────────────────────────┘
                               │
┌──────────────────────────────▼───────────────────────────────────┐
│  Repositories   (lib/repositories/*)                             │
│  AuthRepository, UserRepository, InternshipRepository, ...       │
└──────────────────────────────┬───────────────────────────────────┘
                               │
┌──────────────────────────────▼───────────────────────────────────┐
│  Services / Firebase                                             │
│  FirebaseAuth, Firestore, Storage, Messaging, Analytics          │
└──────────────────────────────────────────────────────────────────┘
```

### Architectural Principles

- **Repository Pattern**: Isolates Firebase implementation details from business logic
- **Dependency Injection**: Riverpod providers serve as the single DI surface
- **Immutable Models**: All domain models are immutable with hand-serialization
- **Centralized Error Handling**: `ExceptionHandler` converts exceptions to typed `Failure` subclasses
- **Role-Based Routing**: GoRouter with role-based redirects for secure navigation

### Technology Stack

| Category | Technology | Purpose |
|----------|-----------|---------|
| **Framework** | Flutter 3.19+ | Cross-platform mobile development |
| **Language** | Dart 3.3.0+ | Programming language |
| **State Management** | Riverpod 2.5.1 | Reactive state management with code generation |
| **Navigation** | GoRouter 13.2.0 | Declarative routing with deep linking |
| **Backend** | Firebase Suite | Cloud services (Auth, Firestore, Storage, etc.) |
| **UI Library** | Material 3 | Design system and components |
| **Image Loading** | cached_network_image | Efficient image caching |
| **Typography** | google_fonts | Custom typography |
| **Local Storage** | Hive | On-device persistence |

---

## 🗄️ Database Schema

The application uses **Cloud Firestore** with the following collections:

### Core Collections

- **`users/{uid}`**: User profiles with role, skills, experience, and contact information
- **`startups/{id}`**: Startup profiles with verification status and business details
- **`internships/{id}`**: Internship postings with requirements, compensation, and status
- **`applications/{id}`**: Student applications with status tracking
- **`verification_requests/{id}`**: Startup verification requests for admin review

### Supporting Collections

- **`chats/{chatId}/messages/{msgId}`**: Real-time messaging between users
- **`notifications/{id}`**: In-app notifications for users
- **`bookmarks/{id}`**: User-saved internships

### Key Relationships

```
users (1) ────── (*) applications
users (founder) ── (*) startups ── (*) internships ── (*) applications
startups (1) ────── (*) verification_requests
```

For detailed ER diagrams and field specifications, see [DATABASE.md](DATABASE.md).

---

## 🚀 Installation

### Prerequisites

- Flutter SDK 3.19.0 or higher
- Dart SDK 3.3.0 or higher
- Android Studio / Xcode for mobile development
- Firebase account with enabled services
- Node.js and npm (for Firebase deployment)

### Step-by-Step Setup

1. **Clone the repository**
   ```bash
   git clone <your-repository-url>
   cd alu_internship_connect
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up Firebase project**
   - Create a new project at [Firebase Console](https://console.firebase.google.com/)
   - Enable the following services:
     - Authentication (Email/Password + Google Sign-in)
     - Firestore Database (in production mode)
     - Storage
     - Cloud Messaging
     - Analytics
     - Crashlytics

4. **Connect Firebase to Flutter**
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This will generate `lib/firebase_options.dart` with your project configuration.

5. **Deploy security rules and indexes**
   ```bash
   npm install -g firebase-tools
   firebase login
   firebase use <your-project-id>
   firebase deploy --only firestore:rules,firestore:indexes,storage
   ```

---

## ⚙️ Configuration

### Firebase Configuration

Replace the placeholder `lib/firebase_options.dart` with your generated configuration from the FlutterFire CLI.

### Environment Variables

The application uses Firebase configuration directly. No additional environment variables are required for basic functionality.

### Admin Setup

There is no self-signup for admins. To create the first admin:

1. Sign up normally through the app
2. Access Firebase Console
3. Navigate to Firestore → users collection
4. Find your user document and set:
   ```json
   {
     "role": "admin"
   }
   ```

---

## 🏃 Running the App

### Development Mode

```bash
# Run on connected device/emulator
flutter run

# Run on specific device
flutter devices
flutter run -d <device-id>

# Run with hot reload disabled
flutter run --no-hot-reload
```

### Build for Production

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

### Web (Limited Support)

```bash
flutter run -d chrome
```

**Note**: This application is designed primarily for mobile platforms. Web support is limited and not recommended for production use.

---

## 🧪 Testing

### Run Unit Tests

```bash
flutter test
```

### Included Tests

- `test/validators_test.dart` - Input validation logic
- `test/user_role_test.dart` - Enum serialization
- `test/internship_model_test.dart` - Model round-trip serialization

### Widget Testing

Add widget tests using `flutter_test` and `mocktail`:

```bash
flutter test test/widget_tests/
```

### Integration Testing

Run integration tests for end-to-end workflows:

```bash
flutter test integration_test/
```

---

## 📦 Deployment

### Firebase Deployment

Deploy security rules and indexes:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

### App Store Deployment

#### Google Play Store

1. Build signed APK or App Bundle
2. Create listing in Google Play Console
3. Upload APK/App Bundle
4. Complete store listing and privacy policy
5. Submit for review

#### Apple App Store

1. Build signed iOS app
2. Create app listing in App Store Connect
3. Upload via Xcode or Transporter
4. Complete app information and screenshots
5. Submit for review

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/          # App-wide constants
│   ├── errors/            # Error handling and failures
│   ├── network/           # Connectivity monitoring
│   ├── theme/             # App theming
│   └── utils/             # Utility functions
├── models/                # Domain models (immutable)
│   ├── app_user.dart
│   ├── application.dart
│   ├── internship.dart
│   ├── startup.dart
│   └── ...
├── repositories/          # Data access layer
│   ├── auth_repository.dart
│   ├── application_repository.dart
│   ├── internship_repository.dart
│   └── ...
├── services/              # Firebase and external services
│   ├── firebase_providers.dart
│   ├── storage_service.dart
│   └── notification_service.dart
├── routes/                # Navigation configuration
│   └── app_router.dart
├── shared/widgets/        # Reusable UI components
│   ├── internship_card.dart
│   ├── error_view.dart
│   └── ...
├── features/              # Feature modules
│   ├── auth/              # Authentication
│   ├── student/           # Student features
│   ├── startup/           # Startup/founder features
│   ├── admin/             # Admin features
│   ├── internships/       # Internship management
│   ├── applications/      # Application tracking
│   ├── chat/              # Messaging
│   ├── notifications/     # Notifications
│   ├── bookmarks/         # Saved internships
│   ├── profile/           # User profiles
│   └── search/            # Search and discovery
├── app.dart               # Root app widget
├── main.dart              # Application entry point
└── firebase_options.dart  # Firebase configuration
```

---

## 🔧 Technical Decisions

### Why Riverpod?

- **Compile-time safety**: Catches errors at compile time
- **Testability**: Easy to mock and override providers
- **No BuildContext dependency**: Can be used outside widget tree
- **Automatic disposal**: Memory-efficient resource management
- **Code generation**: Reduces boilerplate with riverpod_generator

### Why Clean Architecture?

- **Separation of concerns**: Clear boundaries between layers
- **Testability**: Each layer can be tested independently
- **Maintainability**: Easy to locate and modify code
- **Scalability**: Supports growth without architectural changes

### Why Firebase?

- **Real-time capabilities**: Built-in real-time data sync
- **Authentication**: Easy integration with multiple auth providers
- **Scalability**: Handles growth without infrastructure management
- **Security**: Comprehensive security rules and role-based access
- **Analytics**: Built-in analytics and crash reporting

### Why GoRouter?

- **Declarative routing**: Clear route definitions
- **Deep linking**: Native deep linking support
- **Type safety**: Type-safe route parameters
- **State management**: Integration with app state

---

## 🚀 Future Enhancements

### Planned Features

- **Advanced Search**: Integration with Algolia or Typesense
- **Smart Recommendations**: ML-based matching algorithms
- **Video Interviews**: Integrated video calling for interviews
- **Calendar Integration**: Interview scheduling with calendar sync
- **Skill Assessment**: Built-in skill testing and verification
- **Portfolio Showcase**: Enhanced portfolio presentation
- **Analytics Dashboard**: Detailed analytics for founders and admins
- **Community Features**: Forums, events, and networking opportunities

### Technical Improvements

- **Cloud Functions**: Server-side logic for complex operations
- **CI/CD Pipeline**: Automated testing and deployment
- **Performance Monitoring**: Advanced performance tracking
- **A/B Testing**: Feature flagging and A/B testing framework
- **Internationalization**: Multi-language support
- **Accessibility**: Enhanced accessibility features

---

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- Follow Dart effective style guidelines
- Use meaningful variable and function names
- Add comments for complex logic
- Write tests for new features

---

## 📄 License

This project is created for educational purposes as part of the ALU Flutter Development course.

---

## 📞 Support

For questions or issues, please contact:

- **Project Repository**: [GitHub Repository URL]
- **Technical Report**: See [Technical_Report.md](Technical_Report.md)
- **Architecture Documentation**: See [ARCHITECTURE.md](ARCHITECTURE.md)
- **Database Documentation**: See [DATABASE.md](DATABASE.md)

---

## 🙏 Acknowledgments

- African Leadership University for the opportunity to build this platform
- Flutter team for the amazing framework
- Firebase team for the comprehensive backend services
- ALU students and entrepreneurs who inspired this solution

---

**Built with ❤️ for the ALU Community**
