# 🏠 Auction House – Full Stack Project

**Backend** (Node.js/Express) + **Web Frontend** (React/Vite) + **Mobile App** (Flutter)

```
AuctionHouse_Complete/
├── Backend/          ← Node.js + Express + MongoDB + Cloudinary
├── Frontend/         ← React + Vite + Redux Toolkit
├── MobileApp/        ← Flutter (Android & iOS)
├── scripts/
│   └── setup.js      ← Interactive setup wizard
└── package.json      ← Root – run both servers with one command
```

---

## ⚡ Quick Start (5 Steps)

### Step 1 — Prerequisites

Install these if you haven't already:

| Tool | Download | Check |
|------|----------|-------|
| Node.js 18+ | https://nodejs.org | `node -v` |
| MongoDB Community | https://www.mongodb.com/try/download/community | `mongod --version` |
| Flutter 3.10+ | https://flutter.dev/docs/get-started/install | `flutter --version` |

---

### Step 2 — Get Cloudinary credentials (free, required for images)

1. Go to **https://cloudinary.com** → Sign Up Free
2. After login, go to your **Dashboard**
3. Copy: `Cloud Name`, `API Key`, `API Secret`

---

### Step 3 — Configure environment

**Backend** — create `Backend/config/config.env`:
```env
PORT=5000
MONGO_URI=mongodb://127.0.0.1:27017/auctionhouse

JWT_SECRET_KEY=any_long_random_string_here
JWT_EXPIRE=7d
COOKIE_EXPIRE=7

CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_API_KEY=your_api_key
CLOUDINARY_API_SECRET=your_api_secret

SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_MAIL=your_email@gmail.com
SMTP_PASSWORD=your_gmail_app_password

FRONTEND_URL=http://localhost:5173
```

**Web Frontend** — `Frontend/.env` is already created:
```env
VITE_API_BASE_URL=http://localhost:5000
```

---

### Step 4 — Install & Run

```bash
# Terminal 1 – Backend
cd Backend
npm install
npm run dev
# Runs on http://localhost:5000

# Terminal 2 – Web Frontend
cd Frontend
npm install
npm run dev
# Runs on http://localhost:5173
```

Open browser → **http://localhost:5173** ✅

---

### Step 5 — Flutter Mobile App

```bash
cd MobileApp
flutter pub get
```

Set backend URL in `MobileApp/lib/services/api_service.dart`:

```dart
// Android Emulator (default):
static const String baseUrl = 'http://10.0.2.2:5000/api/v1';

// iOS Simulator:
static const String baseUrl = 'http://localhost:5000/api/v1';

// Physical device (run ipconfig/ifconfig to get your IP):
static const String baseUrl = 'http://192.168.1.XXX:5000/api/v1';
```

```bash
flutter run
```

---

## 🔑 Create Super Admin

Register normally, then in MongoDB:
```js
db.users.updateOne({ email: "your@email.com" }, { $set: { role: "Super Admin" } })
```

---

## 🐛 Common Issues

| Problem | Fix |
|---------|-----|
| Cannot connect to MongoDB | Run `mongod` or start MongoDB service |
| Cloudinary upload failed | Check cloud name/key/secret in config.env |
| Flutter "Connection refused" on emulator | Use `http://10.0.2.2:5000/api/v1` |
| Flutter "Connection refused" on physical device | Use your machine's local IP |
| CORS error in browser | Set `FRONTEND_URL=http://localhost:5173` in config.env |
