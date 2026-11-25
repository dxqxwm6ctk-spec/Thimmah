import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class ReceiptProcessingScreen extends StatefulWidget {
  const ReceiptProcessingScreen({super.key});

  @override
  State<ReceiptProcessingScreen> createState() => _ReceiptProcessingScreenState();
}

class _ReceiptProcessingScreenState extends State<ReceiptProcessingScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RotationTransition(
                turns: _controller,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.brassOn(brightness).withValues(alpha: .1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.document_scanner_rounded,
                    size: 48,
                    color: AppTheme.brassOn(brightness),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'نقرأ الفاتورة…',
                style: AppTheme.titleStyle.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text(
                'نستخرج التاجر، والتاريخ، والمجموع، والبنود',
                style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
