// Data contoh (mock) yang diambil dari prototipe treatment.

class Peserta {
  final String nama, nomor, hubungan, jenis, lahir, fktp, kelas;
  final bool aktif, terdaftar;
  const Peserta(this.nama, this.nomor, this.hubungan, this.jenis, this.lahir, this.fktp, this.kelas,
      {this.aktif = true, this.terdaftar = true});
  String get masked => '${nomor.substring(0, 2)}*********${nomor.substring(nomor.length - 2)}';
}

const keluarga = <Peserta>[
  Peserta('Siti Rahayu', '0001234567890', 'Peserta (Istri)', 'Pekerja Penerima Upah (PPU)', '12 Maret 1970', 'Puskesmas Contoh', 'Kelas 1'),
  Peserta('Agus Santoso', '0001234567893', 'Anak',
      'Peserta Bukan Penerima Upah (PBPU) dan Bukan Pekerja (BP) Pemerintah Daerah', '8 Agustus 2001', 'Puskesmas Contoh', 'Kelas 3',
      aktif: false, terdaftar: false),
  Peserta('Budi Santoso', '0001234567891', 'Suami', 'Pekerja Penerima Upah (PPU)', '3 Juni 1967', 'Puskesmas Contoh', 'Kelas 1'),
  Peserta('Rina Santoso', '0001234567892', 'Anak', 'Pekerja Penerima Upah (PPU)', '20 Januari 2004', 'Klinik Contoh', 'Kelas 1'),
];

const tampilanInfoPeserta = <(String, String)>[
  ('Kepesertaan Terdaftar', 'Peserta yang terdaftar di akun Anda.'),
  ('Nomor Kartu Keluarga', 'Semua anggota dalam satu Kartu Keluarga (KK), termasuk yang tidak aktif.'),
];

// ---- Pendaftaran Pelayanan ----
const poliList = <String>[
  'Poli Umum',
  'Poli Gigi dan Mulut',
  'Poli KIA (Kesehatan Ibu dan Anak)',
  'Poli KB (Keluarga Berencana)',
  'Poli Anak',
  'Poli Gizi',
  'Poli Imunisasi',
  'Poli TB (Tuberkulosis)',
  'Unit Gawat Darurat (UGD)',
  'Laboratorium',
];
const tanggalList = <String>['Hari Ini, 24 November 2026', 'Besok, 25 November 2026'];

class Jadwal {
  final String dokter, jam;
  final bool buka;
  final int diambil, sisa;
  const Jadwal(this.dokter, this.jam, this.buka, this.diambil, this.sisa);
}

const jadwalList = <Jadwal>[
  Jadwal('dr. Anisa Putri', '08.00–10.00', true, 12, 8),
  Jadwal('dr. Bayu Pratama', '10.00–12.00', true, 5, 15),
  Jadwal('dr. Citra Lestari', '08.00–14.00', false, 20, 0),
  Jadwal('dr. Dimas Saputra', '13.00–15.00', true, 3, 17),
  Jadwal('dr. Eka Wulandari', '15.00–17.00', false, 0, 0),
  Jadwal('dr. Fajar Hidayat', '16.00–18.00', true, 1, 19),
];
const keluhanList = <String>[
  'Demam',
  'Demam dan sakit tenggorokan',
  'Batuk dan pilek',
  'Sakit kepala',
  'Sakit perut',
  'Kontrol rutin',
];
const alasanBatal = <String>['Sudah sembuh', 'Tidak bisa datang', 'Salah memilih jadwal', 'Ingin berobat di hari lain'];

// ---- Skrining ----
class Kategori {
  final String nama, awam;
  final List<String> soal;
  const Kategori(this.nama, this.awam, this.soal);
}

