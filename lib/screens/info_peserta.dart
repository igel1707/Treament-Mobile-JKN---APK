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
        isi: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, t) in [
            'Datang ke Kantor Cabang BPJS Kesehatan terdekat.',
            'Bawa KTP dan Kartu Keluarga terbaru.',
            'Atau hubungi Care Center BPJS Kesehatan 165.',
          ].indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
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
        aksi: [const AksiDialog('Mengerti')],
      );

  Future<void> _ganti() async {
    final i = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: Text('Tampilkan Peserta', style: T.h2)),
          for (var k = 0; k < tampilanInfoPeserta.length; k++)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Material(
                color: k == tampilan ? C.blue50 : Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: k == tampilan ? C.blue : const Color(0xFF5E92BD), width: k == tampilan ? 3 : 2)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.pop(ctx, k),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: kTap),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(children: [
                        Ikon(k == 1 ? 'Keluarga' : 'Peserta', size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(tampilanInfoPeserta[k].$1, style: T.body.copyWith(fontWeight: FontWeight.w700)),
                            Text(tampilanInfoPeserta[k].$2, style: T.bodyMuted.copyWith(fontSize: 15)),
                          ]),
                        ),
                        const SizedBox(width: 8),
                        Icon(k == tampilan ? Icons.check_circle : Icons.radio_button_unchecked, color: k == tampilan ? C.blue : C.n400, size: 32),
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
        PickField(
          label: 'Tampilkan peserta berdasarkan',
          value: tampilanInfoPeserta[tampilan].$1,
          placeholder: 'Pilih tampilan',
          onTap: _ganti,
          leading: Ikon(kk ? 'Keluarga' : 'Peserta', size: 36),
        ),
        const SizedBox(height: 4),
        Text(tampilanInfoPeserta[tampilan].$2, style: T.bodyMuted),
        const SizedBox(height: 16),
        if (kk)
          Kartu(
            border: C.blue,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Anggota dalam Kartu Keluarga (KK)', style: T.bodyMuted),
              const SizedBox(height: 4),
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                Text('${list.length} jiwa', style: T.title),
                StatusBadge('$nAktif Aktif'),
                if (list.length - nAktif > 0) StatusBadge('${list.length - nAktif} Tidak Aktif', ok: false),
              ]),
            ]),
          ),
        if (kk) const SizedBox(height: 16),
        Text(kk ? 'Anggota keluarga' : 'Peserta terdaftar (${list.length})', style: T.h2),
        const SizedBox(height: 8),
        for (final p in list) ...[_KartuPeserta(p), const SizedBox(height: 12)],
        BigButton('Data tidak sesuai?', gaya: Gaya.outline, onTap: _infoDataTidakSesuai),
      ],
    );
  }
}

class _KartuPeserta extends StatelessWidget {
  final Peserta p;
  const _KartuPeserta(this.p);
  @override
  Widget build(BuildContext context) {
    final rows = [
      ('Nomor Kartu BPJS', _fmtKartu(p.nomor)),
      ('Hubungan Keluarga', p.hubungan),
      ('Jenis Kepesertaan', p.jenis),
      ('Tanggal Lahir', p.lahir),
      ('FKTP (Fasilitas Kesehatan Tingkat Pertama)', p.fktp),
      ('Kelas Rawat Inap', p.kelas),
      if (!p.aktif) ('Keterangan Status', 'Nonaktif mulai akhir bulan ini'),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(border: Border.all(color: C.n200, width: 2), borderRadius: BorderRadius.circular(20), color: Colors.white),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            color: p.aktif ? C.blue : C.n600,
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 48, height: 48, alignment: Alignment.center,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Text(_inisial(p.nama), style: T.label.copyWith(color: p.aktif ? C.blue : C.n600)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(p.nama.toUpperCase(), style: T.h2.copyWith(color: Colors.white, fontSize: 18))),
              const SizedBox(width: 8),
              StatusBadge(p.aktif ? 'Aktif' : 'Nonaktif', ok: p.aktif),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final r in rows) ...[
                Text(r.$1, style: T.bodyMuted),
                Text(r.$2, style: T.body.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
