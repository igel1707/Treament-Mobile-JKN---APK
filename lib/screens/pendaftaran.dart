import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

/// Langkah 1: pilih jenis antrean (hanya FKTP yang aktif di prototipe).
Future<void> bukaPendaftaran(BuildContext context, {List<String> dari = const ['Beranda']}) async {
  final jenis = <(String, String, String)>[
    ('Fasilitas Kesehatan Tingkat Pertama (FKTP)', 'Puskesmas, klinik, atau dokter praktik tempat Anda terdaftar.', 'Faskes'),
    ('Fasilitas Kesehatan Rujukan Tingkat Lanjut (FKRTL)', 'Rumah sakit, dengan surat rujukan dari FKTP.', 'RumahSakit'),
    ('Kantor Cabang BPJS Kesehatan', 'Layanan administrasi kepesertaan.', 'KantorCabang'),
  ];
  final i = await showOptionSheet(
    context,
    title: 'Pilih Jenis Antrean',
    subtitle: 'Pilih tempat Anda akan berobat atau mengurus layanan.',
    count: jenis.length,
    itemBuilder: (i) => [
      Row(children: [
        Container(
          width: 56, height: 56,
          decoration: const BoxDecoration(color: C.blue50, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Ikon(jenis[i].$3, size: 40),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(jenis[i].$1, style: T.body.copyWith(fontWeight: FontWeight.w700, fontSize: 17)),
            Text(jenis[i].$2, style: T.bodyMuted),
          ]),
        ),
        const Icon(Icons.chevron_right, color: C.blue, size: 30),
      ]),
    ],
  );
  if (i == null || !context.mounted) return;
  if (i == 0) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => FormAntreanPage(jejakAwal: dari)));
  } else {
    belumTersedia(context);
  }
}

class _Bagian extends StatelessWidget {
  final int no;
  final String judul;
  const _Bagian(this.no, this.judul);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Row(children: [
          Container(
            width: 32, height: 32, alignment: Alignment.center,
            decoration: const BoxDecoration(color: C.blue, shape: BoxShape.circle),
            child: Text('$no', style: T.label.copyWith(color: Colors.white, fontSize: 16)),
          ),
          const SizedBox(width: 10),
          Text(judul, style: T.h2),
        ]),
      );
}

class FormAntreanPage extends StatefulWidget {
  final List<String> jejakAwal;
  const FormAntreanPage({super.key, required this.jejakAwal});
  @override
  State<FormAntreanPage> createState() => _FormAntreanPageState();
}

class _FormAntreanPageState extends State<FormAntreanPage> {
  int peserta = 0;
  int? poli, tanggal, jadwal;
  final keluhan = TextEditingController();
  bool _coba = false;

  static const _pesertaList = [('Siti Rahayu', '0001234567890'), ('Budi Santoso', '0001234567891'), ('Rina Santoso', '0001234567892')];

  List<String> get _kurang => [
        if (poli == null) 'poli',
        if (tanggal == null) 'tanggal',
        if (jadwal == null) 'jadwal',
        if (keluhan.text.trim().isEmpty) 'keluhan',
      ];

  Future<void> _pilihPeserta() async {
    final i = await showOptionSheet(
      context,
      title: 'Siapa yang membutuhkan pelayanan?',
      count: _pesertaList.length,
      itemBuilder: (i) => [
        Text(_pesertaList[i].$1, style: T.body.copyWith(fontWeight: i == peserta ? FontWeight.w700 : FontWeight.w500)),
        Text(_pesertaList[i].$2, style: T.bodyMuted),
      ],
    );
    if (i != null) setState(() => peserta = i);
  }

