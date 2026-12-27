# Campus Pulse — UiTM Event & Merit Finder

**Campus Pulse** is a Mobile Cloud Computing (MCC) Android application built with **Flutter**. It centralizes upcoming UiTM campus events in one place so students can easily discover programmes, check merit points, bookmark events, and track their semester merit goal, while club and faculty organisers can publish and manage events.

---

## Features

### Student
- **Authentication:** Sign up, sign in, reset password, and manage profile/password.
- **Event Feed:** Browse upcoming campus events, view **Top Merit Events**, search by keyword, and filter/sort by category, merit points, or date.
- **Event Details:** View date, time, venue, organiser, event level, merit points, and share event details.
- **My Merit Plan:** Set a custom semester merit target, track progress, view breakdowns by **category** and **month**, and edit/remove planned events with reminders and notes.
- **Saved Events & Notifications:** Manage bookmarked events and receive new-event alerts and reminders.

### Organiser
- **Organiser Portal:** View active events, total student bookmarks, and alerts sent.
- **Event Management:** Create, edit, and delete campus events with card theme colors and automatic merit calculation based on event level (`Faculty: +5`, `University: +10`, `National: +15`).

---

## Mobile Cloud Architecture

### Third-Party Cloud Services (3)
1. **Firebase Authentication** — User login and registration for Students and Organisers.
2. **Cloud Firestore** — Cloud database for events, user profiles, and bookmarks.
3. **Firebase Cloud Messaging (FCM)** — Push notifications for new events and saved event reminders.

### In-House Web Service (1)
- **Campus Pulse API** *(Node.js + Express, hosted on Render)* — Handles event filtering/sorting, merit point calculation by event level, Top Events of the week, and My Merit Plan summaries.

---

## Tech Stack
- **Frontend:** Flutter (Dart, Material 3, Android)
- **Cloud Services:** Firebase Auth, Cloud Firestore, Firebase Cloud Messaging
- **In-House API:** Node.js + Express (Render)
- **UI Prototype:** [Figma Interactive Prototype](https://www.figma.com/design/iwXr17zRhhSYVpCapmdzv1)

---

## Project Structure (`lib/`)
```text
lib/
├── main.dart
├── core/
│   ├── brand_logo.dart
│   └── theme.dart
├── models/
│   └── event_model.dart
├── services/
│   └── api_service.dart
├── state/
│   └── app_state.dart
└── screens/
    ├── auth/          # splash_screen, login_screen, register_screen
    ├── student/       # student_shell, home, event_detail, merit_plan, saved, notifications
    ├── organiser/     # organiser_shell, organiser_dashboard, create_event
    └── shared/        # profile_screen, account_settings_screen
```

---

## Getting Started

1. Clone the repository:
   ```bash
   git clone <your-repo-url>
   cd campus_pulse
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run on an Android Emulator or connected Android device:
   ```bash
   flutter run
   ```
