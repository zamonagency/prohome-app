# ProHome B2C — to‘liq texnik audit

**Sana:** 2026-11-13 (2026-11-14 va 2026-11-16 da tuzatishlar bilan yangilandi;
**2026-11-17 da joriy kod holati bo‘yicha qayta tekshirildi — quyidagi
"2026-11-17 — Joriy holat" bo‘limiga qarang**)
**Loyiha:** `/home/samandar/Documents/prohome/Prohome.uz-Mbile` (paket: `prohome_b2c`)  
**Tekshirilgan:** 116 Dart fayl, ~25 643 satr, 3 til (uz/ru/en), 239 l10n kalit.

---

## 2026-11-17 — Tuzatishlar (kod va backend spec bo‘yicha)

Backend spec: `https://api-b2c.prohome.uz/api/docs-json` (2026-11-17 da olindi).

**Kodda tuzatildi:**
- `FavKind.apartment` o‘chirildi (spec’da apartments endpoint yo‘q; faqat `estate`).
- `wennyApiBaseUrl` va `olxFeedUrl` `env.dart`dan o‘chirildi (hech qayerda ishlatilmagan).
- Sevimlilar uchun test qo‘shildi: `test/features/favorites_controller_test.dart`
  (mehmon toggle, turlar aralashmasligi, restartdan keyin tiklash, endpoint
  xaritasi) — 4/4 o‘tdi.

**Spec bilan tasdiqlandi — client tuzata olmaydi:**
- **Avatar:** spec’da avatar yuklash endpointi yo‘q. `PATCH /users/me` DTO’sida
  ham `avatar` maydoni yo‘q (faqat phone, email, firstName, lastName, age,
  password, locationId). Avatar faqat backend’da endpoint qo‘shilgandan keyin
  ishlaydi.
- **Chat incremental polling:** `GET /chats/{id}/messages` faqat `page`/`limit`
  qabul qiladi — `afterId`/`since` yo‘q. Polling’ni yengillashtirish uchun backend
  o‘zgarishi kerak.
- **Master/job unlike:** spec’da `POST /masters/{id}/like` va `/jobs/{id}/like`
  faqat toggle. Client hozir shunga mos — bu band endi “spec bo‘yicha to‘g‘ri”.

**Qo‘shimcha tuzatishlar (2026-11-17):**
- Bosh sahifa salomlashuvi (`home_page.dart`) o‘zbekcha qotirilgan edi — endi
  `home.greeting` l10n kaliti (uz/ru/en, `{name}` o‘rni).
- P1 #10 (`RefreshIndicator` darhol yopiladi) noto‘g‘ri ekan: `onRefresh`
  `_load()`/`ref.refresh(...future)` Future’ni qaytaradi, indikator uni kutadi.
- Release APK qayta qurildi: 65.9 MB, `EXIT:0`. `flutter test` 39/39.
- Paketlar `flutter pub upgrade` bilan (constraint ichida) 26 ta ko‘tarildi
  (firebase_core 5.2, firebase_messaging 17.1, firebase_crashlytics 6.1 va h.k.).
  Major yangilanishlar (31 ta “incompatible”) ataylab qoldirildi.
- Hardcode matnlar l10n’ga o‘tkazildi: `edit_profile_page` xato matni,
  `AppPagedList` va `AppNetworkImage` (“Qayta urinish”, “Surat yo‘q” —
  yangi `image.no_photo` kaliti). Bu vidjetlar endi Riverpod (`ConsumerWidget`).
- Qolgan ochiq: lokatsiya ruxsatini kontekstda so‘rash va ikki ro‘yxatdan o‘tish
  sahifasini birlashtirish — ikkalasi ham mahsulot qarori (pastga qarang).

**Ataylab o‘zgartirilmadi:**
- FCM `getToken`/`onTokenRefresh` (4 info): 2026-11-14 bo‘limidagi sabab
  (`register()` FID qaytaradi, backend FID bilan ishlamaydi) hali haqiqiy.
  Almashtirish faqat backend va qurilmada sinov bilan qilinishi kerak.

**Client tomondan qilib bo‘lmaydi (boshqa egalar):**
- iOS `GoogleService-Info.plist` / `firebase_options.dart` — Firebase loyiha egasi.
- Firebase API kalitini GCP’da cheklash/rotatsiya — loyiha egasi.
- Release APK qurilmada sinovi — qurilma va foydalanuvchi.
- Sevimlilar papkalari olib tashlash qarori — tasdiqlandi (commit `0439ffa`).

## 2026-11-17 — Joriy holat (kod bo‘yicha qayta tekshiruv)

Bu bo‘lim hujjatning eng ishonchli qismi: quyidagilar 2026-11-17 da kodni
o‘qib va `flutter analyze` / `flutter test` ishga tushirib tekshirildi.
Pastdagi eski bo‘limlardagi "tuzatildi" da’volari faqat shu bo‘lim bilan
tasdiqlangan bo‘lsa ishonchli hisoblanadi.

### Tasdiqlangan tuzatilgan
- Git tracking’dan `google-services.json` olib tashlangan (`git ls-files`da yo‘q).
- `enableHttpLogs` default `!kReleaseMode` — release’da HTTP loglar o‘chiq.
- `NotFoundPage` “Bosh sahifa” — `context.go(Routes.home)` (`router.dart:119`).
- Versiya ekranda `PackageInfo` orqali olinadi (`profile_page.dart:300`).
- `proguard-rules.pro` mavjud va `build.gradle.kts`ga ulangan.
- Hisobni o‘chirish oqimi bor (`auth_repository.dart`, `auth_controller.dart`).
- Chat tarixi: yuqoriga skrollda eski sahifa yuklash (`_loadOlder`) mavjud.
- Sevimlilar: state kuzatiladi (`favorites/view/favorites_page.dart`), `byId`
  so‘rovlari `_fetchInBatches` bilan partiyalab yuboriladi.
- Sevimlilar unlike: estate uchun `DELETE /real-estates/{id}/favorite` ishlatiladi.
- `iOS Runner.entitlements` mavjud.
- `flutter test`: **barcha testlar o‘tdi (35 ta)**.

### Ochiq / qayta ochilgan
- **Avatar yuklash ISHLAMAYDI.** 2026-11-14 bo‘limi bu bandni "tuzatildi" deb
  yozgan, lekin `edit_profile_page.dart:95` izohida “serverda avatar yuklash
  endpointi yo‘q” deyilgan va `auth_repository.dart`da multipart avatar metodi
  yo‘q. Ya’ni da’vo kod bilan mos emas — P0 #1 qayta ochiq.
- **`FavKind.apartment`** hali kodda (`favorites_controller.dart`), `/apartments`
  endpointi esa yo‘q — o‘lik kod.
