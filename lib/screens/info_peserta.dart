import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

String _fmtKartu(String n) =>
    n.length == 13 ? '${n.substring(0, 4)} ${n.substring(4, 8)} ${n.substring(8)}' : n;
String _inisial(String nama) => nama.split(' ').where((e) => e.isNotEmpty).take(2).map((e) => e[0]).join().toUpperCase();

class InfoPesertaPage extends StatefulWidget {
  final List<String> jejakAwal;
  const InfoPesertaPage({super.key, this.jejakAwal = const ['Beranda']});
  @override
  State<InfoPesertaPage> createState() => _InfoPesertaPageState();
}

class _InfoPesertaPageState extends State<InfoPesertaPage> {
  int tampilan = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _infoDataTidakSesuai());
  }

  Future<void> _infoDataTidakSesuai() => tampilDialog(
        context,
        judul: 'Data Anda Tidak Sesuai?',
        pesan: 'Anda dapat meminta perubahan data ke BPJS Kesehatan dengan cara berikut:',
        isi: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: const Color(0xFFF1F3F5), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, t) in [
            'Datang ke Kantor Cabang BPJS Kesehatan terdekat.',
            'Bawa KTP dan Kartu Keluarga terbaru.',
            'Atau hubungi Care Center BPJS Kesehatan 165.',
          ].indexed)
            Padding(
              padding: EdgeInsets.only(bottom: i == 2 ? 0 : 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 28, height: 28, alignment: Alignment.center,
                  decoration: const BoxDecoration(color: C.blue, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: T.label.copyWith(color: Colors.white, fontSize: 16)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(t, style: T.body.copyWith(color: C.n900))),
              ]),
            ),
        ])),
        aksi: [const AksiDialog('Mengerti')],
      );

  Future<void> _ganti() async {
    final i = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.n200, width: 2))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 48, height: 6, decoration: BoxDecoration(color: const Color(0xFFB8C0C7), borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 4),
              Text('Tampilkan Peserta', style: T.h2.copyWith(height: 1.5)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
            child: Column(children: [
              for (var k = 0; k < tampilanInfoPeserta.length; k++) ...[
                if (k > 0) const SizedBox(height: 12),
                Material(
                  color: k == tampilan ? C.blue50 : Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: k == tampilan ? C.blue : const Color(0xFF5E92BD), width: k == tampilan ? 3 : 2)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(ctx, k),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: kTap),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(children: [
                          Ikon(k == 1 ? 'Keluarga' : 'Peserta', size: 48),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(tampilanInfoPeserta[k].$1, style: T.body.copyWith(fontWeight: k == tampilan ? FontWeight.w700 : FontWeight.w600, color: C.n900)),
                              Text(tampilanInfoPeserta[k].$2, style: T.body.copyWith(color: C.n700)),
                            ]),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: k == tampilan ? C.blue : Colors.white,
                              border: Border.all(color: k == tampilan ? C.blue : C.n400, width: 2),
                            ),
                            child: k == tampilan ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
              ],
            ]),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.n200, width: 2))),
            child: BigButton('Tutup', gaya: Gaya.grey, onTap: () => Navigator.pop(ctx)),
          ),
        ]),
      ),
    );
    if (i != null && mounted) setState(() => tampilan = i);
  }

  @override
  Widget build(BuildContext context) {
    final kk = tampilan == 1;
    final list = kk ? keluarga : keluarga.where((p) => p.terdaftar).toList();
    final nAktif = list.where((p) => p.aktif).length;
    return ScreenFrame(
      title: 'Info Peserta',
      jejak: [...widget.jejakAwal, 'Info Peserta'],
      onBack: () => Navigator.pop(context),
      children: [
        Text('Tampilkan peserta berdasarkan', style: T.label.copyWith(color: C.n900)),
        const SizedBox(height: 6),
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFF5E92BD), width: 2)),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _ganti,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kTap),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                child: Row(children: [
                  Container(
                    width: 56, height: 56,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: C.blue50, shape: BoxShape.circle),
                    child: Ikon(kk ? 'Keluarga' : 'Peserta', size: 40),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(tampilanInfoPeserta[tampilan].$1, style: T.body.copyWith(fontWeight: FontWeight.w600, color: C.n900)),
                      Text(tampilanInfoPeserta[tampilan].$2, style: T.body.copyWith(color: C.n700)),
                    ]),
                  ),
                  const Icon(Icons.keyboard_arrow_down, color: C.n700, size: 28),
                ]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (kk) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFD3D8DC), width: 2)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Ikon('Keluarga', size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Anggota dalam Kartu Keluarga (KK)', style: T.bodyMuted.copyWith(color: C.n600)),
                    Text('${list.length} jiwa', style: T.title.copyWith(color: C.n900, height: 1.5)),
                  ]),
                ),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                _Hitung(C.green50, C.green, nAktif, 'Aktif'),
                const SizedBox(width: 8),
                _Hitung(C.red50, C.red, list.length - nAktif, 'Tidak Aktif'),
              ]),
            ]),
          ),
          const SizedBox(height: 16),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 16),
          child: Text(kk ? 'Anggota keluarga' : 'Peserta terdaftar (${list.length})', style: T.label.copyWith(color: C.n900)),
        ),
        for (final p in list) ...[_KartuPeserta(p), const SizedBox(height: 16)],
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: C.blue, width: 2)),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _infoDataTidakSesuai,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kTap),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.info_outline, color: C.blue, size: 24),
                const SizedBox(width: 8),
                Text('Data tidak sesuai?', style: T.btn.copyWith(color: C.blue)),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

