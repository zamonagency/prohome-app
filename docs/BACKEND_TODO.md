# Backend uchun vazifalar (mobil ilova talablari)

**Sana:** 2026-12-06
**API:** `https://api-b2c.prohome.uz`
**Manba:** API'ni tashqaridan tekshirish va mobil ilova kodi. Backend kodi
ko'rilmagan. Login talab qiladigan endpointlar sinalmagan.

Muhimlik darajasi: 🔴 chiqarishni to'sadi · 🟠 xavfsizlik/pul · 🟡 funksiya · ⚪ sifat.

---

## 🔴 1. `POST /auth/apple` — Sign in with Apple

**Nega:** App Store qoidasi 4.8. Ilovada Google va Telegram login bor, shuning
uchun Apple login ham bo'lishi shart, aks holda iOS versiya review'dan o'tmaydi.
Hozir endpoint **404** qaytaradi.

**Ilova tomoni tayyor** (`lib/src/features/auth/apple_auth.dart`). Ilova
yuboradigan so'rov (`Authorization`siz):

```json
POST /auth/apple
{
  "identityToken": "<Apple JWT>",
  "authorizationCode": "<bir martalik kod>",
  "firstName": "Ali",
  "lastName": "Valiyev",
  "email": "abc@privaterelay.appleid.com"
}
```

`firstName`, `lastName` va `email` **faqat birinchi kirishda** keladi. Keyingi
kirishlarda bu maydonlar umuman bo'lmaydi, shuning uchun birinchi so'rovda
saqlab qolish kerak.

**Backend qilishi kerak:**
1. `identityToken`ni tekshirish: imzo Apple kalitlari bilan
   (`https://appleid.apple.com/auth/keys`, JWKS), `iss = https://appleid.apple.com`,
   `aud = uz.prohome.prohomeB2c`, `exp` o'tmagan.
2. Foydalanuvchini token'dagi `sub` (Apple user ID) bo'yicha topish yoki yaratish.
   Email Apple'ning yashirin manzili (`privaterelay`) bo'lishi mumkin.
3. Javob `/auth/google` bilan **bir xil shaklda** bo'lsin:
   `accessToken`, `refreshToken`, `user`, `isNewAccount`.
   O'chirilish arafasidagi hisob uchun ham Google'dagi kabi xato kodi qaytsin.
4. Hisob o'chirilganda Apple token'ini bekor qilish
   (`POST https://appleid.apple.com/auth/revoke`) — bu Apple talabi.
   Buning uchun `authorizationCode`ni refresh token'ga almashtirib saqlash kerak.
5. Apple Developer'da Sign in with Apple uchun **Key (.p8)** yaratish
   (revoke va token almashish uchun client secret shu kalit bilan imzolanadi).

**Tayyor bo'lgach:** Firebase Remote Config → `apple_login_enabled = true`.
Ilovani qayta chiqarish shart emas, tugma o'zi paydo bo'ladi.

---

## 🔴 2. Universal Links fayli (sayt serveri)