const kategoriSkrining = <Kategori>[
  Kategori('Hipertensi, Stroke, dan Penyakit Jantung Iskemik', 'tekanan darah tinggi, stroke, dan penyakit jantung koroner', [
    'Apakah Anda pernah dinyatakan menderita penyakit Hipertensi (tekanan darah tinggi) dan/atau Diabetes Melitus (kencing manis)?',
    'Apakah Anda pernah dinyatakan menderita penyakit Kardiovaskular (Stroke, Jantung, Pembuluh Darah, dan penyakit Ginjal)?',
    'Apakah Anda mempunyai keluarga inti (ayah, ibu, saudara kandung) yang menderita penyakit tidak menular?',
    'Apakah Anda sedang/mempunyai riwayat merokok?',
    'Apakah Anda sedang/pernah mengonsumsi minuman beralkohol?',
    'Apakah Anda terpapar asap rokok dalam waktu 1 bulan terakhir?',
  ]),
  Kategori('Diabetes Melitus', 'kencing manis', [
    'Apakah Anda menderita Hipertensi (tekanan darah tinggi)?',
  ]),
  Kategori('Kanker Payudara', '', [
    'Apakah ada pembengkakan pada kulit payudara?',
    'Apakah warna kulit payudara kemerahan, keriput, borok, atau bengkak?',
    'Apakah ada benjolan pada ketiak atau bengkak pada lengan atas?',
    'Apakah sering merasa nyeri tulang rusuk dan sesak napas?',
    'Apakah sering keluar cairan dari puting susu? (cairan selain air susu apabila menyusui)',
  ]),
  Kategori('Kanker Leher Rahim (Serviks)', '', [
    'Apakah pernah melakukan hubungan/kontak seksual?',
  ]),
  Kategori('Kanker Paru', '', [
    'Apakah Anda mempunyai riwayat keluarga inti (ayah, ibu, atau saudara kandung) menderita Kanker Paru?',
    'Apakah Anda sedang/mempunyai riwayat merokok kurang dari atau sama dengan 10 tahun?',
    'Apakah Anda mengalami batuk kronis (batuk terus-menerus lebih dari 3 minggu)?',
  ]),
  Kategori('Kanker Usus Besar (Kolorektal)', '', [
    'Apakah Anda mempunyai riwayat keluarga inti (ayah, ibu, atau saudara kandung) menderita polip/kanker di usus atau saluran pencernaan?',
  ]),
  Kategori('Thalasemia', 'kelainan darah bawaan', [
    'Apakah keluarga inti (ayah, ibu, saudara kandung) Anda pernah didiagnosis/dinyatakan oleh dokter menderita penyakit Talasemia atau menjalani transfusi darah rutin?',
    'Apakah keluarga inti (ayah, ibu, saudara kandung) Anda pernah didiagnosis/dinyatakan oleh dokter sebagai pembawa sifat Talasemia?',
  ]),
  Kategori('PPOK (Penyakit Paru Obstruktif Kronik)', 'penyakit paru menahun yang membuat sesak napas', [
    'Apakah Anda sedang/mempunyai riwayat merokok?',
    'Apakah Anda memiliki riwayat penyakit infeksi saluran napas bawah berulang?',
    'Apakah Anda terpapar polusi (di dalam ruangan/di luar ruangan) dan polusi di tempat kerja?',
  ]),
  Kategori('Tuberkulosis (TBC)', 'infeksi paru menular', [
    'Apakah Anda pernah memiliki riwayat kontak serumah dengan pasien/penderita Tuberkulosis (TBC)?',
    'Apakah Anda pernah dinyatakan menderita penyakit Diabetes Melitus (kencing manis)?',
    'Apakah Anda penderita HIV (ODHIV)?',
    'Apakah Anda sedang mengalami batuk lebih dari 2 minggu?',
  ]),
  Kategori('Hepatitis B', 'radang hati B', [
    'Apakah Anda saat ini hamil?',
    'Apakah Anda pernah memiliki riwayat pemeriksaan HBsAg dengan hasil reaktif/positif?',
    'Apakah Anda memiliki anggota keluarga inti sedarah (sekandung) yang mengidap Hepatitis B?',
    'Apakah Anda pernah melakukan hubungan seksual berisiko tanpa pengaman (kondom) dengan pasangan yang tidak diketahui mengidap Hepatitis B?',
    'Apakah ada riwayat menerima transfusi darah?',
    'Apakah Anda sedang atau memiliki riwayat menjalani cuci darah/hemodialisa?',
    'Apakah Anda pengguna/riwayat pengguna narkotika, psikotropika, dan bahan adiktif lainnya (NAPZA) suntik?',
    'Apakah Anda mengidap HIV positif?',
  ]),
  Kategori('Hepatitis C', 'radang hati C', [
    'Apakah Anda pernah melakukan hubungan seksual berisiko tanpa pengaman (kondom) dengan pasangan yang tidak diketahui mengidap Hepatitis C?',
    'Apakah ada riwayat menerima transfusi darah?',
    'Apakah Anda pengguna/riwayat pengguna narkotika, psikotropika, dan bahan adiktif lainnya (NAPZA) suntik?',
    'Apakah Anda sedang atau memiliki riwayat cuci darah/hemodialisa?',
    'Apakah Anda mengidap HIV positif?',
    'Apakah ada riwayat mendapatkan pengobatan Hepatitis C dan tidak sembuh?',
  ]),
];

