import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class _Orang {
  final String nama, nomor, nik, lahir, jk;
  final bool aktif;
  const _Orang(this.nama, this.nomor, this.nik, this.lahir, this.jk, {this.aktif = true});
  String get masked => '${nomor.substring(0, 2)}*********${nomor.substring(nomor.length - 2)}';
}

const _orang = [
  _Orang('Siti Rahayu', '0001234567890', '3573••••••••0001', '12 Maret 1970', 'Perempuan'),
  _Orang('Budi Santoso', '0001234567891', '3573••••••••0002', '3 Juni 1967', 'Laki-laki'),
  _Orang('Rina Santoso', '0001234567892', '3573••••••••0003', '20 Januari 2004', 'Perempuan'),
  _Orang('Agus Santoso', '0001234567893', '3573••••••••0004', '8 Agustus 2001', 'Laki-laki', aktif: false),
];

double? imtDari(double? bb, double? tb) => bb != null && tb != null ? bb / ((tb / 100) * (tb / 100)) : null;
bool imtNormal(double imt) {
  final r = (imt * 10).round() / 10;
  return r >= 18.5 && r <= 24.9;
}


String _fmt(String n) => n.length == 13 ? '${n.substring(0, 4)} ${n.substring(4, 8)} ${n.substring(8)}' : n;
String _ini(String nama) => nama.split(' ').where((e) => e.isNotEmpty).take(2).map((e) => e[0]).join().toUpperCase();

class _Avatar extends StatelessWidget {
  final String nama;
  final double size;
  const _Avatar(this.nama, {this.size = 48});
  @override
  Widget build(BuildContext context) => Container(
        width: size, height: size, alignment: Alignment.center,
        decoration: const BoxDecoration(color: C.blue, shape: BoxShape.circle),
        child: Text(_ini(nama), style: T.label.copyWith(color: Colors.white)),
      );
}

class _Catatan extends StatelessWidget {
  final String teks;
  const _Catatan(this.teks);
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.info_outline, size: 22, color: C.n700),
        const SizedBox(width: 8),
        Expanded(child: Text(teks, style: T.bodyMuted)),
      ]);
}

class _Stat extends StatelessWidget {
  final IconData ic;
  final String a, b;
  const _Stat(this.ic, this.a, this.b);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(color: C.blue50, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Icon(ic, color: C.blue, size: 24),
          Text(a, style: T.label.copyWith(color: C.n900)),
          Text(b, style: T.bodyMuted.copyWith(fontSize: 14)),
        ]),
      );
}

/// Hasil bersama antar layar skrining.
class _Sesi {
  _Orang? orang;
  double? bb, tb;
  final Map<String, String> jawab = {};
  List<String> get risiko => [
        for (var k = 0; k < kategoriSkrining.length; k++)
          if (List.generate(kategoriSkrining[k].soal.length, (i) => jawab['$k-$i']).any((a) => a == 'Ya')) kategoriSkrining[k].nama,
      ];
  bool lengkap(int k) => List.generate(kategoriSkrining[k].soal.length, (i) => jawab['$k-$i']).every((a) => a != null);
}

class SkriningPage extends StatefulWidget {
  final List<String> jejakAwal;
  const SkriningPage({super.key, this.jejakAwal = const ['Beranda']});
  @override
  State<SkriningPage> createState() => _SkriningPageState();
}

class _SkriningPageState extends State<SkriningPage> {
  final sesi = _Sesi();
  bool _coba = false;

