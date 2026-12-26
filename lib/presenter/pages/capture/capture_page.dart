import 'dart:convert';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:expenses_app/data/mock/receipt_art.dart';
import 'package:expenses_app/domain/entities/receipt_draft.dart';
import 'package:expenses_app/injection_container.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../blocs/upload/upload_cubit.dart';
import '../../l10n/strings.dart';
import '../../motion/motion.dart';
import '../../motion/widgets.dart';
import '../../theme/app_theme.dart';
import '../../theme/palette.dart';
import '../../widgets/buttons.dart';
import '../../widgets/input_field.dart';
import '../../widgets/status_stamp.dart';
import '../../widgets/toast.dart';
import '../home/widgets/category.dart';
import '../login/login_page.dart' show failureText;

enum _Stage { aim, review, sending, done }

/// Snap a receipt, check it, send it. Uses the phone camera when there is
/// one, and a demo camera with a generated receipt when there isn't.
class CapturePage extends StatelessWidget {
  const CapturePage({super.key});

  /// Tests and the web preview skip the real camera.
  static bool forceDemoCamera = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<UploadCubit>(), child: const _CaptureView());
  }
}

class _CaptureView extends StatefulWidget {
  const _CaptureView();

  @override
  State<_CaptureView> createState() => _CaptureViewState();
}

class _Shot {
  _Shot({required this.bytes, required this.contentType, required this.filename, this.svg});
  final Uint8List bytes;
  final String contentType;
  final String filename;
  final String? svg;
}

class _CaptureViewState extends State<_CaptureView> with SingleTickerProviderStateMixin {
  CameraController? _camera;
  bool _demo = true;
  _Stage _stage = _Stage.aim;
  _Shot? _shot;
  late final AnimationController _flash = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  final _amount = TextEditingController();
  final _shop = TextEditingController();
  String _type = 'transport';
  final _form = GlobalKey<FormState>();

  late _DemoReceipt _demoReceipt = _DemoReceipt.random();