// ---- Menu Lainnya: (label, ikon, aksi, kata kunci) ----
typedef Layanan = (String, String, String?, String);

const layananTop = <Layanan>[
  ('Pendaftaran Pelayanan', 'Antrean', 'pp', 'antrean online daftar'),
  ('Program JKN', 'Program', null, 'info'),
  ('Riwayat Pelayanan', 'Riwayat', null, 'info'),
  ('Info Peserta', 'Peserta', 'ip', 'kartu'),
  ('Telehealth', 'Telehealth', null, 'konsultasi online dokter'),
  ('Tambah Peserta', 'PenambahanPeserta', null, 'penambahan keluarga'),
];

const layananGrup = <(String, List<Layanan>)>[
  ('Kesehatan', [
    ('Skrining Riwayat Kesehatan', 'Skrining', 'sk', 'riwayat'),
    ('Bugar', 'Bugar', null, 'olahraga'),
    ('Ketersediaan Tempat Tidur', 'TempatTidur', null, 'info ketersediaan kamar rawat inap'),
    ('Jadwal Operasi', 'JadwalOperasi', null, 'info tindakan'),
    ('Minum Obat', 'MinumObat', null, 'pengingat'),
  ]),
  ('Iuran & Pembayaran', [
    ('Info Iuran', 'Iuran', null, 'tagihan bayar'),
    ('Cicilan (Rehab)', 'Rehab', null, 'tunggakan'),
    ('Daftar Auto Debit', 'AutoDebit', null, 'pendaftaran bayar'),
    ('Riwayat Pembayaran', 'RiwayatPembayaran', null, 'pembayaran iuran'),
    ('Virtual Account', 'VirtualAccount', null, 'info bayar'),
  ]),
  ('Lainnya', [
    ('Lokasi Faskes', 'Lokasi', null, 'info fasilitas kesehatan puskesmas rumah sakit'),
    ('Ubah Data Peserta', 'PerubahanData', null, 'perubahan'),
    ('Pengaduan Layanan', 'Pengaduan', null, 'jkn keluhan'),
    ('Tren Penyakit Daerah', 'TrenPenyakit', null, ''),
    ('BPJS Keliling', 'BPJSKeliling', null, ''),
    ('E-Commerce', 'ECommerce', null, 'belanja'),
    ('SOS (Darurat)', 'SOS', null, 'darurat'),
  ]),
];

final semuaLayanan = <Layanan>[...layananTop, for (final g in layananGrup) ...g.$2];

const beritaList = <(String, String, String)>[
  ('assets/berita/autodebit.png', 'Autodebit Iuran JKN-KIS: Anti Ribet dan Makin Praktis', 'Iuran'),
  ('assets/berita/rehab.png', 'Program REHAB: Bayar Tunggakan Iuran secara Bertahap', 'Iuran'),
  ('assets/berita/janji-layanan-fktp.png', 'Janji Layanan JKN di Fasilitas Kesehatan Tingkat Pertama', 'Layanan'),
  ('assets/berita/pandawa.png', 'Dirumah Aja dengan PANDAWA', 'Layanan'),
  ('assets/berita/janji-layanan-fkrtl.png', 'Janji Layanan JKN di Rumah Sakit Rujukan', 'Layanan'),
];
