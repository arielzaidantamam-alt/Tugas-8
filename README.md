# Tugas Sesi 8 - Manajemen User dan Admin

Aplikasi Flutter ini menampilkan daftar dan detail User/Admin, serta menyediakan
operasi CRUD User dan penghapusan Admin.

## Struktur Model dan Service

- `lib/models/user_model.dart`: model `User`, konversi `User.fromJson()`, dan
  serialisasi JSON.
- `lib/services/user_service.dart`: operasi GET, POST, PUT, PATCH, dan DELETE
  untuk User.
- `lib/models/admin.dart`: model `Admin` dengan properti `id`, `name`, `email`,
  dan `department`, termasuk `Admin.fromJson()`.
- `lib/services/admin_service.dart`: operasi GET daftar/detail dan DELETE Admin.
- `lib/services/local_json_store.dart`: penyimpanan JSON lokal menggunakan
  SharedPreferences Android.
- `lib/config/nim_config.dart`: konfigurasi tiga digit NIM dan perhitungan ID.
- `lib/main.dart`: tab daftar User/Admin, pencarian detail dengan ID, formulir,
  dan tombol operasi.

## ID NIM

Contoh tugas memakai tiga digit terakhir NIM `009`. Nilai ini disimpan pada
`nimLastThreeDigits` di `lib/config/nim_config.dart`; ganti dengan tiga digit
terakhir NIM sendiri sebelum pengumpulan.

- ID User: angka tengah dipindahkan ke belakang (`009` menjadi `090`), lalu
  `1499 + 090 = 1589`.
- ID Admin: `792 + 009 = 801`.

## Pengambilan dan Pengubahan Data

GET pertama mengambil data dari JSONPlaceholder (`/users`) dan menyimpannya
secara lokal. Jika jaringan tidak tersedia, aplikasi menampilkan data cadangan
dan mencatat informasi kegagalan di log. Operasi berikutnya membaca dan
mengubah penyimpanan lokal agar perubahan tetap tersedia setelah aplikasi
dibuka kembali. Department Admin diisi dari nama company pada data sumber.

- POST menambahkan User menggunakan ID hasil perhitungan NIM.
- PUT memperbarui nama dan email User.
- PATCH menambahkan ` - Flutter Developer` pada nama User.
- DELETE menghapus User berdasarkan ID.
- DELETE Admin menghapus Admin berdasarkan ID.

## Tampilan dan Pengujian

Tab **User** dan **Admin** menampilkan daftar, pencarian detail berdasarkan ID,
dan halaman detail. Detail User menyediakan PUT/PATCH/DELETE; detail Admin
menyediakan DELETE. Pengujian widget dan service mencakup perhitungan ID,
konversi model JSON, CRUD User, penghapusan Admin, dan navigasi daftar.

Jalankan pengujian dengan `flutter test` dan pemeriksaan statis dengan
`flutter analyze`.