  Future<void> _pilihPeserta() async {
    final tampil = _orang.where((o) => o.nama != 'Agus Santoso').toList();
    final i = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Text('Pilih Peserta', style: T.h2)),
          for (var k = 0; k < tampil.length; k++)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: sesi.orang == tampil[k] ? C.blue : const Color(0xFF5E92BD), width: sesi.orang == tampil[k] ? 3 : 2)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.pop(ctx, k),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: kTap),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        _Avatar(tampil[k].nama, size: 52),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                              Text(tampil[k].nama.toUpperCase(), style: T.label.copyWith(color: C.n900, fontSize: 15)),
                              const StatusBadge('Aktif'),
                            ]),
                            Text(_fmt(tampil[k].nomor), style: T.bodyMuted.copyWith(color: C.n900)),
                            Text(const {'Siti Rahayu': 'Peserta (Anda)', 'Budi Santoso': 'Suami', 'Rina Santoso': 'Anak'}[tampil[k].nama] ?? '', style: T.bodyMuted),
                          ]),
                        ),
                        Icon(sesi.orang == tampil[k] ? Icons.check_circle : Icons.radio_button_unchecked, color: sesi.orang == tampil[k] ? C.blue : C.n400, size: 32),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(width: double.infinity, child: BigButton('Tutup', gaya: Gaya.grey, onTap: () => Navigator.pop(ctx))),
          ),
        ]),
      ),
    );
    if (i != null) setState(() => sesi.orang = tampil[i]);
  }

  Future<void> _mulai() async {
    final o = sesi.orang;
    if (o == null) {
      setState(() => _coba = true);
      await tampilDialog(
        context,
        judul: 'Peserta Belum Dipilih',
        pesan: 'Pilih peserta yang akan mengikuti skrining sebelum memulai.',
        aksi: [const AksiDialog('Mengerti')],
      );
      return;
    }
    await jalankanDenganMuat(context, 'Memeriksa kepesertaan', () => Future.delayed(const Duration(milliseconds: 1300)));
    if (!mounted) return;
    if (!o.aktif) {
      await tampilDialog(
        context,
        judul: 'Bukan Peserta JKN',
        pesan: 'Nomor kartu yang dipilih tidak terdaftar sebagai peserta JKN aktif, sehingga skrining belum dapat dilakukan.',
        bahaya: true,
        aksi: [const AksiDialog('Pilih Peserta Lain')],
      );
      return;
    }
    bool setuju = false;
    await tampilDialog(
      context,
      judul: 'Persetujuan Skrining',
      pesan: 'Dengan menekan Setuju, Anda menyatakan:',
      isi: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: C.n100, borderRadius: BorderRadius.circular(16)),
          child: Column(children: [
            for (final t in const [
              'Bersedia mengikuti skrining atas keinginan sendiri.',
              'Data diri dan riwayat kesehatan Anda boleh dipakai dokter, fasilitas kesehatan, dan BPJS Kesehatan untuk memeriksa kesehatan Anda.',
              'Data yang Anda isi adalah data yang benar.',
              'Skrining hanya dapat dilakukan satu kali setiap tahun.',
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.check_circle, color: C.blue, size: 26),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t, style: T.bodyMuted.copyWith(color: C.n900))),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 10),
        Text('Jika memilih Tidak, skrining tidak dilanjutkan.', style: T.bodyMuted),
      ]),
      aksi: [
        AksiDialog('Setuju', onTap: () => setuju = true),
        const AksiDialog('Tidak', gaya: Gaya.grey),
      ],
    );
    if (!setuju || !mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => _DataDiriPage(sesi: sesi, jejakAwal: widget.jejakAwal)));
  }

  @override
  Widget build(BuildContext context) {
    final o = sesi.orang;
    return ScreenFrame(
      title: 'Skrining Riwayat Kesehatan',
      jejak: [...widget.jejakAwal, 'Skrining'],
      onBack: () => Navigator.pop(context),
      footer: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (o == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              const Icon(Icons.info_outline, size: 22, color: C.n700),
              const SizedBox(width: 8),
              Expanded(child: Text('Belum dipilih: peserta', style: T.bodyMuted)),
            ]),
          ),
        BigButton('Mulai Skrining', gaya: o == null ? Gaya.grey : Gaya.primary, onTap: _mulai),
      ]),
      children: [
        Kartu(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 52, height: 52, alignment: Alignment.center,
                decoration: const BoxDecoration(color: C.blue50, shape: BoxShape.circle),
                child: const Ikon('Skrining', size: 36),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Apa itu skrining?', style: T.h2),
                  Text('Cek awal risiko penyakit', style: T.bodyMuted),
                ]),
              ),
            ]),
            const SizedBox(height: 10),
            Text.rich(TextSpan(style: T.bodyMuted.copyWith(color: C.n900), children: [
              const TextSpan(text: 'Cukup jawab '),
              TextSpan(text: 'Ya', style: T.label.copyWith(color: C.n900)),
              const TextSpan(text: ' atau '),
              TextSpan(text: 'Tidak', style: T.label.copyWith(color: C.n900)),
              const TextSpan(text: ' pada setiap pertanyaan.'),
            ])),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _Stat(Icons.format_list_bulleted, '40', 'pertanyaan')),
              const SizedBox(width: 8),
              Expanded(child: _Stat(Icons.schedule, '±10', 'menit')),
              const SizedBox(width: 8),
              Expanded(child: _Stat(Icons.calendar_today_outlined, '1 kali', 'setahun')),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        Text('Siapa yang akan mengikuti skrining?', style: T.label.copyWith(color: C.n900)),
        const SizedBox(height: 8),
        Semantics(
          button: true, excludeSemantics: true,
          label: o == null ? 'Pilih peserta' : '${o.nama} ${_fmt(o.nomor)}',
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: _coba && o == null ? C.red : (o == null ? const Color(0xFF5E92BD) : C.blue), width: o == null ? 2 : 3)),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _pilihPeserta,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kTap),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    if (o == null)
                      Container(
                        width: 48, height: 48, alignment: Alignment.center,
                        decoration: const BoxDecoration(color: C.blue50, shape: BoxShape.circle),
                        child: const Ikon('Peserta', size: 32),
                      )
                    else
                      _Avatar(o.nama),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(o == null ? 'Pilih peserta' : o.nama.toUpperCase(), style: T.label.copyWith(color: C.n900)),
                        Text(o == null ? 'Tekan untuk memilih nomor kartu' : _fmt(o.nomor), style: T.bodyMuted),
                      ]),
                    ),
                    const Icon(Icons.keyboard_arrow_down, color: C.n900, size: 28),
                  ]),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const _Catatan('Jawab sesuai kondisi Anda yang sebenarnya.'),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
