import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'info_peserta.dart';
import 'menu_lainnya.dart';
import 'pendaftaran.dart';
import 'skrining.dart';

/// Menjalankan aksi menu berdasarkan kode ('pp', 'ip', 'sk') atau tampilkan "belum tersedia".
void jalankanMenu(BuildContext context, String? aksi, {List<String> dariJejak = const ['Beranda']}) {
  switch (aksi) {
    case 'pp':
      bukaPendaftaran(context, dari: dariJejak);
    case 'ip':
      Navigator.push(context, MaterialPageRoute(builder: (_) => InfoPesertaPage(jejakAwal: dariJejak)));
    case 'sk':
      Navigator.push(context, MaterialPageRoute(builder: (_) => SkriningPage(jejakAwal: dariJejak)));
    default:
      belumTersedia(context);
  }
}

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});
  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  static const _bantuan = [
    'Tekan "Ambil Antrean" untuk mendaftar ke fasilitas kesehatan.',
    'Tekan kotak menu untuk membuka layanan.',
    'Menu lain ada di "Menu Lainnya".',
    'Gulir ke bawah untuk melihat Informasi; tekan ‹ › untuk berganti informasi.',
  ];
  final _scroll = ScrollController();
  final _cari = TextEditingController();
  bool _hint = true, _atas = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (!_scroll.hasClients) return;
      final p = _scroll.position;
      final h = p.maxScrollExtent > 40 && p.pixels < 60;
      final a = p.pixels > 200;
      if (h != _hint || a != _atas) setState(() { _hint = h; _atas = a; });
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scroll.hasClients ? _scroll.jumpTo(0) : null);
  }

  @override
  void dispose() { _scroll.dispose(); _cari.dispose(); super.dispose(); }

  String get _sapa {
    final h = DateTime.now().hour;
    if (h < 11) return 'Selamat pagi';
    if (h < 15) return 'Selamat siang';
    if (h < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final q = _cari.text.trim();
    final tiles = <(String, String, VoidCallback)>[
      ('Program JKN', 'Program', () => belumTersedia(context)),
      ('Riwayat Pelayanan', 'Riwayat', () => belumTersedia(context)),
      ('Info Peserta', 'Peserta', () => jalankanMenu(context, 'ip')),
      ('Telehealth', 'Telehealth', () => belumTersedia(context)),
      ('Tambah Peserta', 'PenambahanPeserta', () => belumTersedia(context)),
      ('Menu Lainnya', 'Lainnya', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MenuLainnyaPage()))),
    ];

    return Scaffold(
      backgroundColor: C.bg,
      body: Column(children: [
        // Header putih
        Container(
          decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Color(0x141B1F23), blurRadius: 8, offset: Offset(0, 2))]),
          padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 8, 16, 8),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x261B1F23), blurRadius: 6, offset: Offset(0, 2))]),
              child: Image.asset('assets/images/logo-mobile-jkn-launcher.png', width: 44, height: 44),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Mobile JKN', style: TextStyle(fontFamily: 'Montserrat', fontSize: 18, fontWeight: FontWeight.w700, color: C.navy))),
            Semantics(
              button: true, label: 'Bantuan', excludeSemantics: true,
              child: Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: C.n400, width: 2)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => tampilBantuan(context, _bantuan),
                  child: const SizedBox(
                    width: kTap, height: kTap,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.help_outline, color: C.blue, size: 28),
                      Text('Bantuan', style: TextStyle(fontFamily: 'Montserrat', fontSize: 16, fontWeight: FontWeight.w700, color: C.blue)),
                    ]),
                  ),
                ),
              ),
            ),
          ]),
        ),
        Expanded(
          child: Stack(children: [
            ListView(controller: _scroll, keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, padding: const EdgeInsets.fromLTRB(16, 16, 16, 24), children: [
              Text('$_sapa,', style: T.body.copyWith(fontSize: 18, fontWeight: FontWeight.w500, color: C.blue)),
              const SizedBox(height: 2),
              Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, children: [
                const Text('Siti Rahayu', style: TextStyle(fontFamily: 'Montserrat', fontSize: 28, fontWeight: FontWeight.w800, color: C.navy)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: C.green50, borderRadius: BorderRadius.circular(999), border: Border.all(color: C.green, width: 1.5)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.check_circle, size: 18, color: C.green),
                    const SizedBox(width: 6),
                    Text('Aktif', style: T.label.copyWith(color: C.green)),
                  ]),
                ),
              ]),
              const SizedBox(height: 16),
              KolomCari(controller: _cari, onChanged: (_) => setState(() {})),
              const SizedBox(height: 16),
              if (q.isNotEmpty) ...[
                Builder(builder: (_) {
                  final hasil = saring(q);
                  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(hasil.isEmpty ? 'Hasil pencarian' : '${hasil.length} layanan ditemukan', style: T.h2),
                    const SizedBox(height: 8),
                    hasilCari(context, hasil, const ['Beranda']),
                  ]);
                }),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.blue, width: 3)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(color: C.blue50, borderRadius: BorderRadius.circular(16)),
                        alignment: Alignment.center,
                        child: const Ikon('Antrean', size: 44),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Antrean Online', style: T.h2),
                          Text('Ambil nomor dari rumah, lalu ke fasilitas kesehatan.', style: T.bodyMuted),
                        ]),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    BigButton('Ambil Antrean', onTap: () => bukaPendaftaran(context)),
                  ]),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.82,
                  children: [for (final t in tiles) PetakLayanan(label: t.$1, ikon: t.$2, onTap: t.$3, hijau: t.$1 == 'Menu Lainnya')],
                ),
                const SizedBox(height: 20),
                const _Berita(),
                if (_atas) ...[
                  const SizedBox(height: 16),
                  Center(child: KembaliKeAtas(onTap: () => _scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut))),
                ],
              ],
            ]),
            if (_hint && q.isEmpty) const Positioned(left: 0, right: 0, bottom: 0, child: GulirHint()),
          ]),
        ),
        const _NavBawah(),
      ]),
    );
  }
}