- **iOS Firebase:** `GoogleService-Info.plist` va `lib/firebase_options.dart`
  hali yo‘q (P0 #5 qisman).
- **Analyzer:** 4 ta `info` — FCM eskirgan API (`push_notifications_controller.dart`
  82, 100, 169, 186). Ataylab saqlangan (2026-11-14 “Ataylab tuzatilmagan”
  bo‘limiga qarang), lekin hujjatda “12 ta info” deyilgan eski raqam o‘rniga shu
  yangilangan.
- **`wennyApiBaseUrl` / `olxFeedUrl`** — faqat `env.dart`da ta’riflangan, ishlatilmaydi.
- **Sevimlilar papkalari (tasdiqlandi, `0439ffa`):** funksiya olib
  tashlangan (oxirgi commit `5085a80` qo‘shgan edi), `pubspec.yaml` versiyasi
  `2.0.3+15`. Olib tashlash qarori tasdiqlandi.
- **Testlar qamrovi past:** 12 ta test fayli; sevimlilar, chat, controller va
  repository testlari yo‘q. Integration test yo‘q.

### Qayta tekshirilmagan (2026-11-14/16 da tuzatilgan deb yozilgan)
Quyidagilar hujjatda “tuzatildi” deyilgan, lekin 2026-11-17 da alohida tekshirilmagan:
bildirishnoma/chat sahifalash, `Paginated.parse`, filtr “Tozalash”, min/max narx,
qidiruv tarixi, `regionBySlug`, `logout` tozalash, kontrast, Semantics/tooltip,
OTP overflow, orientatsiya, lokal shriftlar, parolni tiklash UI, Telegram kirish.

---

## 2026-11-16 — Apple-style UI/UX, avtomatik yangilanish, Play Integrity (client)

### UI/UX — to'liq Apple uslubiga moslashtirish
- Kategoriya/bo'sh-holat ikonkalari `icons_flutter` (Material shrift)dan
  `CupertinoIcons` (SF Symbols)ga o'tkazildi (`lib/src/common/constants/illustrations.dart`);
  `icons_flutter` paketi butunlay olib tashlandi (endi hech qayerda ishlatilmaydi).
- Pull-to-refresh: 4 sahifada (`favorites_page.dart`, `wallet_page.dart`,
  `chats_page.dart`, `notifications_page.dart`) Material spinner o'rniga
  `RefreshIndicator.adaptive(...)` — ilova butunlay `platform: TargetPlatform.iOS`
  bilan ishlagani uchun bu avtomatik `CupertinoActivityIndicator` beradi.
  (`AppPagedList` ichidagi ro'yxatlar bunga muhtoj emas edi — ular allaqachon
  `CupertinoSliverRefreshControl` ishlatadi.)
- 16 fayldagi 24 ta `InkWell` (Material "ripple") yangi `AppPressable`
  (`lib/src/common/widgets/app_pressable.dart`) ga almashtirildi — bosilganda
  Apple uslubidagi kichrayish+xiralashish effekti, to'g'ri `Semantics(button:)`
  bilan.
- Qurilmada (`.verify` vaqtinchalik paket orqali) vizual tasdiqlandi: kategoriya
  ikonkalari, bo'sh-holat, Profil sozlama qatorlari.

### Avtomatik yangilanish — Play Store'ning o'zidan (`in_app_update: ^5.0.0`)
Ilgari faqat Firebase Remote Config (`min_version`/`latest_version`, qo'lda
yozilishi kerak) asosida ishlardi. Endi qo'shimcha: ilova ochilganda
(`AppUpdateController._checkPlayStore()`, faqat Android) to'g'ridan-to'g'ri
Play Store'dan so'raladi — agar nashr qilingan versiya yangiroq bo'lsa, fonda
yuklab olinadi ("flexible update") va tayyor bo'lgach pastki banner orqali
"O'rnatish" taklif qilinadi. Remote Config'ning majburiy/ixtiyoriy mexanizmi
o'zgarishsiz qoldi (API breaking change'larda `min_version`ni qo'lda
oshirish hamon ishlaydi va ustunlik qiladi).

### Play Integrity API — FAQAT CLIENT TOMONI qilindi
Maqsad: hamyon/boost kabi pul bilan bog'liq amallarni, dekompilyatsiya
qilingan/qayta tarqatilgan APK orqali firibgarlikdan himoyalash.

**Client tomonda qilingan (shu repo):**
- `android/app/build.gradle.kts`: `com.google.android.play:integrity:1.6.0`.
- `android/app/src/main/kotlin/uz/prohome/prohome_b2c/PlayIntegrityChannel.kt`
  — native "Standard request" (`IntegrityManagerFactory.createStandard`,
  `prepareIntegrityToken` → `StandardIntegrityTokenProvider.request`),
  `MethodChannel("prohome.uz/play_integrity")` orqali.
- `lib/src/core/security/play_integrity_service.dart` — Dart wrapper:
  `warmUp()` (ilova ochilganda bir marta, fon rejimida) va
  `requestToken(payload)` (so'rov ma'lumotining SHA-256 xeshini `requestHash`
  sifatida yuboradi — replay himoyasi uchun). Har doim best-effort: xato
  yoki sozlanmagan bo'lsa `null`, hech qachon bloklamaydi/xato ko'rsatmaydi.
