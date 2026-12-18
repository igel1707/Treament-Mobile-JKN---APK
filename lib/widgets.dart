import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'theme.dart';

class Ikon extends StatelessWidget {
  final String name;
  final double size;
  const Ikon(this.name, {super.key, this.size = 48});
  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/icons/Ikon$name.svg', width: size, height: size);
}

enum Gaya { primary, outline, danger, dangerOutline, grey, off }

class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Gaya gaya;
  final Widget? leading;
  const BigButton(this.label, {super.key, this.onTap, this.gaya = Gaya.primary, this.leading});

  @override
  Widget build(BuildContext context) {
    final off = onTap == null;
    Color bg, fg, border;
    switch (gaya) {
      case Gaya.primary:
        bg = off ? C.n200 : C.blue; fg = off ? C.n600 : Colors.white; border = bg;
      case Gaya.outline:
        bg = Colors.white; fg = C.blue; border = C.blue;
      case Gaya.danger:
        bg = C.red; fg = Colors.white; border = C.red;
      case Gaya.dangerOutline:
        bg = Colors.white; fg = C.red; border = C.red;
      case Gaya.grey:
        bg = C.n200; fg = C.n900; border = C.n200;
      case Gaya.off:
        bg = C.n200; fg = C.n600; border = C.n200;
    }
    return Semantics(
      button: true,
      enabled: !off,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: border, width: 2)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kTap),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 8)],
                  Flexible(child: Text(label, textAlign: TextAlign.center, style: T.btn.copyWith(color: fg))),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final bool ok;
  final bool dot;
  const StatusBadge(this.label, {super.key, this.ok = true, this.dot = false});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: ok ? C.green50 : C.red50, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (dot)
            Icon(Icons.circle, size: 8, color: ok ? C.green : C.red)
          else
            Icon(ok ? Icons.check_circle : Icons.cancel, size: 18, color: ok ? C.green : C.red),
          SizedBox(width: dot ? 5 : 6),
          Text(label, style: T.label.copyWith(color: ok ? C.green : C.red)),
        ]),
      );
}

/// Bingkai layar bagian dalam: header putih, tombol "Kembali" berlabel teks,
/// jejak (breadcrumb), judul biru, isi yang bisa digulir (dengan petunjuk
/// "Gulir ke bawah"), dan footer tetap.
class ScreenFrame extends StatefulWidget {
  final String title;
  final List<String> jejak;
  final VoidCallback onBack;
  final List<Widget> children;
  final Widget? footer;
  final ScrollController? controller;
  const ScreenFrame({
    super.key,
    required this.title,
    required this.onBack,
    required this.children,
    this.jejak = const [],
    this.footer,
    this.controller,
  });

  @override
  State<ScreenFrame> createState() => _ScreenFrameState();
}

class _ScreenFrameState extends State<ScreenFrame> {
  late final ScrollController _c = widget.controller ?? ScrollController();
  bool _hint = false;
  bool _atas = false;
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  void _onScroll() {
    if (!_c.hasClients) return;
    final p = _c.position;
    final bisa = p.maxScrollExtent > 40;
    final hint = bisa && p.pixels < 60;
    final atas = p.pixels > 40;
    final gulir = p.pixels > 0;
    if (hint != _hint || atas != _atas || gulir != _scrolled) setState(() { _hint = hint; _atas = atas; _scrolled = gulir; });
  }

  @override
  void dispose() {
    _c.removeListener(_onScroll);
    if (widget.controller == null) _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final j0 = widget.jejak;
    final jejak = j0.length > 3 ? [j0.first, '…', ...j0.sublist(j0.length - 2)] : j0;
    const garis = BorderSide(color: C.divider, width: 2);
    return Scaffold(
      backgroundColor: C.bg,
      body: Column(children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(color: Colors.white, border: Border(bottom: _scrolled ? garis : BorderSide.none)),
          padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 8, 24, _scrolled ? 12 : 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Semantics(
                button: true,
                label: 'Kembali',
                excludeSemantics: true,
                child: Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: C.blue, width: 2)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: widget.onBack,
                    child: SizedBox(
                      height: kTap,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 28, 0),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.chevron_left, color: C.blue, size: 28),
                          const SizedBox(width: 8),
                          Text('Kembali', style: T.btn.copyWith(color: C.blue)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (jejak.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 4, children: [
                for (var i = 0; i < jejak.length; i++) ...[
                  Text(jejak[i],
                      style: T.bodyMuted.copyWith(
                          color: C.n700, fontWeight: i == jejak.length - 1 ? FontWeight.w700 : FontWeight.w500)),
                  if (i != jejak.length - 1)
                    const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Text('›', style: TextStyle(color: C.n600, fontSize: 16))),
                ],
              ]),
            ],
          ]),
        ),
        Expanded(
          child: Stack(children: [
            NotificationListener<ScrollMetricsNotification>(
              onNotification: (_) {
                WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) _onScroll(); });
                return false;
              },
              child: ListView(
              controller: _c,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.zero,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
                    border: Border(bottom: _scrolled ? BorderSide.none : garis),
                  ),
                  child: Text(widget.title, style: T.title.copyWith(color: C.blue, fontSize: 24, height: 1.5)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    ...widget.children,
                    if (_atas) ...[
                      const SizedBox(height: 16),
                      Center(child: KembaliKeAtas(onTap: () => _c.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut))),
                      const SizedBox(height: 8),
                    ],
                  ]),
                ),
              ],
              ),
            ),
            if (_hint)
              const Positioned(left: 0, right: 0, bottom: 0, child: GulirHint()),
          ]),
        ),
        if (widget.footer != null)
          Container(
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: C.n200, width: 2))),
            padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + MediaQuery.of(context).padding.bottom),
            child: widget.footer,
          ),
      ]),
    );
  }
}

