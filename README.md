<div align="center">

<img src="mobile/assets/images/campusmind_app_icon.png" alt="DayWise app icon" width="110">

# DayWise

**A daily habit coach for students: four quick questions, one wellbeing score, one small mission for tomorrow.**

![Flutter](https://img.shields.io/badge/Flutter-3.47+-02569B?logo=flutter&logoColor=white)
![FastAPI](https://img.shields.io/badge/FastAPI-009688?logo=fastapi&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.14-3776AB?logo=python&logoColor=white)
![scikit-learn](https://img.shields.io/badge/scikit--learn-1.9-F7931E?logo=scikitlearn&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?logo=postgresql&logoColor=white)
![Redis](https://img.shields.io/badge/Redis-FF4438?logo=redis&logoColor=white)

</div>

Once a day, at a time the student picks, DayWise asks about stress, sleep, study and activity in a notification. The phone measures social media time and unlocks by itself. A machine learning model turns the day into a wellbeing score from 1 to 10, and the app picks the one habit most worth working on tomorrow.

> [!IMPORTANT]
> DayWise is a self-check tool, not a medical diagnosis.

## Contents

- [Features](#features)
- [How it works](#how-it-works)
- [Tech stack](#tech-stack)
- [Project structure](#project-structure)
- [Getting started](#getting-started)
- [API reference](#api-reference)
- [The model](#the-model)
- [Privacy and security](#privacy-and-security)
- [Known limits](#known-limits)

## Features

**For students**

- **Check in from the notification.** Answer all four questions without opening the app. There is an in-app check for missed days.
- **Automatic phone data.** Social media time and unlocks come from Android usage access.
- **A mission based on data.** The model finds which missed goal would raise the score most. Gemini only rewrites the mission in friendly words, and a ready-made text is used if it is unavailable.
- **Progress over time.** History, streaks, a score trend and a 7-day average.
- **Personal goals** for social media, unlocks, sleep, study and activity.
- **Support when it matters.** Hard days show a help card with a youth helpline.
- **Light and dark themes**, with layouts for phones and wide screens.

**For admins**

- A dashboard with usage, average scores, habits and group statistics. It shows only totals and averages, never one student's data.

## How it works

```mermaid
flowchart LR
    N[Daily notification<br/>4 answers] --> APP[Flutter app]
    P[Android usage access<br/>social time, unlocks] --> APP
    APP -->|REST + JWT| API[FastAPI backend]
    API --> ML[scikit-learn model<br/>score 1-10]
    API --> LLM[Gemini<br/>mission wording]
    API --> DB[(PostgreSQL)]
    API --> R[(Redis<br/>codes, rate limits)]
    API --> C[Cloudinary<br/>profile photos]
    API --> B[Brevo<br/>email]
```

1. An alarm shows the first question at the chosen time, and each answer brings up the next one.
2. After the last answer, a background job reads the phone data and sends the day to the backend.
3. The backend predicts the score and assigns a band: **good**, **moderate** or **at risk**.
4. The coach tests each missed goal against the model, and picks the one that helps the score most as the mission.
5. The score and mission appear in the same notification.

If nobody answers within about two hours, the day is sent with the previous answers and marked **Estimated**. A real check-in replaces an estimated one.

## Tech stack

| Part | Technology |
|---|---|
| Mobile | Flutter, Provider (MVVM), get_it, Dio, fl_chart, workmanager, flutter_local_notifications |
| Backend | FastAPI, SQLAlchemy (async), Alembic, Pydantic, PyJWT, Argon2 |
| Data | PostgreSQL, Redis |
| ML | scikit-learn, pandas, Jupyter |
| Services | Google Gemini through LangChain, Cloudinary, Brevo |
| Tooling | uv, Docker |

## Project structure

```text
.
├── backend/               FastAPI server
│   ├── main.py            App entry point
│   ├── make_admin.py      Changes a user's role
│   ├── ml/                Trained model used by the API
│   ├── migrations/        Alembic migrations
│   └── src/
│       ├── routes/        Endpoints
│       ├── controllers/   Business logic
│       ├── services/      Predictor, coach, email, codes, photos
│       ├── dependencies/  Auth, admin check, rate limit
│       ├── models/        Database tables
│       └── schemas/       Request and response shapes
├── mobile/                Flutter app
│   ├── ARCHITECTURE.md    Detailed app guide
│   └── lib/
│       ├── views/         Screens
│       ├── viewmodels/    State
│       ├── services/      API, notifications, phone data
│       └── widgets/       Shared UI
└── training/              Dataset, notebook and exported model
```

## Getting started

### Requirements

- [Python 3.14](https://www.python.org/) and [uv](https://docs.astral.sh/uv/)
- [Docker](https://www.docker.com/), for Redis
- A PostgreSQL database, such as [Neon](https://neon.tech/)
- [Flutter 3.47+](https://docs.flutter.dev/get-started/install) and an Android phone or emulator
- Gemini and Cloudinary credentials. Brevo is optional for local work.

### 1. Clone

```bash
git clone https://github.com/mubix-dev/campus-mind.git
cd campus-mind
```

### 2. Run the backend

```bash
cd backend
cp .env.example .env        # then fill in your values
docker compose up -d        # starts Redis
uv sync
uv run uvicorn main:app --reload --port 8000
```

| Variable | Description |
|---|---|
| `DB_URI` | PostgreSQL URL, starting with `postgresql+asyncpg://` |
| `SECRET_KEY` | Long random string that signs login tokens |
| `ALGORITHM` | JWT algorithm, `HS256` |
| `EXP_TIME` | Token lifetime in minutes (`43200` is 30 days) |
| `REDIS_URL` | Redis connection URL |
| `LLM_API_KEY`, `LLM_MODEL` | Gemini API key and model name |
| `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` | Profile photo storage |
| `BREVO_API_KEY`, `MAIL_FROM` | Email key and verified sender. Leave `BREVO_API_KEY` empty to print emails, including codes, in the server log. |

Missing tables are created when the server starts. Check it at <http://localhost:8000/api/v1/health>, or explore the API at <http://localhost:8000/docs>.

<details>
<summary><b>Database migrations</b></summary>

On a **new** database, the first start already creates the current tables, so mark it as up to date once:

```bash
uv run alembic stamp head
```

To update an **existing** database after pulling new migrations:

```bash
uv run alembic upgrade head
```

</details>

<details>
<summary><b>Run the backend with Docker</b></summary>

```bash
docker build -t daywise-backend .
docker run --env-file .env -p 8000:8000 daywise-backend
```

Inside the container, `localhost` is the container itself, so `REDIS_URL` must point to a Redis host it can reach.

</details>

### 3. Run the app

With a phone connected by USB, from the project root:

```bash
cd mobile
flutter pub get
./usb_reverse.sh            # lets the phone reach port 8000 on your computer
flutter run --dart-define=API_BASE_URL=http://localhost:8000/api/v1
```

Run `usb_reverse.sh` again after reconnecting the phone. Without `API_BASE_URL`, the app uses the hosted backend, which can take about a minute to wake up.

To build an APK:

```bash
flutter build apk --release
```

> [!TIP]
> Test the daily notification with a release APK, since stopping `flutter run` can delete the alarm. On Xiaomi, Redmi and POCO phones, also turn on **Autostart** and set the battery saver to **No restrictions**.

### 4. Create an admin (optional)

Register in the app first, then run this in `backend/`:

```bash
uv run python make_admin.py you@example.com
```

Use `make_admin.py EMAIL student` to undo it.

## API reference

All paths start with `/api/v1`. Protected endpoints need an `Authorization: Bearer <token>` header.

| Method | Path | Access | Purpose |
|---|---|---|---|
| `POST` | `/users/register` | Public | Create an account and email a code |
| `POST` | `/users/verify-email` | Public | Confirm the email and log in |
| `POST` | `/users/resend-code` | Public | Send a new confirmation code |
| `POST` | `/users/login` | Public | Log in |
| `POST` | `/users/forgot-password` | Public | Email a reset code |
| `POST` | `/users/reset-password` | Public | Set a new password |
| `GET` | `/users/me` | User | Get the profile |
| `PUT` | `/users/me` | User | Update details and goals |
| `PUT` | `/users/me/profile-pic` | User | Upload a photo (JPG, PNG or WEBP, up to 5 MB) |
| `DELETE` | `/users/me` | User | Delete the account |
| `POST` | `/daily-logs` | User | Save a day and get its score |
| `GET` | `/daily-logs?days=30` | User | List recent days (1 to 365) |
| `POST` | `/daily-logs/{log_id}/coach` | User | Get the mission for a day |
| `GET` | `/admin/stats` | Admin | Get dashboard statistics |
| `GET` | `/health` | Public | Check the model, database and Redis |

<details>
<summary><b>Example: save a day</b></summary>

```bash
curl -X POST http://localhost:8000/api/v1/daily-logs \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "date": "2026-12-26",
    "avg_daily_usage_hours": 4.5,
    "daily_unlocks": 120,
    "stress_level": "Medium",
    "sleep_hours_per_night": 7,
    "study_hours": 3,
    "physical_activity_hours": 1
  }'
```

`stress_level` is `Low`, `Medium`, `High` or `Very High`. The response repeats the day and adds `id`, `score`, `band` and `coach`.

</details>

## The model

The score comes from a linear regression trained on a dataset of 5,000 students. It uses six habits: social media hours, unlocks, study, activity, sleep and stress.

A Random Forest scored higher on a random split, but it had largely learned students' **countries**. Students from Pakistan, for example, got about 5 whatever they answered. The final model leaves out country, gender and age, so the same habits always give the same score.

| Model | R² (random split) | MAE (random split) | R² (new countries) | MAE (new countries) |
|---|---:|---:|---:|---:|
| Random Forest, all features | 0.909 | 0.293 | 0.710 | 0.539 |
| **Linear regression, habits only (used)** | 0.722 | 0.554 | 0.693 | 0.556 |

On countries neither model had seen, the two perform almost the same. The full analysis is in [training/training.ipynb](training/training.ipynb).

| Band | Rule |
|---|---|
| Good | Score of 7 or more |
| Moderate | Score from 5 to 6.9 |
| At risk | Score below 5, or very high stress with under 5 h of sleep or at least 8 h of social media |

To use a retrained model, copy `training/Mental_Health_Model.pkl` to `backend/ml/`. Keep the scikit-learn version the same in both places.

## Privacy and security

- Passwords are hashed with Argon2, and the login token is kept in secure storage on the phone.
- Email codes last 15 minutes, work once and allow five tries.
- Sign-up, login and code endpoints are limited to five requests per minute per IP address.
- Admin health statistics stay hidden until at least five students have data, and small groups are hidden too.
- To word the mission, the day's habits, stress level and recent scores are sent to Gemini, without the student's name or email.
- Students can delete their account and daily logs from the app.

## Known limits

- Automatic phone data and the daily notification work on **Android only**.
- Social media used in a browser or on another device is not counted.
- The model learned from students' average habits, so one day's score matters less than the trend. It shows links between habits and wellbeing, not causes.
- Release builds are signed with the debug key. Set up your own signing key before publishing to a store.

## Learn more

[mobile/ARCHITECTURE.md](mobile/ARCHITECTURE.md) covers the app's MVVM structure, background work and email flow in detail.

## Author

Built by **Mubeen Khan** ([@mubix-dev](https://github.com/mubix-dev)).
