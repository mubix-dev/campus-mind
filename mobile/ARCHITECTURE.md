# CampusMind 2.0: architecture cheat-sheet (for the viva)

CampusMind is a daily habit coach for students. Every day at a time the user picks, a notification asks four
questions (stress, sleep, study, activity). The phone measures social media time and unlocks by itself. The
backend predicts a wellbeing score from 1 to 10, picks one mission for the next day, and the score arrives in
the same notification.

## Files (everything is in `lib/`)
```
main.dart            starts the app: setupLocator() → load settings → MultiProvider → MaterialApp
locator.dart         dependency injection (get_it): creates the 4 services and 5 ViewModels once
routes.dart          named routes (Routes.home, Routes.goals, Routes.admin …), afterLogin() and navigatorKey
theme.dart           ALL colors (AppColors) + light/dark ThemeData (AppTheme)
models.dart          User, DailyLog, Coach, Habit (+ the 5 habits with default goals), DailyQuestion
background.dart      code that runs when the app is closed: the notification answer and the background job

services/
  api_service.dart          the only file that talks to the backend (Dio + saved token)
  reminder_service.dart     the daily notification at the chosen time, the questions and the score message
  phone_data_service.dart   reads social media time and unlocks from Android usage access
  daily_check_service.dart  joins the answers and phone data, and sends the day to the backend

viewmodels/          state of the app (ChangeNotifier)
  auth_viewmodel.dart      logged-in user: login, register, email code, forgot password, photo, details, goals, logout, delete
  daily_viewmodel.dart     the days (Home, History, Day screens), streak, 7-day average, the coach
  checkin_viewmodel.dart   the in-app daily check (when the notification is missed)
  settings_viewmodel.dart  theme and daily time, saved on the phone
  admin_viewmodel.dart     the statistics on the admin dashboard

views/               one file per screen
  splash, login, register, verify (email code), forgot_password, setup (3 steps), home_shell (tabs), home, history, checkin,
  result (one day), goals, profile, settings, about, admin

widgets/             pieces the screens are built from
  common_widgets.dart  BandChip, UserAvatar, IconBox, ProgressBars, MenuTile, SectionLabel,
                       LoadingButton, ErrorText, ErrorView, StatTile
  dialogs.dart         showMessage, confirm dialog, confirmLogout, info sheets (score bands, privacy)
  form_fields.dart     Dropdown, ButtonChoice, SliderField, PersonalDetailsFields
  coach_card.dart      "Your mission" card: the mission, how the week is going, yesterday's result
  habits_card.dart     the 5 habits with a tick when the goal is met, plus stress
  details_sheet.dart   edit age, gender and country (Profile)
  score_gauge.dart     the round score gauge on the Day screen
  trend_chart.dart     the score line and the dashed 7-day average line (History)
  helpline.dart        National Youth Helpline card and the at-risk help card
  app_drawer.dart      the navigation drawer
```

## The daily check, step by step
1. `ReminderService.scheduleDaily()` sets an exact alarm for the chosen time. Android shows the first question.
2. The user taps an answer in the notification. `onNotificationAnswer()` in `background.dart` saves it and shows the next question.
3. After the 4th answer, a background job (workmanager) reads the phone data and sends the day: `POST /daily-logs`.
4. The backend predicts the score with the model. Then `POST /daily-logs/{id}/coach` picks the mission.
5. The notification changes to *"Today's score: 6.8 / 10. Your mission: keep social media under 3 h tomorrow."*
6. No answer within 2 hours: the same job sends the day with the last answers, marked **Estimated**.

## How the mission is chosen (backend `src/services/coach.py`)
1. Find the goals the user missed today (for example social media 4.5 h, goal 3 h).
2. For each missed goal, ask the model: *what would the score be if this goal were met?*
3. The goal that raises the score the most becomes the mission.
4. Gemini rewrites it in friendly words and adds two sentences about the week.
5. If Gemini is down or over its limit, a ready-made sentence is used, so the feature never depends on the AI.
6. The next day, the data shows if the mission was done, and the coach card says so.

## The flow of one action (MVVM)
```
View (screen)  ──user taps──►  ViewModel  ──calls──►  ApiService (Dio)  ──►  FastAPI backend
     ▲                              │
     └──── rebuilds on notifyListeners()  (provider: context.watch)
```
Example, saving goals:
1. `GoalsView` calls `context.read<AuthViewModel>().updateGoals(goals)`.
2. `AuthViewModel` sets `isLoading = true`, calls `notifyListeners()`, then `api.updateProfile()`.
3. `ApiService` sends `PUT /users/me` and returns the updated `User`.
4. The ViewModel saves `user` and calls `notifyListeners()`. The habits card on Home rebuilds with the new ticks.

| Layer | Folder | Rule |
|---|---|---|
| **Model** | `models.dart`, `services/` | Data classes, the API calls and the phone. |
| **View** | `views/`, `widgets/` | Only UI. Never uses Dio directly. |
| **ViewModel** | `viewmodels/` | Holds the state (`isLoading`, `error`, data) and calls the services. |

