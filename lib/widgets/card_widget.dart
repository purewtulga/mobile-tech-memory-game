import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/memory_card.dart';

/// Гоёмсог 3D эргэлттэй карт widget.
class CardWidget extends StatelessWidget {
  const CardWidget({super.key, required this.card, required this.onTap});

  final MemoryCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isFlipped = card.isVisible;

    return Semantics(
      button: true,
      label: isFlipped ? 'Карт: ${card.symbol}' : 'Хаалттай карт',
      child: AnimatedOpacity(
        opacity: card.isMatched ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 300),
        child: IgnorePointer(
          ignoring: card.isMatched,
          child: GestureDetector(
            onTap: onTap,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: isFlipped ? 1 : 0),
              duration: const Duration(milliseconds: 350),
              builder: (context, value, child) {
                final angle = value * math.pi;
                final showFront = angle >= math.pi / 2;

                return Transform(
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001) // perspective
                    ..rotateY(angle),
                  alignment: Alignment.center,
                  child: showFront
                      ? Transform(
                          transform: Matrix4.identity()..rotateY(math.pi),
                          alignment: Alignment.center,
                          child: _buildFront(scheme, card.symbol),
                        )
                      : _buildBack(scheme),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBack(ColorScheme scheme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.psychology_outlined,
        color: scheme.onPrimary,
        size: 32,
      ),
    );
  }

  Widget _buildFront(ColorScheme scheme, String symbol) {
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Text(symbol, style: const TextStyle(fontSize: 38)),
        ),
      ),
    );
  }
}
