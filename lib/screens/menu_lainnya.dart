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

/// Petak layanan khusus halaman Menu Lainnya (tinggi tetap 140, label 16 sp).
class _PetakMenu extends StatelessWidget {
  final String label, ikon;
  final VoidCallback onTap;
  const _PetakMenu({required this.label, required this.ikon, required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: C.n400, width: 1.5)),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: 48, height: 48,
                  decoration: const BoxDecoration(color: C.blue50, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Ikon(ikon, size: 34),
                ),
                const SizedBox(height: 4),
                Text(label,
                    textAlign: TextAlign.center,
                    style: T.body.copyWith(fontWeight: FontWeight.w600, letterSpacing: -0.3, color: C.n900)),
              ]),
            ),
          ),
        ),
      );
}

class MenuLainnyaPage extends StatelessWidget {
  const MenuLainnyaPage({super.key});
  static const _jejak = ['Beranda', 'Menu Lainnya'];

  Widget _judul(String teks, int n, {double ukuran = 20}) => Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(teks, style: T.h2.copyWith(fontSize: ukuran, height: 1.5))),
          const SizedBox(width: 8),
          Text('$n layanan', style: T.bodyMuted),
        ],
      );

  Widget _grid(BuildContext context, List<Layanan> items) => GridView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, mainAxisExtent: 140),
        itemCount: items.length,
        itemBuilder: (_, i) => _PetakMenu(
            label: items[i].$1, ikon: items[i].$2, onTap: () => jalankanMenu(context, items[i].$3, dariJejak: _jejak)),
      );

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      title: 'Menu Lainnya',
      jejak: _jejak,
      onBack: () => Navigator.pop(context),
      children: [
        _judul('Layanan Teratas', layananTop.length),
        const SizedBox(height: 10),
        _grid(context, layananTop),
        const SizedBox(height: 18),
        // Pemisah selebar layar antara dua bagian.
        LayoutBuilder(
          builder: (_, c) => SizedBox(
            height: 6,
            child: OverflowBox(
              minWidth: c.maxWidth + 48,
              maxWidth: c.maxWidth + 48,
              child: Container(height: 6, color: C.n200),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Layanan Lainnya', style: T.h2.copyWith(height: 1.5)),
        for (final g in layananGrup) ...[
          const SizedBox(height: 16),
          _judul(g.$1, g.$2.length, ukuran: 18),
          const SizedBox(height: 10),
          _grid(context, g.$2),
        ],
      ],
    );
  }
}
