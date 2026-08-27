# Ditonton

[![Flutter CI](https://github.com/syihab-net/Ditonton/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/syihab-net/Ditonton/actions/workflows/flutter_ci.yml)

Ditonton adalah aplikasi katalog Movie dan TV Series untuk submission kelas Menjadi Flutter Developer Expert. Aplikasi menerapkan Clean Architecture, dependency injection, BLoC, penyimpanan watchlist lokal, SSL pinning, Firebase Analytics, Firebase Crashlytics, serta pengujian otomatis melalui GitHub Actions.

## Fitur

- Katalog Movie: now playing, popular, top rated, pencarian, detail, rekomendasi, dan watchlist.
- Katalog TV Series: on air, popular, top rated, pencarian, detail, season, episode, rekomendasi, dan watchlist.
- State management menggunakan `flutter_bloc` (`Cubit`) di presentation layer.
- SSL pinning untuk seluruh request ke `api.themoviedb.org`.
- Firebase Analytics untuk event dan navigasi layar.
- Firebase Crashlytics untuk error Flutter serta error platform yang tidak tertangani.
- SQLite untuk penyimpanan watchlist lokal.

## Menjalankan proyek

```bash
flutter pub get
flutter run
```

Konfigurasi Firebase Android untuk package `com.dicoding.ditonton` sudah tersedia. Sertifikat pinning berada di `certificates/tmdb.pem` dan hanya mengizinkan koneksi HTTPS ke API TMDB.

## Verifikasi

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --coverage
flutter build apk --debug
```

GitHub Actions menjalankan seluruh perintah tersebut pada setiap push. Artefak coverage dan APK debug tersedia pada halaman workflow setelah build selesai.

Untuk mengirim satu laporan nonfatal saat verifikasi Crashlytics pada debug build:

```bash
flutter run --dart-define=CRASHLYTICS_TEST=true
```

Flag tersebut tidak aktif pada build normal maupun release.
