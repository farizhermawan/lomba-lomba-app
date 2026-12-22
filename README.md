# Lomba-Lomba

Kelola lomba, dari bagan sampai juara.

Lomba-Lomba membantu panitia 17 Agustus di perumahan atau kantor mengatur lomba, menyusun bagan gugur tunggal, dan mencatat hasil.

## AFL 3 (Flutter Unit & Widget Testing)

Pada AFL 3 ini saya memilih fitur pencatatan hasil pertandingan. Misalnya, kalau peserta Balap Karung hanya dua orang, pertandingan pertama langsung jadi final.

Di [unit test](test/final_result_test.dart), saya menguji method `record()` pada [class Bracket](lib/models/bracket.dart). Salah satu skenarionya seperti ini.

1. **Arrange**. Saya siapkan dua peserta dan mulai pertandingan. Saya pakai `Random(7)` supaya urutan peserta tetap sama setiap kali saya menjalankan test.
2. **Act**. Saya pilih peserta pertama sebagai pemenang dengan skor 1–0.
3. **Assert**. Saya cek apakah kedua skor tersimpan, status pertandingan berubah menjadi `completed`, dan peserta pertama tercatat sebagai juara.

Saya juga coba memasukkan skor negatif untuk masing-masing peserta secara bergantian. Di skenario lain, saya pilih ID 99 sebagai pemenang, padahal yang bertanding hanya peserta dengan ID 1 dan 2. Untuk ketiga kasus ini, hasilnya harus ditolak, pertandingan masih berlangsung, dan belum ada juara.

Satu test lagi saya pakai untuk memastikan `Bracket` menolak pembuatan bagan kalau pesertanya baru satu orang.

Di [widget test](test/widget_test.dart), saya coba tekan **Simpan hasil** sebelum memilih pemenang. Muncul pesan “Pilih pemenang.” Setelah saya pilih Andi dan simpan lagi, di bagan muncul “Juara · Andi”.

### Cara menjalankan test

Untuk mencoba lima unit test terkait final dan satu widget test, jalankan perintah berikut dari folder yang berisi `pubspec.yaml`.

```sh
flutter pub get
flutter test test/final_result_test.dart
flutter test test/widget_test.dart --plain-name "Andi menjadi juara setelah panitia memperbaiki input"
```

Untuk menjalankan semua test dan melihat coverage, gunakan `flutter test --coverage`. Hasilnya bisa dilihat di `coverage/lcov.info`.

## Fitur AFL 2

Panitia bisa menambah, mengedit, dan menghapus acara, lomba, serta peserta. Kalau dalam satu acara ada lomba individu dan tim, panitia bisa memfilter daftar lomba berdasarkan kategori.

Selama pertandingan pertama belum dimulai, panitia masih bisa mengacak ulang bagan. Peserta yang mendapat *bye* langsung lolos ke babak berikutnya. Begitu pertandingan pertama dimulai, daftar peserta terkunci.

Kalau telanjur menekan **Mulai pertandingan**, panitia masih bisa membatalkannya sebelum menyimpan hasil. Saat mencatat hasil, panitia cukup memilih pemenang. Skor boleh dikosongkan.

## Penerapan MVVM

Saat panitia masuk, aplikasi mengambil data acara dari Laravel. Saya pakai satu `EventRepository` supaya daftar lomba tetap sama saat saya pindah halaman. Kalau saya keluar lalu masuk lagi dengan akun yang sama, acara yang sudah saya buat tetap ada.

Misalnya saya menambahkan lomba Balap Karung. Form di `lib/pages/` mengirim nama dan kategori lomba ke `EventViewModel`. Kalau di acara tersebut belum ada lomba dengan nama yang sama, ViewModel menyimpannya lewat repository, lalu memanggil `notifyListeners()`. Dengan begitu, daftar dan jumlah lomba di layar ikut berubah.

Untuk aturan pertandingan, saya taruh logikanya di model `Bracket`. Salah satu contohnya saat panitia salah memilih pemenang semifinal. Kalau saya hanya mengganti nama pemenang di halaman semifinal, peserta yang masuk ke final masih salah.

