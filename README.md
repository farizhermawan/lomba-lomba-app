# Lomba-Lomba

Kelola lomba, dari bagan sampai juara.

Lomba-Lomba membantu panitia 17 Agustus di perumahan atau kantor mengatur lomba, menyusun bagan gugur tunggal, dan mencatat hasil.

## AFL 3 — Pengujian hasil final

Ketika panitia menyimpan hasil final, juara langsung tampil di bagan panitia. Jika input keliru, pertandingan harus tetap berlangsung agar panitia bisa memperbaikinya.

[Unit test final](test/final_result_test.dart) menguji [model Bracket](lib/models/bracket.dart) tanpa API atau database. Untuk menguji `record`, tes menyiapkan dua peserta dan memulai final (Arrange), menyimpan hasil (Act), lalu memeriksa pesan validasi, status pertandingan, dan juara (Assert). Pengacakan memakai seed tetap agar susunan peserta bisa diulang.

| Skenario | Hasil yang diharapkan |
|---|---|
| Bagan dengan satu peserta | Konstruktor melempar `ArgumentError`. |
| Finalis pertama menang 1–0 | Kedua skor tersimpan, status menjadi `completed`, dan finalis pertama menjadi juara. |
| Skor −1 di sisi pertama atau kedua | Kedua kasus ditolak. Final tetap aktif dan belum ada juara. |
| ID pemenang 99 saat peserta hanya 1 dan 2 | Model menolak pilihan tersebut. Final tetap aktif dan belum ada juara. |

[Widget test](test/widget_test.dart) memeriksa alur dari sisi panitia. Menekan **Simpan hasil** tanpa memilih pemenang menampilkan “Pilih pemenang.” Setelah panitia memilih Andi dan menyimpan ulang, “Juara · Andi” muncul di bagan panitia.

Jalankan dari direktori aplikasi Flutter.

```sh
flutter pub get
flutter test test/final_result_test.dart
flutter test test/widget_test.dart --plain-name "go from participant entry to champion"
flutter test --coverage
flutter analyze
```

Pada 15 Desember 2026, seluruh 14 tes lulus, termasuk 5 unit test baru di `final_result_test.dart`. Laporan `coverage/lcov.info` mencatat 49 dari 49 baris terukur di `lib/models/bracket.dart` dijalankan oleh keseluruhan tes. Angka ini hanya berlaku untuk file tersebut. Analisis statis tidak menemukan masalah.

## Cakupan AFL 2

- Panitia masuk ke sesi demo untuk menambah, mengedit, atau menghapus acara, lomba, dan peserta. Daftar lomba bisa difilter berdasarkan kategori individu atau tim.
- Panitia bisa mengacak ulang bagan sampai pertandingan pertama dimulai. Peserta yang mendapat *bye* langsung maju ke babak berikutnya. Daftar peserta terkunci begitu pertandingan pertama dimulai.
- Panitia bisa membatalkan status mulai sebelum menyimpan hasil. Skor opsional. Hasil bisa dikoreksi selama pertandingan berikutnya belum pernah dimulai.
- Flutter hanya menampilkan kode TV. Web Laravel menangani input kode, tayangan bagan, skor, juara, dan pergantian lomba.

Data tetap tersedia selama sesi demo. Keluar dari sesi atau menjalankan ulang aplikasi mengembalikan data contoh.

## Arsitektur MVVM

| Lapisan | Implementasi |
|---|---|
| Model | `Event`, `Competition`, dan `Participant` menyimpan data acara, lomba, dan peserta. `Bracket` dan `BracketMatch` menangani susunan babak, status pertandingan, dan perpindahan pemenang. |
| Repository | `EventRepository` menyimpan acara, lomba, peserta, dan bagan di memori. Penghapusan acara juga menghapus lomba serta peserta terkait. |
| ViewModel | `EventViewModel` menggunakan `ChangeNotifier` untuk mengelola filter, memvalidasi input, dan memberi tahu View ketika data berubah. |
| View | Halaman di `lib/pages/` menampilkan daftar, formulir, bagan, dan kode TV. `ChangeNotifierProvider` menyediakan ViewModel ke halaman, dan `Consumer` membangun ulang tampilan saat state berubah. |

Saat panitia menambah lomba, formulir mengirim nama dan kategori ke `EventViewModel`. ViewModel memeriksa nama duplikat di acara itu, menyimpan lomba lewat repository, lalu memanggil `notifyListeners()`. `Consumer` memperbarui daftar dan jumlah lomba di layar.

## Alur demo

1. Pilih **Masuk**, buka **Agustusan Warga**, dan pilih **Balap Karung**. Tambahkan dua peserta.
2. Buka **Bagan pertandingan** dan pilih **Buat bagan**. Panitia dapat memilih **Acak ulang** hingga pertandingan pertama dimulai.
3. Pilih **Mulai pertandingan**, lalu **Catat hasil**. Pilih pemenang, isi skor jika perlu, lalu pilih **Simpan hasil**. Dengan dua peserta, pertandingan ini langsung menentukan juara.
4. Setelah final selesai, buka **Kode TV** dari detail acara. Kode demo lokal belum terhubung ke server. Untuk mencoba tayangan, gunakan kode dari demo Laravel.

## Menjalankan di Android

Siapkan Flutter SDK, Android SDK, dan emulator atau ponsel Android dengan USB debugging aktif. Persyaratan versi Dart tercantum di `pubspec.yaml`.

Jalankan perintah berikut dari folder yang berisi `pubspec.yaml`.

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

Ganti `<device-id>` dengan ID perangkat Android dari `flutter devices`. Untuk menyalakan emulator yang sudah tersedia:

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

## Refleksi AFL 2

Di versi awal Lomba-Lomba, saya menyimpan daftar lomba di halaman detail acara. Begitu saya kembali ke beranda, lomba yang baru ditambahkan ikut hilang. Saya pindahkan daftar itu ke repository yang dipakai sepanjang sesi demo. Sekarang saya bisa menutup halaman detail, membukanya lagi, dan lanjut dari data yang sama.

Kasus yang membantu saya memahami MVVM adalah koreksi hasil semifinal. Kalau panitia salah memilih pemenang, mengganti nama di layar semifinal saja masih menyisakan finalis yang salah. Saya taruh aturan koreksi di model `Bracket`. Di tes dengan empat peserta, saya ubah pemenang semifinal dan periksa siapa yang masuk final. Setelah final dimulai, saya coba ubah hasil semifinal itu sekali lagi. Kali ini model menolak koreksinya. Saya bisa memeriksa kedua kondisi itu tanpa membuka halaman pertandingan. Di aplikasi, ViewModel meneruskan pilihan panitia ke model, lalu memberi tahu halaman bagan saat hasilnya berubah.
