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
flutter test test/widget_test.dart --plain-name "go from participant entry to champion"
```

Untuk menjalankan semua test dan melihat coverage, gunakan `flutter test --coverage`. Pada 15 Desember 2026, semua 14 test lulus. Khusus untuk `lib/models/bracket.dart`, hasilnya 49 dari 49 baris (100%) di `coverage/lcov.info`. `flutter analyze` juga tidak menemukan masalah.

## Fitur AFL 2

Panitia bisa menambah, mengedit, dan menghapus acara, lomba, serta peserta. Kalau dalam satu acara ada lomba individu dan tim, panitia bisa memfilter daftar lomba berdasarkan kategori.

Selama pertandingan pertama belum dimulai, panitia masih bisa mengacak ulang bagan. Peserta yang mendapat *bye* langsung lolos ke babak berikutnya. Begitu pertandingan pertama dimulai, daftar peserta terkunci.

Kalau telanjur menekan **Mulai pertandingan**, panitia masih bisa membatalkannya sebelum menyimpan hasil. Saat mencatat hasil, panitia cukup memilih pemenang. Skor boleh dikosongkan.

## Penerapan MVVM

Di versi awal Lomba-Lomba, saya menyimpan daftar lomba di halaman detail acara. Begitu saya kembali ke beranda, lomba yang baru ditambahkan ikut hilang. Saya pindahkan daftar itu ke `EventRepository` yang dipakai sepanjang sesi demo. Sekarang saya bisa menutup halaman detail, membukanya lagi, dan lanjut dari data yang sama. Kalau saya logout atau menjalankan ulang aplikasi, datanya kembali ke data contoh.

Misalnya saya menambahkan lomba Balap Karung. Form di `lib/pages/` mengirim nama dan kategori lomba ke `EventViewModel`. Kalau di acara tersebut belum ada lomba dengan nama yang sama, ViewModel menyimpannya lewat repository, lalu memanggil `notifyListeners()`. Dengan begitu, daftar dan jumlah lomba di layar ikut berubah.

Untuk aturan pertandingan, saya taruh logikanya di model `Bracket`. Salah satu contohnya saat panitia salah memilih pemenang semifinal. Kalau saya hanya mengganti nama pemenang di halaman semifinal, peserta yang masuk ke final masih salah.

Di [test dengan empat peserta](test/bracket_test.dart), saya ubah pemenang semifinal dan cek siapa yang masuk final. Setelah final dimulai, saya coba koreksi lagi hasil semifinal tadi. Kali ini koreksinya harus ditolak.

Kalau saya cek manual, saya harus input empat peserta, buat bagan, lalu jalankan kedua semifinal dulu. Dengan `flutter test test/bracket_test.dart`, saya bisa mengulang skenario tadi tanpa perlu input ulang peserta.

## Alur demo

1. Pilih **Masuk**, buka **Agustusan Warga**, dan pilih **Balap Karung**. Tambahkan dua peserta.
2. Buka **Bagan pertandingan** dan pilih **Buat bagan**. Panitia dapat memilih **Acak ulang** hingga pertandingan pertama dimulai.
3. Pilih **Mulai pertandingan**, lalu **Catat hasil**. Pilih pemenang, isi skor jika perlu, lalu pilih **Simpan hasil**. Dengan dua peserta, pertandingan ini langsung menentukan juara.
4. Setelah final selesai, buka **Kode TV** dari detail acara. Di HP, panitia hanya melihat kode. Bagan dan skor untuk penonton ditayangkan lewat web Laravel. Kode demo di aplikasi ini belum terhubung ke server.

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

Tes bagan mencakup 2–33 peserta, *bye*, perpindahan pemenang, dan koreksi hasil. Tes widget mengikuti alur dari memasukkan peserta sampai juara tampil di bagan panitia, lalu memastikan halaman kode TV tidak menampilkan pertandingan.

Perintah build menghasilkan `build/app/outputs/flutter-apk/app-debug.apk`.
