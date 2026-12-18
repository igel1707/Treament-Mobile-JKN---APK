# Mobile JKN Treatment (Flutter)

Aplikasi Flutter untuk prototipe **Treatment** Mobile JKN (dibangun dari basecode Treatment terbaru). Data masih contoh (mock).

Layar: Beranda, Menu Lainnya, Info Peserta, Pendaftaran Pelayanan (formulir + karcis antrean), Skrining Riwayat Kesehatan (11 kategori, IMT, hasil, jawaban).

Prinsip desain mengikuti checklist Huang: area sentuh minimal 88 dp, teks minimal 16 dp, tombol Kembali berlabel teks, dialog menyebut masalah dan langkah berikutnya.

## Pasang di Android
Unduh `mobile-jkn-treatment.apk` dari halaman **Releases**, lalu pasang di HP (izinkan instal dari sumber lain).

## Jalankan dari kode
    flutter pub get
    flutter run -d chrome      # atau -d windows / perangkat Android

## Build APK
    flutter build apk --release
