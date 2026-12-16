# CampusMind app: architecture cheat-sheet (for the viva)

## Files (everything is in `lib/`)
```
main.dart            starts the app: setupLocator() → MultiProvider → MaterialApp
locator.dart         dependency injection (get_it): creates ApiService + the 4 ViewModels once
routes.dart          named routes: Routes.login, Routes.home, Routes.result … + navigatorKey
theme.dart           ALL colors (AppColors) + light/dark ThemeData (AppTheme)
models.dart          User, Assessment, Insight (fromJson) + the check-in answer options

services/
  api_service.dart       the only file that talks to the backend (Dio + saved token)
  reminder_service.dart  weekly check-in notification (on the phone, no backend)

viewmodels/          state of the app (ChangeNotifier)
  auth_viewmodel.dart        logged-in user: login, register, photo upload, logout, delete
  assessment_viewmodel.dart  history list (Home + History tabs) + the result being viewed
  checkin_viewmodel.dart     the 12 answers of the check-in form (3-step wizard) + submit
  settings_viewmodel.dart    theme (light / dark / system) + weekly reminder, saved on the phone

views/               one file per screen
  splash, login, register, home_shell (tabs), home, history,
  checkin, result, profile, settings, about

widgets/             pieces the screens are built from
  common_widgets.dart  small shared pieces: BandChip, UserAvatar, IconBox, ProgressBars, MenuTile,
                       SectionLabel, LoadingButton, ErrorText, ErrorView
  dialogs.dart         everything that pops up: showMessage, confirm dialog, confirmLogout, info sheets
  form_fields.dart     check-in question types: Dropdown, ButtonChoice, ChipChoice, SliderField
  review_sheet.dart    "Review your answers" bottom sheet
  score_gauge.dart     the round score gauge on the Result screen
  insight_card.dart    the AI insight ("What's driving your score") on the Result screen
  trend_chart.dart     the line chart on the History tab
  helpline.dart        National Youth Helpline card / call action, and the at-risk help card
  app_drawer.dart      the navigation drawer
```

## The flow of one action (MVVM)
```
View (screen)  ──user taps──►  ViewModel  ──calls──►  ApiService (Dio)  ──►  FastAPI backend
     ▲                              │
     └──── rebuilds on notifyListeners()  (provider: context.watch)
```
Example, logging in:
1. `LoginView` calls `context.read<AuthViewModel>().login(email, password)`.
2. `AuthViewModel` sets `isLoading = true`, calls `notifyListeners()`, then calls `api.login()` and `api.getMe()`.
3. `ApiService` POSTs `/users/login` and saves the token in secure storage.
4. The ViewModel sets `user` (or `error`) and calls `notifyListeners()`. The screen rebuilds and shows the spinner, then the error or the next page.

| Layer | Folder | Rule |
|---|---|---|
| **Model** | `models.dart`, `services/` | Data classes and the API calls. |
| **View** | `views/`, `widgets/` | Only UI. Never uses Dio directly. |
| **ViewModel** | `viewmodels/` | Holds the state (`isLoading`, `error`, data) and calls `ApiService`. |

## Where each lab requirement lives
| Requirement | Where |
|---|---|
| **MVVM** | `views/` ↔ `viewmodels/` ↔ `services/` + `models.dart` (above). |
| **Named routing** | `routes.dart`. `MaterialApp(routes: Routes.all)`. Screens navigate with `Navigator.pushNamed(context, Routes.result, arguments: id)`. |
| **Dependency injection** | `locator.dart` (get_it). `ApiService` is created once and **passed into each ViewModel's constructor**, e.g. `AuthViewModel(locator<ApiService>())`, `SettingsViewModel(locator<ReminderService>())`. |
| **State management** | provider. `MultiProvider` in `main.dart` makes the 4 ViewModels available to every screen. Screens use `context.watch` to rebuild and `context.read` to call methods. |
| **Navigation drawer** | `widgets/app_drawer.dart`: a Material 3 `NavigationDrawer`. |
| **Navigation pane** | `views/home_shell.dart`: a `NavigationRail` on wide screens (600 dp or more: tablet or landscape). |
| **Bottom navigation** | `views/home_shell.dart`: a `NavigationBar` on phones. |
| **Sheets** | `showModalBottomSheet` is used for the check-in **Review answers** sheet, the **photo source** sheet (Profile), the **What does my score mean?** sheet and the **Privacy policy** sheet. |
| **Central theme** | `theme.dart`. Colors are defined only here, and the light and dark `ThemeData` (buttons, inputs, cards, navigation, sheets, dialogs) are built here. Screens read `Theme.of(context)`. The theme is chosen in Settings. |
| **Persistent storage** | Login token: `flutter_secure_storage` (encrypted). Theme and reminder settings: `shared_preferences`. Users and check-ins: PostgreSQL (Neon) through the API. Profile photos: Cloudinary. |
| **APIs** | Every backend endpoint is used: register, login, me, profile-pic, delete account, predict, list, get, analyze. |

## Likely viva questions
- **Why get_it?** Classes don't create their own dependencies; they receive them. To use a different server or a fake `ApiService`, you change one line in `locator.dart`, and no screen changes.
- **`watch` or `read`?** Use `watch` inside `build()`: the widget rebuilds when the ViewModel changes. Use `read` inside button callbacks: it only fetches the ViewModel once.
- **Why one `AssessmentViewModel` for Home, History and Result?** They show the same data. After a new check-in, the list reloads once and all three screens update.
- **How does logout work when the token expires?** In `api_service.dart`, the Dio interceptor sees a 401, deletes the token and opens the Login screen through `navigatorKey`.
- **Why `addPostFrameCallback` in `initState`?** Loading data calls `notifyListeners()`, and Flutter doesn't allow that while the first frame is still being built. So the load starts right after that frame.

## Run
The app uses the live backend on Render (https://campus-mind-u5cg.onrender.com), so the laptop doesn't need to run anything.
```bash
# in mobile/
flutter run                     # or press F5 in VS Code: "CampusMind (live server)"
flutter build apk --release     # APK to share: build/app/outputs/flutter-apk/app-release.apk
```
The free server sleeps after 15 minutes without use, and the next request takes about a minute.
Before a demo, open https://campus-mind-u5cg.onrender.com/api/v1/health to wake it up.

To use the backend on your laptop instead:
```bash
# in backend/
docker compose up -d
uv run uvicorn main:app --reload --port 8000

# in mobile/ (phone on USB), or F5 with "CampusMind (laptop backend)"
./usb_reverse.sh                # phone's localhost:8000 -> laptop:8000 (redo after re-plugging)
flutter run --dart-define=API_BASE_URL=http://localhost:8000/api/v1
```