class _DataDiriPage extends StatefulWidget {
  final _Sesi sesi;
  final List<String> jejakAwal;
  const _DataDiriPage({required this.sesi, required this.jejakAwal});
  @override
  State<_DataDiriPage> createState() => _DataDiriPageState();
}

class _DataDiriPageState extends State<_DataDiriPage> {
  _Sesi get s => widget.sesi;

  Future<void> _angka(bool berat) async {
    final c = TextEditingController(text: (berat ? s.bb ?? 60 : s.tb ?? 155).toStringAsFixed(0));
    final hasil = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 24, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: StatefulBuilder(builder: (ctx, set) {
          void step(int d) {
            final v = (double.tryParse(c.text) ?? 0) + d;
            c.text = v.clamp(1, 300).toStringAsFixed(0);
            set(() {});
          }

          return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(berat ? 'Berat badan (kg)' : 'Tinggi badan (cm)', style: T.h2),
            const SizedBox(height: 12),
            Row(children: [
              SizedBox(width: kTap, child: BigButton('', leading: const Icon(Icons.remove, color: C.blue, size: 32), gaya: Gaya.outline, onTap: () => step(-1))),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: c,
                  autofocus: true,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                  style: const TextStyle(fontFamily: 'Montserrat', fontSize: 24, fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 24),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.blue, width: 2)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.blue, width: 4)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(width: kTap, child: BigButton('', leading: const Icon(Icons.add, color: C.blue, size: 32), gaya: Gaya.outline, onTap: () => step(1))),
            ]),
            const SizedBox(height: 16),
            BigButton('Simpan Nilai', onTap: () {
              final v = double.tryParse(c.text);
              if (v != null && v > 0) Navigator.pop(ctx, v);
            }),
            const SizedBox(height: 8),
            BigButton('Batal', gaya: Gaya.grey, onTap: () => Navigator.pop(ctx)),
          ]);
        }),
      ),
    );
    if (hasil != null) setState(() => berat ? s.bb = hasil : s.tb = hasil);
  }

  Widget _isian(String label, double? v, String satuan, bool berat) => Expanded(
        child: Semantics(
          button: true, excludeSemantics: true,
          label: '$label ${v == null ? 'belum diisi' : '${v.toStringAsFixed(0)} $satuan'}',
          child: Material(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: v == null ? const Color(0xFF5E92BD) : C.blue, width: v == null ? 2 : 3)),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _angka(berat),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kTap),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(label, style: T.bodyMuted),
                    Row(children: [
                      Expanded(child: Text(v == null ? '–' : v.toStringAsFixed(0), style: T.body.copyWith(fontWeight: FontWeight.w700))),
                      Text(satuan, style: T.label.copyWith(color: C.n900)),
                    ]),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _terkunci(String label, String nilai, Color? warna) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          constraints: const BoxConstraints(minHeight: kTap),
          decoration: BoxDecoration(color: C.n100, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.n200, width: 2)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(label, style: T.bodyMuted)),
              const Icon(Icons.lock_outline, size: 18, color: C.n600),
            ]),
            Text(nilai, style: T.body.copyWith(fontWeight: FontWeight.w700, color: warna ?? C.n900)),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final imt = imtDari(s.bb, s.tb);
    final ok = imt != null && imtNormal(imt);
    final siap = s.bb != null && s.tb != null;
    final o = s.orang!;
    return ScreenFrame(
      title: 'Data Diri',
      jejak: [...widget.jejakAwal, 'Skrining', 'Data Diri'],
      onBack: () => Navigator.pop(context),
      footer: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!siap)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              const Icon(Icons.info_outline, size: 22, color: C.n700),
              const SizedBox(width: 8),
              Expanded(child: Text('Belum diisi: ${[if (s.bb == null) 'berat badan', if (s.tb == null) 'tinggi badan'].join(' dan ')}', style: T.bodyMuted)),
            ]),
          ),
        BigButton('Lanjut ke Pertanyaan', onTap: siap
            ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => _FormPage(sesi: s, jejakAwal: widget.jejakAwal)))
            : null),
      ]),
      children: [
        Kartu(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              _Avatar(o.nama),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                    Text(o.nama.toUpperCase(), style: T.label.copyWith(color: C.n900)),
                    const StatusBadge('Aktif'),
                  ]),
                  Text('${o.jk} · ${o.lahir}', style: T.bodyMuted),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Nomor kartu', style: T.bodyMuted),
                Text(_fmt(o.nomor), style: T.label.copyWith(color: C.n900)),
              ])),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('NIK', style: T.bodyMuted),
                Text(o.nik.replaceAll('••••••••', '········'), style: T.label.copyWith(color: C.n900)),
              ])),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        Text('Berat dan tinggi badan', style: T.label.copyWith(color: C.n900)),
        const SizedBox(height: 8),
        Row(children: [_isian('Berat badan', s.bb, 'kg', true), const SizedBox(width: 10), _isian('Tinggi badan', s.tb, 'cm', false)]),
        const SizedBox(height: 10),
        Row(children: [
          _terkunci('IMT', imt == null ? '–' : imt.toStringAsFixed(1).replaceAll('.', ','), null),
          const SizedBox(width: 10),
          _terkunci('Kesimpulan', imt == null ? '–' : (ok ? 'Tidak berisiko' : 'Berisiko'), imt == null ? null : (ok ? C.green : C.red)),
        ]),
        const SizedBox(height: 12),
        const _Catatan('IMT normal: 18,5–24,9\nIMT = Indeks Massa Tubuh'),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
