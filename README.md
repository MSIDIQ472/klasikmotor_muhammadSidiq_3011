# KlasikMotor 3011

Aplikasi Android untuk menjelajah katalog motor klasik (era 1920-an sampai
1970-an). Data motor diambil langsung dari Wikipedia, lalu pengguna bisa
membaca ringkasan artikelnya dan menyimpan motor favorit.

Tugas akhir mata kuliah Aplikasi Mobile, Universitas Andalas.

## Fitur

- **Login dan daftar akun** dengan Firebase Authentication (email + password).
- **Katalog motor klasik** dari Wikipedia, dengan filter wilayah:
  Semua, Inggris, Amerika, Eropa, dan Asia.
- **Pencarian** merek atau model (misalnya `triumph`, `bsa`, `honda`),
  dibatasi ke motor yang diluncurkan tahun 1920-an–1970-an.
- **Halaman detail** berisi foto, ringkasan artikel, dan tautan ke artikel
  lengkap di Wikipedia.
- **Favorit** tersimpan di perangkat (SQLite), terpisah untuk setiap akun.
- **Tema terang/gelap** yang tersimpan (shared_preferences).

## Teknologi

| Kebutuhan | Package |
|---|---|
| State management | `provider` |
| REST API | `http` (Wikipedia REST API) |
| Autentikasi | `firebase_core`, `firebase_auth` |
| Database lokal | `sqflite`, `path` |
| Preferensi | `shared_preferences` |
| Buka tautan | `url_launcher` |

## Sumber data

Aplikasi memakai dua endpoint Wikipedia:

- Pencarian: `GET https://en.wikipedia.org/w/rest.php/v1/search/page`
- Ringkasan artikel: `GET https://en.wikipedia.org/api/rest_v1/page/summary/{judul}`

Supaya hasilnya benar-benar motor klasik, pencarian tidak memakai teks bebas,
melainkan kategori Wikipedia (`incategory:`). Contohnya, chip **Inggris**
mencari artikel yang masuk kategori merek Inggris (BSA, Triumph, Norton, dan
lain-lain) *dan* kategori "Motorcycles introduced in the 1950s" (atau dekade
klasik lainnya). Artikel tanpa foto tidak ditampilkan.

Teks ringkasan berasal dari Wikipedia dengan lisensi CC BY-SA 4.0.

## Struktur folder

```
lib/
  models/      data Motorcycle, MotorcycleDetail, UserModel
  services/    akses Wikipedia, Firebase Auth, SQLite, shared_preferences
  providers/   state katalog, favorit, dan tema
  pages/       halaman (splash, login, daftar, katalog, detail, favorit, profil)
  widgets/     komponen yang dipakai ulang (kartu motor, gambar, dll.)
  theme/       warna, ukuran, dan gaya teks
test/          unit test dan widget test
```

## Menjalankan proyek

Prasyarat: Flutter SDK, Android SDK, dan HP Android (USB debugging aktif)
atau emulator.

```bash
flutter pub get
flutter run
```

File konfigurasi Firebase (`lib/firebase_options.dart` dan
`android/app/google-services.json`) dibuat dengan `flutterfire configure`.
Jika memakai project Firebase sendiri, jalankan ulang perintah itu lalu
aktifkan **Authentication → Sign-in method → Email/Password** di Firebase
Console.

## Pengujian

```bash
flutter analyze
flutter test
```

Test memakai `MockClient` dari package `http`, jadi tidak membutuhkan
internet maupun Firebase.
