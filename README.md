<p align="center">
  <img src="docs/logo.svg" width="260" alt="Zara">
</p>

<p align="center">
  A restaurant ordering app with a customer side and an admin side, built with Flutter. It runs on a local database, with no server.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter: 3.47">
  <img src="https://img.shields.io/badge/Dart-3.13-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart: 3.13">
  <img src="https://img.shields.io/badge/data-on%20the%20phone-2E7D32?style=flat-square" alt="data: on the phone">
  <img src="https://img.shields.io/badge/Riverpod-3-437E17?style=flat-square" alt="Riverpod: 3">
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20iOS-555555?style=flat-square" alt="platform: Android %7C iOS">
  <img src="https://img.shields.io/badge/status-sample%20project-E0A100?style=flat-square" alt="status: sample project">
</p>

> A sample project. The restaurant, its menu and its customers are demo data.

## Screenshots

<table>
  <tr>
    <td><img src="screenshots/02_onboarding.png" width="200" alt="Welcome page"></td>
    <td><img src="screenshots/06_home.png" width="200" alt="Home"></td>
    <td><img src="screenshots/08_dish.png" width="200" alt="Dish page"></td>
    <td><img src="screenshots/09_cart.png" width="200" alt="Cart"></td>
  </tr>
  <tr>
    <td><img src="screenshots/12_order_tracking.png" width="200" alt="Order tracking"></td>
    <td><img src="screenshots/14_profile.png" width="200" alt="Profile"></td>
    <td><img src="screenshots/14b_choose_picture.png" width="200" alt="Picture picker"></td>
    <td><img src="screenshots/20_admin_dashboard.png" width="200" alt="Admin dashboard"></td>
  </tr>
</table>

All screens: [customer](screenshots/overview_customer.jpg) and [admin](screenshots/overview_admin.jpg).

## Features

**Customers**
- Browse by category, search, and keep favorites
- Choose sizes and extras, apply promo codes, and pay cash on delivery
- Follow each step of an order with its expected arrival time
- Sign in by email or phone, save addresses, and pick a profile picture

**Admins**
- Dashboard, live orders and sales reports
- Manage dishes, categories, offers and customers
- Set opening state, delivery fee, minimum order and more

## Quick start

No server or account setup is needed. The app starts with sample data and keeps every change on the phone.

```sh
git clone https://github.com/abdisamadjoe/zara-app.git
cd zara-app
flutter pub get
flutter run                                # from the welcome page, or whoever logged in last
flutter run --dart-define=ROLE=customer    # straight in as the customer
flutter run --dart-define=ROLE=admin       # straight in as the admin
```

Log in with either account. They only open the data on this phone.

| Side | Email | Password |
|---|---|---|
| Admin | `admin@example.com` | `ZaraAdmin2027` |
| Customer | `customer@example.com` | `ZaraCustomer2027` |

Place an order as the customer, log out, and it is waiting on the admin side. Orders, the menu, offers, settings,
addresses and favorites are all saved on the phone. Clearing the app's data brings the sample data back.

Each phone has its own data. Creating accounts, SMS codes, password resets and push notifications need a server, so
they are not part of the local version.

## Tests

```sh
flutter test                              # logic and every screen at several sizes
cd functions && npm install && npm test   # server pricing
```

To redraw the screenshots without a phone:

```sh
flutter test tool/screenshots_test.dart --dart-define=OUT=/tmp/shots
```

## Tech stack

| Part | Used |
|---|---|
| App | Flutter 3.47, Riverpod 3, go_router 18 |
| Data | Local database on the phone ([lib/demo/local_db.dart](lib/demo/local_db.dart)) |
| Optional backend, not connected | Firebase, with Cloud Functions in TypeScript |
| Bundle id | `com.zararestaurant.zara` |

Design rules are in [design/UNSLOP.md](design/UNSLOP.md).

## Architecture

```
lib/
  main.dart, app.dart            starts the app on the local database
  main_firebase.dart             starts it on a Firebase project instead
  demo/                          local database, its repositories, sample data, the two accounts
  core/                          theme, router (role guards), shared widgets, money/pricing utils
  models/                        plain immutable models with fromDoc/toMap
  services/                      auth, Firestore repositories, storage, messaging
  features/auth/                 splash, onboarding, login (email or phone), register, OTP, complete profile
  features/customer/             home, menu, food details, cart, checkout, orders, profile
  features/admin/                dashboard, orders, menu, categories, offers, customers, reports, settings
functions/src/                   onOrderCreated, onOrderStatusChanged, onUserCreated, setAdminRole, cleanupTokens
firestore.rules, storage.rules, firestore.indexes.json
```