class _Hitung extends StatelessWidget {
  final Color bg, titik;
  final int n;
  final String label;
  const _Hitung(this.bg, this.titik, this.n, this.label);
  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Row(children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: titik, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text.rich(TextSpan(style: T.body.copyWith(color: C.n900), children: [
              TextSpan(text: '$n', style: const TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: ' $label'),
            ])),
          ]),
        ),
      );
}

class _KartuPeserta extends StatelessWidget {
  final Peserta p;
  const _KartuPeserta(this.p);

  Widget _f(String a, String b, {bool besar = false}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(a, style: T.bodyMuted.copyWith(color: C.n600)),
        Text(b,
            style: T.body.copyWith(
                fontSize: besar ? 18 : 16,
                fontWeight: besar ? FontWeight.w600 : FontWeight.w500,
                letterSpacing: besar ? 0.7 : 0,
                color: C.n900)),
      ]);

  @override
  Widget build(BuildContext context) {
    final head = p.aktif ? C.blue : C.n600;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFD3D8DC), width: 2), borderRadius: BorderRadius.circular(20), color: Colors.white),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            color: head,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(children: [
              Container(
                width: 48, height: 48, alignment: Alignment.center,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Text(_inisial(p.nama), style: T.label.copyWith(color: head)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.nama.toUpperCase(), style: T.h2.copyWith(color: Colors.white, fontSize: 18, height: 1.5)),
                  Text(p.hubungan, style: T.body.copyWith(color: p.aktif ? const Color(0xFFDCEBF5) : C.n200)),
                ]),
              ),
              const SizedBox(width: 8),
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: p.aktif ? C.green : C.red,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(p.aktif ? 'Aktif' : 'Tidak Aktif', style: T.label.copyWith(color: Colors.white, height: 1)),
                ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (!p.aktif) ...[
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.info_outline, color: C.red, size: 22)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Nonaktif mulai akhir bulan ini', style: T.body.copyWith(color: C.red, fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 14),
              ],
              _f('Nomor kartu BPJS Kesehatan', _fmtKartu(p.nomor), besar: true),
              Container(height: 2, margin: const EdgeInsets.symmetric(vertical: 14), color: C.n200),
              _f('Jenis kepesertaan', p.jenis),
              const SizedBox(height: 14),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: _f('Tanggal lahir', p.lahir)),
                const SizedBox(width: 12),
                Expanded(child: _f('Kelas rawat inap', p.kelas)),
              ]),
              const SizedBox(height: 14),
              _f('Fasilitas Kesehatan Tingkat Pertama (FKTP)', p.fktp),
            ]),
          ),
        ]),
      ),
    );
  }
}
