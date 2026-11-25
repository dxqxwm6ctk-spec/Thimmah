import 'dart:io';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import 'receipt_review_screen.dart';

/// شاشة تصوير الفاتورة — الشاشة الوحيدة بالتطبيق اللي تضل داكنة دايماً
/// بغض النظر عن وضع التطبيق (فاتح/داكن)، متل واجهة كاميرا حقيقية.
///
/// [transactionId] لو انفتحت هالشاشة لإضافة صفحة ثانية لعملية موجودة
/// أصلاً (من شاشة تفاصيل العملية) — بتُمرَّر للمراجعة وبتتخطى حفظ عملية
/// جديدة، بس تضيف فاتورة مربوطة بنفس العملية.
class ReceiptCaptureScreen extends ConsumerStatefulWidget {
  const ReceiptCaptureScreen({super.key, this.transactionId});
  final String? transactionId;

  @override
  ConsumerState<ReceiptCaptureScreen> createState() => _ReceiptCaptureScreenState();
}

class _ReceiptCaptureScreenState extends ConsumerState<ReceiptCaptureScreen> {
  CameraController? _controller;
  Future<void>? _initializeFuture;
  bool _flashOn = false;
  bool _multiPage = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializeFuture = _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'ما في كاميرا متاحة على هالجهاز');
        return;
      }
      final controller = CameraController(cameras.first, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذّر فتح الكاميرا — تأكّد من إذن الوصول لها');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null) return;
    final next = !_flashOn;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      setState(() => _flashOn = next);
    } catch (_) {
      // بعض الأجهزة بلا فلاش — نتجاهل الفشل بهدوء.
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || controller.value.isTakingPicture) return;
    try {
      final file = await controller.takePicture();
      _goToProcessing(File(file.path));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر التقاط الصورة، حاول مرة ثانية')));
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) _goToProcessing(File(picked.path));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر فتح معرض الصور')));
    }
  }

  void _goToProcessing(File imageFile) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptProcessingScreen(imageFile: imageFile, transactionId: widget.transactionId)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0D0C0A),
    body: SafeArea(
      child: Column(children: [
        _header(context),
        Expanded(child: _viewfinder(context)),
        const SizedBox(height: 14),
        _modeToggle(),
        const SizedBox(height: 18),
        _captureBar(context),
        const SizedBox(height: 12),
      ]),
    ),
  );

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.close, color: Colors.white)),
      const Expanded(child: Text('تصوير فاتورة', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16))),
      IconButton(onPressed: _toggleFlash, icon: Icon(_flashOn ? Icons.flash_on : Icons.flash_off, color: Colors.white)),
    ]),
  );

  Widget _viewfinder(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(fit: StackFit.expand, children: [
        Container(color: const Color(0xFF1A1815)),
        FutureBuilder<void>(
          future: _initializeFuture,
          builder: (context, snapshot) {
            if (_error != null) {
              return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70))));
            }
            final controller = _controller;
            if (snapshot.connectionState != ConnectionState.done || controller == null || !controller.value.isInitialized) {
              return const Center(child: CircularProgressIndicator(color: Colors.white70));
            }
            return CameraPreview(controller);
          },
        ),
        const _CornerBrackets(),
        Positioned(
          bottom: 18,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xB80D0C0A), borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
              child: const Text('أبقِ الفاتورة كاملة داخل الإطار', style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
          ),
        ),
      ]),
    ),
  );

  Widget _modeToggle() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      _modePill('فاتورة واحدة', selected: !_multiPage, onTap: () => setState(() => _multiPage = false)),
      const SizedBox(width: 10),
      _modePill('عدّة صفحات', selected: _multiPage, onTap: () => setState(() => _multiPage = true)),
    ]),
  );

  Widget _modePill(String label, {required bool selected, required VoidCallback onTap}) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? AppTheme.darkBrass : Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        border: Border.all(color: AppTheme.darkBrass, width: 1.2),
      ),
      child: Text(label, style: TextStyle(color: selected ? const Color(0xFF1E1B17) : Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
    ),
  );

  Widget _captureBar(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      IconButton(onPressed: _pickFromGallery, icon: const Icon(Icons.image_outlined, color: Colors.white, size: 28), tooltip: 'اختيار من المعرض'),
      GestureDetector(
        onTap: _capture,
        child: Container(
          width: 74,
          height: 74,
          decoration: const BoxDecoration(shape: BoxShape.circle, border: Border.fromBorderSide(BorderSide(color: Colors.white, width: 3))),
          padding: const EdgeInsets.all(6),
          child: const DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white)),
        ),
      ),
      IconButton(onPressed: () => context.push('/receipts/archive'), icon: const Icon(Icons.folder_open_outlined, color: Colors.white, size: 28), tooltip: 'أرشيف الفواتير'),
    ]),
  );
}

/// أربع زوايا نحاسية مزخرفة تؤطّر مكان الفاتورة — دليل بصري فقط، بلا
/// كشف حواف فعلي.
class _CornerBrackets extends StatelessWidget {
  const _CornerBrackets();
  static const _size = 38.0;
  static const _thickness = 2.5;
  static const _inset = 22.0;

  @override
  Widget build(BuildContext context) => Stack(children: [
    Positioned(top: _inset, left: _inset, child: _bracket(top: true, left: true)),
    Positioned(top: _inset, right: _inset, child: _bracket(top: true, left: false)),
    Positioned(bottom: _inset, left: _inset, child: _bracket(top: false, left: true)),
    Positioned(bottom: _inset, right: _inset, child: _bracket(top: false, left: false)),
  ]);

  Widget _bracket({required bool top, required bool left}) => Container(
    width: _size,
    height: _size,
    decoration: BoxDecoration(
      border: Border(
        top: top ? const BorderSide(color: AppTheme.darkBrass, width: _thickness) : BorderSide.none,
        bottom: !top ? const BorderSide(color: AppTheme.darkBrass, width: _thickness) : BorderSide.none,
        left: left ? const BorderSide(color: AppTheme.darkBrass, width: _thickness) : BorderSide.none,
        right: !left ? const BorderSide(color: AppTheme.darkBrass, width: _thickness) : BorderSide.none,
      ),
      borderRadius: BorderRadius.only(
        topLeft: top && left ? const Radius.circular(6) : Radius.zero,
        topRight: top && !left ? const Radius.circular(6) : Radius.zero,
        bottomLeft: !top && left ? const Radius.circular(6) : Radius.zero,
        bottomRight: !top && !left ? const Radius.circular(6) : Radius.zero,
      ),
    ),
  );
}