  @override
  void initState() {
    super.initState();
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    if (CapturePage.forceDemoCamera) return;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw StateError('no camera');
      final controller = CameraController(cameras.first, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _demo = false;
      });
    } catch (_) {
      if (mounted) setState(() => _demo = true);
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    _flash.dispose();
    _amount.dispose();
    _shop.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    HapticFeedback.mediumImpact();
    _flash.forward(from: 0);
    _Shot shot;
    if (!_demo && _camera != null) {
      try {
        final file = await _camera!.takePicture();
        shot = _Shot(bytes: await file.readAsBytes(), contentType: 'image/jpeg', filename: 'receipt.jpg');
      } catch (_) {
        return;
      }
    } else {
      final svg = _demoReceipt.svg;
      shot = _Shot(bytes: Uint8List.fromList(utf8.encode(svg)), contentType: 'image/svg+xml', filename: 'receipt.svg', svg: svg);
      _amount.text = '${_demoReceipt.amount}';
      _shop.text = _demoReceipt.shop;
      _type = _demoReceipt.type;
    }
    _show(shot);
  }

  Future<void> _pickFromGallery() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 85, maxWidth: 2000);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      _show(_Shot(bytes: bytes, contentType: file.mimeType ?? 'image/jpeg', filename: file.name.isEmpty ? 'receipt.jpg' : file.name));
    } catch (_) {
      // The picker is not on every platform; the camera still is.
    }
  }

  void _show(_Shot shot) {
    if (!mounted) return;
    setState(() {
      _shot = shot;
      _stage = _Stage.review;
    });
  }

  void _retake() {
    setState(() {
      _stage = _Stage.aim;
      _shot = null;
      if (_demo) _demoReceipt = _DemoReceipt.random();
    });
  }

  void _send() {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final shot = _shot!;
    setState(() => _stage = _Stage.sending);
    context.read<UploadCubit>().send(ReceiptDraft(
          bytes: shot.bytes,
          filename: shot.filename,
          contentType: shot.contentType,
          amount: int.tryParse(_amount.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0,
          shopName: _shop.text.trim(),
          type: _type,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final p = context.palette;
    const dark = Color(0xFF120E14);
    return BlocListener<UploadCubit, UploadState>(
      listener: (context, state) {
        if (state.status == UploadStatus.sent) {
          HapticFeedback.heavyImpact();
          setState(() => _stage = _Stage.done);
        } else if (state.status == UploadStatus.failed) {
          setState(() => _stage = _Stage.review);
          showToast(context, '${s.sendFailed}. ${failureText(s, state.failure)}', tone: ToastTone.bad);
        }
      },
      child: Scaffold(
        backgroundColor: dark,
        resizeToAvoidBottomInset: true,
        body: Stack(
          children: [
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Row(
                      children: [
                        RoundIconButton(
                          icon: Icons.close_rounded,
                          bg: Colors.white.withValues(alpha: 0.1),
                          fg: Colors.white,
                          onTap: () => Navigator.of(context).pop(_stage == _Stage.done),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SoftSwitcher(
                            child: Text(
                              switch (_stage) {
                                _Stage.aim => s.placeReceipt,
                                _Stage.review => s.checkReceipt,
                                _Stage.sending => s.sending,
                                _Stage.done => s.sent,
                              },
                              key: ValueKey(_stage),
                              style: T.section(p).copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                        if (_demo && _stage == _Stage.aim)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: p.saffron.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(s.demoCamera, style: T.small(p).copyWith(color: p.saffron, fontWeight: FontWeight.w600)),
                          ),
                      ],
                    ),
                  ),
                  Expanded(child: _viewport(context)),
                  AnimatedSize(
                    duration: Motion.page,
                    curve: Motion.fluid,
                    alignment: Alignment.topCenter,
                    child: _bottom(context),
                  ),
                ],
              ),
            ),
            // The white blink of the shutter.
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _flash,
                builder: (context, _) => Container(
                  color: Colors.white.withValues(alpha: (1 - Motion.enter.transform(_flash.value)) * (_flash.isAnimating ? 0.85 : 0)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _viewport(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final reviewing = _stage != _Stage.aim;
    return AnimatedPadding(
      duration: Motion.page,
      curve: Motion.fluid,
      padding: reviewing ? const EdgeInsets.fromLTRB(48, 6, 48, 14) : const EdgeInsets.fromLTRB(16, 6, 16, 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: Motion.page,
            curve: Motion.fluid,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(reviewing ? 26 : 34),
              color: const Color(0xFF241D27),
              boxShadow: reviewing ? [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 40, offset: const Offset(0, 20))] : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: SizedBox.expand(
              child: AnimatedSwitcher(
                duration: Motion.medium,
                child: reviewing && _shot != null
                    ? _ShotView(key: const ValueKey('shot'), shot: _shot!)
                    : (!_demo && _camera != null
                        ? FittedBox(
                            key: const ValueKey('cam'),
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: _camera!.value.previewSize?.height ?? 1080,
                              height: _camera!.value.previewSize?.width ?? 1920,
                              child: CameraPreview(_camera!),
                            ),
                          )
                        : _DemoScene(key: ValueKey(_demoReceipt.svg.hashCode), receipt: _demoReceipt)),
              ),
            ),
          ),
          if (_stage == _Stage.aim) const Positioned.fill(child: _Viewfinder()),
          if (_stage == _Stage.sending)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  color: Colors.black.withValues(alpha: 0.35),
                ),
                child: const Center(child: _UploadPulse()),
              ),
            ),
          if (_stage == _Stage.done)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Motion.pop,
              builder: (context, t, child) => Opacity(
                opacity: t.clamp(0, 1),
                child: Transform.scale(scale: 1.8 - 0.8 * t, child: child),
              ),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: p.surface.withValues(alpha: 0.92), shape: BoxShape.circle),
                child: InkStamp(status: 'accept', size: 120, label: s.stepSent),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bottom(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    switch (_stage) {
      case _Stage.aim:
        return Padding(
          key: const ValueKey('aim'),
          padding: const EdgeInsets.fromLTRB(28, 6, 28, 22),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SideAction(icon: Icons.photo_library_rounded, label: s.gallery, onTap: _pickFromGallery),
              _Shutter(onTap: _capture),
              const SizedBox(width: 64),
            ],
          ),
        );
      case _Stage.review:
      case _Stage.sending:
        final sending = _stage == _Stage.sending;
        return Container(
          key: const ValueKey('form'),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: EdgeInsets.fromLTRB(20, 20, 20, 16 + MediaQuery.viewInsetsOf(context).bottom * 0),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InputField(
                        controller: _amount,
                        label: s.amount,
                        icon: Icons.currency_yen_rounded,
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? s.amount : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InputField(controller: _shop, label: s.shopName, icon: Icons.storefront_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final t in categoryKeys)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: Pressable(
                            scale: 0.94,
                            onTap: () => setState(() => _type = t),
                            child: AnimatedContainer(
                              duration: Motion.medium,
                              curve: Motion.fluid,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: _type == t ? categoryColor(p, t).withValues(alpha: 0.16) : p.paper,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: _type == t ? categoryColor(p, t) : p.line),
                              ),
                              child: Row(children: [
                                Icon(categoryIcon(t), size: 16, color: categoryColor(p, t)),
                                const SizedBox(width: 6),
                                Text(s.category(t),
                                    style: T.label(p).copyWith(
                                        color: _type == t ? p.ink : p.inkSoft,
                                        fontWeight: _type == t ? FontWeight.w600 : FontWeight.w500)),
                              ]),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    SoftButton(label: s.retake, icon: Icons.refresh_rounded, onTap: sending ? null : _retake),
                    const SizedBox(width: 10),
                    Expanded(child: PrimaryButton(label: s.send, icon: Icons.send_rounded, loading: sending, onTap: _send)),
                  ],
                ),
              ],
            ),
          ),
        );
      case _Stage.done:
        return Container(
          key: const ValueKey('done'),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaggerIn(child: Text(s.sent, textAlign: TextAlign.center, style: T.title(p))),
              const SizedBox(height: 4),
              StaggerIn(index: 1, child: Text(s.sentHint, textAlign: TextAlign.center, style: T.label(p))),
              const SizedBox(height: 18),
              StaggerIn(
                index: 2,
                child: Row(
                  children: [
                    Expanded(
                      child: SoftButton(
                        label: s.another,
                        icon: Icons.add_a_photo_rounded,
                        onTap: () {
                          context.read<UploadCubit>().reset();
                          _amount.clear();
                          _shop.clear();
                          _retake();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: PrimaryButton(label: s.backHome, onTap: () => Navigator.of(context).pop(true))),
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _ShotView extends StatelessWidget {
  const _ShotView({super.key, required this.shot});

  final _Shot shot;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF2C2430),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: shot.svg != null
            ? SvgPicture.string(shot.svg!, fit: BoxFit.contain)
            : Image.memory(shot.bytes, fit: BoxFit.contain, gaplessPlayback: true),
      ),
    );
  }
}

/// A generated receipt for the demo camera.
class _DemoReceipt {
  _DemoReceipt(this.shop, this.type, this.amount, this.items, this.seed);

  factory _DemoReceipt.random() {
    final r = math.Random();
    const options = [
      ('Umi Ramen', 'meals', ['Shoyu ramen', 'Gyoza', 'Green tea']),
      ('Hikari Taxi', 'transport', ['Fare', 'Night surcharge']),
      ('Kami Stationery', 'supplies', ['Notebook A5', 'Gel pens x5', 'Sticky notes']),
      ('Sakura Cafe', 'meals', ['Matcha latte', 'Cheesecake']),
    ];
    final o = options[r.nextInt(options.length)];
    final amount = (600 + r.nextInt(3400)) ~/ 10 * 10;
    return _DemoReceipt(o.$1, o.$2, amount, o.$3, r.nextInt(1 << 30));
  }

  final String shop;
  final String type;
  final int amount;
  final List<String> items;
  final int seed;

  late final String svg = () {
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    return receiptSvg(
      id: 'new${seed.toRadixString(36)}',
      shop: shop,
      date: '${now.year}-${two(now.month)}-${two(now.day)}  ${two(now.hour)}:${two(now.minute)}',
      amount: amount,
      items: items,
      seed: seed,
    );
  }();
}

/// A dark desk with the demo receipt resting on it, breathing slightly.
class _DemoScene extends StatelessWidget {
  const _DemoScene({super.key, required this.receipt});

  final _DemoReceipt receipt;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.2),
          radius: 1.1,
          colors: [Color(0xFF4A3A44), Color(0xFF1A1419)],
        ),
      ),
      child: Breathing(
        period: const Duration(milliseconds: 3600),
        builder: (context, t) => Center(
          child: Transform.rotate(
            angle: -0.05 + 0.02 * t,
            child: Transform.scale(
              scale: 0.98 + 0.02 * t,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 60, vertical: 40),
                decoration: BoxDecoration(
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 30, offset: const Offset(0, 18))],
                ),
                child: SvgPicture.string(receipt.svg, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Corner brackets that breathe, and a soft scan line moving through.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IgnorePointer(
      child: Breathing(
        period: const Duration(milliseconds: 2200),
        builder: (context, t) => CustomPaint(painter: _FinderPainter(t, p.saffron)),
      ),
    );
  }
}

