import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Existing burst API, with an optional CS3 stack-first animation.
class CoinBurstOverlay {
  CoinBurstOverlay._();

  static void show(
      BuildContext context, {
        required GlobalKey targetKey,
        GlobalKey? sourceKey,
        Offset? startPosition,
        required String coinAsset,
        int coinCount = 10,
        Duration baseDuration = const Duration(milliseconds: 700),
        Duration staggerDelay = const Duration(milliseconds: 55),
        double coinSize = 26,
        VoidCallback? onCoinLanded,
        VoidCallback? onComplete,
        bool stackFirst = false,
        Duration stackDuration = const Duration(milliseconds: 500),
        VoidCallback? onFlightStarted,
      }) {
    assert(startPosition != null || sourceKey != null);
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    final overlayBox = overlay?.context.findRenderObject();
    final targetBox = targetKey.currentContext?.findRenderObject();

    if (overlay == null ||
        overlayBox is! RenderBox ||
        targetBox is! RenderBox ||
        !overlayBox.attached ||
        !targetBox.attached ||
        !overlayBox.hasSize ||
        !targetBox.hasSize ||
        coinCount <= 0) {
      onComplete?.call();
      return;
    }

    final target = overlayBox.globalToLocal(
      targetBox.localToGlobal(targetBox.size.center(Offset.zero)),
    );

    Offset globalOrigin;
    if (startPosition != null) {
      globalOrigin = startPosition;
    } else {
      final sourceBox = sourceKey?.currentContext?.findRenderObject();
      if (sourceBox is! RenderBox ||
          !sourceBox.attached ||
          !sourceBox.hasSize) {
        onComplete?.call();
        return;
      }
      globalOrigin = sourceBox.localToGlobal(
        sourceBox.size.center(Offset.zero),
      );
    }
    final origin = overlayBox.globalToLocal(globalOrigin);
    final effectiveSize = math.min(
      math.max(coinSize, 1.0),
      overlayBox.size.shortestSide * 0.13,
    );

    late OverlayEntry entry;
    bool removed = false;
    void finish() {
      if (removed) return;
      removed = true;
      entry.remove();
      entry.dispose();
      onComplete?.call();
    }

    entry = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: IgnorePointer(
          child: _CoinAnimation(
            origin: origin,
            target: target,
            screenSize: overlayBox.size,
            count: coinCount,
            coinSize: effectiveSize,
            asset: coinAsset,
            baseDuration: baseDuration,
            staggerDelay: staggerDelay,
            stackDuration: stackFirst ? stackDuration : Duration.zero,
            stackFirst: stackFirst,
            onFlightStarted: onFlightStarted,
            onCoinLanded: onCoinLanded,
            onComplete: finish,
          ),
        ),
      ),
    );
    overlay.insert(entry);
  }
}

class _CoinAnimation extends StatefulWidget {
  final Offset origin;
  final Offset target;
  final Size screenSize;
  final int count;
  final double coinSize;
  final String asset;
  final Duration baseDuration;
  final Duration staggerDelay;
  final Duration stackDuration;
  final bool stackFirst;
  final VoidCallback? onFlightStarted;
  final VoidCallback? onCoinLanded;
  final VoidCallback onComplete;

  const _CoinAnimation({
    required this.origin,
    required this.target,
    required this.screenSize,
    required this.count,
    required this.coinSize,
    required this.asset,
    required this.baseDuration,
    required this.staggerDelay,
    required this.stackDuration,
    required this.stackFirst,
    required this.onFlightStarted,
    required this.onCoinLanded,
    required this.onComplete,
  });

  @override
  State<_CoinAnimation> createState() => _CoinAnimationState();
}

