import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'beranda.dart';

/// Petak layanan: ikon dalam lingkaran biru muda + label.
class PetakLayanan extends StatelessWidget {
  final String label, ikon;
  final VoidCallback onTap;
  final double ikonSize;
  final bool hijau;
  const PetakLayanan({super.key, required this.label, required this.ikon, required this.onTap, this.ikonSize = 34, this.hijau = false});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: C.n400, width: 2)),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(color: hijau ? C.green50 : C.blue50, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Ikon(ikon, size: ikonSize),
                ),
                const SizedBox(height: 8),
                Text(label, textAlign: TextAlign.center, style: T.label.copyWith(color: C.n900, fontSize: 16, height: 1.25)),
              ]),
            ),
          ),
        ),
      );
}

/// Kolom cari layanan (mengetik untuk menyaring).
class KolomCari extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const KolomCari({super.key, required this.controller, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final aktif = controller.text.trim().isNotEmpty;
    return Container(
      height: kTap,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: aktif ? C.blue : C.n400, width: aktif ? 3 : 2),
        boxShadow: const [BoxShadow(color: Color(0x1A1B1F23), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Row(children: [
        const SizedBox(width: 14),
        Container(
          width: 44, height: 44,
          decoration: const BoxDecoration(color: C.blue50, shape: BoxShape.circle),
          child: const Icon(Icons.search, color: C.blue, size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: T.bodyMuted.copyWith(color: C.n900),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Cari layanan, misal: Antrean',
              hintStyle: TextStyle(fontFamily: 'Montserrat', fontSize: 16, color: C.n600),
            ),
          ),
        ),
        if (aktif)
          IconButton(
            tooltip: 'Hapus pencarian',
            iconSize: 28,
            onPressed: () { controller.clear(); onChanged(''); },
            icon: const Icon(Icons.close, color: C.n600),
          ),
      ]),
    );
  }
}

List<Layanan> saring(String q) {
  final k = q.trim().toLowerCase();
  if (k.isEmpty) return [];
  return semuaLayanan.where((x) => ('${x.$1} ${x.$4}').toLowerCase().contains(k)).toList();
}

Widget hasilCari(BuildContext context, List<Layanan> hasil, List<String> jejak) {
  if (hasil.isEmpty) {
    return Kartu(
      child: Column(children: [
        const Icon(Icons.search_off, size: 40, color: C.n400),
        const SizedBox(height: 8),
        Text('Layanan tidak ditemukan', style: T.h2, textAlign: TextAlign.center),
        const SizedBox(height: 4),
        Text('Coba kata lain, misal: antrean, iuran, atau kartu.', style: T.bodyMuted, textAlign: TextAlign.center),
      ]),
    );
  }
  return GridView.count(
    crossAxisCount: 3,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 10,
    crossAxisSpacing: 10,
    childAspectRatio: 0.82,
    children: [
      for (final m in hasil) PetakLayanan(label: m.$1, ikon: m.$2, onTap: () => jalankanMenu(context, m.$3, dariJejak: jejak)),
    ],
  );
}

class MenuLainnyaPage extends StatefulWidget {
  const MenuLainnyaPage({super.key});
  @override
  State<MenuLainnyaPage> createState() => _MenuLainnyaPageState();
}

class _MenuLainnyaPageState extends State<MenuLainnyaPage> {
  final _c = TextEditingController();
  static const _jejak = ['Beranda', 'Menu Lainnya'];

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  Widget _grid(List<Layanan> items) => GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.82,
        children: [
          for (final m in items) PetakLayanan(label: m.$1, ikon: m.$2, onTap: () => jalankanMenu(context, m.$3, dariJejak: _jejak)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final q = _c.text.trim();
    final hasil = saring(q);
    return ScreenFrame(
      title: 'Menu Lainnya',
      jejak: _jejak,
      onBack: () => Navigator.pop(context),
      children: [
        KolomCari(controller: _c, onChanged: (_) => setState(() {})),
        const SizedBox(height: 20),
        if (q.isNotEmpty) ...[
          Text(hasil.isEmpty ? 'Hasil pencarian' : '${hasil.length} layanan ditemukan', style: T.h2),
          const SizedBox(height: 8),
          hasilCari(context, hasil, _jejak),
        ] else ...[
          Text('Layanan Teratas', style: T.h2),
          const SizedBox(height: 8),
          _grid(layananTop),
          const SizedBox(height: 20),
          Text('Layanan Lainnya', style: T.h2),
          for (final g in layananGrup) ...[
            const SizedBox(height: 12),
            Text(g.$1, style: T.label.copyWith(color: C.blue, fontSize: 18)),
            const SizedBox(height: 8),
            _grid(g.$2),
          ],
        ],
      ],
    );
  }
}