  Future<void> _pilihJadwal() async {
    final i = await showOptionSheet(
      context,
      title: 'Pilih Jadwal Tenaga Medis',
      count: jadwalList.length,
      enabled: (i) => jadwalList[i].buka,
      itemBuilder: (i) {
        final j = jadwalList[i];
        final warna = j.buka ? (j.sisa < 10 ? C.amber800 : C.green) : C.n600;
        return [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Jam praktik', style: T.bodyMuted),
                Text(j.jam.replaceAll('–', ' – '), style: T.h2.copyWith(color: j.buka ? C.n900 : C.n600)),
              ]),
            ),
            _Pil(j.buka ? 'Buka' : 'Tutup', j.buka),
          ]),
          const Divider(height: 20),
          Row(children: [
            Expanded(child: Text(j.dokter, style: T.body.copyWith(fontWeight: FontWeight.w700, color: j.buka ? C.n900 : C.n600))),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('Sisa kuota', style: T.bodyMuted),
              Text('${j.sisa}', style: T.h2.copyWith(color: warna)),
            ]),
          ]),
          if (!j.buka) Padding(padding: const EdgeInsets.only(top: 6), child: Text('Jadwal tutup, tidak dapat dipilih.', style: T.bodyMuted.copyWith(color: C.red, fontWeight: FontWeight.w600))),
        ];
      },
    );
    if (i != null) setState(() => jadwal = i);
  }

  Future<void> _simpan() async {
    setState(() => _coba = true);
    final k = _kurang;
    if (k.isNotEmpty) {
      final j = k.first;
      await tampilDialog(
        context,
        judul: j == 'keluhan' ? 'Keluhan Belum Diisi' : '${j[0].toUpperCase()}${j.substring(1)} Belum Dipilih',
        pesan: j == 'keluhan' ? 'Tuliskan keluhan Anda agar petugas dapat membantu.' : 'Pilih $j sebelum menyimpan.',
        aksi: [const AksiDialog('Mengerti')],
      );
      return;
    }
    await _dialogBerhasil();
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KarcisPage(
          jejakAwal: widget.jejakAwal,
          peserta: _pesertaList[peserta].$1,
          poli: poliList[poli!],
          jadwal: jadwalList[jadwal!],
          tanggal: tanggalList[tanggal!],
          keluhan: keluhan.text.trim(),
        ),
      ),
    );
  }

  Future<void> _dialogBerhasil() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 104, height: 104,
                decoration: const BoxDecoration(color: Color(0xFFCFE6D9), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Container(
                  width: 76, height: 76,
                  decoration: const BoxDecoration(color: C.green, shape: BoxShape.circle),
                  child: const Icon(Icons.check, color: Colors.white, size: 44),
                ),
              ),
              const SizedBox(height: 16),
              Text('Pendaftaran Berhasil', textAlign: TextAlign.center, style: T.h2),
              const SizedBox(height: 8),
              Text('Nomor antrean Anda sudah dibuat. Tunjukkan nomor antrean kepada petugas di loket pendaftaran.',
                  textAlign: TextAlign.center, style: T.bodyMuted),
              const SizedBox(height: 16),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 2500),
                builder: (_, v, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(value: v, minHeight: 8, color: C.green, backgroundColor: C.n200),
                ),
              ),
              const SizedBox(height: 8),
              Text('Menampilkan karcis antrean…', style: T.bodyMuted),
            ]),
          ),
        ),
      ),
    );
    await Future.delayed(const Duration(milliseconds: 2700));
    if (mounted) Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    final kurang = _kurang;
    return ScreenFrame(
      title: 'Fasilitas Kesehatan Tingkat Pertama',
      jejak: [...widget.jejakAwal, 'Jenis Antrean', 'Formulir'],
      onBack: () => Navigator.pop(context),
      footer: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (kurang.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.error_outline, color: C.red, size: 22),
              const SizedBox(width: 8),
              Expanded(child: Text('Belum lengkap: ${kurang.join(', ')}.', style: T.bodyMuted.copyWith(color: C.red, fontWeight: FontWeight.w700))),
            ]),
          ),
        BigButton('Simpan', gaya: kurang.isEmpty ? Gaya.primary : Gaya.grey, onTap: _simpan),
      ]),
      children: [
        const _Bagian(1, 'Data Peserta'),
        Text('Siapa yang membutuhkan pelayanan?', style: T.label),
        const SizedBox(height: 8),
        _Kotak(
          onTap: _pilihPeserta,
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_pesertaList[peserta].$1, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                Text(_pesertaList[peserta].$2, style: T.bodyMuted),
              ]),
            ),
            const Icon(Icons.keyboard_arrow_down, color: C.n900, size: 28),
          ]),
        ),
        const SizedBox(height: 16),
        Text('Fasilitas Kesehatan', style: T.label),
        const SizedBox(height: 8),
        Kartu(
          color: C.n100,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Fasilitas Kesehatan Tingkat Pertama (FKTP)', style: T.bodyMuted),
            Text('Puskesmas Contoh', style: T.body.copyWith(fontWeight: FontWeight.w700)),
            const Divider(height: 20),
            Row(children: [const Icon(Icons.location_on_outlined, size: 22, color: C.n700), const SizedBox(width: 8), Expanded(child: Text('Jl. Contoh No. 1, Kota Malang', style: T.bodyMuted.copyWith(color: C.n900)))]),
            const SizedBox(height: 6),
            Row(children: [const Icon(Icons.phone_outlined, size: 22, color: C.n700), const SizedBox(width: 8), Text('(0341) 000000', style: T.bodyMuted.copyWith(color: C.n900))]),
          ]),
        ),
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline, size: 22, color: C.n600),
          const SizedBox(width: 8),
          Expanded(child: Text('Ubah FKTP lewat menu Perubahan Data Peserta.', style: T.bodyMuted)),
        ]),
        const SizedBox(height: 16),
        const _Bagian(2, 'Jadwal Kunjungan'),
        Text('Poli (bagian layanan)', style: T.label),
        const SizedBox(height: 8),
        _Kotak(
          error: _coba && poli == null,
          onTap: () async {
            final i = await pilihTeks(context, 'Pilih Poli', poliList, terpilih: poli);
            if (i != null) setState(() => poli = i);
          },
          child: Row(children: [
            Expanded(child: Text(poli == null ? 'Pilih poli' : poliList[poli!], style: poli == null ? T.bodyMuted : T.body.copyWith(fontWeight: FontWeight.w700))),
            const Icon(Icons.keyboard_arrow_down, color: C.n900, size: 28),
          ]),
        ),
        const SizedBox(height: 16),
        Text('Tanggal Kunjungan', style: T.label),
        const SizedBox(height: 8),
        Row(children: [
          for (var k = 0; k < tanggalList.length; k++) ...[
            if (k > 0) const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                button: true, selected: tanggal == k, excludeSemantics: true,
                label: tanggalList[k],
                child: Material(
                  color: tanggal == k ? C.blue : Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: _coba && tanggal == null ? C.red : (tanggal == k ? C.blue : const Color(0xFF5E92BD)), width: 2)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(() => tanggal = k),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: kTap),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(tanggalList[k].split(', ').first, style: T.btn.copyWith(color: tanggal == k ? Colors.white : C.n900)),
                        Text(tanggalList[k].split(', ').last,
                            style: T.bodyMuted.copyWith(fontSize: 14, color: tanggal == k ? Colors.white : C.n700)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 16),
        Text('Jadwal Tenaga Medis', style: T.label),
        const SizedBox(height: 8),
        _Kotak(
          error: _coba && jadwal == null,
          onTap: _pilihJadwal,
          child: Row(children: [
            Expanded(
              child: jadwal == null
                  ? Text('Pilih tenaga medis', style: T.bodyMuted)
                  : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(jadwalList[jadwal!].dokter, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                        Text('Pukul ${jadwalList[jadwal!].jam}', style: T.bodyMuted),
                        const _Pil('Buka', true),
                      ]),
                    ]),
            ),
            const Icon(Icons.keyboard_arrow_down, color: C.n900, size: 28),
          ]),
        ),
        const SizedBox(height: 16),
        const _Bagian(3, 'Keluhan'),
        Text('Keluhan Anda', style: T.label),
        const SizedBox(height: 8),
        TextField(
          controller: keluhan,
          onChanged: (_) => setState(() {}),
          style: T.body,
          minLines: 2,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Tuliskan keluhan Anda',
            hintStyle: T.bodyMuted,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(16),
            constraints: const BoxConstraints(minHeight: kTap),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: _coba && keluhan.text.trim().isEmpty ? C.red : const Color(0xFF5E92BD), width: 2),
            ),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: C.blue, width: 3)),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

