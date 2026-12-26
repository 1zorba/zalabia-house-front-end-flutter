import 'dart:ui';
import 'package:flutter/material.dart';

class SuccessDialog {
  /// يعرض حوار نجاح ولا ينتقل حتى يضغط المستخدم على زر الموافق
  static Future<void> show(
    BuildContext context,
    String message, {
    String title = 'تم بنجاح',
    String buttonText = 'موافق',
    VoidCallback? onConfirm,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'SuccessDialog',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (dialogContext, _, __) {
        return _SuccessDialogCard(
          title: title,
          message: message,
          buttonText: buttonText,
          onConfirm: () {
            Navigator.of(dialogContext).pop();
            onConfirm?.call();
          },
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.86, end: 1.0).animate(curved),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.08),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class _SuccessDialogCard extends StatefulWidget {
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback onConfirm;

  const _SuccessDialogCard({
    required this.title,
    required this.message,
    required this.buttonText,
    required this.onConfirm,
  });

  @override
  State<_SuccessDialogCard> createState() => _SuccessDialogCardState();
}

class _SuccessDialogCardState extends State<_SuccessDialogCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fxController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  late final Animation<double> _checkProgress = CurvedAnimation(
    parent: _fxController,
    curve: const Interval(0.15, 0.65, curve: Curves.easeOutCubic),
  );

  late final Animation<double> _shimmerPos =
      Tween<double>(begin: -1.6, end: 2.2).animate(
        CurvedAnimation(
          parent: _fxController,
          curve: const Interval(0.35, 1.0, curve: Curves.easeInOutCubic),
        ),
      );

  @override
  void initState() {
    super.initState();
    _fxController.forward();
  }

  @override
  void dispose() {
    _fxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF10B981);
    const secondary = Color(0xFF38BDF8);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Material(
          color: Colors.transparent,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: AnimatedBuilder(
                  animation: _fxController,
                  builder: (context, _) {
                    return Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF0A0F1C,
                            ).withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: primary.withValues(alpha: 0.45),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: primary.withValues(alpha: 0.22),
                                blurRadius: 32,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [primary, secondary],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: primary.withValues(alpha: 0.35),
                                      blurRadius: 20,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: CustomPaint(
                                    size: const Size(30, 30),
                                    painter: _CheckmarkPainter(
                                      progress: _checkProgress.value,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                widget.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    gradient: const LinearGradient(
                                      colors: [primary, secondary],
                                    ),
                                  ),
                                  child: ElevatedButton(
                                    onPressed: widget.onConfirm,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: Text(
                                      widget.buttonText,
                                      style: const TextStyle(
                                        color: Color(0xFF041016),
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: FractionalTranslation(
                              translation: Offset(_shimmerPos.value, 0),
                              child: Transform.rotate(
                                angle: -0.35,
                                child: Container(
                                  width: 110,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Colors.white.withValues(alpha: 0.14),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;

  _CheckmarkPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = const Color(0xFF041016)
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final p1 = Offset(size.width * 0.20, size.height * 0.54);
    final p2 = Offset(size.width * 0.44, size.height * 0.78);
    final p3 = Offset(size.width * 0.82, size.height * 0.28);

    final path = Path();
    if (progress < 0.45) {
      final t = progress / 0.45;
      path.moveTo(p1.dx, p1.dy);
      path.lineTo(lerpDouble(p1.dx, p2.dx, t)!, lerpDouble(p1.dy, p2.dy, t)!);
    } else {
      final t = (progress - 0.45) / 0.55;
      path.moveTo(p1.dx, p1.dy);
      path.lineTo(p2.dx, p2.dy);
      path.lineTo(lerpDouble(p2.dx, p3.dx, t)!, lerpDouble(p2.dy, p3.dy, t)!);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
