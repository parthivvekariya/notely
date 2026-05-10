 📝 Notes App

A clean, secure Notes application built with Flutter and Supabase — featuring email/password authentication, full CRUD operations, per-user data isolation via Row Level Security, and client-side search.

---

 ✨ Features

| Feature | Details |
|---|---|
| Authentication | Email + password sign-up / log in / log out |
| Session persistence | Supabase session is stored in secure storage — user stays logged in after restart |
| Notes CRUD | Create, read, update, delete notes |
| Per-user isolation | RLS policies on Supabase ensure users can only see/edit their own notes |
| Search (Option B) | Client-side search by title and content |
| Offline handling | Friendly error state shown when the network request fails |
| Optimistic UI | Delete is reflected immediately; rolled back on failure |

---

 🛠 Tech Stack

- Flutter 3.22+
- Supabase (Auth + PostgreSQL via `supabase_flutter ^2.5.0`)
- Provider for state management
- flutter_slidable for swipe-to-delete gesture
- google_fonts + Material 3 for UI

---

 🚀 Getting Started

 Prerequisites

- Flutter SDK `>=3.3.0` — [install guide](https://docs.flutter.dev/get-started/install)
- A free [Supabase](https://supabase.com) account
- Android Studio / VS Code with Flutter plugin
- A device or emulator running Android

---

 1. Clone the repository

```bash
git clone https://github.com/YOUR_USERNAME/notes_app.git
cd notes_app
```

 2. Create a Supabase project

1. Go to [supabase.com](https://supabase.com) → New Project
2. Note your Project URL and anon public key from  
   `Project Settings → API`

 3. Set up the database

Run the following SQL in `Supabase Dashboard → SQL Editor`:

```sql
-- ─── Table ────────────────────────────────────────────────────────────────
create table public.notes (
  id          uuid        default gen_random_uuid() primary key,
  title       text        not null default '',
  content     text        not null default '',
  created_at  timestamptz default now() not null,
  updated_at  timestamptz default now() not null,
  user_id     uuid        references auth.users (id) on delete cascade not null
);

-- ─── Index for faster per-user queries ───────────────────────────────────
create index notes_user_id_idx on public.notes (user_id);

-- ─── Row Level Security ───────────────────────────────────────────────────
alter table public.notes enable row level security;

create policy "Users can view their own notes"
  on public.notes for select
  using ( auth.uid() = user_id );

create policy "Users can insert their own notes"
  on public.notes for insert
  with check ( auth.uid() = user_id );

create policy "Users can update their own notes"
  on public.notes for update
  using ( auth.uid() = user_id );

create policy "Users can delete their own notes"
  on public.notes for delete
  using ( auth.uid() = user_id );
```

> Why RLS? Even if someone obtains the anon key, they can only access rows where `user_id = auth.uid()`. Server-side enforcement, not just client-side filtering.

 4. Add your Supabase credentials

Open `lib/utils/constants.dart` and replace the placeholders:

```dart
static const String supabaseUrl    = 'https://xxxx.supabase.co';
static const String supabaseAnonKey = 'your-anon-key-here';
```

 5. Install dependencies

```bash
flutter pub get
```

 6. Run the app

```bash
 List connected devices
flutter devices

 Run on a specific device
flutter run -d <device-id>
```

---

 📦 Building the APK

```bash
 Debug APK (faster, good for testing)
flutter build apk --debug

 Release APK (optimised, requires signing setup)
flutter build apk --release
```

Output path: `build/app/outputs/flutter-apk/app-debug.apk`

---

 🗃 Database Schema

```
Table: public.notes
┌─────────────┬──────────────┬─────────────────────────────────┐
│ Column      │ Type         │ Notes                           │
├─────────────┼──────────────┼─────────────────────────────────┤
│ id          │ uuid (PK)    │ auto-generated                  │
│ title       │ text         │ note title                      │
│ content     │ text         │ note body                       │
│ created_at  │ timestamptz  │ server default now()            │
│ updated_at  │ timestamptz  │ updated on every edit           │
│ user_id     │ uuid (FK)    │ → auth.users.id, cascade delete │
└─────────────┴──────────────┴─────────────────────────────────┘
```

---

 🔐 Authentication Approach

- Provider: `supabase_flutter` — handles token storage via `flutter_secure_storage` automatically
- Sign up: `supabase.auth.signUp()` — if email confirmation is disabled in the Supabase dashboard, the user is signed in immediately
- Sign in: `supabase.auth.signInWithPassword()`
- Session persistence: The SDK restores the session from secure storage on every app launch — no manual token management needed
- Sign out: `supabase.auth.signOut()` — clears the local session

---

 📁 Project Structure

```
lib/
├── main.dart                       App entry point, Supabase init, providers
├── models/
│   └── note.dart                   Note data class with fromMap / toMap
├── services/
│   ├── auth_service.dart           Supabase Auth wrapper
│   └── notes_service.dart         Supabase CRUD operations
├── providers/
│   ├── auth_provider.dart          Auth state (ChangeNotifier)
│   └── notes_provider.dart        Notes state + search + CRUD
├── screens/
│   ├── splash_screen.dart          Session-aware redirect screen
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── signup_screen.dart
│   └── notes/
│       ├── notes_list_screen.dart  List + search + swipe-to-delete
│       └── note_editor_screen.dart Create / edit note
├── widgets/
│   ├── note_card.dart              Single note list tile
│   └── custom_text_field.dart     Reusable form field
└── utils/
    ├── app_theme.dart              Material 3 theme
    └── constants.dart             Supabase URL + anon key
```

---

 ⚖️ Assumptions & Trade-offs

| Decision | Reason |
|---|---|
| Client-side search (Option B) | Simpler implementation; perfectly adequate for personal note volumes. Full-text search can be added via Supabase `fts` if needed. |
| Provider over Riverpod/Bloc | Meets the scope of this project with less boilerplate; easy to migrate later. |
| No real-time subscriptions | Pull-to-refresh is used instead; reduces complexity while keeping data fresh. |
| Optimistic delete | Improves perceived performance; rolls back on failure. |
| Email confirmation optional | The app handles both flows (immediate login, and a "check your email" dialog). You can disable confirmation in `Supabase → Auth → Email`. |

---

 📤 Submission

- APK: attached / provided separately
- GitHub: https://github.com/parthivvekariya/notely.git