## Where each lab requirement lives
| Requirement | Where |
|---|---|
| **MVVM** | `views/` ↔ `viewmodels/` ↔ `services/` + `models.dart` (above). |
| **Named routing** | `routes.dart`. `MaterialApp(routes: Routes.all)`. Screens navigate with `Navigator.pushNamed(context, Routes.result, arguments: id)`. |
| **Dependency injection** | `locator.dart` (get_it). Services are created once and **passed into each ViewModel's constructor**, e.g. `DailyViewModel(locator<ApiService>(), locator<PhoneDataService>())`. |
| **State management** | provider. `MultiProvider` in `main.dart` makes the 5 ViewModels available to every screen. Screens use `context.watch` to rebuild and `context.read` to call methods. |
| **Navigation drawer** | `widgets/app_drawer.dart`: a Material 3 `NavigationDrawer`. |
| **Navigation pane** | `views/home_shell.dart`: a `NavigationRail` on wide screens (600 dp or more). |
| **Bottom navigation** | `views/home_shell.dart`: a `NavigationBar` on phones. |
| **Sheets** | `showModalBottomSheet`: personal details, photo source, *What does my score mean?*, privacy policy. |
| **Central theme** | `theme.dart`. Colors are defined only here. Screens read `Theme.of(context)`. Light, dark or system is chosen in Settings. |
| **Persistent storage** | Login token: `flutter_secure_storage` (encrypted). Theme, daily time and the last answers: `shared_preferences`. Users and days: PostgreSQL (Neon) through the API. Photos: Cloudinary. |
| **APIs** | `/users` (register, verify-email, resend-code, login, forgot-password, reset-password, me, details and goals, photo, delete), `/daily-logs` (save, list, coach), `/admin/stats`. |

## Email: confirm, welcome, forgot password
- **Sign up:** the server saves the account as not confirmed and emails a 6-digit code. The app opens *Confirm your email*.
- **Confirm:** the right code (`POST /users/verify-email`) confirms the email, logs the student in and sends the **welcome email**.
- **Login before confirming:** the server answers 403 and emails a new code. The app opens the code screen.
- **Forgot password:** Login → *Forgot password?* → a code by email → the code and a new password (`POST /users/reset-password`).
- Codes are kept in Redis for 15 minutes, work once, and allow 5 tries. Forgot password with an unknown email shows *"No user found with this email"* and sends nothing.
- Emails go through **Brevo's HTTPS API**, because Render's free plan blocks the normal email (SMTP) ports.
  Settings: `BREVO_API_KEY` and `MAIL_FROM`. Without a key (for example on the laptop), the email is printed in the backend log.

## The admin
- A user's `role` is `student` or `admin`. Nobody can register as admin. In `backend/`: `uv run python make_admin.py EMAIL`.
- An admin logs in normally. `Routes.afterLogin()` sends them to the admin dashboard.
- `GET /admin/stats` is protected by `is_admin` (403 for students) and sends **only totals and averages**.
- Health numbers are hidden while fewer than 5 people have data. Each age group, gender and country with fewer than 5 users shows *Not enough users*, because an average of one person is that person's data.

## Likely viva questions
- **Why get_it?** Classes receive their dependencies instead of creating them. To use a different server or a fake `ApiService`, you change one line in `locator.dart`, and no screen changes.
- **`watch` or `read`?** `watch` inside `build()`: the widget rebuilds when the ViewModel changes. `read` inside button callbacks: it only fetches the ViewModel once.
- **How does the app work when it is closed?** The alarm is kept by Android. The notification answers and the job run in `background.dart`, marked `@pragma('vm:entry-point')` so Flutter keeps them in the release build.
- **Why does the backend choose the mission and not the AI?** The model knows which habit moves the score. The AI only writes the words, so the mission is always based on data, and there's a ready-made text when the AI fails.
- **Why a 7-day average?** The model was trained on students' average habits, not single days. One bad day shouldn't look like a disaster.
- **What can't the app measure?** Stress and study, so they are asked. Phone use in a browser or on a laptop isn't counted.
- **Why `addPostFrameCallback` in `initState`?** Loading data calls `notifyListeners()`, and Flutter doesn't allow that while the first frame is still being built.

## Run
The app uses the live backend on Render (https://campus-mind-u5cg.onrender.com).
```bash
# in mobile/
flutter run                     # or F5 in VS Code
flutter build apk --release     # APK to share: build/app/outputs/flutter-apk/app-release.apk
adb install -r build/app/outputs/flutter-apk/app-release.apk
```
The free server sleeps after 15 minutes without use, and the next request takes about a minute.
Before a demo, open https://campus-mind-u5cg.onrender.com/api/v1/health to wake it up.

To test the daily notification, use the release APK, not `flutter run`: stopping a `flutter run` session can
delete the alarm. On Xiaomi, Redmi and POCO phones, turn on **Autostart** and set Battery saver to
**No restrictions** for CampusMind.

To use the backend on your laptop instead:
```bash
# in backend/
docker compose up -d
uv run uvicorn main:app --reload --port 8000

# in mobile/ (phone on USB)
./usb_reverse.sh                # phone's localhost:8000 -> laptop:8000 (redo after re-plugging)
flutter run --dart-define=API_BASE_URL=http://localhost:8000/api/v1
```