class _Berita extends StatefulWidget {
  const _Berita();
  @override
  State<_Berita> createState() => _BeritaState();
}

class _BeritaState extends State<_Berita> {
  int i = 0;
  void _go(int d) => setState(() => i = (i + d + beritaList.length) % beritaList.length);

  Widget _panah(String label, IconData ic, int d) => Semantics(
        button: true, label: label, excludeSemantics: true,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(side: BorderSide(color: C.n400, width: 2)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _go(d),
            child: SizedBox(width: 56, height: 56, child: Icon(ic, color: C.blue, size: 30)),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final b = beritaList[i];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(child: Text('Informasi', style: T.h2)),
        _panah('Sebelumnya', Icons.chevron_left, -1),
        const SizedBox(width: 8),
        _panah('Berikutnya', Icons.chevron_right, 1),
      ]),
      const SizedBox(height: 12),
      Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: C.n200, width: 2)),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AspectRatio(aspectRatio: 1.6, child: Image.asset(b.$1, fit: BoxFit.cover, width: double.infinity)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(color: C.blue50, borderRadius: BorderRadius.circular(999)),
                child: Text(b.$3, style: T.label.copyWith(color: C.blue)),
              ),
              const SizedBox(height: 6),
              Text(b.$2, style: T.body.copyWith(fontWeight: FontWeight.w700)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var k = 0; k < beritaList.length; k++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: k == i ? 24 : 8, height: 8,
            decoration: BoxDecoration(color: k == i ? C.blue : C.n200, borderRadius: BorderRadius.circular(999)),
          ),
      ]),
    ]);
  }
}

class _NavBawah extends StatelessWidget {
  const _NavBawah();
  static const _item = [
    ('Beranda', Icons.home_outlined),
    ('Berita', Icons.article_outlined),
    ('Kartu', Icons.credit_card_outlined),
    ('FAQ', Icons.help_outline),
    ('Profil', Icons.person_outline),
  ];
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.n200))),
        child: SafeArea(
          top: false,
          child: Row(children: [
            for (var i = 0; i < _item.length; i++)
              Expanded(
                child: Semantics(
                  button: true, label: _item[i].$1, excludeSemantics: true,
                  child: InkWell(
                    onTap: i == 0 ? null : () => belumTersedia(context),
                    child: SizedBox(
                      height: kTap,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(
                          width: 64, height: 36,
                          decoration: BoxDecoration(color: i == 0 ? C.blue : Colors.transparent, borderRadius: BorderRadius.circular(999)),
                          child: Icon(_item[i].$2, size: 26, color: i == 0 ? Colors.white : C.n600),
                        ),
                        Text(_item[i].$1,
                            style: TextStyle(fontFamily: 'Montserrat', fontSize: 14, fontWeight: i == 0 ? FontWeight.w700 : FontWeight.w500, color: i == 0 ? C.blue : C.n600)),
                      ]),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      );
}
