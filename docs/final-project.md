# Lomba-Lomba | Draf laporan final

## Masalah dan tujuan

Saat mengadakan lomba 17 Agustus, panitia perlu mencatat peserta, mengatur siapa melawan siapa, dan memberi tahu warga hasil pertandingan. Kalau pemenang semifinal dikoreksi, nama peserta di final juga harus ikut berubah. Saya ingin panitia cukup mencatat hasil sekali di HP dan warga bisa mengikuti bagan di TV.

## MVP sebelum uji pengguna

Panitia masuk dengan Google di Android. Dari beranda, panitia membuat acara, menambahkan lomba individu atau tim, lalu memasukkan peserta. Aplikasi mengacak bagan gugur tunggal. Peserta yang tidak mendapat lawan otomatis lolos. Setelah pertandingan dimulai, daftar peserta terkunci.

Panitia bisa memilih pemenang tanpa mengisi skor. Koreksi semifinal mengubah peserta final selama final belum dimulai. Kalau final sudah berjalan, aplikasi menolak koreksi tersebut.

Setiap TV perlu persetujuan terpisah. Panitia membuka kode dari detail acara dan memasukkannya di [Mode TV](https://lomba.farizhermawan.web.id/tv). Kode berlaku dua menit. Panitia mencocokkan empat angka sebelum memberi izin. Satu layar bisa diputus tanpa menghentikan layar lain.

## Pilihan desain dan implementasi

```text
Halaman Flutter → EventViewModel → API Laravel ↔ PostgreSQL
                        ↓                            ↑
                 EventRepository              Laravel Blade ← TV
```

Saya memakai MVVM agar aturan pertandingan bisa diuji tanpa membuka halaman Flutter. Setelah perubahan disimpan, Flutter memperbarui data lokal dari respons server. TV membaca data lewat Laravel setiap lima detik. Popup di HP dipakai untuk mengatur izin layar.

Salah satu kendala saat pengembangan adalah timer kode TV yang langsung turun dari 2:00 ke 0:00. Sekarang PostgreSQL menghitung sisa waktu, lalu aplikasi menghitung mundur setiap detik. Respons lama yang datang setelah waktu habis tidak boleh membuka kembali tombol izin.

## Uji pengguna

Gunakan [lembar observasi](observasi.csv) untuk tiga calon panitia. Catat tanggal, perangkat dan versi APK. Gunakan akun uji dan nama peserta fiktif. Minta izin sebelum merekam. Simpan bukti tanpa email, kode aktif atau identitas pribadi.

Bacakan kolom Action saja. Mulai dengan acara kosong untuk tiap pengguna. Siapkan dua browser dengan sesi terpisah. Biarkan pengguna mencoba sendiri, lalu catat waktu, salah tekan, bantuan, dan hasil akhirnya. Setelah selesai, tanyakan bagian yang paling membingungkan dan minta nilai kemudahan 1–5 beserta alasannya. Ulangi tugas menghubungkan TV setelah jeda untuk melihat apakah langkahnya masih diingat.

Status yang bisa dipakai adalah mandiri, dengan bantuan, gagal, atau belum diuji. Prioritas awal P1 berarti alur terhenti, P2 fungsi terganggu, P3 masalah validasi, dan P4 tampilan. Sesuaikan setelah observasi.

## Temuan dan MVP akhir

Belum ada hasil observasi yang dicatat di lembar ini. Untuk tiap temuan, isi tabel berikut setelah sesi dan uji ulang perubahan dengan tugas yang sama.

| Tugas dan pengguna | Hambatan dan dampak | Bukti awal | Perubahan dan alasan | Bukti dan hasil uji ulang |
|---|---|---|---|---|
| | | | | |

## Demo akhir

Rekam alur dari beranda kosong sampai juara tampil di TV. Tunjukkan koreksi semifinal sebelum final, lalu putuskan satu dari dua TV. Sertakan cuplikan sebelum dan sesudah perbaikan berdasarkan temuan pengguna. Saat merekam login, sembunyikan email dan kredensial.

[Repository Flutter](https://github.com/farizhermawan/lomba-lomba-app). [Repository Laravel dan Mode TV](https://github.com/farizhermawan/lomba-lomba-backend) bersifat privat. Video demo belum direkam.