- **Roles.** After sign-in, the router reads `role` from `users/{uid}` and sends the user to `/home` or
  `/admin/dashboard`. A customer can never open an `/admin` route, and the security rules enforce the same on the data.
  A blocked customer is signed out with a message.
- **Money** is stored as integer cents everywhere.
- **Prices are never trusted from the phone.** The app writes the order with its own totals so the customer sees
  them right away. `onOrderCreated` then re-prices every line from `foods`, live `offers` and `settings`, assigns the
  sequential order number (from 1001), and cancels the order with a reason if the restaurant is closed, the customer is
  blocked, a dish is unavailable or the minimum isn't met.
- **Offers** take a percentage off chosen dishes, a whole category or the whole menu between two dates. The best live
  offer wins (capped at 90%). An offer with a **promo code** only counts once the customer types the code in the cart.
  Codes sit in the `offers` collection, which the app reads, so treat them as public.
- **Sizes and extras** belong to a dish. The first size is the normal price and the others add to it. The same dish with
  different choices is a separate line in the cart.
- **Fees.** Settings hold the delivery fee, the amount from which delivery is free, and an optional service fee. `lib/core/utils/pricing.dart` and `functions/src/pricing.ts` implement the same rules, and their
  tests use the same cases.
- **Stats.** `stats/summary` and `stats/daily_yyyyMMdd` are written only by functions. Orders count when placed;
  sales count when delivered, on the delivery day, in the `TIME_ZONE` from `functions/src/config.ts`.
- **Push.** Admins get "New order #1025" with the customer and total. Customers get each status change. Tapping a notification opens
  that order. Android uses the `zara_orders` channel.

## Firebase setup (optional)

This project is not connected to Firebase. These steps are only for turning it into a live app, where phones share
orders. Run that version with `flutter run -t lib/main_firebase.dart`.

You need the Firebase CLI (`npm i -g firebase-tools`) and the FlutterFire CLI (`dart pub global activate flutterfire_cli`).

1. **Create the Firebase project** (or two: `zara-dev` and `zara-prod`) and upgrade it to the **Blaze** plan, which Cloud Functions requires.
2. In the console, turn on:
   - **Authentication**: Email/Password and Phone.
   - **Firestore** (production mode). Pick a location close to the restaurant, and put the matching region into `REGION` in `functions/src/config.ts` and `functionsRegion` in `lib/core/constants/app_constants.dart` (both default to `europe-west1`).
   - **Storage**.
3. Connect the app:
   ```sh
   flutterfire configure --project=<project-id> --platforms=android,ios
   ```
   This replaces the placeholder `lib/firebase_options.dart` and adds `google-services.json` / `GoogleService-Info.plist`.
4. Put the project id in `.firebaserc`, then deploy the backend:
   ```sh
   cd functions && npm install && cd ..
   firebase deploy --only firestore,storage,functions
   ```
5. **Phone sign-in on Android** needs the app's SHA-1 and SHA-256 in Firebase → Project settings → Android app
   (`cd android && ./gradlew signingReport`).
6. **Push on iOS** needs an APNs key uploaded in Firebase → Cloud Messaging, plus the *Push Notifications* and
   *Background Modes → Remote notifications* capabilities in Xcode.

### Make the first admin

Admins cannot sign themselves up. Register normally in the app, then in the Firestore console open
`users/<uid>` and change `role` from `customer` to `admin`. Restart the app and it opens the admin area.

Or create the admin and a test customer in one go. Copy `functions/accounts.example.json` to
`functions/accounts.local.json` (git ignores it), fill in the emails and passwords, and download a service account key
from Firebase → Project settings → Service accounts. Then:

```sh
cd functions
GOOGLE_APPLICATION_CREDENTIALS=/path/to/service-account.json node scripts/create-accounts.mjs <project-id>
```

Do not reuse the demo passwords: this repository is public.

After that, an admin can promote staff from **More → Customers → (customer) → Make staff**.

### Before the first order

As the admin, open **More → Restaurant settings** and **save once**: set the delivery fee, minimum order,
currency and phone, and switch **Open for orders** on. Orders are refused until this document exists.
Free delivery from an amount, the service fee and the delivery time are optional and stay hidden while empty.
Then add categories and dishes from the **Menu** tab. Photos with a transparent background (PNG or WebP) show as
cut-outs, the way the demo looks. Ordinary photos fill their frame.