**Nega:** `https://prohome.uz/...` havolalari iPhone'da ilovani ochmaydi.
`/.well-known/apple-app-site-association` hozir JSON o'rniga saytning HTML
sahifasini qaytaradi. (Android'ning `assetlinks.json` fayli to'g'ri ishlayapti.)

**Qilish kerak:** tayyor fayl va nginx misoli `docs/ios/` papkasida
(`apple-app-site-association`, `UNIVERSAL_LINKS.md`).
- `TEAMID` o'rniga haqiqiy Apple Team ID qo'yiladi.
- `prohome.uz` va `www.prohome.uz` ikkalasida, redirect'siz,
  `Content-Type: application/json` bilan berilsin.

---

## 🟠 3. Usta sahifasida shaxsiy ma'lumot ochiq

`GET /masters/:id` login talab qilmaydi, lekin `user` obyektida
**`email`** va **`status`** maydonlarini qaytaradi.
(Tekshirildi: `email, firstName, id, lastName, locationId, phone, status`.)

Hozir 19 ta ustaning hammasida email bo'sh. Lekin kimdir email qo'shsa, u
hammaga ochiq bo'lib qoladi. Ro'yxat endpointi (`GET /masters`) bu maydonlarni
qaytarmaydi.

**Qilish kerak:** ochiq javobdan `user.email` va `user.status`ni olib tashlash.
`phone` ataylab ochiqmi (ustaga qo'ng'iroq qilish uchun) — mahsulot qarori.

---

## 🟠 4. Play Integrity token'ini tekshirish (pul amallari)

**Nega:** Android ilova `POST /wallet/boost` so'roviga
`X-Play-Integrity-Token` sarlavhasini qo'shadi, lekin backend uni o'qimaydi.
Ya'ni o'zgartirilgan (crack qilingan) APK orqali firibgarlikdan hozir
**hech qanday himoya yo'q**.

**Qilish kerak:**
1. Google Cloud'da Play Integrity API'ni yoqish, `playintegrity` ruxsatli
   service account yaratish.
2. Token'ni ochish:
   `POST https://playintegrity.googleapis.com/v1/uz.prohome.b2c:decodeIntegrityToken`
   `{"integrity_token": "<token>"}`.
3. `requestDetails.requestHash` so'rov tanasining SHA-256 xeshiga teng bo'lsin
   (`{"entityType","entityId","days"}`). Mos kelmasa — rad etish.
4. `appIntegrity.appRecognitionVerdict = PLAY_RECOGNIZED` va
   `deviceIntegrity` ni tekshirish. Shubhali bo'lsa rad etish yoki qo'lda
   tekshiruvga yuborish (qanchalik qattiq — mahsulot qarori).

Batafsil: `docs/AUDIT.md`, "Play Integrity" bo'limi.

---

## 🟡 5. Chat: faqat yangi xabarlarni olish

**Nega:** `GET /chats/{id}/messages` faqat `page`/`limit` qabul qiladi.
Socket ulanmagan paytda ilova har 4–15 soniyada butun sahifani (30 ta xabar)
qayta yuklaydi — trafik va server yuki.

**Qilish kerak:** `afterId` (yoki `since`) parametri:
`GET /chats/{id}/messages?afterId=1234` → faqat `id > 1234` xabarlar,
o'sish tartibida.

Socket (`/chat` namespace) tomonidan: yangi xabar hodisasi `new_message`
nomi bilan, `{chatId, message: {...}}` shaklida yuborilsin (ilova
`newMessage` va `message` nomlarini ham qabul qiladi).

---

## 🟡 6. Avatar yuklash

**Nega:** profil rasmini o'zgartirib bo'lmaydi. Spec'da avatar yuklash
endpointi yo'q, `PATCH /users/me` DTO'sida ham `avatar` maydoni yo'q.

**Qilish kerak:** `POST /users/me/avatar` (`multipart/form-data`, maydon
`file`) → yangilangan `user` (yoki `{avatar: "<url>"}`). Hajm cheklovi
(masalan 5 MB) va rasm turi tekshiruvi. Ilova tomoni endpoint chiqqach qo'shiladi.

---

## 🟡 7. Push: FCM Installation ID (FID)

Ilova ikkala yo'l bilan ro'yxatdan o'tadi:
- `POST /notifications/device-token` — eski FCM token (ishlaydi).
- `POST /notifications/installations` — Firebase Installation ID (FID).

`getToken()` Firebase'da eskirgan. Kelajakda ilova faqat FID yuboradi.
**Qilish kerak:** backend FID orqali push yubora olishini tekshirish
(FCM HTTP v1, `installations` ga mos manzil), keyin ilova eski yo'lni o'chiradi.

---

## 🟡 8. Bo'sh bo'limlar

`GET /jobs` va `GET /news` **0 ta** yozuv qaytaradi, `home/stats` da
`jobs: 0`. Ilovada "Ish e'lonlari" va "Yangiliklar" bo'limlari bo'sh turadi.
Kontent qo'shilishi yoki bo'limlar vaqtincha yashirilishi kerak
(Remote Config orqali yashirishni ilova tomonida qilsa bo'ladi).

---

## ⚪ 9. Telegram import sifati

- 225 ta e'londan 5 tasining sarlavhasi shunchaki **"Локация"**, boshqalarida
  emoji va tartibsiz kirill matn (`✅Фаргона шахар Моталка`).
- E'lonlar soxta foydalanuvchiga biriktirilgan:
  `firstName: Telegram, lastName: Import, phone: +998000000000`.
  Ilovada "Qo'ng'iroq qilish" tugmasi shu raqamni ko'rsatadi.

**Qilish kerak:** parserni yaxshilash (sarlavhani matndan to'g'ri ajratish,
emoji'ni tozalash), mavjud yozuvlarni tozalash, haqiqiy kontakt raqamini
saqlash yoki bu e'lonlarda qo'ng'iroq tugmasini o'chirish uchun belgi
(`source: "telegram"`) qaytarish.

---

## ⚪ 10. Server sozlamalari

- `x-powered-by: Express` sarlavhasi server texnologiyasini ochadi →
  `app.disable('x-powered-by')`.
- `access-control-allow-origin: *` → faqat `https://prohome.uz` va
  `https://www.prohome.uz` (mobil ilovaga CORS kerak emas).

---

## Konsol ishlari (kod emas)

| Vazifa | Qayerda |
|---|---|
| APNs Auth Key (.p8) yuklash — busiz iOS'ga push kelmaydi | Firebase → Cloud Messaging → Apple app |
| iOS uchun Google Sign-In yoqish, plist'ni `CLIENT_ID` bilan qayta yuklash | Firebase → Authentication |
| Remote Config: `min_version_ios`, `latest_version_ios`, `update_url_ios`, `apple_login_enabled` | Firebase → Remote Config |
| Firebase API kalitini cheklash yoki almashtirish (git tarixiga tushgan) | Google Cloud → Credentials |

---

## Yaxshi ishlayotganlar (o'zgartirish shart emas)

- Ochiq endpointlar 200 qaytaradi, javob vaqti 0.4–0.7 s.
- Validatsiya to'g'ri: `limit=1000`, `page=-1`, `page=abc`, `masters/abc` → 400;
  mavjud bo'lmagan ID → 404.
- `/companies` himoyalangan, `/companies/public` ochiq.
- Android `assetlinks.json` to'g'ri joylangan.
