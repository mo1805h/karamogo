import 'package:flutter/material.dart';

import '../theme.dart';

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
          i < count ? Icons.star_rounded : Icons.star_outline_rounded,
          color: i < count ? KColors.star : Colors.black26,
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

  const ListenButton({super.key, required this.onPressed, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: IconButton.filled(
        onPressed: onPressed,
        iconSize: size * 0.5,
        style: IconButton.styleFrom(backgroundColor: KColors.green),
        icon: const Icon(Icons.volume_up_rounded, color: Colors.white),
        tooltip: 'Écouter',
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
      decoration: BoxDecoration(
        color: KColors.sand,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text('Audio en mooré bientôt disponible',
          style: TextStyle(fontSize: 13, color: KColors.ink)),
    );
  }
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text, style: const TextStyle(fontSize: 16)),
      behavior: SnackBarBehavior.floating,
    ));
}

String languageName(String code) => switch (code) {
      'mos' => 'Mooré',
      'dyu' => 'Dioula',
      _ => 'Français',
    };
