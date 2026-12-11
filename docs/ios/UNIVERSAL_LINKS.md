# iOS Universal Links (prohome.uz → ilova)

Ilova `applinks:prohome.uz` va `applinks:www.prohome.uz` ni kutadi
(`ios/Runner/Runner.entitlements`). Hozir serverda fayl **yo'q** — so'rovga
sayt HTML sahifasini qaytaradi, shuning uchun havolalar Safari'da ochiladi.

## Veb-jamoa uchun

1. `apple-app-site-association` faylidagi `TEAMID` ni Apple Developer
   Team ID bilan almashtiring (developer.apple.com → Membership, 10 belgi).
2. Faylni **kengaytmasiz** shu manzillarda bering:
   - `https://prohome.uz/.well-known/apple-app-site-association`
   - `https://www.prohome.uz/.well-known/apple-app-site-association`
3. Talablar: HTTPS, redirect'siz, `Content-Type: application/json`.
   SPA fallback (index.html) bu yo'lni yutib yubormasligi kerak.

nginx misol:

```nginx
location = /.well-known/apple-app-site-association {
    default_type application/json;
    alias /var/www/prohome/apple-app-site-association;
}
```

Tekshirish: `curl -i https://prohome.uz/.well-known/apple-app-site-association`
JSON qaytarishi kerak. Apple CDN keshi tufayli ilovada ishlashi bir necha
soat olishi mumkin.
