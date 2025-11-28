# flexbot

A new Flutter project with Firebase integration.

## Firebase Setup

This project uses Firebase for backend services. The Firebase configuration is managed through environment variables.

### Configuration

1. Copy `.env.example` to `.env`:
   ```bash
   cp .env.example .env
   ```

2. Update the `.env` file with your Firebase credentials:
   - `FIREBASE_API_KEY`
   - `FIREBASE_AUTH_DOMAIN`
   - `FIREBASE_DATABASE_URL`
   - `FIREBASE_PROJECT_ID`
   - `FIREBASE_STORAGE_BUCKET`
   - `FIREBASE_MESSAGING_SENDER_ID`
   - `FIREBASE_APP_ID`

3. Install dependencies:
   ```bash
   flutter pub get
   ```

### Firebase Services Available

- **Firebase Core**: Base Firebase functionality
- **Firebase Auth**: Authentication services
- **Firebase Database**: Realtime Database
- **Cloud Firestore**: NoSQL database
- **Firebase Storage**: File storage

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
