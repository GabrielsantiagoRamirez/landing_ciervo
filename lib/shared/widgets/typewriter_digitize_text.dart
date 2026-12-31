import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Texto con efecto de escritura + digitalización (cursor dorado y destello).
///
/// Respeta `MediaQuery.disableAnimations` (prefers-reduced-motion): en ese caso
/// muestra el texto completo de inmediato.
class TypewriterDigitizeText extends StatefulWidget {
  const TypewriterDigitizeText({
    super.key,
    required this.text,
    required this.style,
    this.textAlign = TextAlign.start,
    this.charDuration = const Duration(milliseconds: 28),
    this.startDelay = Duration.zero,
    this.showCursor = true,
    this.onCompleted,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final Duration charDuration;
  final Duration startDelay;
  final bool showCursor;
  final VoidCallback? onCompleted;

  @override
  State<TypewriterDigitizeText> createState() => _TypewriterDigitizeTextState();
}

class _TypewriterDigitizeTextState extends State<TypewriterDigitizeText>
    with TickerProviderStateMixin {
  int _visibleChars = 0;
  Timer? _typeTimer;
  late final AnimationController _cursorController;
  late final AnimationController _glitchController;
  bool _done = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 530),
    )..repeat(reverse: true);
    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _begin());
  }

  @override
  void didUpdateWidget(covariant TypewriterDigitizeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _typeTimer?.cancel();
      _visibleChars = 0;
      _done = false;
      _started = false;
      _begin();
    }
  }

  void _begin() {
    if (!mounted || _started) return;
    _started = true;

    if (MediaQuery.disableAnimationsOf(context) || widget.text.isEmpty) {
      setState(() {
        _visibleChars = widget.text.length;
        _done = true;
      });
      widget.onCompleted?.call();
      return;
    }

    Future<void>.delayed(widget.startDelay, () {
      if (!mounted) return;
      _typeTimer = Timer.periodic(widget.charDuration, (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_visibleChars >= widget.text.length) {
          timer.cancel();
          setState(() => _done = true);
          _glitchController.forward(from: 0);
          widget.onCompleted?.call();
          return;
        }
        setState(() => _visibleChars++);
        if (_visibleChars % 4 == 0) {
          _glitchController.forward(from: 0);
        }
      });
    });
  }

  @override
  void dispose() {
    _typeTimer?.cancel();
    _cursorController.dispose();
    _glitchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = widget.text.substring(0, _visibleChars.clamp(0, widget.text.length));
    final showCursor = widget.showCursor && !_done;

    return AnimatedBuilder(
      animation: Listenable.merge([_cursorController, _glitchController]),
      builder: (context, _) {
        final glitch = Curves.easeOut.transform(_glitchController.value);
        final glow = AppColors.gold.withValues(alpha: 0.18 * (1 - glitch));
        final cursorOpacity = showCursor ? _cursorController.value : 0.0;

        return Stack(
          alignment: _stackAlignment,
          children: [
            // Reserva de espacio para evitar saltos de layout.
            Opacity(
              opacity: 0,
              child: Text(
                widget.text,
                textAlign: widget.textAlign,
                style: widget.style,
              ),
            ),
            Transform.translate(
              offset: Offset(math.sin(glitch * math.pi * 2) * 1.2, 0),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: visible,
                      style: widget.style.copyWith(
                        shadows: [
                          Shadow(color: glow, blurRadius: 10 + 8 * (1 - glitch)),
                          Shadow(
                            color: AppColors.gold.withValues(alpha: 0.12 * (1 - glitch)),
                            blurRadius: 22,
                          ),
                        ],
                      ),
                    ),
                    if (showCursor)
                      TextSpan(
                        text: '▌',
                        style: widget.style.copyWith(
                          color: AppColors.gold.withValues(alpha: 0.35 + 0.65 * cursorOpacity),
                          fontWeight: FontWeight.w400,
                          shadows: [
                            Shadow(
                              color: AppColors.gold.withValues(alpha: 0.5),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                textAlign: widget.textAlign,
              ),
            ),
          ],
        );
      },
    );
  }

  Alignment get _stackAlignment {
    return switch (widget.textAlign) {
      TextAlign.center => Alignment.center,
      TextAlign.right || TextAlign.end => Alignment.centerRight,
      _ => Alignment.centerLeft,
    };
  }
}
