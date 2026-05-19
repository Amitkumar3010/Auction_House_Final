# Auction House — Flutter Frontend

A complete Flutter mobile app for the Auction House platform, fully integrated with the existing Node.js/Express backend.

---

## 📱 Features

### For All Users
- Browse live, upcoming, and ended auctions
- View auction details and bid history
- Leaderboard with top bidders
- Animated home screen with stats

### For Bidders
- Place bids on live auctions
- Real-time current bid display
- Bid ranking (1st 🥇, 2nd 🥈, 3rd 🥉)

### For Auctioneers
- Create new auctions (image, category, condition, schedule)
- Manage & delete your auctions
- Submit commission payment proof

### For Super Admins
- Full dashboard with charts (revenue, user distribution)
- Review and approve/reject payment proofs
- Delete any auction

---

## 🔧 Setup

### 1. Prerequisites
- Flutter SDK ≥ 3.10.0
- Dart SDK ≥ 3.0.0
- Running backend (see `Backend/` folder)

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Configure Backend URL

Open `lib/services/api_service.dart` and update:

```dart
static const String baseUrl = 'http://YOUR_BACKEND_IP:5000/api/v1';
```

- **Android emulator**: `http://10.0.2.2:5000/api/v1`
- **Physical device**: `http://YOUR_LOCAL_IP:5000/api/v1` (e.g. `http://192.168.1.5:5000/api/v1`)
- **Production**: `https://your-domain.com/api/v1`

### 4. Run the app
```bash
flutter run
```

---

## 📁 Project Structure

```
lib/
├── main.dart                          # App entry + routes
├── models/
│   ├── user_model.dart
│   └── auction_model.dart
├── services/
│   └── api_service.dart               # All API calls
├── providers/
│   ├── auth_provider.dart             # Auth state
│   └── auction_provider.dart          # Auction state
├── screens/
│   ├── home_screen.dart
│   ├── leaderboard_screen.dart
│   ├── submit_commission_screen.dart
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── auctions/
│   │   ├── auctions_screen.dart
│   │   ├── auction_detail_screen.dart
│   │   ├── create_auction_screen.dart
│   │   └── my_auctions_screen.dart
│   ├── profile/
│   │   └── profile_screen.dart
│   └── dashboard/
│       └── dashboard_screen.dart
├── widgets/
│   ├── common_widgets.dart            # Reusable components
│   └── main_nav_shell.dart            # Bottom nav
└── utils/
    └── theme.dart                     # Colors, theme, constants
```

---

## 🔗 API Endpoints Used

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/user/register` | Register user |
| POST | `/user/login` | Login |
| GET | `/user/me` | Get profile |
| GET | `/user/logout` | Logout |
| GET | `/user/leaderboard` | Leaderboard |
| GET | `/auctionitem/allitems` | All auctions |
| GET | `/auctionitem/auction/:id` | Auction detail |
| POST | `/auctionitem/create` | Create auction |
| DELETE | `/auctionitem/delete/:id` | Delete auction |
| GET | `/auctionitem/myitems` | My auctions |
| POST | `/bid/place/:id` | Place bid |
| POST | `/commission/proof` | Submit commission proof |
| GET | `/superadmin/users/getall` | All users (admin) |
| GET | `/superadmin/paymentproofs/getall` | Payment proofs (admin) |
| PUT | `/superadmin/paymentproofs/status/update/:id` | Update proof status |
| DELETE | `/superadmin/paymentproofs/delete/:id` | Delete proof |
| DELETE | `/superadmin/auctionitem/delete/:id` | Delete auction (admin) |
| GET | `/superadmin/monthlyincome` | Monthly revenue |

---

## 🎨 Design

- Primary color: `#3D3BF3` (matching the web frontend)
- Accent color: `#FF2929` (red highlights)
- Google Fonts (Inter)
- Gradient backgrounds, card shadows, smooth animations

---

## 🔐 Authentication

Uses JWT token stored in `SharedPreferences`. Token is sent via both `Authorization: Bearer <token>` header and `Cookie: token=<token>` to match the backend's cookie-based auth.