## Release

**Android.** Make the key once, keep it and its passwords somewhere safe, and never commit them:

```sh
keytool -genkey -v -keystore ~/zara-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias zara
cp android/key.properties.example android/key.properties   # then fill it in
flutter build appbundle -t lib/main_firebase.dart   # leave out -t for the local version
```

Without `android/key.properties` a release build is signed with the debug key. That is fine for testing, and Google
Play refuses it.

**iOS.** Needs a Mac with Xcode and an Apple Developer account: open `ios/Runner.xcworkspace`, choose the team, then
`flutter build ipa -t lib/main_firebase.dart`. The iOS app has not been built yet.

For each release, raise `version` in `pubspec.yaml` and `AppConstants.version` together. A test compares them.

## What Zara needs to supply

| | Now | Where it goes |
|---|---|---|
| Logo | An interim "Z" drawn for this app | Replace `assets/brand/mark.svg`, run `python3 tool/brand_icons.py` for all icons and splash images, and update `ZaraMark` in `lib/core/widgets/zara_logo.dart` |
| Brand colour | Leaf green `#437E17` for buttons and words, `#6AA238` for icons and large words | `lib/core/theme/app_colors.dart`, `android/app/src/main/res/values/colors.xml`, `tool/brand_icons.py`, `ios/Runner/Base.lproj/LaunchScreen.storyboard` |
| Welcome picture | A stock rider and pizza | A photo of Zara's own rider and pizza, same file names in `assets/images/` |
| Dishes, prices, photos | Sample dishes with Unsplash photos, in the local version only | The admin area: Menu, Categories, Offers |
| Phone, hours, delivery fee, minimum order | Sample values, in the local version only | The admin area: More, Restaurant settings |
| Privacy policy page | None | Google Play and the App Store both ask for its address |

## Differences from the plan

- **Models are hand-written** rather than generated by freezed/json_serializable. That avoids a build_runner step,
  and Firestore `Timestamp` handling stays explicit.
- **The customer count uses a Firestore trigger** on `users/{uid}` instead of an Auth trigger. It counts actual
  customer profiles, and it is a v2 function.
- **Category and search filtering happen on the device.** One restaurant's menu is small enough to load whole, so the
  `foods` composite index is deployed but not required.
- **Rating, calories and delivery time show only when the admin fills them in.** Customers cannot rate in v1, so the app
  never invents a figure. The demo has sample values.
- **Added after the plan:** sizes, extras, promo codes, free delivery from an amount, a service fee, and favorites as a tab.
- **A field `users.avatar`** holds the portrait a customer chose. Customers edit it themselves.
- **Expected arrival** is the time of the order plus the delivery time from settings, rounded up to five minutes. It is
  hidden while that setting is empty, and says the order is late once the time has passed. There is no live map, as planned.
- **An extra field `users.orderCount`** is kept by `onOrderCreated` for the Customers screen. Customers cannot edit it.

## Release checklist

- [ ] A customer cannot read another customer's orders
- [ ] A customer cannot make themselves admin
- [ ] A changed price in the app does not change the order total
- [ ] A blocked customer cannot order
- [ ] Ordering is blocked when the restaurant is set to closed
- [ ] Notifications arrive with the app closed, on Android and iOS
- [ ] `android/key.properties` in place, and the build signed with the release key
- [ ] Zara's own logo and photos in place
- [ ] A full order on a real phone, from sign-up to delivered, against the live Firebase project
- [ ] A pass with TalkBack and VoiceOver

## Credits

| | From | Licence |
|---|---|---|
| `assets/images/rider.webp` | [Photo by Nurulloh A.A](https://unsplash.com/photos/4_Ha_neGOEY), cut out, with Zara's name put on the box | [Unsplash](https://unsplash.com/license) |
| `assets/images/pizza.webp` | [Photo by Aurélien Lemasson-Théobald](https://unsplash.com/photos/x00CzBt4Dfk), cut out. Also on the sign-in pages | [Unsplash](https://unsplash.com/license) |
| `assets/images/avatars/01` to `30` | [faker-js/assets-person-portrait](https://github.com/faker-js/assets-person-portrait). Made by AI; the people do not exist | CC0 |

A customer's choice is stored as `users.avatar`, for example `07`. To swap a face, add a new number to `Portrait.all` in
`lib/core/widgets/user_photo.dart` instead of reusing an old one, or people who chose the old face get the new one.