class _FinderPainter extends CustomPainter {
  _FinderPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = 34.0 - 6 * t;
    final rect = Rect.fromLTRB(inset, inset + 20, size.width - inset, size.height - inset - 20);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    const len = 30.0;
    const r = 18.0;
    for (final (corner, dx, dy) in [
      (rect.topLeft, 1.0, 1.0),
      (rect.topRight, -1.0, 1.0),
      (rect.bottomLeft, 1.0, -1.0),
      (rect.bottomRight, -1.0, -1.0),
    ]) {
      final path = Path()
        ..moveTo(corner.dx, corner.dy + dy * (len + r))
        ..lineTo(corner.dx, corner.dy + dy * r)
        ..quadraticBezierTo(corner.dx, corner.dy, corner.dx + dx * r, corner.dy)
        ..lineTo(corner.dx + dx * (len + r), corner.dy);
      canvas.drawPath(path, paint);
    }
    final y = rect.top + rect.height * t;
    final scan = Paint()
      ..shader = LinearGradient(colors: [color.withValues(alpha: 0), color.withValues(alpha: 0.8), color.withValues(alpha: 0)])
          .createShader(Rect.fromLTWH(rect.left, y, rect.width, 2));
    canvas.drawRect(Rect.fromLTWH(rect.left + 12, y, rect.width - 24, 2), scan);
  }

  @override
  bool shouldRepaint(_FinderPainter old) => old.t != t;
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: S.of(context).capture,
      child: Pressable(
        onTap: onTap,
        scale: 0.88,
        child: Container(
          width: 82,
          height: 82,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)),
          child: const DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white)),
        ),
      ),
    );
  }
}

class _SideAction extends StatelessWidget {
  const _SideAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: 64,
      child: Pressable(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 6),
            Text(label, style: T.small(p).copyWith(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

/// Three soft rings that expand while the receipt goes up.
class _UploadPulse extends StatelessWidget {
  const _UploadPulse();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Breathing(
      period: const Duration(milliseconds: 900),
      builder: (context, t) => Stack(
        alignment: Alignment.center,
        children: [
          for (var i = 0; i < 3; i++)
            Container(
              width: 70 + 26.0 * i + 12 * t,
              height: 70 + 26.0 * i + 12 * t,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.35 - i * 0.1), width: 1.5),
              ),
            ),
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(color: p.saffron, shape: BoxShape.circle),
            child: Transform.translate(
              offset: Offset(0, -3 * t),
              child: const Icon(Icons.arrow_upward_rounded, color: Color(0xFF3B2410), size: 30),
            ),
          ),
        ],
      ),
    );
  }
}
