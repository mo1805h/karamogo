import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

/// A tactile "3D" button: a coloured face sitting on a darker edge, which
/// sinks when pressed. Used for every tappable card and answer in the app.
class Chunky extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color? edge;
  final Color? border;
  final double radius;
  final double depth;
  final EdgeInsetsGeometry padding;

  const Chunky({
    super.key,
    required this.child,
    this.onTap,
    this.color = Colors.white,
    this.edge,
    this.border,
    this.radius = 20,
    this.depth = 5,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  State<Chunky> createState() => _ChunkyState();
}

class _ChunkyState extends State<Chunky> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final edge = widget.edge ??
        (widget.color == Colors.white ? KColors.line : KColors.darken(widget.color));
    final pressed = _down && widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        margin: EdgeInsets.only(top: pressed ? widget.depth : 0, bottom: pressed ? 0 : widget.depth),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: widget.border ?? edge, width: 2),
          boxShadow: pressed
              ? const []
              : [BoxShadow(color: edge, offset: Offset(0, widget.depth), blurRadius: 0)],
        ),
        child: widget.child,
      ),
    );
  }
}

/// An emoji inside a soft tinted circle.
class EmojiBadge extends StatelessWidget {
  final String emoji;
  final Color color;
  final double size;

  const EmojiBadge({super.key, required this.emoji, required this.color, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: KColors.tint(color), shape: BoxShape.circle),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}

/// Rounded progress bar.
class KProgress extends StatelessWidget {
  final double value;
  final Color color;
  final double height;

  const KProgress({super.key, required this.value, required this.color, this.height = 12});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Stack(
        children: [
          Container(height: height, color: KColors.sand),
          AnimatedFractionallySizedBox(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            widthFactor: value.clamp(0.0, 1.0),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(height),
              ),
              alignment: Alignment.topCenter,
              padding: EdgeInsets.symmetric(horizontal: height / 2, vertical: height / 5),
              child: Container(
                height: max(2.0, height / 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three stars, filled according to [count].
class StarsRow extends StatelessWidget {
  final int count;
  final double size;

  const StarsRow({super.key, required this.count, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (i) => Icon(
          Icons.star_rounded,
          color: i < count ? KColors.star : KColors.line,
          size: size,
        ),
      ),
    );
  }
}

/// Round "listen again" button.
class ListenButton extends StatelessWidget {
  final VoidCallback onPressed;
  final double size;
  final Color color;

  const ListenButton({super.key, required this.onPressed, this.size = 56, this.color = KColors.leaf});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Écouter',
      child: Chunky(
        onTap: onPressed,
        color: color,
        radius: size,
        depth: 4,
        padding: EdgeInsets.all(size * 0.2),
        child: Icon(Icons.volume_up_rounded, color: Colors.white, size: size * 0.5),
      ),
    );
  }
}

/// Small notice shown while Mooré recordings are not uploaded yet.
class MissingAudioNote extends StatelessWidget {
  const MissingAudioNote({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: KColors.sand, borderRadius: BorderRadius.circular(12)),
      child: const Text('Audio en mooré bientôt disponible',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: KColors.muted)),
    );
  }
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

String languageName(String code) => switch (code) {
      'mos' => 'Mooré',
      'dyu' => 'Dioula',
      _ => 'Français',
    };