class _FormPage extends StatefulWidget {
  final _Sesi sesi;
  final List<String> jejakAwal;
  const _FormPage({required this.sesi, required this.jejakAwal});
  @override
  State<_FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<_FormPage> {
  _Sesi get s => widget.sesi;
  int kat = 0;
  bool cek = false;
  final _scroll = ScrollController();

  void _ke(int k) {
    setState(() {
      kat = k;
      cek = false;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _lanjut() async {
    if (!s.lengkap(kat)) {
      setState(() => cek = true);
      return;
    }
    if (kat < kategoriSkrining.length - 1) {
      _ke(kat + 1);
      return;
    }
    bool simpan = false;
    await tampilDialog(
      context,
      judul: 'Simpan Hasil Skrining?',
      pesan: 'Jawaban tidak dapat diubah setelah disimpan.',
      aksi: [AksiDialog('Ya, Simpan', onTap: () => simpan = true), const AksiDialog('Kembali', gaya: Gaya.outline)],
    );
    if (!simpan || !mounted) return;
    await jalankanDenganMuat(context, 'Menyimpan hasil skrining', () => Future.delayed(const Duration(milliseconds: 1300)));
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => _HasilPage(sesi: s, jejakAwal: widget.jejakAwal)));
  }

  @override
  Widget build(BuildContext context) {
    final k = kategoriSkrining[kat];
    final terakhir = kat == kategoriSkrining.length - 1;
    return ScreenFrame(
      controller: _scroll,
      title: 'Pertanyaan Skrining',
      jejak: [...widget.jejakAwal, 'Skrining', 'Pertanyaan'],
      onBack: () => kat == 0 ? Navigator.pop(context) : _ke(kat - 1),
      footer: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Kategori ${kat + 1} dari ${kategoriSkrining.length}', style: T.label.copyWith(color: C.n900)),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(value: (kat + 1) / kategoriSkrining.length, minHeight: 14, color: C.blue, backgroundColor: C.n200),
        ),
        const SizedBox(height: 10),
        Row(children: [
          if (kat > 0) ...[
            Expanded(child: BigButton('Sebelumnya', gaya: Gaya.outline, onTap: () => _ke(kat - 1))),
            const SizedBox(width: 12),
          ],
          Expanded(child: BigButton(terakhir ? 'Simpan Jawaban' : 'Selanjutnya', onTap: _lanjut)),
        ]),
      ]),
      children: [
        Text(k.nama, style: T.title.copyWith(color: C.n900, fontSize: 26)),
        if (k.awam.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text('Disebut juga: ${k.awam}.', style: T.bodyMuted),
        ],
        const SizedBox(height: 12),
        for (final t in const [
          ['Jawab ', 'semua', ' pertanyaan di halaman ini.'],
          ['Tekan ', 'Ya', ' atau ', 'Tidak', ' pada setiap pertanyaan.'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Padding(padding: EdgeInsets.only(top: 8, right: 8), child: Icon(Icons.circle, size: 6, color: C.n900)),
              Expanded(
                child: Text.rich(TextSpan(style: T.bodyMuted.copyWith(color: C.n900), children: [
                  for (var q = 0; q < t.length; q++) TextSpan(text: t[q], style: q.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null),
                ])),
              ),
            ]),
          ),
        const SizedBox(height: 12),
        if (kat == 0) ...[
          Kartu(
            border: C.n200,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Tinggi dan Berat Badan', style: T.label.copyWith(color: C.n900)),
              const SizedBox(height: 8),
              Row(children: [
                _Mini('Tinggi badan', '${s.tb?.toStringAsFixed(0)} cm'),
                const SizedBox(width: 8),
                _Mini('Berat badan', '${s.bb?.toStringAsFixed(0)} kg'),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                _Mini('IMT', imtDari(s.bb, s.tb)!.toStringAsFixed(1).replaceAll('.', ',')),
                const SizedBox(width: 8),
                _Mini('Kesimpulan IMT', imtNormal(imtDari(s.bb, s.tb)!) ? 'Tidak berisiko' : 'Berisiko',
                    warna: imtNormal(imtDari(s.bb, s.tb)!) ? C.green : C.red),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
        ],
        for (var i = 0; i < k.soal.length; i++) ...[
          _Soal(
            nomor: i + 1,
            teks: k.soal[i],
            nilai: s.jawab['$kat-$i'],
            galat: cek && s.jawab['$kat-$i'] == null,
            onPilih: (v) => setState(() => s.jawab['$kat-$i'] = v),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _Mini extends StatelessWidget {
  final String a, b;
  final Color? warna;
  const _Mini(this.a, this.b, {this.warna});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: C.blue50.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a, style: T.bodyMuted),
            Text(b, style: T.body.copyWith(fontWeight: FontWeight.w700, color: warna ?? C.n900)),
          ]),
        ),
      );
}

class _Soal extends StatelessWidget {
  final int nomor;
  final String teks;
  final String? nilai;
  final bool galat;
  final ValueChanged<String> onPilih;
  const _Soal({required this.nomor, required this.teks, required this.nilai, required this.galat, required this.onPilih});

  @override
  Widget build(BuildContext context) => Kartu(
        border: galat ? C.red : C.n200,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$nomor. $teks', style: T.body),
          const SizedBox(height: 12),
          Row(children: [
            for (final v in const ['Ya', 'Tidak']) ...[
              Expanded(
                child: Semantics(
                  button: true,
                  selected: nilai == v,
                  label: v,
                  excludeSemantics: true,
                  child: Material(
                    color: nilai == v ? C.blue : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16), side: BorderSide(color: nilai == v ? C.blue : C.n400, width: 2)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => onPilih(v),
                      child: SizedBox(
                        height: kTap,
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          if (nilai == v) const Icon(Icons.check, color: Colors.white, size: 26),
                          if (nilai == v) const SizedBox(width: 6),
                          Text(v, style: T.btn.copyWith(color: nilai == v ? Colors.white : C.n900)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              if (v == 'Ya') const SizedBox(width: 12),
            ],
          ]),
          if (galat)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                const Icon(Icons.error, color: C.red, size: 20),
                const SizedBox(width: 6),
                Text('Belum dijawab', style: T.bodyMuted.copyWith(color: C.red, fontWeight: FontWeight.w700)),
              ]),
            ),
        ]),
      );
}

// ---------------------------------------------------------------------------
class _HasilPage extends StatelessWidget {
  final _Sesi sesi;
  final List<String> jejakAwal;
  const _HasilPage({required this.sesi, required this.jejakAwal});

  @override
  Widget build(BuildContext context) {
    final r = sesi.risiko;
    return ScreenFrame(
      title: 'Hasil Skrining',
      jejak: [...jejakAwal, 'Skrining', 'Hasil'],
      onBack: () => Navigator.of(context).popUntil((x) => x.isFirst),
      footer: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        BigButton('Lihat Jawaban Skrining', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _JawabanPage(sesi: sesi, jejakAwal: jejakAwal)))),
        const SizedBox(height: 8),
        BigButton('Halaman Utama', gaya: Gaya.grey, onTap: () => Navigator.of(context).popUntil((x) => x.isFirst)),
      ]),
      children: [
        Kartu(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Info Pelaksanaan Skrining', style: T.label.copyWith(color: C.n900)),
            const SizedBox(height: 10),
            Row(children: [
              _Avatar(sesi.orang?.nama ?? ''),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                    Text((sesi.orang?.nama ?? '').toUpperCase(), style: T.label.copyWith(color: C.n900)),
                    const StatusBadge('Aktif'),
                  ]),
                  Text(_fmt(sesi.orang?.nomor ?? ''), style: T.bodyMuted),
                ]),
              ),
            ]),
            const Divider(height: 24),
            for (final (ic, a, b) in const [
              (Icons.calendar_today_outlined, 'Tanggal skrining', '24 November 2026'),
              (Icons.schedule, 'Skrining berikutnya', '1 Januari 2027'),
              (Icons.local_hospital_outlined, 'Fasilitas Kesehatan Tingkat Pertama (FKTP)', 'Puskesmas Contoh'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: C.blue50, borderRadius: BorderRadius.circular(10)),
                    child: Icon(ic, color: C.blue, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(a, style: T.bodyMuted),
                      Text(b, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 12),
        Kartu(
          color: r.isEmpty ? C.green50 : C.amber50,
          border: r.isEmpty ? C.green : const Color(0xFFE0A800),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(r.isEmpty ? Icons.check_circle_outline : Icons.warning_amber_rounded, color: r.isEmpty ? C.green : C.amber800, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Hasil skrining', style: T.bodyMuted.copyWith(color: C.n900)),
                  Text(r.isEmpty ? 'Risiko rendah' : 'Anda berisiko pada ${r.length} penyakit', style: T.h2),
                ]),
              ),
            ]),
            const SizedBox(height: 8),
            if (r.isEmpty) Text('Tidak ditemukan risiko dari jawaban Anda.', style: T.body),
            for (final n in r) Text(n, style: T.body.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Text.rich(TextSpan(style: T.bodyMuted.copyWith(color: C.n900), children: [
              const TextSpan(text: 'Hasil ini menunjukkan '),
              const TextSpan(text: 'risiko', style: TextStyle(fontWeight: FontWeight.w700)),
              const TextSpan(text: ', bukan diagnosis.'),
            ])),
          ]),
        ),
        const SizedBox(height: 12),
        Kartu(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Langkah selanjutnya', style: T.label.copyWith(color: C.n900)),
            const SizedBox(height: 10),
            for (final (i, t) in [
              'Konsultasikan hasil ini dengan dokter di FKTP Anda, Puskesmas Contoh.',
              'Lakukan pemeriksaan kesehatan di FKTP tersebut.',
              'Pastikan status kepesertaan JKN Anda tetap aktif.',
              'Info lebih lanjut: Care Center BPJS Kesehatan 165.',
            ].indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 28, height: 28, alignment: Alignment.center,
                    decoration: const BoxDecoration(color: C.blue, shape: BoxShape.circle),
                    child: Text('${i + 1}', style: T.label.copyWith(color: Colors.white, fontSize: 14)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(t, style: T.bodyMuted.copyWith(color: C.n900))),
                ]),
              ),
          ]),
        ),
      ],
    );
  }
}