/// Petunjuk "Gulir ke bawah" di dasar area isi, hilang setelah digulir.
class GulirHint extends StatelessWidget {
  const GulirHint({super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          height: 44,
          decoration: const BoxDecoration(
            color: C.blue50,
            border: Border.symmetric(horizontal: BorderSide(color: C.blueBorder)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.keyboard_arrow_down, color: Color(0xFF064A73), size: 24),
            const SizedBox(width: 4),
            Text('Gulir ke bawah', style: T.label.copyWith(color: const Color(0xFF064A73), fontSize: 16, height: 1)),
          ]),
        ),
      );
}

class KembaliKeAtas extends StatelessWidget {
  final VoidCallback onTap;
  const KembaliKeAtas({super.key, required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Kembali ke atas',
        excludeSemantics: true,
        child: Material(
          color: C.blue50,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 28, 12),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 64, height: 64,
                  decoration: const BoxDecoration(color: C.blue, shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_upward, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Text('Kembali ke atas', style: T.btn.copyWith(color: C.blue900, fontSize: 16)),
              ]),
            ),
          ),
        ),
      );
}

class Kartu extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? border;
  const Kartu({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color, this.border});
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border ?? C.n200, width: 2),
        ),
        child: child,
      );
}

/// Kolom isian yang dipilih lewat sheet (tanpa mengetik).
class PickField extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback? onTap;
  final bool error;
  final String? errorText;
  final bool readOnly;
  final Widget? leading;
  const PickField({
    super.key,
    required this.label,
    required this.value,
    required this.placeholder,
    this.onTap,
    this.error = false,
    this.errorText,
    this.readOnly = false,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final filled = value != null;
    final bc = error ? C.red : (readOnly ? C.n200 : (filled ? C.blue : const Color(0xFF5E92BD)));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: T.label),
      const SizedBox(height: 8),
      Semantics(
        button: !readOnly,
        label: '$label: ${value ?? placeholder}',
        excludeSemantics: true,
        child: Material(
          color: readOnly ? C.n100 : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: bc, width: error ? 3 : 2)),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: readOnly ? null : onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kTap),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                child: Row(children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 12)],
                  Expanded(
                    child: Text(value ?? placeholder,
                        style: T.body.copyWith(
                            color: filled ? C.n900 : C.n600, fontWeight: filled ? FontWeight.w600 : FontWeight.w400)),
                  ),
                  Icon(readOnly ? Icons.lock_outline : Icons.keyboard_arrow_down, color: C.n600, size: 28),
                ]),
              ),
            ),
          ),
        ),
      ),
      if (error && errorText != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(children: [
            const Icon(Icons.error, color: C.red, size: 20),
            const SizedBox(width: 6),
            Expanded(child: Text(errorText!, style: T.bodyMuted.copyWith(color: C.red, fontWeight: FontWeight.w600))),
          ]),
        ),
    ]);
  }
}

/// Sheet bawah berisi pilihan, ditutup lewat satu tombol "Tutup".
Future<int?> showOptionSheet(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<Widget> Function(int i) itemBuilder,
  required int count,
  bool Function(int i)? enabled,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.88),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.n200, width: 2))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(child: Container(width: 48, height: 6, decoration: BoxDecoration(color: const Color(0xFFB8C0C7), borderRadius: BorderRadius.circular(3)))),
              const SizedBox(height: 4),
              Text(title, style: T.h2.copyWith(height: 1.5)),
              if (subtitle != null) Text(subtitle, style: T.body.copyWith(color: C.n700)),
            ]),
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              itemCount: count,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final on = enabled?.call(i) ?? true;
                return Material(
                  color: on ? Colors.white : C.n100,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14), side: BorderSide(color: on ? const Color(0xFF5E92BD) : C.n200, width: 2)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: on ? () => Navigator.pop(ctx, i) : null,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: kTap),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Column(
                              mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: itemBuilder(i)),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.n200, width: 2))),
            child: BigButton('Tutup', gaya: Gaya.grey, onTap: () => Navigator.pop(ctx)),
          ),
        ]),
      ),
    ),
  );
}