class _Kotak extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool error;
  const _Kotak({required this.child, required this.onTap, this.error = false});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: error ? C.red : const Color(0xFF5E92BD), width: error ? 3 : 2)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kTap),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), child: child),
          ),
        ),
      );
}

class _Pil extends StatelessWidget {
  final String t;
  final bool ok;
  const _Pil(this.t, this.ok);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: ok ? C.green : C.red, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.circle, size: 8, color: Colors.white),
          const SizedBox(width: 6),
          Text(t, style: T.label.copyWith(color: Colors.white, fontSize: 14)),
        ]),
      );
}

class KarcisPage extends StatefulWidget {
  final List<String> jejakAwal;
  final String peserta, poli, tanggal, keluhan;
  final Jadwal jadwal;
  const KarcisPage({
    super.key,
    required this.jejakAwal,
    required this.peserta,
    required this.poli,
    required this.tanggal,
    required this.keluhan,
    required this.jadwal,
  });
  @override
  State<KarcisPage> createState() => _KarcisPageState();
}

class _KarcisPageState extends State<KarcisPage> {
  DateTime diperbarui = DateTime.now();

  String _jam(DateTime t) => '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  Future<void> _perbarui() async {
    await jalankanDenganMuat(context, 'Memperbarui data antrean', () => Future.delayed(const Duration(milliseconds: 1000)));
    if (mounted) setState(() => diperbarui = DateTime.now());
  }

  Future<void> _batalkan() async {
    String? alasan;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(
                child: Container(
                  width: 76, height: 76,
                  decoration: const BoxDecoration(color: C.red50, shape: BoxShape.circle),
                  child: const Icon(Icons.error_outline, size: 40, color: C.red),
                ),
              ),
              const SizedBox(height: 12),
              Text('Batalkan Antrean?', textAlign: TextAlign.center, style: T.h2),
              const SizedBox(height: 8),
              Text('Antrean yang dibatalkan tidak dapat dikembalikan. Pilih alasan pembatalan terlebih dahulu.',
                  textAlign: TextAlign.center, style: T.bodyMuted),
              const SizedBox(height: 16),
              Text('Alasan Pembatalan', style: T.label),
              const SizedBox(height: 8),
              _Kotak(
                onTap: () async {
                  final i = await pilihTeks(ctx, 'Pilih Alasan Pembatalan', alasanBatal, terpilih: alasan == null ? null : alasanBatal.indexOf(alasan!));
                  if (i != null) setD(() => alasan = alasanBatal[i]);
                },
                child: Row(children: [
                  Expanded(child: Text(alasan ?? 'Pilih alasan', style: alasan == null ? T.bodyMuted : T.body.copyWith(fontWeight: FontWeight.w700))),
                  const Icon(Icons.keyboard_arrow_down, color: C.n900, size: 28),
                ]),
              ),
              const SizedBox(height: 16),
              BigButton('Ya, Batalkan', gaya: Gaya.danger, onTap: alasan == null ? null : () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              }),
              const SizedBox(height: 8),
              BigButton('Kembali', gaya: Gaya.grey, onTap: () => Navigator.pop(ctx)),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final tahap = [
      ('Ruang Tunggu', 'Anda sedang menunggu giliran untuk dilayani di poli.'),
      (w.poli, 'Pemeriksaan oleh tenaga medis.'),
      ('Selesai', 'Pelayanan kesehatan Anda telah selesai.'),
    ];
    return ScreenFrame(
      title: 'Karcis Antrean',
      jejak: [...w.jejakAwal, 'Formulir', 'Karcis Antrean'],
      onBack: () => Navigator.pop(context),
      children: [
        Kartu(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Nomor Antrean', textAlign: TextAlign.center, style: T.bodyMuted),
            const Text('PU5-014', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Montserrat', fontSize: 48, fontWeight: FontWeight.w800, color: C.blue)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: C.blue50, borderRadius: BorderRadius.circular(16), border: Border.all(color: C.blueBorder, width: 2)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
                  Text('Tanggal kunjungan', style: T.bodyMuted.copyWith(color: C.n900)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: C.blue, borderRadius: BorderRadius.circular(999)),
                    child: Text(w.tanggal.split(', ').first, style: T.label.copyWith(color: Colors.white, fontSize: 14)),
                  ),
                ]),
                Text(w.tanggal.split(', ').last, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                const Divider(height: 20),
                Row(children: [
                  Expanded(child: _Info('Jam praktik', w.jadwal.jam)),
                  Expanded(child: _Info('Sisa antrean', '0 orang')),
                ]),
                const Divider(height: 20),
                Row(children: [
                  Expanded(child: Text('Perkiraan waktu tunggu', style: T.bodyMuted)),
                  Text('Belum\ntersedia', textAlign: TextAlign.right, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                ]),
              ]),
            ),
            const SizedBox(height: 12),
            BigButton('Klik untuk memperbarui data antrean', gaya: Gaya.outline, onTap: _perbarui),
            const SizedBox(height: 6),
            Center(child: Text('Terakhir diperbarui pukul ${_jam(diperbarui)}', style: T.bodyMuted)),
            const Divider(height: 28),
            _Info('Peserta', w.peserta),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _Info('Poli', w.poli)), Expanded(child: _Info('Tenaga medis', w.jadwal.dokter))]),
            const SizedBox(height: 10),
            Text('Fasilitas kesehatan', style: T.bodyMuted),
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: C.n100, borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Puskesmas Contoh', style: T.body.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Row(children: [const Icon(Icons.location_on_outlined, size: 20), const SizedBox(width: 6), Text('Jl. Contoh No. 1, Malang', style: T.bodyMuted.copyWith(color: C.n900))]),
                Row(children: [const Icon(Icons.phone_outlined, size: 20), const SizedBox(width: 6), Text('(0341) 000000', style: T.bodyMuted.copyWith(color: C.n900))]),
              ]),
            ),
            const SizedBox(height: 10),
            _Info('Keluhan', w.keluhan),
            const Divider(height: 28),
            Text('Tahap layanan', style: T.label.copyWith(color: C.n900)),
            const SizedBox(height: 10),
            for (var i = 0; i < tahap.length; i++)
              IntrinsicHeight(
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Column(children: [
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(color: i == 0 ? C.blue : Colors.white, shape: BoxShape.circle, border: Border.all(color: i == 0 ? C.blue : C.n400, width: 2)),
                      child: i == 0 ? const Icon(Icons.check, color: Colors.white, size: 20) : null,
                    ),
                    if (i < tahap.length - 1) Expanded(child: Container(width: 3, color: i == 0 ? C.blue : C.n200)),
                  ]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(tahap[i].$1, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                        Text(tahap[i].$2, style: T.bodyMuted),
                      ]),
                    ),
                  ),
                ]),
              ),
            const SizedBox(height: 4),
            BigButton('Batalkan Antrean', gaya: Gaya.dangerOutline, leading: const Icon(Icons.cancel_outlined, color: C.red), onTap: _batalkan),
          ]),
        ),
      ],
    );
  }
}

class _Info extends StatelessWidget {
  final String a, b;
  const _Info(this.a, this.b);
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(a, style: T.bodyMuted),
        Text(b, style: T.body.copyWith(fontWeight: FontWeight.w700)),
      ]);
}