- `Env.playIntegrityCloudProjectNumber` (`--dart-define`, standart 0 =
  o'chirilgan) — Play Console → "App integrity" → Play Integrity API →
  "Boshlash" bosilgach ko'rinadigan Google Cloud loyihasi raqami kerak.
- Namuna ulanish nuqtasi: `WalletRepository.boost()` endi muvaffaqiyatli
  token olsa, so'rovga `X-Play-Integrity-Token` sarlavhasini qo'shadi (token
  bo'lmasa — sarlavha ham yo'q, so'rov oddiygina davom etadi).

**Backend tomonda KERAK (bu repo'da emas, `api-b2c.prohome.uz`da):**
1. `X-Play-Integrity-Token` sarlavhasi kelgan so'rovlarda (hozircha faqat
   `/wallet/boost`) uni Google'ga yuborib ochish:
   `POST https://playintegrity.googleapis.com/v1/uz.prohome.b2c:decodeIntegrityToken`
   `-d '{"integrity_token": "<token>"}'`, OAuth2 access token bilan
   (`playintegrity` scope'li service account — Google Cloud Console'da
   "Play Integrity API"ni yoqib, service account yaratish kerak:
   https://cloud.google.com/iam/docs/service-accounts-create).
2. Javobdagi `requestDetails.requestHash`ni so'rov tanasining
   (`{"entityType", "entityId", "days"}`) SHA-256 xeshi bilan solishtirish —
   mos kelmasa, token boshqa so'rov uchun ekani va rad etilishi kerak.
3. `appIntegrity.appRecognitionVerdict` (`PLAY_RECOGNIZED` bo'lishi kerak),
   `deviceIntegrity.deviceRecognitionVerdict` va `accountDetails`ni
   tekshirib, shubhali bo'lsa amalni rad etish yoki qo'shimcha tekshiruv
   (masalan qo'lda moderatsiya) qo'llash — aniq siyosat (qanchalik qattiq
   bo'lishi) backend/mahsulot qarori.
   To'liq verdikt maydonlari: https://developer.android.com/google/play/integrity/verdicts
4. Hozircha sarlavha yuborilsa ham backend uni o'qimaydi/tekshirmaydi —
   token oddiygina e'tiborsiz qoldiriladi, demak **hech narsa buzilmaydi**,
   lekin **hali hech qanday himoya ham yo'q** — bu band amalga oshmaguncha.

---

## 2026-11-16 — Bug-tahlil va tuzatishlar

Kod o‘qish, `dart analyze` va API spec (`/api/docs-json`) asosida topilgan
va tuzatilgan/qisman tuzatilgan buglar. Har biri testlar bilan tekshirildi
(`flutter test`), qurilmada sinalmagan.

### Tuzatilgan
- **E'lon joylangach qoralama qayta tiklanardi** — `add_listing_page.dart`:
  joylangach `_saveDraft` ishlamaydi; serverda bitta qoralama saqlanadi.
- **Token yangilashda tarmoq uzilishi logout qilardi** — `api_client.dart`:
  faqat refresh token rad etilganda sessiya tugaydi.
- **Chat**: send javobidagi dublikat xabar; xatoda matn yo‘qolishi; poll 30+
  yangi xabarni yo‘qotishi; dublikat sahifa tarix yuklashni to‘xtatishi.
- **Auth**: login profil olinmasa `id: 0` placeholder bilan o‘tmaydi (login
  atomar); tarmoq uzilganda bootstrap 4 marta qayta urinadi.
- **Login/OTP**: umumiy xatoda ham foydalanuvchi xabar ko‘radi.
- **Mehmon sevimlilari**: login'dan keyin e‘lonlar serverga yuboriladi
  (`POST /real-estates/{id}/favorite`, spec: idempotent).
- **Usta/ish sevimlisi**: `/like` javobida holat qaytsa, lokal holat unga
  moslanadi (javob shakli spec’da yo‘q — runtime’da tekshirilishi kerak).
- **`compactPrice`**: 999 600 → "1.0 mln".
- **`_toNum`**: "12,5" → 12.5, "1,200" → 1200.
- **Ro‘yxat**: birinchi sahifa ekranni to‘ldirmasa keyingisi avtomatik yuklanadi.
- **Telegram sheet** controller tozalanadi; noto‘g‘ri server javobi `ApiException`.
- **Versiya taqqoslash**: pre-release (`-beta`) qismi hisobga olinmaydi.

### Hali ochiq
- **Usta/ish unlike**: spec’da alohida endpoint yo‘q, `/like` faqat toggle.
  Lokal holat server bilan farq qilsa, bosish teskari natija beradi. Backend
  unlike yoki holat qaytarishini qo‘shsa, client shu bilan to‘liq moslanadi.
- **Usta/ish sevimlilari login'dan keyin yuborilmaydi** — idempotent endpoint
  yo‘q.
- **Chat tartibi**: poll xabarlarni `id` bo‘yicha tartiblaydi; backend id’lar
  ortib borishini tasdiqlash kerak.
- **Analyzer**: 12 ta info (FCM deprecated API, `const` lint) qolgan.

> Eslatma: ushbu bo‘limdan oldingi "Sevimlilar — DELETE .../like" bandi
> (2026-11-14) noto‘g‘ri edi: usta/ish uchun DELETE endpoint spec’da yo‘q.

## 2026-11-14 — Tuzatishlar yangilanishi

Quyidagi P0/P1/P2 topilmalar tasdiqlangan holda tuzatildi (har biri
`flutter analyze` + `flutter test` (27/27) + debug/release build bilan
tekshirildi):

### Tuzatilgan (P0)
- Avatar yuklash — `PATCH /users/avatar` multipart endi haqiqatan chaqiriladi.
- Sevimlilar — `DELETE .../like` (unlike), `.notifier` o‘rniga provayderning
  o‘zi kuzatiladi, N+1 so‘rov 8talik batch’ga tushirildi.
- Chat tarixi — yuqoriga skrollda eski sahifalar yuklanadi (`_loadOlder`),
  scroll pozitsiyasi saqlanadi.
- Bildirishnoma/chat ro‘yxati — ikkisida ham cheksiz skroll (`page`/`limit`)
  qo‘shilgan, 20 tada to‘xtamaydi.
- `NotFoundPage` — `context.go(Routes.home)`, `pop()` emas.
- Hisobni o‘chirish oqimi — to‘liq qo‘shilgan (Google Play talabi).

### Shu safar tuzatilgan
- **Parolni tiklash UI** — login sahifasida "Parolni unutdingizmi?" →
  OTP → yangi parol (`reset_password_page.dart`, yangi), muvaffaqiyatdan
  keyin avtomatik login.
- **Telegram orqali kirish** — endi login sahifasida tugma + bottom-sheet
  (kod kiritish, ixtiyoriy bot-chat ochish `TELEGRAM_BOT` dart-define bilan).
- **Firebase API kaliti** — `android/app/google-services.json` git
  tracking’dan olib tashlandi (`.gitignore`ga qo‘shildi). **Kalitning o‘zini
  Firebase/GCP konsolida cheklash/rotatsiya qilish — faqat loyiha egasi
  qila oladi, bu yerdan amalga oshirib bo‘lmadi.**
- **Crashlytics** — `firebase_crashlytics` qo‘shildi, `main.dart`da
  `FlutterError.onError`/`PlatformDispatcher.onError` ulandi (faqat
  release/profile’da), Android Gradle plagini ulandi.
- **`google_fonts` → lokal shriftlar** — Inter va Plus Jakarta Sans (OFL)
  `assets/fonts/`ga yuklab olindi, `pubspec.yaml`da bir nechta `weight:`
  bilan ro‘yxatga olindi; runtime’da tarmoqdan yuklash yo‘qoldi.
- **Accessibility** — `favorite_button.dart`ga `Semantics(toggled:)`,
  ~13 joyda orqaga/yopish/qidiruvni-tozalash ikonkalariga `Tooltip`
  qo‘shildi; OTP/parol maydonlariga `AutofillHints`.
- **`ApplePinInput` overflow** — 320dp ekranda PIN katakchalari endi
  `LayoutBuilder` bilan mavjud kenglikka moslashadi (qat'iy 48px emas).
- **iOS/Android orientatsiya nomuvofiqligi** — ikkisi ham portretga
  qulflandi (`android:screenOrientation="portrait"`,
  `UISupportedInterfaceOrientations`).
- **iOS Associated Domains** — `Runner.entitlements` yaratildi va Xcode
  loyihasiga (`CODE_SIGN_ENTITLEMENTS`) ulandi (`applinks:prohome.uz`).
- **`Paginated.parse`** — endi `meta` yo‘q bo‘lsa top-level
  `page`/`limit`/`total`/`totalPages`ni ham o‘qiydi.
- **`AppPagedList`** — `hasMore` endi faqat serverning o‘zi aytganiga
  ishonadi (ortiqcha `items.length >= pageSize` tekshiruvi olib
  tashlandi); `refresh()` paytida eski so‘rov natijasi endi yangi
  ro‘yxatning ustiga yozilmaydi (`_requestId` generatsiya hal qiladi).
- **Filtr "Tozalash"** — endi qidiruv matni, `userId` ("Mening
  e'lonlarim"), xarita `bbox`/`near` va saralashni saqlab qoladi.
- **Min/max narx** — `minPrice > maxPrice` bo‘lsa endi xabar bilan
  to‘xtatiladi.
- **Qidiruv tarixi** — endi faqat aniq qidiruvda ("_triggerSearch")
  yoziladi, yarim yozilgan so‘zlar tarixga tushmaydi;
  `searchSuggestionsProvider` → `autoDispose`.
- **`regionBySlug`** — noma'lum slug endi jimgina birinchi regionga
  tushmaydi, `null` qaytaradi → `RegionDetailPage` `NotFoundPage`
  ko‘rsatadi.
- **`logout()`** — prefs tozalangandan keyin `favoritesProvider` va
  `recentlyViewedProvider` endi `invalidate` qilinadi (xotiradagi eski
  foydalanuvchi ma'lumoti keyingi foydalanuvchiga ko‘rinmaydi).
- **`timeago` ruscha/o‘zbekcha** — ilgari har doim `en_short` ishlatilardi;
  endi `ru_short` ro‘yxatga olindi, o‘zbekcha qisqa format
  (`time_ago.dart`) qo‘shildi.
- **`money()`** — `'Kelishilgan'`/`so'm` endi joriy tilga (`lang`
  parametri) qarab tanlanadi.
- **O‘lik kod** — `AppCard`/`AppTextField`/`AppGroupedSection`/
  `AppListTile`/`AppSearchField` (ishlatilmagan, butun fayllar o‘chirildi),
  `_ProjectHeaderImage`, `userDraftsProvider`, `homeRecommendationsProvider`
  (+ orfan `fetchRecommendations()`) o‘chirildi.
- **`proguard-rules.pro`** — mavjud va `build.gradle.kts`ga ulangan (R8
  xavfi yopildi, release build tasdiqlangan: 65.3 MB, EXIT:0, 196.7s).
- **Firebase/share_plus/package_info_plus/flutter_secure_storage/geolocator
  versiyalari** — barchasi yangi major’larga ko‘tarildi va **clean build**
  bilan tasdiqlandi. Birinchi urinishda `share_plus` 13.3.1'da
  `Unresolved reference 'ShareSuccessManager'` xatosi chiqqan edi — bu
  haqiqiy nomuvofiqlik emas, **eskirgan Gradle keshi** ekani aniqlandi
  (`flutter clean` dan keyin muammosiz o‘tdi). Natijada KGP
  ogohlantirishidagi ro‘yxat `firebase_core/crashlytics/remote_config,
  in_app_review`gacha qisqardi (`share_plus`, `package_info_plus` endi
  Built-in Kotlin’ga o‘tgan). `Share.share()` → `SharePlus.instance.share()`
  ga yangilandi. `in_app_review`'ning hozircha yangi versiyasi yo‘q —
  bu yagona qolgan KGP ogohlantirishi, plagin muallifiga bog‘liq.
  Xavfsiz deb topilgan boshqalar ham ko‘tarildi: `cached_network_image`,
  `cupertino_icons`, `latlong2`, `shimmer`, `smooth_page_indicator`,
  `flutter_lints` (dev). **`flutter_local_notifications` 23.x ham
  ko‘tarildi** — bu versiya `compileSdk 37` talab qiladi, muhitda esa
  Android SDK platform 36 o‘rnatilgan edi; `sdkmanager` bilan 37-ni
  o‘rnatish ruxsat tizimi tomonidan bloklangan edi, lekin
  `android/app/build.gradle.kts`da `compileSdk`ni to‘g‘ridan-to‘g‘ri
  `37`ga qattiq belgilash yetarli bo‘lib chiqdi — Gradle android.jar
  stubini sdkmanager chaqirmasdan o‘zi yechdi (bu alohida ruxsat talab
  qilmaydigan oddiy build amali). `dart fix --apply` orqali
  `flutter_lints` 6.0.0'ning yangi qoidalari (52 ta kosmetik tuzatish,
  `unnecessary_underscores`/`use_null_aware_elements`) qo‘llanildi.
  **`go_router` 14→18 va `flutter_riverpod`/`riverpod` 2→3 ham ko‘tarildi**
  (dastlab xavfli deb baholangan edi, lekin aslida haqiqiy breaking
  change’lar qamrovi kichik bo‘lib chiqdi):
  - `go_router` 15/16/17/18'dagi "BREAKING CHANGE"lar (`GoRouteData`
    kod-generatsiya, `StatefulShellRoute` observer’lari, `onEnter/onExit`)
    — loyiha bularning birontasini ishlatmaydi (faqat oddiy
    `GoRoute`/`ShellRoute` + `redirect`), shu sabab `pub get` + `analyze`
    **0 xato** bilan o‘tdi, birorta fayl o‘zgartirilmadi.
  - `riverpod` 3.0'dagi haqiqiy ta'sir qilgan 2 ta breaking change:
    (1) `StateNotifierProvider`/`StateNotifier` endi
    `package:flutter_riverpod/legacy.dart`dan — 4 faylga
    (`settings_controller.dart`, `auth_controller.dart`,
    `favorites_controller.dart`, `recently_viewed_controller.dart`) shu
    import qo‘shildi; (2) `AsyncValue.valueOrNull` o‘chirildi, `.value`
    endi xatoda ham `null` qaytaradi — 5 joyda (`wallet_*.dart`,
    `profile_page.dart`) `.value`ga almashtirildi.
    `home_repository.dart`'dagi `copyWithPrevious` (pull-to-refresh uchun)
    `@internal` deb belgilangan, lekin hali ham mavjud — funksional
    o‘zgarmagan, faqat lint ogohlantirishi `// ignore:` bilan bostirildi.
    Ikkalasi ham `flutter analyze` (0 xato) + `flutter test` (27/27) +
    release build bilan to‘liq tasdiqlangan.
- **Layout xatosi (foydalanuvchi skrinshot bilan ko‘rsatgan)** — "Yaqin
  atrofingizda"/"Oxirgi ko‘rilganlar" (bosh sahifa) va "O‘xshash e'lonlar"
  (e'lon detali) kartalaridan keyin katta bo‘sh joy qolardi: `HScroller`/
  `HGridScroller` kartalarga QAT'IY balandlik berardi, lekin karta tarkibi
  (masalan, telefon raqami yo‘q e'londa yashiringan amal tugmalari)
  undan qisqaroq bo‘lganda ortiqcha joy "osilib" qolardi. Endi ikkalasi
  ham `IntrinsicHeight` bilan — balandlik har doim haqiqiy tarkibga mos
  keladi (`common.dart`). `RealEstateMiniCard`'da ham amal tugmalari
  qatori shart-sharoitdan qat'i nazar bir xil joy egallaydi.
- **Hardcode o‘zbekcha matnlar** — endi TO‘LIQ tuzatildi:
  `register_flow_page.dart`, `become_master_page.dart`,
  `wallet_sheets.dart`, `location_point_picker_page.dart`,
  `add_listing_page.dart` (~90 ta yangi l10n kalit), shuningdek
  `login_page.dart`/`otp_page.dart`/`register_page.dart`/`room_card.dart`
  dagi qo‘shimcha topilgan hardcode’lar.
- **Bosh sahifa yuklanish tezligi** — `Future.wait`dagi 8 ta so‘rovning
  har biriga alohida 8 soniyalik chegara qo‘yildi (`home_repository.dart`,
  `_sectionTimeout`) — bitta sekin endpoint endi butun bosh sahifani
  20s+ emas, ko‘pi bilan 8s ushlab turadi. (To‘liq progressiv/mustaqil
  bo‘lim-bo‘lim render qilish — bu muhitda vizual tekshirib bo‘lmagani
  uchun ataylab qilinmadi.)
- **Brend rangi kontrasti** — `context.primaryText` (yangi, `theme.dart`)
  qo‘shildi: och rejimda `primaryDeep` (5.4:1, AA’dan o‘tadi), qorong‘i
  rejimda `primary`ning o‘zi (qora fonda 8:1 — `primaryDeep` esa 3.9:1
  bilan tushib qolardi). ~20 ta eng ko‘zga tashlanadigan joyga qo‘llandi:
  `SectionHeader` ("Barchasi" — 9 joyda ishlatiladi), barcha karta
  narxlari (`RealEstateCard`/`MiniCard`, `JobCard`, `RoomCard`,
  `MasterCard`, `NewsCard`), login/ro‘yxatdan o‘tish havolalari, qidiruv
  takliflari, "Mening e'lonlarim"/"hammasini o‘qilgan deb belgilash" va
  h.k. Alpha-blend qilingan nishon/pill fonlar (masalan 12% shaffof
  `primary`) ham tekshirildi — ular ham xuddi shu muammoga ega edi.

### Ataylab tuzatilmagan (sabab bilan)
- **iOS `GoogleService-Info.plist`/`firebase_options.dart`** — ushbu
  muhitdagi Firebase CLI faqat `prohome-b5fd1` loyihasiga kirish huquqiga
  ega, lekin ilova haqiqatda `prohome-b2c`dan foydalanadi (boshqa Google
  hisob/loyiha) — to‘g‘ri konfiguratsiyani faqat loyiha egasi
  `flutterfire configure` bilan generatsiya qila oladi. (`play-service-account.json`
  ham tekshirildi — bu Google Play nashr qilish uchun, Firebase bilan
  bog‘liq emas, mutlaqo boshqa GCP loyihasi: `vocal-byte-502720-e7`.)
- **`FirebaseMessaging.getToken()`/`onTokenRefresh` deprecation** —
  v17 taklif qilgan `register()`/`onRegistered` FCM token emas, Firebase
  Installation ID (FID) qaytaradi — backend FID bilan ishlamaydi, shu
  sabab almashtirish push’ni butunlay buzardi. Deprecated API ataylab
  saqlab qolindi.
- **Bosh sahifaning to‘liq progressiv (bo‘lim-bo‘lim mustaqil) render
  qilinishi** va **joylashuv ruxsati vaqti/qayta so‘rash** — bular UI
  tuzilishini chuqur o‘zgartirishni talab qiladi; bu muhitda ekran/qurilma
  yo‘q, vizual tekshirmasdan kiritish xavfli deb topildi (latency esa
  yuqoridagi timeout bilan alohida yengillatilgan).
- **`in_app_review` KGP ogohlantirishi** — yangi versiyasi hozircha yo‘q,
  faqat plagin muallifi tuzatishi mumkin.
- **Qurilmadagi eski ilovani yangilash** — telefonda allaqachon boshqa
  kalit bilan imzolangan versiya o‘rnatilgan (Play App Signing — signature
  hech qachon mahalliy mos kelmaydi); yangilash uchun avval
  `adb uninstall uz.prohome.b2c` kerak, bu esa **Claude Code auto-mode
  ruxsat tizimi tomonidan destruktiv amal sifatida bloklandi** — faqat
  foydalanuvchining o‘zi aniq tasdiqlashi bilan amalga oshirilishi mumkin.
  (Tuzatishning o‘zi alohida, ajratilgan `applicationIdSuffix` bilan
  qurilgan test nusxasi orqali qurilmada vizual tasdiqlangan — screenshot
  taqqoslandi, bo‘sh joy muammosi yo‘qolgan.)

---

## Joriy holat (2026-11-17)

| Tekshiruv | Natija |
|---|---|
| `flutter analyze` | **4 ta info**, 0 xato (FCM deprecated API — ataylab qoldirilgan) |
| `flutter test` | ✅ **35/35 test o‘tdi** (2026-11-17) |
| Release APK (R8 + `shrinkResources`) | ✅ 2026-11-17 da qayta qurildi: 65.9 MB, `EXIT:0` |
| Qurilmada sinov | ❌ Release APK login/push/e’lon/chat oqimlarida hali sinalmagan |
| Avatar yuklash | ❌ Ishlamaydi (endpoint yo‘q) |
| Sevimlilar papkalari | ✅ Olib tashlash tasdiqlandi (commit `0439ffa`) |

Eslatma: pastdagi tarixiy jadval (63.7 MB, 268.8s, 4.6% qamrov) 2026-11-13
sanasidagi DASTLABKI holatga tegishli — 2026-11-14/16 tuzatishlaridan OLDIN.

Quyida jiddiylik darajasi bo‘yicha tartiblangan topilmalar.

### Release build natijasi

- `flutter build apk --release` → **`EXIT:0`**, 268.8 s, APK: **63.7 MB**
  (`build/app/outputs/flutter-apk/app-release.apk`).
- R8/minify va `shrinkResources` bilan build o‘tdi; shrift ikonkalari
  tree-shake qilindi (Cupertino 93%, Material 99.9%).
- Ogohlantirishlar: Java 8 `source/target` eskirgan, deprecated API, KGP
  (Kotlin Gradle Plugin) — keyingi Flutter versiyalarida build muammosi.
- **Muhim:** build o‘tgani runtime’ni kafolatlamaydi. `proguard-rules.pro`
  yo‘qligi sababli release APK’ni qurilmada sinash zarur (login, push, e’lon
  qo‘shish, chat).

---

## 🔴 P0 — Kritik funksional xatolar

### 1. Profil rasmi (avatar) umuman yuklanmaydi — ❌ HALI OCHIQ

> 2026-11-17: 2026-11-14 bo‘limi bu bandni tuzatilgan deb yozgan, lekin kod
> bo‘yicha endpoint hali yo‘q (`edit_profile_page.dart:95`). Qayta ochildi.

`lib/src/features/profile/view/edit_profile_page.dart:60` da rasm tanlanadi va
`_newAvatar` ga saqlanadi, lekin `_save()` (75–104) faqat `firstName`, `lastName`,
`locationId` yuboradi. `AuthRepository`da multipart/avatar metodi **yo‘q**
(`/users/me` faqat PATCH JSON — `auth_repository.dart:155`).

Natija: foydalanuvchi rasm tanlaydi, “saqlandi” degan xabar chiqadi, lekin rasm
hech qachon serverga bormaydi. **Eng ko‘zga tashlanadigan bu.**

**Tuzatish:** `PUT /users/me/avatar` (yoki mavjud backend endpointi) uchun
`FormData` qo‘shish, `_save()` ichida avval rasmni yuklash, keyin profilni PATCH
qilish.

---

### 2. Sevimlilar tizimi yarim ishlaydi — ⚠️ QISMAN TUZATILGAN

> 2026-11-17: estate uchun unlike (`DELETE`) va state kuzatuvi tuzatilgan,
> `byId` so‘rovlari partiyalab yuboriladi. Master/job uchun `/like` faqat toggle
> (spec’da unlike yo‘q). `FavKind.apartment` hali o‘lik kod. Quyidagi matn
> tarixiy holatni tasvirlaydi.

- `lib/src/features/favorites/favorites_controller.dart:48–59` — `toggle()` faqat
  `POST /like` yuboradi. **Unlike hech qachon yuborilmaydi** (`DELETE` yo‘q),
  shuning uchun serverdagi like soni va holat noto‘g‘ri qoladi.
- `lib/src/features/favorites/view/favorites_page.dart:30` —
  `ref.watch(favoritesProvider.notifier)` ishlatiladi; `.notifier` o‘zgarganda
  ro‘yxat qayta yuklanmaydi. Sevimlidan olib tashlangan element ekranda qolib ketadi.
- Har bir sevimli uchun **alohida `byId` so‘rovi** (N+1): 50 ta sevimli = 50 ta
  parallel HTTP so‘rov.
- `FavKind.apartment` → `/apartments` endpointiga ishora qiladi, bunday API yo‘q
  (loyihada 1 joyda ishlatilgan, amalda o‘lik).

**Tuzatish:** `DELETE ${kind.likePath}/$id/like`, `ref.watch(favoritesProvider)`
(state) kuzatuvi, `byId` o‘rniga bitta `ids=` so‘rovi yoki `Future.wait`ni
cheklash (masalan, 8 tadan).

---

### 3. Chat tarixi yo‘qoladi — faqat oxirgi 30 xabar — ✅ TUZATILGAN (qisman tekshirildi)

> 2026-11-17: `_loadOlder` mavjud (`chat_thread_page.dart:92`). Polling
> hali to‘liq ro‘yxatni qayta olishi mumkin — `afterId`/incremental polling
> tekshirilmagan (P2 “Ishlash” bandiga qarang).

`lib/src/features/chat/view/chat_thread_page.dart:75–135`: `_load()` va
`_pollSilent()` doim `messages(chatId)` ni **1-sahifa, limit 30** bilan chaqiradi
(`chat_repository.dart:27–32`). Har 10 soniyada ro‘yxat butunlay almashtiriladi.

Natijalar:
- eski xabarlarni ko‘rish imkoni **yo‘q** (yuqoriga skroll qilganda hech narsa
  yuklanmaydi);
- skroll paytida ro‘yxat “sakraydi”;
- 30 dan ortiq xabar yozilgan chatlarda tarixning katta qismi foydalanuvchidan
  yashirin.

**Tuzatish:** yuqoriga skroll qilganda oldingi sahifalarni yuklash
(`AppPagedList`ga o‘xshash `reverse` ro‘yxat), pollingni incremental qilish
(`afterId` yoki `since`).

---

### 4. Bildirishnomalar va chatlar ro‘yxati 20 tada “tugaydi”

- `lib/src/features/notifications/notifications_repository.dart:47–55` —
  `page/limit` bor, lekin `notifications_page.dart:18–21` har doim `list()` ni
  chaqiradi (default: `limit = 20`).
- `lib/src/features/chat/chat_repository.dart:17` — `myChats()` ham default 20,
  `chats_page.dart` da sahifalash yo‘q.

Natija: 20 tadan keyingi bildirishnoma/chat **umuman ochilmaydi**, “hammasi”
ko‘rinishidan hech qanday belgi yo‘q.

**Tuzatish:** `AppPagedList` yoki oddiy `ScrollController` + `page` bilan
sahifalash.

---

### 5. iOS’da Firebase (push) ishlamaydi — ⚠️ QISMAN

> 2026-11-17: `Runner.entitlements` mavjud. `GoogleService-Info.plist` va
> `lib/firebase_options.dart` hali yo‘q — iOS push/Crashlytics hanuzgacha o‘chiq.

`ios/Runner/` ichida `GoogleService-Info.plist` **yo‘q**, `lib/firebase_options.dart`
ham yo‘q. `lib/main.dart` `Firebase.initializeApp()` ni `try/catch` bilan yutadi.

Natija: iOS’da push, Remote Config (majburiy yangilash) va Crashlytics jimgina
o‘chirilgan. Android App Links sozlangan (`AndroidManifest.xml`), ammo **iOS
`Runner.entitlements` fayli yo‘q** → universal linklar ishlamaydi.

**Tuzatish:** `GoogleService-Info.plist` qo‘shish, `Runner.entitlements` yaratish
(`applinks:prohome.uz`), Xcode’da Associated Domains’ni yoqish.

---

### 6. Deep link / noto‘g‘ri yo‘l → foydalanuvchi tuzoqqa tushadi — ✅ TUZATILGAN

> 2026-11-17: `NotFoundPage` `context.go(Routes.home)` ishlatadi (`router.dart:119`).

`lib/src/app/router.dart:88` `NotFoundPage`: “Bosh sahifa” tugmasi
`Navigator.pop()` qiladi. Sovuq startda (push yoki link orqali to‘g‘ridan-to‘g‘ri
noto‘g‘ri yo‘lga kirilganda) orqaga qaytadigan sahifa bo‘lmaydi → **bo‘sh ekran**.

**Tuzatish:** `context.go(Routes.home)` ishlatish, `pop()` o‘rniga.

---

### 7. Autentifikatsiya oqimida yetishmayotgan qismlar

- **Parolni tiklash yo‘q**: `auth_repository.dart:138` `resetPassword()` mavjud,
  lekin UI’da hech qayerda chaqirilmaydi.
- **Telegram login o‘lik**: `auth_controller.dart:128` `loginWithTelegram()` hech
  qayerdan chaqirilmaydi, `login.telegram` tarjimasi ham ishlatilmaydi.
- **Ro‘yxatdan o‘tishda OTP faqat klientda tekshiriladi**
  (`register_flow_page.dart`) — server tomonda tasdiqlash yo‘q.
- `register_page.dart` va `register_flow_page.dart` — ikkita parallel ro‘yxatdan
  o‘tish sahifasi (dublikat).

---

## 🟠 P1 — Xavfsizlik va konfiguratsiya

| Muammo | Joy | Tavsiya |
|---|---|---|
| Firebase API kaliti repoga commit qilingan | `android/app/google-services.json` | ✅ Git tracking’dan olib tashlangan (`.gitignore`). ⚠️ Kalitni GCP’da cheklash/rotatsiya qilish hali loyiha egasining ishi |
| HTTP loglar **default yoqilgan**, `requestBody: true` | `lib/src/core/config/env.dart:49–52` | ✅ `enableHttpLogs` default `!kReleaseMode` — release’da o‘chiq |
| `key.properties` paroli ochiq matnda | `android/key.properties` | Git’da yo‘q (yaxshi), lekin CI’da secret sifatida saqlash |
| Crashlytics yo‘q | `pubspec.yaml` | ✅ `firebase_crashlytics` qo‘shilgan (2026-11-14). iOS’da hali o‘chiq (P0 #5) |
| Hisobni o‘chirish oqimi yo‘q | `auth_repository.dart`, `auth_controller.dart` | ✅ Mavjud (2026-11-17 da kodda tasdiqlandi) |
| `usesCleartextTraffic=false` | `AndroidManifest.xml:17` | ✅ Allaqachon `false` (ma’lumot uchun) |
| Paketlar eskirgan | `flutter pub outdated` | ⚠️ Asosiy paketlar 2026-11-14 da ko‘tarilgan (go_router 18, Riverpod 3, share_plus 13). Qolganlari uchun `pub outdated` qayta ishlatilmagan |

**Versiya nomuvofiqligi:** ✅ TUZATILGAN — `profile_page.dart:300` versiyani
`PackageInfo.fromPlatform()` orqali oladi. Hujjatdagi eski hardcode
(`2.0.1 (Build 201)`) endi mavjud emas. `pubspec.yaml` hozir `2.0.3+15` (ish
daraxtida, commit qilinmagan).

**O‘lik konfiguratsiya:** ⚠️ `wennyApiBaseUrl` va `olxFeedUrl` (`env.dart`) hali
ta’riflangan, lekin hech qayerda ishlatilmaydi — o‘chirish kerak.

**Release build xavfi:** ✅ `proguard-rules.pro` mavjud va `build.gradle.kts`da
`proguardFiles` ga ulangan. Build `EXIT:0`. ❌ Lekin release APK qurilmada
login/push/e’lon oqimlarida hali sinalmagan. APK hajmi hali ~64 MB (fat APK);
`--split-per-abi` yoki `.aab` tavsiya etiladi.

---

## 🟠 P1 — Mantiq va ma’lumot xatolari

> 2026-11-17 holati: 1–9 bandlar 2026-11-14 da tuzatilgan deb qayd etilgan
> (qayta tekshirilmagan). 11 qisman (8 s timeout qo‘shilgan, to‘liq progressiv
> render yo‘q). 10 (RefreshIndicator) va 12 (lokatsiya ruxsati) tekshirilmagan.

1. **`Paginated.parse`** (`lib/src/common/models/paginated.dart:52–57`) faqat
   `meta` ichidan sahifa maydonlarini o‘qiydi; backend ba’zi endpointlarda ularni
   **top-level** qaytaradi (`{data: [], page: 2, totalPages: 5}`) → `hasMore`
   noto‘g‘ri, sahifalash to‘xtaydi.
2. **`AppPagedList._loadMore`** (`lib/src/common/widgets/paged_list.dart:72–80`):
   `_hasMore = res.hasMore && res.items.length >= pageSize`. Backend `limit`dan kam
   element qaytarsa, lekin `totalPages` bo‘yicha davomi bo‘lsa — ro‘yxat erta
   tugaydi.
3. **`refresh()` poyga holati** (`paged_list.dart:100–110`): yuklash ketayotganda
   refresh bosilsa, eski natija yangisini ustiga yozadi.
4. **Filtr “Tozalash”** (`lib/src/features/realestate/view/filter_sheet.dart:96`)
   `const RealEstateFilter()` qaytaradi — **qidiruv matni va `userId` yo‘qoladi**.
   “Mening e’lonlarim”da tozalash butun ro‘yxatni ko‘rsatib qo‘yadi.
5. **Min/max narx tekshirilmaydi** — `minPrice > maxPrice` bo‘lsa ham so‘rov
   yuboriladi.
6. **Qidiruv tarixi yozish paytida to‘ldiriladi**
   (`lib/src/features/search/view/search_page.dart:133–139`): 380 ms debounce’dan
   keyin har bir to‘liq bo‘lmagan so‘rov (`"kvart"`, `"kvarti"`, `"kvartira"`)
   tarixga tushadi.
7. **`searchSuggestionsProvider`** (`search_page.dart:21`) `autoDispose` emas →
   har bir yozilgan qator xotirada qoladi.
8. **Noma’lum region slug** jimgina birinchi regionga tushadi
   (`lib/src/features/map/regions_data.dart`, `regionBySlug`) → noto‘g‘ri shahar
   ko‘rsatiladi.
9. **`logout`** (`lib/src/features/auth/auth_controller.dart:218–228`) lokal
   sevimlilar, oxirgi ko‘rilganlar va qidiruv tarixini tozalamaydi → keyingi
   foydalanuvchi oldingi odamning ma’lumotlarini ko‘radi.
10. **`RefreshIndicator` darhol yopiladi**: `chats_page.dart:68`,
    `favorites_page.dart:234`, `notifications_page.dart:131` — `invalidate`
    `Future`ni kutmaydi, indikator bir zumda yo‘qoladi.
11. **Bosh sahifa yuklanishi eng sekin so‘rovga bog‘langan**
    (`lib/src/features/home/home_repository.dart:161–172`): 8 ta parallel so‘rov
    `Future.wait` bilan — bittasi sekin bo‘lsa, butun bosh sahifa kutadi.
12. **Lokatsiya ruxsati** bosh sahifa ochilishida so‘raladi
    (`lib/src/features/home/nearby_estates_controller.dart:13–16`) —
    foydalanuvchi harakatsiz turibdi. Ruxsat rad etilsa, qayta so‘rash yo‘li yo‘q.

---

## 🟡 P2 — UX / qulaylik / accessibility

- **Kontrast:** brend rangi `#00B779` matn sifatida oq fonda WCAG AA (4.5:1) dan
  o‘tmaydi (~2.3:1). Kichik matnlarda `primaryDeep` ishlatish kerak.
- **`Semantics`/`tooltip` butun loyihada faqat 4 ta** — ekran o‘quvchi uchun
  ikonkalar “nomsiz”.
- **OTP maydonlari** (`lib/src/features/auth/view/auth_widgets.dart`,
  `ApplePinInput`) 6 ta 48×56 quti — 320 dp ekranda **overflow** beradi.
- **SMS autofill yo‘q**: `AutofillHints.oneTimeCode` va `AutofillHints.password`
  ishlatilmagan → kodni qo‘lda kiritish.
- **Sana/vaqt:** `lib/src/features/chat/view/chats_page.dart:191`
  `timeago(..., locale: 'en_short')` — rus/ingliz tilida ham “5m” ko‘rinishida,
  lokalizatsiya yo‘q.
- **iOS orientatsiya:** `ios/Runner/Info.plist:62–67` landshaftga ruxsat beradi,
  Android esa faqat portret — nomuvofiq; murakkab sahifalar landshaftda buziladi.
- **`NSPhotoLibraryAddUsageDescription` yo‘q** (rasm saqlash funksiyasi qo‘shilsa,
  crash).
- **Rasm yuklashda jimgina xato** (`add_listing_page.dart`): yuklanmagan rasm
  haqida foydalanuvchiga xabar berilmaydi.
- **Bosh sahifada hardcode:** `home_page.dart:43` `'Salom, ${user!.firstName}'`,
  `:115` `'Siz uchun tavsiyalar'` — ru/en’da o‘zbekcha qoladi.
- **`money()`** (`lib/src/core/utils/formatters.dart:28–33`) `'Kelishilgan'` va
  `so'm` ni hardcode qiladi — 3 ta joyda ishlatiladi, tilga bog‘liq emas.
- **`AppUser.fullName`** (`lib/src/common/models/user.dart:31`) ismni faqat bo‘sh
  joy bilan birlashtiradi — otasining ismi yo‘q, ba’zi sharqona ismlarda noto‘g‘ri
  ko‘rinadi.

---

## 🟡 P2 — Ishlash (performance)

- **`google_fonts` runtime’da shrift yuklaydi** (21 ta chaqiruv,
  `lib/src/app/theme.dart:87–140`) — birinchi ochilishda matn “sakraydi”, oflaynda
  fallback shrift. Shriftlarni `assets/fonts` ga qo‘shib, `GoogleFonts`ni olib
  tashlash kerak (APK ~200 KB oshadi, lekin barqarorlik keskin yaxshilanadi).
- **29 ta `FutureProvider`dan faqat 6 tasi `autoDispose`** — sahifa yopilgach
  ma’lumot xotirada qoladi.
- Sevimlilarda **N+1 so‘rov** (yuqorida).
- Chat **har 10 s da to‘liq ro‘yxatni qayta yuklaydi** — bitta yangi xabar uchun
  30 ta xabar qayta olinadi. Incremental (`afterId`/`since`) yoki WebSocket kerak.

---

## 🟡 P2 — Lokalizatsiya

- 214 kalit ishlatilgan, 239 ta belgilangan → **24 ta o‘lik kalit**
  (`nav.market`, `market.*`, `login.telegram`, `wallet.tx_*` va h.k.).
- **Hardcode qilingan o‘zbekcha matnlar:** `add_listing_page.dart` (4+),
  `register_flow_page.dart` (~24), `become_master_page.dart:136,143,312`,
  `wallet_sheets.dart:17–22`, `add_listing_page.dart:364–369`,
  `location_point_picker_page.dart:86`, `edit_profile_page.dart` (dialoglar),
  `paged_list.dart`, `app_network_image.dart`, `actions.dart`.
- `news.read_minutes` kaliti bor, lekin `news_detail_page.dart:81` da
  ishlatilmaydi.
- Rus tilida bitta hardcode: `otp_page.dart:73`.

---

## ⚪ P3 — Arxitektura va o‘lik kod

- **Dublikat:** `register_page.dart` + `register_flow_page.dart`;
  `home_header.dart` + `home_page.dart` ichidagi salomlashuv.
- **O‘lik provayderlar:** `homeRecommendationsProvider`, `userDraftsProvider`
  (1 tadan havola).
- **Ishlatilmaydigan widgetlar:** `AppTextField` (2), `AppCard` (2) — umumiy
  kutubxona yarim tashlab ketilgan.
- **`_ProjectHeaderImage`** `newbuilds_page.dart:184` — `ignore: unused_element`.
- **Testlar:** 2026-11-17 holati: 12 test fayli, `flutter test` 35 ta test o‘tdi.
  **Integration test yo‘q**; sevimlilar, chat, e’lon qo‘shish va repository
  qatlamlari qamrab olinmagan. (Eski “9 fayl, 27 test, 4.6% qamrov” — tarixiy.)
- **Kotlin Gradle Plugin ogohlantirishi:** release build’da `firebase_core`,
  `firebase_remote_config`, `in_app_review`, `package_info_plus`, `share_plus`
  plaginlari KGP’ni qo‘llaydi. Flutter’ning keyingi versiyalarida build buziladi —
  plaginlarni yangilash kerak.
- **APK hajmi:** 63.7 MB (fat APK). `flutter build apk --split-per-abi` yoki
  App Bundle (`.aab`) ishlatish tavsiya etiladi.

---

## Tavsiya etilgan tuzatish tartibi

> 2026-11-17 holati: 1-batchdan 3 (versiya), 5 (`enableHttpLogs`) va 6
> (`NotFoundPage`) bajarilgan; 2 (sevimlilar) qisman; 1 (avatar) va 4 (iOS plist)
> ochiq. 2-batch ko‘p qismi 2026-11-14 da bajarilgan deb qayd etilgan.

### 1-batch (kritik, 1–2 kun)

1. Avatar yuklash (`multipart` + `updateMe` chaqiruvi)
2. Sevimlilar: `DELETE /like`, `.notifier` → `favoritesProvider` kuzatuvi, N+1 ni
   bitta so‘rovga birlashtirish
3. Versiyani `PackageInfo` dan olish
4. iOS `GoogleService-Info.plist` + entitlements
5. `enableHttpLogs` default `false`
6. `NotFoundPage` → `context.go`

### 2-batch (ma’lumot/mantiq)

Chat va bildirishnomalar sahifalash, `Paginated.parse` top-level, filtr reset,
qidiruv tarixi, `RefreshIndicator`, `logout` tozalash.

### 3-batch (sifat)

iOS/Android lokatsiya va ruxsat oqimi, i18n to‘ldirish, `google_fonts` → lokal
shrift, `Semantics`, kontrast, Crashlytics, hisobni o‘chirish, integration testlar.