/// Sheet pilihan teks sederhana.
Future<int?> pilihTeks(BuildContext context, String title, List<String> opsi, {String? subtitle, int? terpilih}) =>
    showOptionSheet(
      context,
      title: title,
      subtitle: subtitle,
      count: opsi.length,
      itemBuilder: (i) => [
        Row(children: [
          Expanded(child: Text(opsi[i], style: T.body.copyWith(fontWeight: i == terpilih ? FontWeight.w700 : FontWeight.w600, color: C.n900))),
          const SizedBox(width: 12),
          TitikPilih(i == terpilih),
        ]),
      ],
    );

class AksiDialog {
  final String label;
  final Gaya gaya;
  final VoidCallback? onTap;
  const AksiDialog(this.label, {this.gaya = Gaya.primary, this.onTap});
}

/// Dialog dengan judul jelas, pesan penjelas, aksi utama di atas dan alternatif di bawah.
Future<void> tampilDialog(
  BuildContext context, {
  required String judul,
  required String pesan,
  bool bahaya = false,
  String? ikon,
  Widget? isi,
  required List<AksiDialog> aksi,
}) {
  return showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(
            child: Container(
              width: 72, height: 72,
              decoration: BoxDecoration(color: bahaya ? C.red50 : C.blue50, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: ikon != null
                  ? Ikon(ikon, size: 44)
                  : Icon(bahaya ? Icons.error_outline : Icons.info_outline, size: 40, color: bahaya ? C.red : C.blue),
            ),
          ),
          const SizedBox(height: 12),
          Text(judul, textAlign: TextAlign.center, style: T.h2.copyWith(height: 1.5)),
          const SizedBox(height: 12),
          Text(pesan, textAlign: TextAlign.center, style: T.body.copyWith(color: C.n700)),
          if (isi != null) ...[const SizedBox(height: 12), isi],
          const SizedBox(height: 20),
          for (var i = 0; i < aksi.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            BigButton(aksi[i].label, gaya: aksi[i].gaya, onTap: () {
              Navigator.pop(ctx);
              aksi[i].onTap?.call();
            }),
          ],
        ]),
      ),
    ),
  );
}

/// Layar memuat yang menjelaskan apa yang sedang terjadi.
Future<void> jalankanDenganMuat(BuildContext context, String judul, Future<void> Function() kerja) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(alignment: Alignment.center, children: [
              const SizedBox(
                  width: 112,
                  height: 112,
                  child: CircularProgressIndicator(strokeWidth: 6, color: C.blue, backgroundColor: C.blue50, value: null)),
              ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.asset('assets/images/logo-mobile-jkn-launcher.png', width: 72, height: 72)),
            ]),
            const SizedBox(height: 16),
            Text(judul, textAlign: TextAlign.center, style: T.h2.copyWith(fontSize: 18, height: 1.5)),
            const SizedBox(height: 4),
            Text('Mohon tunggu sebentar. Jangan tutup aplikasi.', textAlign: TextAlign.center, style: T.body.copyWith(color: C.n700)),
          ]),
        ),
      ),
    ),
  );
  await kerja();
  if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
}

Future<void> tampilBantuan(BuildContext context, List<String> butir) => showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Bantuan', style: T.h2),
            const SizedBox(height: 12),
            for (final b in butir)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.only(top: 6, right: 10), child: Icon(Icons.circle, size: 8, color: C.blue)),
                  Expanded(child: Text(b, style: T.body)),
                ]),
              ),
            Text('Butuh bantuan lain? Hubungi Care Center BPJS Kesehatan 165.', style: T.bodyMuted),
            const SizedBox(height: 16),
            BigButton('Tutup', gaya: Gaya.grey, onTap: () => Navigator.pop(ctx)),
          ]),
        ),
      ),
    );

/// Dialog standar untuk layanan yang belum tersedia di prototipe.
Future<void> belumTersedia(BuildContext context) => tampilDialog(
      context,
      judul: 'Layanan Belum Tersedia',
      pesan: 'Layanan ini belum ada di prototipe treatment. Silakan pilih layanan lain.',
      aksi: [const AksiDialog('Tutup', gaya: Gaya.primary)],
    );

/// Penanda pilihan (lingkaran 28 dp, centang saat terpilih).
class TitikPilih extends StatelessWidget {
  final bool pilih;
  const TitikPilih(this.pilih, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 28, height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pilih ? C.blue : Colors.white,
          border: Border.all(color: pilih ? C.blue : C.n400, width: 2),
        ),
        child: pilih ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
      );
}

/// Dialog sukses (lingkaran hijau + centang) yang tertutup sendiri.
Future<void> tampilSukses(BuildContext context, String judul, String pesan,
    {Duration durasi = const Duration(milliseconds: 1900)}) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
          child: Semantics(
            liveRegion: true,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 96, height: 96,
                decoration: const BoxDecoration(color: C.green, shape: BoxShape.circle),
                child: const Icon(Icons.check, color: Colors.white, size: 56),
              ),
              const SizedBox(height: 12),
              Text(judul, textAlign: TextAlign.center, style: T.h2.copyWith(height: 1.5)),
              const SizedBox(height: 12),
              Text(pesan, textAlign: TextAlign.center, style: T.body.copyWith(color: C.n700)),
            ]),
          ),
        ),
      ),
    ),
  );
  await Future.delayed(durasi);
  if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
}
