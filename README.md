# Lomba-Lomba

Kelola lomba, dari bagan sampai juara.

Lomba-Lomba membantu panitia 17 Agustus di perumahan atau kantor mengatur lomba, menyusun bagan gugur tunggal, dan mencatat hasil.

## Cakupan AFL 2

- Panitia masuk ke sesi demo untuk menambah, mengedit, atau menghapus acara, lomba, dan peserta. Daftar lomba bisa difilter berdasarkan kategori individu atau tim.
- Panitia bisa mengacak ulang bagan sampai pertandingan pertama dimulai. Peserta yang mendapat *bye* langsung maju ke babak berikutnya. Daftar peserta terkunci begitu pertandingan pertama dimulai.
- Panitia bisa membatalkan status mulai sebelum menyimpan hasil. Skor opsional. Hasil bisa dikoreksi selama pertandingan berikutnya belum pernah dimulai.
- Mode TV menampilkan bagan, skor, dan juara dalam sesi yang sama. Jika ada lebih dari satu lomba, tampilan berganti setiap 15 detik.

Data tetap tersedia selama sesi demo. Keluar dari sesi atau menjalankan ulang aplikasi mengembalikan data contoh.

## Arsitektur MVVM

| Lapisan | Implementasi |
|---|---|
| Model | `Event`, `Competition`, dan `Participant` menyimpan data acara, lomba, dan peserta. `Bracket` dan `BracketMatch` menangani susunan babak, status pertandingan, dan perpindahan pemenang. |
| Repository | `EventRepository` menyimpan acara, lomba, peserta, dan bagan di memori. Penghapusan acara juga menghapus lomba serta peserta terkait. |
| ViewModel | `EventViewModel` menggunakan `ChangeNotifier` untuk mengelola filter, memvalidasi input, dan memberi tahu View ketika data berubah. |
| View | Halaman di `lib/pages/` menampilkan daftar, formulir, bagan, dan Mode TV. `ChangeNotifierProvider` menyediakan ViewModel ke halaman, dan `Consumer` membangun ulang tampilan saat state berubah. |

Saat panitia menambah lomba, formulir mengirim nama dan kategori ke `EventViewModel`. ViewModel memeriksa nama duplikat di acara itu, menyimpan lomba lewat repository, lalu memanggil `notifyListeners()`. `Consumer` memperbarui daftar dan jumlah lomba di layar.

## Alur demo

1. Pilih **Masuk**, buka **Agustusan Warga**, dan pilih **Balap Karung**. Tambahkan dua peserta.
2. Buka **Bagan pertandingan** dan pilih **Buat bagan**. Panitia dapat memilih **Acak ulang** hingga pertandingan pertama dimulai.
3. Pilih **Mulai pertandingan**, lalu **Catat hasil**. Pilih pemenang, isi skor jika perlu, lalu pilih **Simpan hasil**. Dengan dua peserta, pertandingan ini langsung menentukan juara.
4. Setelah final selesai, buka **Mode TV** dari detail acara dan masukkan kode yang tertera, lalu pilih **Buka tampilan TV**.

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

Tes bagan mencakup 2–33 peserta, *bye*, perpindahan pemenang, dan koreksi hasil. Tes widget mengikuti alur dari memasukkan peserta sampai juara tampil di Mode TV, termasuk pergantian lomba setelah 15 detik.

Perintah build menghasilkan `build/app/outputs/flutter-apk/app-debug.apk`.

## Refleksi AFL 2

Di versi awal Lomba-Lomba, saya menyimpan daftar lomba di halaman detail acara. Begitu saya kembali ke beranda, lomba yang baru ditambahkan ikut hilang. Saya pindahkan daftar itu ke repository yang dipakai sepanjang sesi demo. Sekarang saya bisa menutup halaman detail, membukanya lagi, dan lanjut dari data yang sama.

Kasus yang membantu saya memahami MVVM adalah koreksi hasil semifinal. Kalau panitia salah memilih pemenang, mengganti nama di layar semifinal saja masih menyisakan finalis yang salah. Saya taruh aturan koreksi di model `Bracket`. Di tes dengan empat peserta, saya ubah pemenang semifinal dan periksa siapa yang masuk final. Setelah final dimulai, saya coba ubah hasil semifinal itu sekali lagi. Kali ini model menolak koreksinya. Saya bisa memeriksa kedua kondisi itu tanpa membuka halaman pertandingan. Di aplikasi, ViewModel meneruskan pilihan panitia ke model, lalu memberi tahu halaman bagan saat hasilnya berubah.
