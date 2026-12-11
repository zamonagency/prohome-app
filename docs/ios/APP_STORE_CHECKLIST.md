# iOS — App Store'ga chiqarishdan oldin (2026-12-06)

Ilova kodi tayyor. Quyidagilar kod emas: akkaunt, konsol va backend sozlamalari.

## 1. Maxfiy fayllar (repo'da yo'q, `.gitignore`da)

| Fayl | Joyi | Qayerdan |
|---|---|---|
| `GoogleService-Info.plist` | `ios/Runner/` | Firebase → Project settings → iOS app (`uz.prohome.prohomeB2c`) |
| `google-services.json` | `android/app/` | Firebase → Android app (`uz.prohome.b2c`) |

Fayl bo'lmasa debug build ishlaydi (Firebase o'chiq bo'ladi). Release build esa
ataylab xato beradi, shunda Firebase'siz versiya chiqib ketmaydi.

## 2. Apple Developer / Xcode

- Xcode → Runner → Signing & Capabilities → **Team** tanlang (DEVELOPMENT_TEAM).
- App ID'da yoqilgan bo'lsin: **Push Notifications**, **Associated Domains**,
  **Sign in with Apple** (entitlements faylida bor).

## 3. Firebase

- Cloud Messaging → Apple app configuration → **APNs Auth Key (.p8)** yuklang.
  Busiz iOS'ga push kelmaydi.
- Google login uchun: Authentication → Google'ni yoqing, so'ng plist'ni qayta
  yuklab oling (`CLIENT_ID` va `REVERSED_CLIENT_ID` bo'lishi kerak). Keyin
  build'ga `--dart-define=GOOGLE_IOS_CLIENT_ID=...` bering va `Info.plist`ga
  `REVERSED_CLIENT_ID` URL scheme qo'shing.
- Remote Config kalitlari:
  - `min_version_ios`, `latest_version_ios`, `update_url_ios` — yangilanish oynasi.
  - `apple_login_enabled` (bool, standart `false`) — backend tayyor bo'lgach `true`.

## 4. Build

```bash
flutter build ipa \
  --dart-define=APP_STORE_ID=<App Store ID> \
  --dart-define=GOOGLE_IOS_CLIENT_ID=<plist dagi CLIENT_ID>
```

`APP_STORE_ID` App Store Connect'da ilova yaratilgach ma'lum bo'ladi; usiz
"Baholash" va "Yangilash" tugmalari iOS'da yashirin turadi.

Crashlytics dSYM'lari release/profile build'da avtomatik yuklanadi
("Upload Crashlytics dSYM" build phase).

## 5. Backend: `POST /auth/apple` (Sign in with Apple)

App Store qoidasi 4.8: Google bilan kirish bor ekan, Apple bilan kirish ham
bo'lishi shart. Ilova tomoni tayyor, endpoint kerak.

So'rov (`auth: false`):

```json
{
  "identityToken": "<JWT>",
  "authorizationCode": "<code>",
  "firstName": "Ali",
  "lastName": "Valiyev",
  "email": "x@privaterelay.appleid.com"
}
```

`firstName`, `lastName`, `email` faqat **birinchi** kirishda keladi — saqlab
qo'ying. Backend:

1. `identityToken`ni Apple kalitlari bilan tekshiradi
   (`https://appleid.apple.com/auth/keys`), `iss = https://appleid.apple.com`,
   `aud = uz.prohome.prohomeB2c`.
2. `sub` bo'yicha foydalanuvchini topadi yoki yaratadi.
3. Javob `/auth/google` bilan bir xil: `accessToken`, `refreshToken`, `user`,
   `isNewAccount`.
4. Hisob o'chirilganda `authorizationCode` orqali Apple token'ini bekor qilish
   (`/auth/revoke`) — Apple talabi.

Tayyor bo'lgach: Remote Config `apple_login_enabled = true`.

## 6. Universal Links

`docs/ios/UNIVERSAL_LINKS.md` ga qarang — `apple-app-site-association` faylini
`https://prohome.uz/.well-known/` ga joylash kerak (Team ID bilan).
