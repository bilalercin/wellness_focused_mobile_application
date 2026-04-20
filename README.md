# Welness

`Welness` is a Flutter academy case submission for a wellness-focused mobile application where users can chat with AI coaches such as a dietitian, fitness coach, pilates coach, and yoga teacher.

## Overview

The app includes:

- `Coaches` tab with 4 wellness assistants
- `Chat History` tab with resume and delete flows
- Firebase AI powered chat responses
- Firebase Remote Config driven coach personas
- Persistent on-device chat history with `Hive`
- Splash screen and first-launch onboarding flow

## Screenshots

### Coaches

<img src="assets/screenshots/coaches.png" width="50" alt="Coaches screen">

### Chat

<img src="assets/screenshots/chat.png" width="50" alt="Chat">


### History


<img src="assets/screenshots/histoty.png" width="50" alt="History">


## Architecture

The project follows a feature-based structure with clear separation between UI and service layers.

```text
lib/
  app/
  core/
  features/
    coaches/
    chat/
    history/
  shared/
```

### Main decisions

- `Cubit` is used for state management because the case explicitly asks for it and it keeps the UI logic predictable.
- `Firebase Remote Config` is used to fetch coach system prompts dynamically instead of hardcoding personas directly into the chat layer.
- `Firebase AI` is used as the chat engine, and the selected coach persona is injected as system instruction during model setup.
- `Hive` is used for local persistence so chat sessions and messages stay on the device and can be resumed later.
- The app stores onboarding completion locally so the welcome flow is shown only once.

## Features Implemented

### Coaches

- 4 coaches are shown on the home screen
- each coach has its own role, style, and welcome message
- personas are mapped through Remote Config keys

### Chat

- each coach opens a dedicated chat session
- AI responses are generated with Firebase AI
- long responses are handled more safely to reduce incomplete replies
- a chat can be deleted directly from the chat screen

### Chat History

- conversations are stored locally on the device
- previous chats can be reopened with existing context
- sessions can be deleted from history
- empty sessions are not kept if the user leaves without sending a message

### Launch Experience

- branded splash screen
- onboarding / introduction screens on first launch
- app name updated to `Welness`

## Local Storage

The local persistence layer stores:

- session metadata
- coach information related to the session
- ordered message history for each session
- onboarding completion flag

This allows the user to close and reopen the app without losing previous conversations.

## Firebase Integration

The app expects a Firebase project with:

- `Firebase AI Logic`
- `Vertex AI API`
- `Firebase Remote Config`

The following files are intentionally excluded from version control:

- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `lib/firebase_options.dart`

## Run Locally

1. Add your Firebase config files to the native platform folders.
2. Make sure Firebase AI and Remote Config are enabled in your Firebase / Google Cloud project.
3. Install dependencies:

```bash
flutter pub get
```

4. Run the app:

```bash
flutter run
```

## Verification

The project has been checked with:

```bash
flutter analyze
flutter test
```

## Notes

- Remote Config has default fallback prompts so the app can still behave gracefully if config fetch fails.
- The repository does not include secret Firebase configuration files.
- The current screenshots are included in the repository for README documentation.