Di [test dengan empat peserta](test/bracket_test.dart), saya ubah pemenang semifinal dan cek siapa yang masuk final. Setelah final dimulai, saya coba koreksi lagi hasil semifinal tadi. Kali ini koreksinya harus ditolak.

Kalau saya cek manual, saya harus input empat peserta, buat bagan, lalu jalankan kedua semifinal dulu. Dengan `flutter test test/bracket_test.dart`, saya bisa mengulang skenario tadi tanpa perlu input ulang peserta.

## Flutter dan Laravel

[Backend Laravel dan Mode TV](https://github.com/farizhermawan/lomba-lomba-backend) ada di repo privat. Aplikasi Android memakai `https://lomba.farizhermawan.web.id`. Jika alamat server berubah, gunakan `flutter run --dart-define=LOMBA_ORIGIN=https://domain-anda` dan sesuaikan callback Google di backend. Client secret dan token utama Laravel tetap di server.

Setelah login, Flutter mengambil daftar acara panitia lewat `GET /api/events`. Saat panitia mengubah skor, aplikasi menunggu hasil dari Laravel sebelum memperbarui bagan. Untuk mengambil perubahan dari HP lain, tarik daftar acara ke bawah di beranda.

## Alur demo

1. Masuk dengan Google untuk memakai acara sendiri. Untuk mencoba data contoh, jalankan `python3 tests/demo.py`, lalu `php artisan demo:ticket` di folder backend lokal. Di aplikasi Android debug, pilih **Gunakan kode akses** dan tempel seluruh kode dalam waktu dua menit. Kode hanya berlaku sekali.
2. Buka **Pekan Olahraga** dan ketuk ikon TV. Masukkan kode acak enam digit di `/tv` dalam dua menit. Cocokkan empat angka yang muncul di kedua layar, lalu tekan **Izinkan** di HP. Jika angka berbeda, tekan **Tolak**.
3. Buka **Tarik Tambang** di HP dan catat hasil final. Web TV mengambil data setiap 5 detik dan mengganti tampilan setiap 15 detik. Pilih **Tambah TV** untuk menghubungkan layar berikutnya. Setujui setiap TV secara terpisah. Untuk menghentikan satu tayangan, cocokkan label di bawah layar dengan daftar di HP lalu ketuk **Putuskan**. Sesi TV berakhir otomatis setelah enam jam.
4. Untuk mencoba undian dari awal, buat lomba baru. Akun Google baru memiliki daftar acara sendiri yang awalnya kosong.

## Tes integrasi

Dengan server lokal aktif di port 8000 dan kedua repo dalam folder yang sama, jalankan `flutter test tool/live_api_test.dart`. Tes membuat acara sementara, mencatat skor, memeriksa nama juara di halaman TV, lalu menghapus acara.

Untuk tes login Android, gunakan emulator dalam keadaan logout. Jalankan `python3 tool/android_login_test.py emulator-5554`. Tes ini memakai acara Pekan Olahraga tanpa kode tetap di server pengembangan yang terhubung ke domain aplikasi.

## Menjalankan di Android

Siapkan Flutter SDK, Android SDK, dan emulator atau ponsel Android dengan USB debugging aktif. Persyaratan versi Dart tercantum di `pubspec.yaml`.

Jalankan perintah berikut dari folder yang berisi `pubspec.yaml`.

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

Ganti `<device-id>` dengan ID perangkat Android dari `flutter devices`. Untuk menyalakan emulator yang sudah tersedia, jalankan perintah berikut.

```sh
flutter emulators
flutter emulators --launch <emulator-id>
```

## Pengujian dan build

```sh
flutter analyze
flutter test
flutter build apk --debug
```

Tes bagan mencakup 2–33 peserta, *bye*, perpindahan pemenang, dan koreksi hasil. Tes widget mengikuti alur dari memasukkan peserta sampai juara tampil di bagan panitia, lalu memastikan dialog kode TV tidak menampilkan pertandingan.

Perintah build menghasilkan `build/app/outputs/flutter-apk/app-debug.apk`.