class _CoinAnimationState extends State<_CoinAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_CoinMotion> _motions;
  late final List<bool> _landed;
  late final double _stackMs;
  late final double _totalMs;
  bool _flightStarted = false;

  @override
  void initState() {
    super.initState();
    _stackMs = math.max(0, widget.stackDuration.inMilliseconds).toDouble();
    final step = math.max(0, widget.staggerDelay.inMilliseconds);
    final flyMs = math.max(1, widget.baseDuration.inMilliseconds);
    _landed = List.filled(widget.count, false);

    final half = widget.coinSize / 2;
    final availableBelow = math.max(
      0.0, widget.screenSize.height - half - widget.origin.dy,
    );
    final availableAbove = math.max(0.0, widget.origin.dy - half);
    final stackDirection = availableBelow >= availableAbove ? 1.0 : -1.0;
    final stackRoom = math.max(availableAbove, availableBelow);
    final stackSpacing = math.min(
      math.min(widget.coinSize * 0.12,
          widget.screenSize.height * 0.12 / widget.count),
      stackRoom / math.max(1, widget.count - 1),
    );

    _motions = List.generate(widget.count, (i) {
      final random = math.Random(i * 998);
      final spread = Offset(
        (random.nextDouble() - 0.5) * widget.coinSize * 2,
        (random.nextDouble() - 0.5) * widget.coinSize,
      );
      final stackOffset = Offset(
        0,
        (widget.count - 1 - i) * stackSpacing * stackDirection,
      );
      final start = widget.origin +
          (widget.stackFirst ? stackOffset : spread);
      var arc = math.min(
        widget.screenSize.height * 0.25,
        widget.coinSize * (2.5 + random.nextDouble()),
      );

      // Positive arc goes upward. When the header is near the top,
      // bend the path downward instead, keeping it inside the overlay.
      if (widget.stackFirst) {
        final above = math.max(
          0.0, math.min(start.dy, widget.target.dy) - half,
        );
        final below = math.max(
          0.0,
          widget.screenSize.height -
              math.max(start.dy, widget.target.dy) - half,
        );
        if (above < arc && below > above) {
          arc = -math.min(arc, below);
        } else {
          arc = math.min(arc, above);
        }
      }
      return _CoinMotion(
        start: start,
        arc: arc,
        delayMs: _stackMs +
            (widget.stackFirst ? widget.count - 1 - i : i) * step,
        flightMs: (flyMs + (widget.stackFirst ? 0 : random.nextInt(150)))
            .toDouble(),
      );
    });

    _totalMs = _motions
        .map((m) => m.delayMs + m.flightMs)
        .reduce((a, b) => math.max(a, b));
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _totalMs.ceil()),
    )
      ..addListener(_updateCallbacks)
      ..addStatusListener(_onStatus);

    _controller.forward();
  }

  void _updateCallbacks() {
    final elapsed = _controller.value * _totalMs;
    if (!_flightStarted && elapsed >= _stackMs) {
      _flightStarted = true;
      widget.onFlightStarted?.call();
    }
    for (var i = 0; i < _motions.length; i++) {
      final motion = _motions[i];
      if (!_landed[i] && elapsed >= motion.delayMs + motion.flightMs) {
        _landed[i] = true;
        widget.onCoinLanded?.call();
      }
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _updateCallbacks();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onComplete();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: Image.asset(
        widget.asset,
        width: widget.coinSize,
        height: widget.coinSize,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
      ),
      builder: (context, coin) {
        final elapsed = _controller.value * _totalMs;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (int i = 0; i < _motions.length; i++)
              _buildCoin(i, elapsed, coin!),
          ],
        );
      },
    );
  }

  Widget _buildCoin(int i, double elapsed, Widget coin) {
    final motion = _motions[i];
    if (elapsed >= motion.delayMs + motion.flightMs) {
      return const SizedBox.shrink();
    }

    Offset position;
    double scale;
    double opacity;
    if (elapsed < motion.delayMs) {
      if (!widget.stackFirst) return const SizedBox.shrink();

      final fallDuration = math.min(160.0, _stackMs);
      final dropStart = (widget.count <= 1
          ? 0.0
          : i / (widget.count - 1)) *
          math.max(0.0, _stackMs - fallDuration);
      if (elapsed < dropStart) return const SizedBox.shrink();
      final t = ((elapsed - dropStart) / math.max(1.0, fallDuration))
          .clamp(0.0, 1.0).toDouble();

      // Each coin emerges from the actual AD REWARDS icon, then
      // settles into its stack position (no off-screen drop).
      position = Offset.lerp(
        widget.origin,
        motion.start,
        Curves.easeOutCubic.transform(t),
      )!;
      scale = 0.9 + 0.1 * t;
      opacity = math.min(1.0, t * 4);
    } else {
      final raw = ((elapsed - motion.delayMs) / motion.flightMs)
          .clamp(0.0, 1.0).toDouble();
      final t = Curves.easeInOutCubic.transform(raw);
      position = Offset.lerp(motion.start, widget.target, t)! -
          Offset(0, motion.arc * math.sin(math.pi * t));
      scale = widget.stackFirst
          ? 1.0 - 0.78 * t
          : (raw < 0.15 ? 0.4 + raw / 0.15 * 0.8 : 1.2 - t);
      opacity = ((1 - raw) / 0.15).clamp(0.0, 1.0).toDouble();
    }
    return Positioned(
      left: position.dx - widget.coinSize / 2,
      top: position.dy - widget.coinSize / 2,
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(scale: scale, child: coin),
      ),
    );
  }
}

class _CoinMotion {
  final Offset start;
  final double arc;
  final double delayMs;
  final double flightMs;

  const _CoinMotion({
    required this.start,
    required this.arc,
    required this.delayMs,
    required this.flightMs,
  });
}