class _JawabanPage extends StatelessWidget {
  final _Sesi sesi;
  final List<String> jejakAwal;
  const _JawabanPage({required this.sesi, required this.jejakAwal});
  @override
  Widget build(BuildContext context) => ScreenFrame(
        title: 'Jawaban Skrining',
        jejak: [...jejakAwal, 'Hasil', 'Jawaban'],
        onBack: () => Navigator.pop(context),
        footer: BigButton('Kembali ke Hasil', onTap: () => Navigator.pop(context)),
        children: [
          Text('Halaman ini hanya menampilkan jawaban; jawaban tidak dapat diubah.', style: T.bodyMuted),
          for (var k = 0; k < kategoriSkrining.length; k++) ...[
            const SizedBox(height: 16),
            Text(kategoriSkrining[k].nama, style: T.h2),
            const SizedBox(height: 8),
            for (var i = 0; i < kategoriSkrining[k].soal.length; i++) ...[
              Kartu(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${i + 1}. ${kategoriSkrining[k].soal[i]}', style: T.body),
                  const SizedBox(height: 6),
                  Text('Jawaban: ${sesi.jawab['$k-$i'] ?? '-'}', style: T.body.copyWith(fontWeight: FontWeight.w700, color: C.blue900)),
                ]),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      );
}
