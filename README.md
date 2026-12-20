# ATG — AI Test Generator (Flutter)

Bu ilova `../atglaravel` (Laravel) ilovasining mobil klienti.
Ma'lumotlar Laravel serverining `/api/*` yo'llaridan olinadi.
Autentifikatsiya sessiya cookie (`laravel-session`) orqali ishlaydi.

## Nima bor

- Kirish va ro'yxatdan o'tish (email yoki telefon)
Web ilova kabi chap panel (sidebar) va o'sha bo'limlar:

- Dashboard: salomlashish, 4 stat karta, tezkor harakatlar, so'nggi testlar
- AI test yaratish: fan, qiyinchilik, savollar soni, savol turlari, matn
  (AI ishlamasa — demo savollar saqlanadi)
- Mening testlarim
- Sinf: topshiriqlar, sinf reytingi, chat
- Natijalar: fanlar bo'yicha jadval
- Statistika: faollik grafigi, kengaytirilgan tahlil, savol turlari
- Reyting: o'z o'rni, TOP 3 podium, ro'yxat
- Premium: rejalar va rol/reja almashtirish
- Sozlamalar: avatar yuklash/o'chirish, ism, parol, bildirishnomalar,
  til (uz/ru/en), tungi rejim, server manzili, chiqish, hisobni o'chirish
- Test topshirish: `mc`, `tf`, `short`, `match` savol turlari
- Natija va tahlil (javoblar 2 soatdan keyin ochiladi)
- Bildirishnomalar
- Eksport: PDF, DOCX va TXT (fayl yuklamalar papkasiga saqlanadi)
- AI rasmli savollar (Premium rejada)
- Admin va o'qituvchi paneli brauzerda ochiladi (kirish ekranidan)

Qo'shimcha paketlar: `file_picker`, `path_provider`, `url_launcher`.

## Ishga tushirish

1. Laravel serverni ishga tushiring:

   ```bash
   cd ../atglaravel
   php artisan serve --host=0.0.0.0 --port=8001
   ```

2. Ilovani ishga tushiring:

   ```bash
   flutter run
   ```

3. Server manzilini kirish ekranidagi **Server:** tugmasi bilan o'zgartiring:
   - Android emulyatori: `http://10.0.2.2:8001`
   - Telefon: `http://<kompyuter IP>:8001`
   - Desktop: `http://127.0.0.1:8001`

## Tekshirish

```bash
flutter analyze
flutter test
dart run tool/api_smoke.dart   # haqiqiy serverga qarshi API oqimi
```

## Tuzilma

```
lib/
  main.dart
  core/       api_client.dart, app_state.dart, theme.dart
  models/     models.dart
  screens/    auth, home, dashboard, create_test, tests, test_take,
              results, stats, rating, premium, class, chat,
              notifications, profile (sozlamalar)
  widgets/    app_sidebar.dart, common.dart, test_tile.dart
```
# atg_app
