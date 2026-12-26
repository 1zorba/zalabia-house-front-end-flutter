import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

class ErrorToast {
  static OverlayEntry? _currentEntry;
  static Timer? _dismissTimer;

  /// استدعِها من أي شاشة بتمرير context والرسالة فقط
  static void show(
    BuildContext context,
    String message, {
    Duration duration = const Duration(seconds: 3),
  }) {
    _dismissTimer?.cancel();
    _currentEntry?.remove();
    _currentEntry = null;

    final overlay = Overlay.of(context);
    late _IslandErrorToastState toastState;

    _currentEntry = OverlayEntry(
      builder: (_) => _IslandErrorToast(
        message: message,
        duration: duration,
        onReady: (state) => toastState = state,
        onDismissed: () {
          _dismissTimer?.cancel();
          _currentEntry?.remove();
          _currentEntry = null;
        },
      ),
    );

    overlay.insert(_currentEntry!);

    _dismissTimer = Timer(duration, () {
      if (_currentEntry != null && toastState.mounted) {
        toastState.dismiss();
      }
    });
  }
}

class _IslandErrorToast extends StatefulWidget {
  final String message;
  final Duration duration;
  final ValueChanged<_IslandErrorToastState> onReady;
  final VoidCallback onDismissed;

  const _IslandErrorToast({
    required this.message,
    required this.duration,
    required this.onReady,
    required this.onDismissed,
  });

  @override
  State<_IslandErrorToast> createState() => _IslandErrorToastState();
}

class _IslandErrorToastState extends State<_IslandErrorToast>
    with TickerProviderStateMixin {
  late final AnimationController _dropController =
      AnimationController.unbounded(vsync: this);

  late final AnimationController _fxController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  late final AnimationController _progressController = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  // مسح ضوئي قطري بعد الاستقرار
  late final Animation<double> _shimmerPos = Tween<double>(
    begin: -1.6,
    end: 2.2,
  ).animate(
    CurvedAnimation(
      parent: _fxController,
      curve: const Interval(0.28, 0.95, curve: Curves.easeInOutCubic),
    ),
  );

  // نبضة النقطة الحمراء الجانبية
  late final Animation<double> _dotPulse = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.0), weight: 50),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.55), weight: 50),
  ]).animate(
    CurvedAnimation(
      parent: _fxController,
      curve: const Interval(0.15, 1.0),
    ),
  );

  double _dragOffsetY = 0;
  bool _isDismissing = false;

  static const _dropSpring = SpringDescription(
    mass: 0.9,
    stiffness: 240,
    damping: 16,
  );

  @override
  void initState() {
    super.initState();
    widget.onReady(this);

    _dropController.value = -140;
    final sim = SpringSimulation(_dropSpring, -140, 0, 260);
    _dropController.animateWith(sim);

    _fxController.forward();
    _progressController.forward();
  }

  Future<void> dismiss() async {
    if (!mounted || _isDismissing) return;
    _isDismissing = true;
    _progressController.stop();

    await _dropController.animateTo(
      -175,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeInExpo,
    );

    widget.onDismissed();
  }

  @override
  void dispose() {
    _dropController.dispose();
    _fxController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top + 12;

    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: dismiss,
          onVerticalDragUpdate: (d) {
            if (d.delta.dy < 0 || _dragOffsetY < 0) {
              setState(() {
                _dragOffsetY = (_dragOffsetY + d.delta.dy).clamp(-130.0, 0.0);
              });
            }
          },
          onVerticalDragEnd: (d) {
            if (_dragOffsetY < -30 || (d.primaryVelocity ?? 0) < -420) {
              dismiss();
            } else {
              setState(() => _dragOffsetY = 0);
            }
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _dropController,
              _fxController,
              _progressController,
            ]),
            builder: (context, child) {
              final rawY = _dropController.value + _dragOffsetY;
              final progress = ((rawY + 140) / 140).clamp(0.0, 1.0);

              // سقوط بقوس ناعم + انكماش/تمدد شبيه بالكبسولة الذكية
              final arcX = (1.0 - progress) * 18;
              final scaleX = lerpDouble(0.68, 1.0, Curves.easeOutBack.transform(progress))!;
              final scaleY = lerpDouble(0.55, 1.0, Curves.easeOutCubic.transform(progress))!;
              final opacity = progress.clamp(0.0, 1.0);

              return Transform.translate(
                offset: Offset(arcX, rawY),
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scaleX: scaleX,
                    scaleY: scaleY,
                    alignment: Alignment.topCenter,
                    child: child,
                  ),
                ),
              );
            },
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: _PillSurface(
                message: widget.message,
                shimmerPos: _shimmerPos.value,
                dotPulse: _dotPulse.value,
                remainingRatio: (1.0 - _progressController.value).clamp(0.0, 1.0),
                onClose: dismiss,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillSurface extends StatelessWidget {
  final String message;
  final double shimmerPos;
  final double dotPulse;
  final double remainingRatio;
  final VoidCallback onClose;

  const _PillSurface({
    required this.message,
    required this.shimmerPos,
    required this.dotPulse,
    required this.remainingRatio,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF06070A).withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.22),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF2A5F).withValues(alpha: 0.22),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
                    child: Row(
                      children: [
                        // شارة حالة مضيئة بتدرّج أحمر/نيون
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFF2A5F), Color(0xFF7C3AED)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFFF2A5F)
                                    .withValues(alpha: 0.35 * dotPulse),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.key_off_rounded,
                            color: Colors.white,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            message,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFF8FAFC),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        // نقطة نبض صغيرة + زر إغلاق مدمج
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(left: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFFFF2A5F)
                                .withValues(alpha: dotPulse),
                          ),
                        ),
                        InkWell(
                          onTap: onClose,
                          borderRadius: BorderRadius.circular(20),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              size: 17,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // شريط تقدم رفيع جداً مدمج أسفل الكبسولة
                  Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: remainingRatio,
                      child: Container(
                        height: 2,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFFF2A5F), Color(0xFF38BDF8)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // طبقة المسح الضوئي (Shimmer) فوق الكبسولة
            Positioned.fill(
              child: IgnorePointer(
                child: FractionalTranslation(
                  translation: Offset(shimmerPos, 0),
                  child: Transform.rotate(
                    angle: -0.35,
                    child: Container(
                      width: 90,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withValues(alpha: 0.16),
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
        ),
      ),
    );
  }
}